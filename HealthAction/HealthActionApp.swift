import SwiftUI
import UIKit

@main
struct HealthActionApp: App {
    @State private var store = AppStore()
    @State private var health = HealthKitManager()

    init() {
        // Dark, iron-black chrome for nav + tab bars.
        let appearance = UITabBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = UIColor(Theme.ironBlack)
        UITabBar.appearance().standardAppearance = appearance
        UITabBar.appearance().scrollEdgeAppearance = appearance

        let nav = UINavigationBarAppearance()
        nav.configureWithOpaqueBackground()
        nav.backgroundColor = UIColor(Theme.ironBlack)
        nav.titleTextAttributes = [.foregroundColor: UIColor(Theme.chalk)]
        nav.largeTitleTextAttributes = [.foregroundColor: UIColor(Theme.chalk)]
        UINavigationBar.appearance().standardAppearance = nav
        UINavigationBar.appearance().scrollEdgeAppearance = nav
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(store)
                .environment(health)
                .preferredColorScheme(.dark)
                .tint(Theme.gold)
        }
    }
}
