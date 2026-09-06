import Foundation
import Combine

@MainActor
final class BatteryMonitor: ObservableObject {
    @Published private(set) var snapshot = BatteryService.currentSnapshot()

    private var timer: Timer?
    private let cooldown: TimeInterval = 60 * 60

    func start(settings: AppSettings) {
        timer?.invalidate()
        refresh()
        timer = Timer.scheduledTimer(withTimeInterval: 45, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.refresh()
            }
        }
        if let timer {
            RunLoop.main.add(timer, forMode: .common)
        }
    }

    func stop() {
        timer?.invalidate()
        timer = nil
    }

    func refresh() {
        let settings = AppSettings.shared
        snapshot = BatteryService.currentSnapshot()
        BatteryHistoryStore.shared.record(snapshot)
        settings.clearExpiredNotificationSnooze()
        guard snapshot.isPresent, settings.notificationsEnabled, settings.isValidThresholds else { return }
        guard !settings.isNotificationSnoozed else { return }

        let lower = settings.lowerThreshold
        let upper = settings.upperThreshold
        let level = snapshot.levelPercent

        if !snapshot.isCharging && level <= lower {
            if !settings.wasBelowLower, shouldFire(last: settings.lastLowNotifyAt) {
                NotificationService.notify(
                    title: "K-Tech PowerGuard",
                    body: L10n.t("notify.low_body", level, lower)
                )
                settings.lastLowNotifyAt = Date()
            }
            settings.wasBelowLower = true
        } else if level > lower + 3 {
            settings.wasBelowLower = false
        }

        if snapshot.isCharging && level >= upper {
            if !settings.wasAboveUpper, shouldFire(last: settings.lastHighNotifyAt) {
                NotificationService.notify(
                    title: "K-Tech PowerGuard",
                    body: L10n.t("notify.high_body", level, upper)
                )
                settings.lastHighNotifyAt = Date()
            }
            settings.wasAboveUpper = true
        } else if level < upper - 3 {
            settings.wasAboveUpper = false
        }
    }

    private func shouldFire(last: Date?) -> Bool {
        guard let last else { return true }
        return Date().timeIntervalSince(last) >= cooldown
    }
}
