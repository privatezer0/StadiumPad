import Foundation
import AudioToolbox
import CoreAudio

struct InputDevice: Identifiable {
    let id: AudioDeviceID
    let name: String
    let uid: String
    let channels: Int
}
func inputDevices() -> [InputDevice] {
    var address = AudioObjectPropertyAddress(mSelector:kAudioHardwarePropertyDevices,mScope:kAudioObjectPropertyScopeGlobal,mElement:kAudioObjectPropertyElementMain)
    var size: UInt32 = 0
    guard AudioObjectGetPropertyDataSize(AudioObjectID(kAudioObjectSystemObject),&address,0,nil,&size) == noErr else { return [] }
    var ids = [AudioDeviceID](repeating:0,count:Int(size)/MemoryLayout<AudioDeviceID>.size)
    guard AudioObjectGetPropertyData(AudioObjectID(kAudioObjectSystemObject),&address,0,nil,&size,&ids) == noErr else { return [] }
    return ids.compactMap { id in
        var a = AudioObjectPropertyAddress(mSelector:kAudioDevicePropertyStreamConfiguration,mScope:kAudioDevicePropertyScopeInput,mElement:kAudioObjectPropertyElementMain)
        var s: UInt32 = 0
        guard AudioObjectGetPropertyDataSize(id,&a,0,nil,&s) == noErr, s > 0 else { return nil }
        let p = UnsafeMutableRawPointer.allocate(byteCount:Int(s),alignment:MemoryLayout<AudioBufferList>.alignment)
        defer { p.deallocate() }
        guard AudioObjectGetPropertyData(id,&a,0,nil,&s,p) == noErr else { return nil }
        let buffers = UnsafeMutableAudioBufferListPointer(p.assumingMemoryBound(to:AudioBufferList.self))
        let count = buffers.reduce(0) { $0 + Int($1.mNumberChannels) }
        guard count > 0 else { return nil }
        func string(_ selector: AudioObjectPropertySelector) -> String? {
            var a = AudioObjectPropertyAddress(mSelector:selector,mScope:kAudioObjectPropertyScopeGlobal,mElement:kAudioObjectPropertyElementMain)
            var value: Unmanaged<CFString>?
            var size = UInt32(MemoryLayout<Unmanaged<CFString>?>.size)
            guard AudioObjectGetPropertyData(id,&a,0,nil,&size,&value) == noErr else { return nil }
            return value?.takeRetainedValue() as String?
        }
        guard let name = string(kAudioObjectPropertyName), let uid = string(kAudioDevicePropertyDeviceUID) else { return nil }
        return InputDevice(id:id,name:name,uid:uid,channels:count)
    }
}
struct CaptureError: LocalizedError {
    let message: String
    var errorDescription: String? { message }
}
final class AudioCapture {
    private var queue: AudioQueueRef?
    private let lock = NSLock()
    private var dsp = MeterDSP()
    private var channel = 0, channels = 0
    private var requeueError: OSStatus = noErr
    private var stopping = true
    private var lastBuffer = Date.distantPast
    func start(device: InputDevice, channel: Int) throws {
        stop()
        guard (1...device.channels).contains(channel) else { throw CaptureError(message:"That input channel is unavailable.") }
        self.channel = channel-1; channels = device.channels
        lock.lock(); dsp = MeterDSP(); requeueError = noErr; stopping = false; lastBuffer = Date(); lock.unlock()
        var format = AudioStreamBasicDescription(mSampleRate:48000,mFormatID:kAudioFormatLinearPCM,
            mFormatFlags:kAudioFormatFlagIsFloat | kAudioFormatFlagIsPacked,
            mBytesPerPacket:UInt32(4*channels),mFramesPerPacket:1,mBytesPerFrame:UInt32(4*channels),mChannelsPerFrame:UInt32(channels),mBitsPerChannel:32,mReserved:0)
        func require(_ status: OSStatus, _ action: String) throws {
            if status != noErr { throw CaptureError(message:"\(action) failed (\(status)). Check the selected device and microphone permission.") }
        }
        var q: AudioQueueRef?
        try require(AudioQueueNewInput(&format,{ user,queue,buffer,_,_,_ in
            guard let user else { return }
            let capture = Unmanaged<AudioCapture>.fromOpaque(user).takeUnretainedValue()
            let samples = buffer.pointee.mAudioData.assumingMemoryBound(to:Float.self)
            let count = Int(buffer.pointee.mAudioDataByteSize)/MemoryLayout<Float>.size
            capture.lock.lock()
            guard !capture.stopping else { capture.lock.unlock(); return }
            capture.dsp.consume(UnsafeBufferPointer(start:samples,count:count),channels:capture.channels,channel:capture.channel)
            capture.lastBuffer = Date()
            capture.lock.unlock()
            let status = AudioQueueEnqueueBuffer(queue,buffer,0,nil)
            if status != noErr { capture.lock.lock(); if !capture.stopping { capture.requeueError = status }; capture.lock.unlock() }
        },Unmanaged.passUnretained(self).toOpaque(),nil,nil,0,&q),"Opening audio input")
        guard let q else { throw CaptureError(message:"The audio input could not be opened.") }
        queue = q
        do {
            let uid = device.uid as CFString
            var uidReference = Unmanaged.passUnretained(uid)
            try require(AudioQueueSetProperty(q,kAudioQueueProperty_CurrentDevice,&uidReference,UInt32(MemoryLayout<Unmanaged<CFString>>.size)),"Selecting audio input")
            for _ in 0..<4 {
                var buffer: AudioQueueBufferRef?
                try require(AudioQueueAllocateBuffer(q,UInt32(1024*channels*4),&buffer),"Allocating audio input")
                if let buffer { try require(AudioQueueEnqueueBuffer(q,buffer,0,nil),"Preparing audio input") }
            }
            try require(AudioQueueStart(q,nil),"Starting audio input")
        } catch { stop(); throw error }
    }
    func resetMeasurement() {
        lock.lock(); dsp = MeterDSP(); lock.unlock()
    }
    func snapshot() -> (Reading,String?) {
        lock.lock(); defer { lock.unlock() }
        let error: String? = requeueError != noErr ? "Audio capture failed (\(requeueError)). Start a new take." :
            (Date().timeIntervalSince(lastBuffer) > 2 ? "No audio buffers received. Check the device connection and microphone permission." : nil)
        return (dsp.reading(),error)
    }
    func stop() {
        lock.lock(); stopping = true; lock.unlock()
        if let queue { AudioQueueStop(queue,true); AudioQueueDispose(queue,true); self.queue = nil }
    }
    deinit { stop() }
}
