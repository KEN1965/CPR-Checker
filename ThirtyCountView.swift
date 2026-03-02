import SwiftUI
import Combine

struct ThirtyCountView: View {
    private let backgroundColor = Color(red: 0.86, green: 0.94, blue: 1.0) // light blue
    private let buttonColor = Color(red: 0.12, green: 0.38, blue: 1.0) // vivid blue

    @State private var isRunning = false
    @State private var tapCount = 0
    @State private var elapsedSeconds: Int = 0
    @State private var timerCancellable: AnyCancellable?
    @State private var ripples: [UUID] = []
    @State private var result: ResultType? = nil
    private let rippleColor = Color.white.opacity(0.7)
    @State private var bpm: Double? = nil
    @State private var tapTimestamps: [Date] = []


    private let targetCount = 30
    
    private enum ResultType {
        case good
        case bad
    }

    var body: some View {
        ZStack(alignment: .top) {
            backgroundColor
                .ignoresSafeArea()

            VStack(spacing: 24) {
                Spacer(minLength: 24)

                Group {
                    if let bpm = bpm, tapTimestamps.count >= 3 {
                        HStack(alignment: .lastTextBaseline, spacing: 8) {
                            Text(String(format: "%.0f", bpm))
                                .font(.system(size: 60, weight: .bold))
                                .foregroundStyle(.primary)
                            Text("common.bpm")
                                .font(.system(size: 12, weight: .medium))
                                .foregroundStyle(.primary)
                                .opacity(0.8)
                        }
                    } else {
                        Text("common.tapToStart")
                            .font(.system(size: 24, weight: .semibold))
                            .foregroundStyle(.primary)
                            .padding(.bottom, 40)
                    }
                }
                Text(timeString(from: elapsedSeconds))
                    .font(.system(size: 26, weight: .medium, design: .monospaced))
                    .foregroundStyle(.primary)
                    .padding(.top, 16)
                Text("\(tapCount)")
                    .font(.system(size: 40, weight: .bold, design: .monospaced))
                    .foregroundStyle(.primary)

                Text("common.tapCount")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundStyle(.primary)
                    .opacity(0.8)
                
                ZStack {
                    ForEach(ripples, id: \.self) { id in
                        RippleCircle(color: rippleColor) {
                            if let idx = ripples.firstIndex(of: id) {
                                ripples.remove(at: idx)
                            }
                        }
                    }

                    Circle()
                        .strokeBorder(Color.white.opacity(0.9), lineWidth: 8)
                        .background(Circle().fill(Color.white.opacity(0.2)))
                        .overlay(
                            Text("+")
                                .font(.system(size: 48, weight: .bold))
                                .foregroundStyle(.primary.opacity(0.9))
                        )
                }
                .overlay(
                    Group {
                        if let result = result {
                            Image(result == .good ? "good" : "bad")
                                .resizable()
                                .scaledToFit()
                                .frame(width: 240, height: 240)
                                .transition(.scale.combined(with: .opacity))
                                .allowsHitTesting(false)
                        }
                    }
                )
                .frame(width: 240, height: 240)
                .contentShape(Circle())
                .onTapGesture {
                    // Ignore taps if result is already shown
                    guard result == nil else { return }

                    ripples.append(UUID())
                    handleTap()
                }
                .allowsHitTesting(result == nil)
                
//                Spacer()

                Button {
                    reset()
                } label: {
                    Text("common.reset")
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .padding(.vertical, 16)
                        .background(
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .fill(buttonColor)
                        )
                }
                .buttonStyle(.plain)
                .padding(.horizontal, 40)

                Spacer()
            }

            if result != nil {
                Color.black.opacity(0.25)
                    .ignoresSafeArea()
                    .transition(.opacity)
                    .allowsHitTesting(false)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
    }

    private func handleTap() {
        if !isRunning {
            isRunning = true
            tapCount = 0
            elapsedSeconds = 0
            bpm = nil
            tapTimestamps.removeAll()
            startTimer()
        }

        bpm = BPMCalculator.appendTapAndComputeBPM(timestamps: &tapTimestamps)

        tapCount += 1
        if tapCount >= targetCount {
            // Reached 30
            stopTimer()
            isRunning = false
            if (15...18).contains(elapsedSeconds) {
                result = .good
            } else {
                result = .bad
            }
        }
    }

    private func startTimer() {
        stopTimer()
        timerCancellable = Timer.publish(every: 1, on: .main, in: .common)
            .autoconnect()
            .sink { _ in
                elapsedSeconds += 1
            }
    }

    private func stopTimer() {
        timerCancellable?.cancel()
        timerCancellable = nil
    }

    private func reset() {
        stopTimer()
        isRunning = false
        tapCount = 0
        elapsedSeconds = 0
        bpm = nil
        tapTimestamps.removeAll()
        result = nil
    }

    private func timeString(from totalSeconds: Int) -> String {
        let minutes = totalSeconds / 60
        let seconds = totalSeconds % 60
        return String(format: "%02d : %02d", minutes, seconds)
    }
}

private struct RippleCircle: View {
    let color: Color
    var onComplete: () -> Void

    @State private var scale: CGFloat = 0.1
    @State private var opacity: CGFloat = 1.0

    var body: some View {
        // Rainbow angular gradient
        let rainbow = AngularGradient(
            gradient: Gradient(colors: [
                .red, .orange, .yellow, .green, .mint, .cyan, .blue, .indigo, .purple, .pink, .red
            ]),
            center: .center
        )

        // Ring thickness can be tuned here
        let ringLineWidth: CGFloat = 32

        Circle()
            .fill(rainbow)
            // Mask with a stroked circle to create a band (ring) instead of a full disk
            .mask(
                Circle().stroke(lineWidth: ringLineWidth)
            )
            .scaleEffect(scale)
            .opacity(opacity)
            .onAppear {
                withAnimation(.easeOut(duration: 0.9)) {
                    scale = 1.7
                    opacity = 0.0
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.95) {
                    onComplete()
                }
            }
    }
}

#Preview {
    NavigationStack { ThirtyCountView() }
}
