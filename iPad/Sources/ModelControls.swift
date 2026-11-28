import SwiftUI
import StadiumProtocol

/// Gesture presentation only. The caller retains native context and confirmation.
struct ModelDial:View {
    @Binding var value:Double
    let range:ClosedRange<Double>
    let step:Double
    let name:String
    let display:String
    let editing:(Bool)->Void
    var cancel:()->Void = {}
    @State private var anchor:Double?
    @GestureState private var active=false
    @Environment(\.isEnabled) private var enabled
    private var fraction:Double {max(0,min(1,(value-range.lowerBound)/(range.upperBound-range.lowerBound)))}
    private func set(_ next:Double){value=max(range.lowerBound,min(range.upperBound,range.lowerBound+((next-range.lowerBound)/step).rounded()*step))}
    var body:some View {
        ZStack {
            Circle().fill(LinearGradient(colors:[Color(white:0.48),Color(white:0.12),Color(white:0.27)],startPoint:.topLeading,endPoint:.bottomTrailing))
            Circle().trim(from:0,to:0.75).stroke(.gray.opacity(0.5),style:StrokeStyle(lineWidth:4,lineCap:.round)).rotationEffect(.degrees(135)).padding(3)
            Circle().trim(from:0,to:0.75*fraction).stroke(.tint,style:StrokeStyle(lineWidth:4,lineCap:.round)).rotationEffect(.degrees(135)).padding(3)
            Capsule().fill(.white).frame(width:3,height:17).offset(y:-14).rotationEffect(.degrees(-135+270*fraction))
        }.frame(width:64,height:64).contentShape(Circle()).opacity(enabled ? 1:0.4)
        .gesture(DragGesture(minimumDistance:0).updating($active){_,v,_ in v=true}.onChanged {g in
            guard enabled else{return};if anchor==nil {anchor=value;editing(true)}
            set((anchor ?? value)+(-g.translation.height/180+g.translation.width/360)*(range.upperBound-range.lowerBound))
        }.onEnded {_ in guard enabled else{return};anchor=nil;editing(false)})
        .onChange(of:active){_,v in if !v {Task { @MainActor in await Task.yield();if anchor != nil {anchor=nil;cancel()}}}}
        .accessibilityIdentifier("model-dial-"+name)
        .accessibilityElement(children:.ignore).accessibilityLabel(name).accessibilityValue(display)
        .accessibilityHint("Drag up or right to increase; down or left to decrease")
        .accessibilityAdjustableAction {direction in guard enabled else{return};editing(true);set(value+(direction == .increment ? 1:-1)*max(step,(range.upperBound-range.lowerBound)/100));editing(false)}
    }
}

struct ModelSlider:View {
    @Binding var value:Double
    let range:ClosedRange<Double>
    let step:Double
    let name:String
    let editing:(Bool)->Void
    var cancel:()->Void = {}
    @GestureState private var active=false
    @State private var tracking=false
    @Environment(\.isEnabled) private var enabled
    private var fraction:Double {max(0,min(1,(value-range.lowerBound)/(range.upperBound-range.lowerBound)))}
    private func set(_ next:Double){value=max(range.lowerBound,min(range.upperBound,range.lowerBound+((next-range.lowerBound)/step).rounded()*step))}
    var body:some View {
        GeometryReader {g in
            let travel=max(1,g.size.width-30)
            ZStack(alignment:.leading) {
                Capsule().fill(.white.opacity(0.2)).frame(height:10).padding(.horizontal,15)
                Capsule().fill(.tint).frame(width:travel*fraction,height:10).offset(x:15)
                Circle().fill(.white).overlay(Circle().stroke(.tint,lineWidth:3)).frame(width:30,height:30).offset(x:travel*fraction)
            }.frame(maxHeight:.infinity).contentShape(Rectangle())
            .gesture(DragGesture(minimumDistance:0).updating($active){_,v,_ in v=true}.onChanged {g in
                guard enabled else{return};tracking=true;editing(true);set(range.lowerBound+max(0,min(1,(g.location.x-15)/travel))*(range.upperBound-range.lowerBound))
            }.onEnded {_ in guard enabled else{return};tracking=false;editing(false)})
        }.frame(height:44).opacity(enabled ? 1:0.4)
        .onChange(of:active){_,v in if !v {Task { @MainActor in await Task.yield();if tracking {tracking=false;cancel()}}}}
        .accessibilityIdentifier("model-slider-"+name)
        .accessibilityElement(children:.ignore).accessibilityLabel(name).accessibilityValue(String(format:"%.2f",value))
        .accessibilityAdjustableAction {direction in guard enabled else{return};editing(true);set(value+(direction == .increment ? 1:-1)*max(step,(range.upperBound-range.lowerBound)/100));editing(false)}
    }
}

#if DEBUG
/// Local gesture qualification. No monitor, transport, tone or settings are used.
struct ModelControlsHarness:View {
    @State private var value:Value = .number(5)
    @State private var working=false
    @State private var knobs=true
    private var definition:ParameterDefinition {try! JSONDecoder().decode(ParameterDefinition.self,from:Data(#"{"id":1,"key":"gain","name":"Gain","type":"f","minimum":0,"maximum":10,"unit":"","harness":false}"#.utf8))}
    var body:some View {
        VStack(spacing:24) {
            Text("Local control preview")
            Picker("Control view",selection:$knobs){Text("Knobs").tag(true);Text("Sliders").tag(false)}.pickerStyle(.segmented)
            ParameterRow(definition:definition,value:value,enabled:true,working:working,knobView:knobs){next in
                working=true;Task { @MainActor in value=next;working=false }
            }.frame(height:100)
            Text(String(format:"Submitted: %.2f",value.numeric ?? 0)).accessibilityIdentifier("model-control-submitted")
        }.padding(40).frame(width:500)
    }
}
#endif
