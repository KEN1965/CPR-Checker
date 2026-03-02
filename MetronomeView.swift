import SwiftUI
import Combine
import AVFoundation

struct MetronomeView: View {
    @State private var bpm: Int = 110
    @State private var timeElapsed: Int = 0
    @State private var isRunning: Bool = false

    @State private var timerCancellable: AnyCancellable?
    @State private var tickTimer: DispatchSourceTimer?
    @State private var tickAudio = TickAudioEngine()
    private let tickQueue = DispatchQueue(label: "cprchecker.metronome.tick", qos: .userInteractive)

    private let bpmRange: ClosedRange<Int> = 90...130
    private let backgroundColor = Color(red: 0.85, green: 0.93, blue: 0.98)

    private var bpmBinding: Binding<Double> {
        Binding<Double>(
            get: { Double(bpm) },
            set: { newValue in
                let newBPM = Int(newValue.rounded())
                guard newBPM != bpm else { return }
                bpm = newBPM
                playSliderClick()
                if isRunning {
                    restartTickTimer()
                }
            }
        )
    }

    private var sliderBounds: ClosedRange<Double> {
        Double(bpmRange.lowerBound)...Double(bpmRange.upperBound)
    }

    var body: some View {
        ZStack {
            backgroundColor
                .ignoresSafeArea()

            VStack(spacing: 40) {
                Spacer().frame(height: 8)

                Text("\(bpm)")
                    .font(.system(size: 96, weight: .bold, design: .default))
                    .foregroundColor(.primary)

                Text(timeString(from: timeElapsed))
                    .font(.system(size: 36, weight: .medium, design: .monospaced))
                    .foregroundColor(.primary)
                    .padding(.bottom, 44)

                Slider(value: bpmBinding, in: sliderBounds, step: 1)
                    .disabled(isRunning)
                    .padding(.horizontal, 44)
                    .padding(.bottom, 40)

//                Spacer()

                Button {
                    toggleRunning()
                } label: {
                    Text(isRunning ? String(localized: "metronome.stop") : String(localized: "metronome.start"))
                        .font(.system(size: 26, weight: .semibold, design: .default))
                        .frame(maxWidth: .infinity)
                        .frame(height: 86)
                        .background(Color.accentColor)
                        .foregroundColor(.white)
                        .cornerRadius(12)
                        .padding(.horizontal, 40)
                }

                Spacer()
            }
        }
        .toolbar {
            ToolbarItem(placement: .principal) { Text("") }
        }
        .navigationBarTitleDisplayMode(.inline)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            AdMobBannerView(adUnitID: AdMobConfig.bannerAdUnitID)
                .frame(maxWidth: .infinity)
                .frame(height: 50)
                .background(backgroundColor)
        }
        .onChange(of: isRunning) { _, running in
            if running {
                startElapsedTimer()
                startTickTimer()
            } else {
                stopElapsedTimer()
                stopTickTimer()
                timeElapsed = 0
            }
        }
        .onDisappear {
            stopElapsedTimer()
            stopTickTimer()
            tickAudio.stop()
        }
    }

    private func toggleRunning() {
        isRunning.toggle()
    }

    // MARK: - Elapsed time (Combine Timer)
    private func startElapsedTimer() {
        timerCancellable = Timer.publish(every: 1, on: .main, in: .common)
            .autoconnect()
            .sink { _ in timeElapsed += 1 }
    }

    private func stopElapsedTimer() {
        timerCancellable?.cancel()
        timerCancellable = nil
    }

    // MARK: - Metronome tick (DispatchSourceTimer)
    private func startTickTimer() {
        stopTickTimer()
        let timer = DispatchSource.makeTimerSource(flags: [], queue: tickQueue)
        let interval = max(0.01, 60.0 / Double(bpm))
        // Play the first beat immediately, then keep a stable interval cadence.
        playTick()
        timer.schedule(deadline: .now() + interval, repeating: interval, leeway: .milliseconds(1))
        timer.setEventHandler { [tickAudio] in
            tickAudio.play(boost: true)
        }
        timer.resume()
        tickTimer = timer
    }

    private func restartTickTimer() {
        if isRunning {
            startTickTimer()
        }
    }

    private func stopTickTimer() {
        tickTimer?.setEventHandler {}
        tickTimer?.cancel()
        tickTimer = nil
    }

    private func playTick() {
        tickAudio.play(boost: true)
    }

    private func playSliderClick() {
        tickAudio.play(boost: false)
    }

    private func timeString(from totalSeconds: Int) -> String {
        let minutes = totalSeconds / 60
        let seconds = totalSeconds % 60
        return String(format: "%02d : %02d", minutes, seconds)
    }
}

private final class TickAudioEngine {
    private let engine = AVAudioEngine()
    private let player = AVAudioPlayerNode()
    private let format = AVAudioFormat(standardFormatWithSampleRate: 44_100, channels: 1)!
    private let normalBuffer: AVAudioPCMBuffer
    private let boostBuffer: AVAudioPCMBuffer

    init() {
        normalBuffer = TickAudioEngine.makeClickBuffer(format: format, gain: 0.7)
        boostBuffer = TickAudioEngine.makeClickBuffer(format: format, gain: 1.0)

        engine.attach(player)
        engine.connect(player, to: engine.mainMixerNode, format: format)
        startIfNeeded()
    }

    func play(boost: Bool) {
        startIfNeeded()
        let buffer = boost ? boostBuffer : normalBuffer
        player.scheduleBuffer(buffer, at: nil, options: .interrupts, completionHandler: nil)
        if !player.isPlaying {
            player.play()
        }
    }

    func stop() {
        player.stop()
        engine.stop()
    }

    private func startIfNeeded() {
        guard !engine.isRunning else { return }
        engine.prepare()
        try? engine.start()
        if !player.isPlaying {
            player.play()
        }
    }

    private static func makeClickBuffer(format: AVAudioFormat, gain: Float) -> AVAudioPCMBuffer {
        let sampleRate = format.sampleRate
        let duration: Double = 0.02
        let frameCount = AVAudioFrameCount(duration * sampleRate)
        let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frameCount)!
        buffer.frameLength = frameCount

        let frequency: Double = 2200
        let twoPi = 2.0 * Double.pi
        guard let channelData = buffer.floatChannelData?[0] else { return buffer }

        for i in 0..<Int(frameCount) {
            let t = Double(i) / sampleRate
            let envelope = exp(-t * 90)
            let sample = sin(twoPi * frequency * t) * envelope
            channelData[i] = Float(sample) * gain
        }

        return buffer
    }
}

struct MetronomeView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationStack { MetronomeView() }
    }
}
