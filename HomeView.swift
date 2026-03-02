import SwiftUI

struct HomeView: View {
    // Simple callbacks for buttons; replace with navigation/actions later
    var onTapSettings: () -> Void = {}
    var onTapRhythmCheck: () -> Void = {}
    var onTapSoundTraining: () -> Void = {}

    // Colors approximating the screenshot
    private let backgroundColor = Color(red: 0.86, green: 0.94, blue: 1.0) // light blue
    private let buttonColor = Color(red: 0.12, green: 0.38, blue: 1.0) // vivid blue

    @State private var goToRhythmCheck = false
    @State private var goToSoundTraining = false
    @State private var showingSettings = false

    var body: some View {
        NavigationStack {
            ZStack(alignment: .top) {
                backgroundColor
                    .ignoresSafeArea()

                VStack(spacing: 24) {
                    header
                    Spacer(minLength: 24)

                    logoBlock
                        .padding(.horizontal, 24)
                        .padding(.bottom, 44)
//                    Spacer(minLength: 0)

                    actionButtons
                        .padding(.horizontal, 40)

                    Spacer()
                }
            }
            .navigationDestination(isPresented: $goToRhythmCheck) {
                RhythmCheckView()
            }
            .navigationDestination(isPresented: $goToSoundTraining) {
                MetronomeView()
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .principal) { Text("app.name").font(.system(size: 18, weight: .semibold)) } }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        onTapSettings()
                        showingSettings = true
                    } label: {
                        Image(systemName: "gearshape")
                            .imageScale(.large)
                    }
                }
            }
            .sheet(isPresented: $showingSettings) {
                NavigationStack {
                    HomeSettingsView()
                        .toolbar {
                            ToolbarItem(placement: .topBarTrailing) {
                                Button(String(localized: "common.close")) {
                                    showingSettings = false
                                }
                            }
                        }
                }
            }
            .safeAreaInset(edge: .bottom, spacing: 0) {
                AdMobBannerView(adUnitID: AdMobConfig.bannerAdUnitID)
                    .frame(maxWidth: .infinity)
                    .frame(height: 50)
                    .background(backgroundColor)
            }
        }
    }

    private var header: some View {
        // Empty because we put title in the toolbar; keep for layout symmetry if needed
        Color.clear.frame(height: 0)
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

    private var actionButtons: some View {
        VStack(spacing: 20) {
            HomePrimaryLargeButton(title: String(localized: "home.button.rhythmCheck"), action: { goToRhythmCheck = true }, color: buttonColor)
            HomePrimaryLargeButton(title: String(localized: "home.button.soundTraining"), action: { goToSoundTraining = true }, color: buttonColor)
        }
    }
}

private struct HomePrimaryLargeButton: View {
    let title: String
    let action: () -> Void
    let color: Color

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 22, weight: .semibold))
                .foregroundStyle(.white)
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity)
                .frame(height: 88) // 高さを固定
                .background(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(color)
                )
        }
        .buttonStyle(.plain)
        .shadow(color: .black.opacity(0.1), radius: 6, x: 0, y: 3)
    }
}

#Preview {
    HomeView(
        onTapSettings: {},
        onTapRhythmCheck: {},
        onTapSoundTraining: {}
    )
}

private struct HomeSettingsView: View {
    @Environment(\.openURL) private var openURL
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @State private var showMailUnavailableAlert = false
    @State private var showReviewUnavailableAlert = false
    @State private var showPrivacyOptionsUnavailableAlert = false
    @State private var isPrivacyOptionsRequired = false
    private let pageBackground = Color(.systemGray5)
    private let supportMailAddress = "hammer528@msn.com"
    private let appShareMessage = String(localized: "settings.share.message")
    private let appStoreURL = URL(string: "https://apps.apple.com/jp/app/id1335496199")!

    private var appVersion: String {
        (Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String) ?? "2.0.0"
    }

    private var uiScale: CGFloat {
        horizontalSizeClass == .regular ? 1.08 : 0.92
    }

    private func adaptiveSize(_ base: CGFloat) -> CGFloat {
        base * uiScale
    }

    private var rowHeight: CGFloat {
        max(48, adaptiveSize(56))
    }

