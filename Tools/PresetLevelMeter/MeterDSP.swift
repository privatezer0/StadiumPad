import Foundation

// Mono BS.1770 K weighting, 48 kHz, coefficients from ITU-R BS.1770-4 Tables 1/2.
// No acoustic calibration or true-peak claim is implied by digital loudness.
struct Biquad {
    let b0: Double, b1: Double, b2: Double, a1: Double, a2: Double
    var z1 = 0.0, z2 = 0.0
    mutating func process(_ x: Double) -> Double {
        let y = b0*x + z1
        z1 = b1*x - a1*y + z2
        z2 = b2*x - a2*y
        return y
    }
}
struct Reading: Codable {
    var seconds: Double
    var rmsDBFS: Double?
    var samplePeakDBFS: Double?
    var momentaryLUFS: Double?
    var shortTermLUFS: Double?
    var integratedLUFS: Double?
    var clippedSamples: Int
    var invalidSamples: Int
}
func powerDB(_ x: Double) -> Double? { x > 0 && x.isFinite ? 10*log10(x) : nil }
func lufs(_ x: Double) -> Double? { powerDB(x).map { $0 - 0.691 } }
final class MeterDSP {
    static let rate = 48000
    private var shelf = Biquad(b0:1.53512485958697,b1:-2.69169618940638,b2:1.19839281085285,a1:-1.69065929318241,a2:0.73248077421585)
    private var highpass = Biquad(b0:1,b1:-2,b2:1,a1:-1.99004745483398,a2:0.99007225036621)
    private var ring = [Double](repeating:0,count:144000)
    private var index = 0, count = 0
    private var sum400 = 0.0, sum3 = 0.0, rawSum = 0.0, peak = 0.0
    private var blocks = [Double]()
    private var clipped = 0, invalid = 0
    func consume(_ samples: UnsafeBufferPointer<Float>, channels: Int, channel: Int) {
        guard channels > 0, channel >= 0, channel < channels else { return }
        for i in stride(from:channel,to:samples.count,by:channels) { consume(Double(samples[i])) }
    }
    func consume(_ value: Double) {
        let x: Double
        if value.isFinite { x = value } else { invalid += 1; x = 0 }
        if abs(x) >= 0.9999 { clipped += 1 }
        rawSum += x*x; peak = max(peak,abs(x))
        let y = highpass.process(shelf.process(x)), p = y*y
        let old400 = ring[(index + ring.count - 19200) % ring.count]
        sum400 += p - old400
        sum3 += p - ring[index]
        ring[index] = p
        index = (index+1) % ring.count; count += 1
        if count >= 19200 && (count-19200) % 4800 == 0 { blocks.append(max(0,sum400)/19200) }
    }
    func reading() -> Reading {
        let aboveAbsolute = blocks.filter { (lufs($0) ?? -.infinity) > -70 }
        var integrated: Double?
        if !aboveAbsolute.isEmpty {
            let relativePower = aboveAbsolute.reduce(0,+)/Double(aboveAbsolute.count)*0.1
            let gated = aboveAbsolute.filter { $0 > relativePower }
            if !gated.isEmpty { integrated = lufs(gated.reduce(0,+)/Double(gated.count)) }
        }
        return Reading(seconds:Double(count)/48000,rmsDBFS:count > 0 ? powerDB(rawSum/Double(count)) : nil,
            samplePeakDBFS:powerDB(peak*peak),momentaryLUFS:count >= 19200 ? lufs(max(0,sum400)/19200) : nil,
            shortTermLUFS:count >= 144000 ? lufs(max(0,sum3)/144000) : nil,integratedLUFS:integrated,
            clippedSamples:clipped,invalidSamples:invalid)
    }
}
struct Measurement: Codable, Identifiable {
    var id = UUID()
    var date: Date
    var preset: String
    var guitar: String
    var setup: String
    var device: String
    var channel: Int
    var reading: Reading
    var referenceID: UUID?
    var suggestedDB: Double?
    var validForComparison: Bool { reading.seconds >= 3 && reading.clippedSamples == 0 && reading.invalidSamples == 0 && reading.integratedLUFS != nil }
}
func suggestedAdjustment(reference: Measurement?, measured: Measurement) -> Double? {
    guard let ref = reference, ref.validForComparison, measured.validForComparison,
          ref.device == measured.device, ref.channel == measured.channel,
          ref.setup == measured.setup, ref.guitar == measured.guitar,
          let target = ref.reading.integratedLUFS, let actual = measured.reading.integratedLUFS else { return nil }
    return target-actual
}
func selfTest() {
    func tone(_ amplitude: Double, _ seconds: Double, silence: Double = 0) -> Reading {
        let meter = MeterDSP()
        for n in 0..<Int(seconds*48000) { meter.consume(amplitude*sin(2 * .pi * 1000 * Double(n)/48000)) }
        for _ in 0..<Int(silence*48000) { meter.consume(0) }
        return meter.reading()
    }
    func check(_ ok: Bool, _ name: String) { if !ok { fatalError("FAILED: \(name)") }; print("PASS \(name)") }
    let a = tone(0.1,5), b = tone(0.2,5), gated = tone(0.1,5,silence:5)
    check(abs(a.rmsDBFS! - (-23.0103)) < 0.002,"sine RMS")
    check(abs(a.integratedLUFS! - (-23.0)) < 0.1,"1 kHz absolute loudness")
    check(abs(b.integratedLUFS!-a.integratedLUFS!-6.0206) < 0.001,"gain delta")
    check(abs(gated.integratedLUFS!-a.integratedLUFS!) < 0.2,"silence gating")
    check(abs(a.momentaryLUFS!-a.shortTermLUFS!) < 0.01,"rolling windows")
    check(tone(0,5).integratedLUFS == nil,"silence unavailable")
    check(tone(0.1,0.2).integratedLUFS == nil,"short segment unavailable")
    check(tone(1.1,0.5).clippedSamples > 0,"clipping detected")
    let bad = MeterDSP(); bad.consume(.nan)
    check(bad.reading().invalidSamples == 1,"nonfinite detected")
    let ref = Measurement(date:Date(),preset:"Reference",guitar:"G",setup:"Fixed",device:"D",channel:1,reading:a)
    var measured = Measurement(date:Date(),preset:"Test",guitar:"G",setup:"Fixed",device:"D",channel:1,reading:b)
    check(abs(suggestedAdjustment(reference:ref,measured:measured)! + 6.0206) < 0.001,"recommendation direction")
    measured.setup = "Moved mic"
    check(suggestedAdjustment(reference:ref,measured:measured) == nil,"setup mismatch blocked")
    measured.setup = "Fixed"; measured.reading.clippedSamples = 1
    check(suggestedAdjustment(reference:ref,measured:measured) == nil,"clipped recommendation blocked")
    check(MeterDSP().reading().seconds == 0,"fresh capture reset")
}
