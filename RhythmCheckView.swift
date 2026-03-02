import SwiftUI

struct RhythmCheckView: View {
    // Colors consistent with HomeView
    private let backgroundColor = Color(red: 0.86, green: 0.94, blue: 1.0) // light blue
    private let buttonColor = Color(red: 0.12, green: 0.38, blue: 1.0) // vivid blue

    var onTapFree: () -> Void = {}
    var onTapThirty: () -> Void = {}

    @State private var goToFree = false
    @State private var goToThirty = false

    var body: some View {
        ZStack(alignment: .top) {
            backgroundColor
                .ignoresSafeArea()

            VStack(spacing: 24) {
                Spacer(minLength: 24)

                logoBlock
                    .padding(.horizontal, 24)
                    .padding(.bottom, 44)
//                Spacer()

                VStack(spacing: 12) {
                    PrimaryLargeButton(title: String(localized: "rhythmCheck.button.free"), action: { goToFree = true }, color: buttonColor)
                    PrimaryLargeButton(title: String(localized: "rhythmCheck.button.thirty"), action: { goToThirty = true }, color: buttonColor)
                }
                .padding(.horizontal, 40)

                Spacer()
            }
        }
        .navigationDestination(isPresented: $goToFree) {
            FreeRhythmView()
        }
        .navigationDestination(isPresented: $goToThirty) {
            ThirtyCountView()
        }
        .navigationTitle("app.name")
        .navigationBarTitleDisplayMode(.inline)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            AdMobBannerView(adUnitID: AdMobConfig.bannerAdUnitID)
                .frame(maxWidth: .infinity)
                .frame(height: 50)
                .background(backgroundColor)
        }
    }

    private var logoBlock: some View {
        VStack(spacing: 8) {
            Text("home.logo.letsCheckOut")
                .font(.system(size: 20, weight: .semibold))
                .foregroundStyle(.primary)
                .opacity(0.8)

            Text("CPR")
                .font(.system(size: 96, weight: .black, design: .rounded))
                .kerning(2)
                .foregroundStyle(.primary)

            Text("home.logo.fullName")
                .font(.system(size: 14, weight: .medium))
                .foregroundStyle(.primary)
                .opacity(0.8)
        }
        .multilineTextAlignment(.center)
    }
}

#Preview {
    NavigationStack { RhythmCheckView() }
}