    var body: some View {
        List {
            Section {
                VStack(alignment: .leading, spacing: 8) {
                    Text("settings.about.title")
                        .font(.system(size: adaptiveSize(20), weight: .regular))
                        .foregroundStyle(.primary)
                    Text("settings.about.description")
                        .font(.system(size: adaptiveSize(16), weight: .regular))
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.vertical, 8)
            }

            Section {
                settingsButtonRow(String(localized: "settings.feedback"), action: openFeedbackMail)
            }

            if isPrivacyOptionsRequired {
                Section {
                    settingsButtonRow(
                        String(localized: "settings.privacyOptions", defaultValue: "Privacy Options"),
                        action: openPrivacyOptions
                    )
                }
            }

            Section {
                settingsShareRow(String(localized: "settings.share"))
                settingsButtonRow(String(localized: "settings.review"), action: openReviewPage)
            }

            Section {
                HStack {
                    Text("settings.version")
                        .foregroundStyle(.primary)
                    Spacer()
                    Text(appVersion)
                        .foregroundStyle(.secondary)
                }
                .font(.system(size: adaptiveSize(20), weight: .regular))
                .frame(height: rowHeight)
            }
        }
        .listStyle(.plain)
        .listSectionSpacing(18)
        .contentMargins(.top, 0, for: .scrollContent)
        .scrollContentBackground(.hidden)
        .background(pageBackground.ignoresSafeArea())
        .navigationBarTitleDisplayMode(.inline)
        .alert(String(localized: "alert.mailOpenFailed.title"), isPresented: $showMailUnavailableAlert) {
            Button(String(localized: "common.ok"), role: .cancel) {}
        } message: {
            Text("alert.mailOpenFailed.message")
        }
        .alert(String(localized: "alert.appStoreOpenFailed.title"), isPresented: $showReviewUnavailableAlert) {
            Button(String(localized: "common.ok"), role: .cancel) {}
        } message: {
            Text("alert.appStoreOpenFailed.message")
        }
        .alert(
            String(localized: "alert.privacyOptionsOpenFailed.title", defaultValue: "Could not open privacy options"),
            isPresented: $showPrivacyOptionsUnavailableAlert
        ) {
            Button(String(localized: "common.ok"), role: .cancel) {}
        } message: {
            Text(
                String(
                    localized: "alert.privacyOptionsOpenFailed.message",
                    defaultValue: "Please try again later."
                )
            )
        }
        .onAppear {
            isPrivacyOptionsRequired = AdConsentManager.shared.isPrivacyOptionsRequired()
        }
    }

    private func settingsButtonRow(_ title: String, action: @escaping () -> Void = {}) -> some View {
        Button(action: action) {
            Text(title)
                .foregroundStyle(.primary)
                .font(.system(size: adaptiveSize(20), weight: .regular))
                .frame(maxWidth: .infinity, alignment: .leading)
                .frame(height: rowHeight)
        }
        .buttonStyle(.plain)
    }

    private func settingsShareRow(_ title: String) -> some View {
        ShareLink(item: appStoreURL, subject: Text("app.name"), message: Text(appShareMessage)) {
            Text(title)
                .foregroundStyle(.primary)
                .font(.system(size: adaptiveSize(20), weight: .regular))
                .frame(maxWidth: .infinity, alignment: .leading)
                .frame(height: rowHeight)
        }
        .buttonStyle(.plain)
    }

    private func openFeedbackMail() {
        let subject = String(localized: "settings.feedback.mail.subject")
        let body = String(localized: "settings.feedback.mail.body")
        var components = URLComponents()
        components.scheme = "mailto"
        components.path = supportMailAddress
        components.queryItems = [
            URLQueryItem(name: "subject", value: subject),
            URLQueryItem(name: "body", value: body)
        ]

        if let url = components.url {
            openURL(url) { accepted in
                if !accepted {
                    showMailUnavailableAlert = true
                }
            }
        } else {
            showMailUnavailableAlert = true
        }
    }

    private func openReviewPage() {
        guard var components = URLComponents(url: appStoreURL, resolvingAgainstBaseURL: false) else {
            showReviewUnavailableAlert = true
            return
        }

        var queryItems = components.queryItems ?? []
        queryItems.removeAll { $0.name == "action" }
        queryItems.append(URLQueryItem(name: "action", value: "write-review"))
        components.queryItems = queryItems

        guard let reviewURL = components.url else {
            showReviewUnavailableAlert = true
            return
        }

        openURL(reviewURL) { accepted in
            if !accepted {
                showReviewUnavailableAlert = true
            }
        }
    }

    private func openPrivacyOptions() {
        AdConsentManager.shared.presentPrivacyOptionsForm { success in
            if !success {
                showPrivacyOptionsUnavailableAlert = true
            }
        }
    }
}
