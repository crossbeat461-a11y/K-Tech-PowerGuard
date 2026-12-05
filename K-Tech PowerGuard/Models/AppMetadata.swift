import Foundation

enum AppMetadata {
    static let labHomeURL = URL(string: "https://k-techlab.com/")!
    static let releasesURL = URL(string: "https://github.com/crossbeat461-a11y/K-Tech-PowerGuard/releases")!
    static let issuesURL = URL(string: "https://github.com/crossbeat461-a11y/K-Tech-PowerGuard/issues")!

    static var shortVersion: String {
        Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.1.1"
    }
}
