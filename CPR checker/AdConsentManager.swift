import Foundation

#if canImport(GoogleMobileAds)
import GoogleMobileAds
#endif

#if canImport(UserMessagingPlatform)
import UserMessagingPlatform
#endif

@MainActor
final class AdConsentManager {
    static let shared = AdConsentManager()

    private var hasRequestedConsent = false
    private var hasStartedMobileAds = false
    private var fallbackStartWorkItem: DispatchWorkItem?

    private init() {}

    func requestConsentAndStartAdsIfNeeded() {
        guard !hasRequestedConsent else {
            startMobileAdsIfNeeded()
            return
        }
        hasRequestedConsent = true
        scheduleFallbackAdStart()

        #if canImport(UserMessagingPlatform)
        let params = RequestParameters()

        ConsentInformation.shared.requestConsentInfoUpdate(with: params) { [weak self] error in
            guard let self else { return }

            if let error {
                print("UMP consent info update error: \(error.localizedDescription)")
                Task { @MainActor in
                    self.startMobileAdsIfNeeded(ignoreConsentGate: true)
                }
                return
            }

            // For returning users, ad requests may already be allowed.
            Task { @MainActor in
                self.startMobileAdsIfNeeded()
            }

            ConsentForm.loadAndPresentIfRequired(from: nil) { [weak self] formError in
                guard let self else { return }
                if let formError {
                    print("UMP consent form error: \(formError.localizedDescription)")
                    Task { @MainActor in
                        self.startMobileAdsIfNeeded(ignoreConsentGate: true)
                    }
                    return
                }
                Task { @MainActor in
                    self.startMobileAdsIfNeeded()
                }
            }
        }
        #else
        startMobileAdsIfNeeded(ignoreConsentGate: true)
        #endif
    }

    private func startMobileAdsIfNeeded(ignoreConsentGate: Bool = false) {
        #if canImport(UserMessagingPlatform)
        if !ignoreConsentGate {
            guard ConsentInformation.shared.canRequestAds else { return }
        }
        #endif

        #if canImport(GoogleMobileAds)
        guard !hasStartedMobileAds else { return }
        hasStartedMobileAds = true
        fallbackStartWorkItem?.cancel()
        fallbackStartWorkItem = nil
        #if DEBUG
        MobileAds.shared.requestConfiguration.testDeviceIdentifiers = [
            "b3204b38a4fd073d49f322a003f38cfa"
        ]
        #endif
        MobileAds.shared.start(completionHandler: nil)
        #endif
    }

    private func scheduleFallbackAdStart() {
        fallbackStartWorkItem?.cancel()
        let workItem = DispatchWorkItem { [weak self] in
            guard let self else { return }
            Task { @MainActor in
                self.startMobileAdsIfNeeded(ignoreConsentGate: true)
            }
        }
        fallbackStartWorkItem = workItem
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0, execute: workItem)
    }

    func isPrivacyOptionsRequired() -> Bool {
        #if canImport(UserMessagingPlatform)
        return ConsentInformation.shared.privacyOptionsRequirementStatus == .required
        #else
        return false
        #endif
    }

    func presentPrivacyOptionsForm(completion: @escaping (Bool) -> Void) {
        #if canImport(UserMessagingPlatform)
        guard isPrivacyOptionsRequired() else {
            completion(false)
            return
        }

        ConsentForm.presentPrivacyOptionsForm(from: nil) { error in
            completion(error == nil)
        }
        #else
        completion(false)
        #endif
    }
}
