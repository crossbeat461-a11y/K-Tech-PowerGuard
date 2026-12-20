import Foundation
import Combine

@MainActor
final class UpdateChecker: ObservableObject {
    static let shared = UpdateChecker()

    private enum Keys {
        static let enabled = "updateCheckEnabled"
        static let lastCheckAt = "updateLastCheckAt"
        static let lastNotifiedVersion = "updateLastNotifiedVersion"
    }

    private static let latestReleaseURL = URL(
        string: "https://api.github.com/repos/crossbeat461-a11y/K-Tech-PowerGuard/releases/latest"
    )!
    private static let minimumCheckInterval: TimeInterval = 24 * 60 * 60

    @Published var updateCheckEnabled: Bool {
        didSet { UserDefaults.standard.set(updateCheckEnabled, forKey: Keys.enabled) }
    }

    @Published private(set) var availableVersion: String?
    @Published private(set) var isChecking = false
    @Published private(set) var lastCheckFailed = false

    private var lastCheckAt: Date? {
        didSet {
            if let lastCheckAt {
                UserDefaults.standard.set(lastCheckAt, forKey: Keys.lastCheckAt)
            } else {
                UserDefaults.standard.removeObject(forKey: Keys.lastCheckAt)
            }
        }
    }

    private var lastNotifiedVersion: String? {
        didSet {
            if let lastNotifiedVersion {
                UserDefaults.standard.set(lastNotifiedVersion, forKey: Keys.lastNotifiedVersion)
            } else {
                UserDefaults.standard.removeObject(forKey: Keys.lastNotifiedVersion)
            }
        }
    }

    private init() {
        let defaults = UserDefaults.standard
        updateCheckEnabled = defaults.object(forKey: Keys.enabled) as? Bool ?? true
        lastCheckAt = defaults.object(forKey: Keys.lastCheckAt) as? Date
        lastNotifiedVersion = defaults.string(forKey: Keys.lastNotifiedVersion)
    }

    var hasUpdate: Bool { availableVersion != nil }

    func checkIfDue(force: Bool = false, notify: Bool = true) async {
        guard updateCheckEnabled || force else { return }
        if !force, let lastCheckAt, Date().timeIntervalSince(lastCheckAt) < Self.minimumCheckInterval {
            return
        }
        await checkNow(notify: notify)
    }

    func checkNow(notify: Bool) async {
        guard !isChecking else { return }
        isChecking = true
        lastCheckFailed = false
        defer { isChecking = false }

        do {
            let remote = try await fetchLatestTag()
            lastCheckAt = Date()
            if Self.isNewer(remote, than: AppMetadata.shortVersion) {
                availableVersion = remote
                if notify {
                    notifyOnceIfNeeded(version: remote)
                }
            } else {
                availableVersion = nil
            }
        } catch {
            lastCheckFailed = true
        }
    }

    private func notifyOnceIfNeeded(version: String) {
        guard lastNotifiedVersion != version else { return }
        lastNotifiedVersion = version
        NotificationService.notify(
            title: L10n.t("update.notify_title"),
            body: L10n.t("update.notify_body", version)
        )
    }

    private func fetchLatestTag() async throws -> String {
        var request = URLRequest(url: Self.latestReleaseURL)
        request.setValue("application/vnd.github+json", forHTTPHeaderField: "Accept")
        request.setValue("K-Tech-PowerGuard/\(AppMetadata.shortVersion)", forHTTPHeaderField: "User-Agent")
        request.timeoutInterval = 20

        let (data, response) = try await URLSession.shared.data(for: request)
        guard let http = response as? HTTPURLResponse, (200...299).contains(http.statusCode) else {
            throw URLError(.badServerResponse)
        }
        let decoded = try JSONDecoder().decode(GitHubLatestRelease.self, from: data)
        return Self.normalizeVersion(decoded.tagName)
    }

    static func normalizeVersion(_ raw: String) -> String {
        var value = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        if value.lowercased().hasPrefix("v") {
            value = String(value.dropFirst())
        }
        return value
    }

    static func isNewer(_ candidate: String, than current: String) -> Bool {
        compare(normalizeVersion(candidate), normalizeVersion(current)) == .orderedDescending
    }

    private static func compare(_ lhs: String, _ rhs: String) -> ComparisonResult {
        let left = lhs.split(separator: ".").map { Int($0) ?? 0 }
        let right = rhs.split(separator: ".").map { Int($0) ?? 0 }
        let count = max(left.count, right.count)
        for index in 0..<count {
            let a = index < left.count ? left[index] : 0
            let b = index < right.count ? right[index] : 0
            if a != b {
                return a > b ? .orderedDescending : .orderedAscending
            }
        }
        return .orderedSame
    }
}

private struct GitHubLatestRelease: Decodable {
    let tagName: String

    enum CodingKeys: String, CodingKey {
        case tagName = "tag_name"
    }
}
