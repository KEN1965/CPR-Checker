import SwiftUI

enum AdMobConfig {
    static let appID = "ca-app-pub-5009939459633318~4483294395"
    static let productionBannerAdUnitID = "ca-app-pub-5009939459633318/8132902970"
    static let testBannerAdUnitID = "ca-app-pub-3940256099942544/2435281174"

    #if DEBUG
    static let useTestAdsInDebug = true
    static var bannerAdUnitID: String {
        useTestAdsInDebug ? testBannerAdUnitID : productionBannerAdUnitID
    }
    #else
    static let bannerAdUnitID = productionBannerAdUnitID
    #endif
}

#if canImport(GoogleMobileAds)
import GoogleMobileAds
import UIKit

struct AdMobBannerView: UIViewControllerRepresentable {
    let adUnitID: String

    func makeUIViewController(context: Context) -> BannerAdViewController {
        BannerAdViewController(adUnitID: adUnitID)
    }

    func updateUIViewController(_ uiViewController: BannerAdViewController, context: Context) {
        uiViewController.updateAdUnitID(adUnitID)
    }
}

final class BannerAdViewController: UIViewController, BannerViewDelegate {
    private let bannerView = BannerView(adSize: AdSizeBanner)
    private var currentAdUnitID: String
    private var hasLoaded = false

    init(adUnitID: String) {
        self.currentAdUnitID = adUnitID
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .clear

        bannerView.translatesAutoresizingMaskIntoConstraints = false
        bannerView.adUnitID = currentAdUnitID
        bannerView.rootViewController = self
        bannerView.delegate = self

        view.addSubview(bannerView)
        NSLayoutConstraint.activate([
            bannerView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            bannerView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            bannerView.widthAnchor.constraint(equalToConstant: 320),
            bannerView.heightAnchor.constraint(equalToConstant: 50)
        ])
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        if !hasLoaded {
            hasLoaded = true
            loadBanner()
        }
    }

    func updateAdUnitID(_ adUnitID: String) {
        guard adUnitID != currentAdUnitID else { return }
        currentAdUnitID = adUnitID
        bannerView.adUnitID = adUnitID
        loadBanner()
    }

    private func loadBanner() {
        print("AdMob: loading banner with adUnitID=\(currentAdUnitID)")
        bannerView.load(Request())
    }

    func bannerViewDidReceiveAd(_ bannerView: BannerView) {
        print("AdMob: banner loaded")
    }

    func bannerView(_ bannerView: BannerView, didFailToReceiveAdWithError error: Error) {
        print("AdMob: banner failed to load: \(error.localizedDescription)")
    }
}
#else
struct AdMobBannerView: View {
    let adUnitID: String

    var body: some View {
        Color.clear
    }
}
#endif
