import UIKit

final class AppDelegate: NSObject, UIApplicationDelegate {
    // Keep the app portrait-only at runtime.
    var orientationLock: UIInterfaceOrientationMask = .portrait

    func application(
        _ application: UIApplication,
        supportedInterfaceOrientationsFor window: UIWindow?
    ) -> UIInterfaceOrientationMask {
        orientationLock
    }
}
