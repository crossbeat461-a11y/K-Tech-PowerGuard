import Foundation

enum AppMetadata {
    static let labHomeURL = URL(string: "https://k-techlab.com/")!
    static let releasesURL = URL(string: "https://github.com/crossbeat461-a11y/K-Tech-PowerGuard/releases")!
    static let issuesURL = URL(string: "https://github.com/crossbeat461-a11y/K-Tech-PowerGuard/issues")!
    static let buyMeACoffeeURL = URL(string: "https://buymeacoffee.com/k_tech_lab")!
    /// System Settings → Battery → Charging / Battery Health (Optimized Battery Charging, Charge Limit).
    static let batteryChargingSettingsURL = URL(
        string: "x-apple.systempreferences:com.apple.Battery-Settings.extension?batteryhealth"
    )!

    static var shortVersion: String {
        Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.3.0"
    }
}
