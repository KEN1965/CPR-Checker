import SwiftUI

struct FreeRhythmView: View {
    private let backgroundColor = Color(red: 0.86, green: 0.94, blue: 1.0) // light blue
    private let buttonColor = Color(red: 0.12, green: 0.38, blue: 1.0) // vivid blue

    @State private var isRunning = false
    @State private var tapCount = 0
    @State private var bpm: Double? = nil
    @State private var tapTimestamps: [Date] = []
    @State private var ripples: [UUID] = []
    private let rippleColor = Color.white.opacity(0.7)
    
    var body: some View {
        ZStack(alignment: .top) {
            backgroundColor
                .ignoresSafeArea()

            VStack(spacing: 24) {
                Spacer(minLength: 24)

                Group {
                    if let bpm = bpm, isRunning, tapTimestamps.count >= 3 {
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
                Text("\(tapCount)")
                    .font(.system(size: 40, weight: .bold, design: .monospaced))
                    .foregroundStyle(.primary)
                
                Text("common.tapCount")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundStyle(.primary)
                    .opacity(0.8)

                ZStack {
                    // Ripple layers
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
                .frame(width: 240, height: 240)
                .contentShape(Circle())
                .onTapGesture {
                    // trigger ripple first
                    ripples.append(UUID())

                    if !isRunning {
                        isRunning = true
                        tapCount = 0
                        bpm = nil
                        tapTimestamps.removeAll()
                        tapTimestamps.append(Date())
                    } else {
                        tapCount += 1
                        bpm = BPMCalculator.appendTapAndComputeBPM(timestamps: &tapTimestamps)
                    }
                }

//                Spacer()

                Button {
                    isRunning = false
                    tapCount = 0
                    bpm = nil
                    tapTimestamps.removeAll()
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
        }
        .navigationBarTitleDisplayMode(.inline)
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
}

#Preview {
    NavigationStack { FreeRhythmView() }
}
