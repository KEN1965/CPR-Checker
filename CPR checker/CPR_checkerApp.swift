//
//  CPR_checkerApp.swift
//  CPR checker
//
//  Created by Kenichi Takahama on 2026/02/05.
//

import SwiftUI

@main
struct CPR_checkerApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate

    var body: some Scene {
        WindowGroup {
            HomeView()
                .task {
                    AdConsentManager.shared.requestConsentAndStartAdsIfNeeded()
                }
        }
    }
}
