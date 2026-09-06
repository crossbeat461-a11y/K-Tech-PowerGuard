import SwiftUI
import AppKit
import Combine

@MainActor
final class AppSettings: ObservableObject {
    static let shared = AppSettings()

    private enum Keys {
        static let lowerThreshold = "lowerThreshold"
        static let upperThreshold = "upperThreshold"
        static let launchAtLogin = "launchAtLogin"
        static let notificationsEnabled = "notificationsEnabled"
        static let preset = "neoPreset"
        static let customAccentR = "customAccentR"
        static let customAccentG = "customAccentG"
        static let customAccentB = "customAccentB"
        static let useCustomAccent = "useCustomAccent"
        static let language = "appLanguage"
        static let glassIntensity = "glassIntensity"
        static let lastLowNotifyAt = "lastLowNotifyAt"
        static let lastHighNotifyAt = "lastHighNotifyAt"
        static let wasBelowLower = "wasBelowLower"
        static let wasAboveUpper = "wasAboveUpper"
        static let notificationsSnoozedUntil = "notificationsSnoozedUntil"
    }

    @Published var lowerThreshold: Int {
        didSet { UserDefaults.standard.set(lowerThreshold, forKey: Keys.lowerThreshold) }
    }

    @Published var upperThreshold: Int {
        didSet { UserDefaults.standard.set(upperThreshold, forKey: Keys.upperThreshold) }
    }

    @Published var launchAtLogin: Bool {
        didSet { UserDefaults.standard.set(launchAtLogin, forKey: Keys.launchAtLogin) }
    }

    @Published var notificationsEnabled: Bool {
        didSet { UserDefaults.standard.set(notificationsEnabled, forKey: Keys.notificationsEnabled) }
    }

    @Published var selectedPreset: NeoColorPreset {
        didSet { UserDefaults.standard.set(selectedPreset.rawValue, forKey: Keys.preset) }
    }

    @Published var useCustomAccent: Bool {
        didSet { UserDefaults.standard.set(useCustomAccent, forKey: Keys.useCustomAccent) }
    }

    @Published var language: AppLanguage {
        didSet { UserDefaults.standard.set(language.rawValue, forKey: Keys.language) }
    }

    @Published var glassIntensity: GlassIntensity {
        didSet { UserDefaults.standard.set(glassIntensity.rawValue, forKey: Keys.glassIntensity) }
    }

    @Published var lastLowNotifyAt: Date? {
        didSet { persistOptionalDate(lastLowNotifyAt, key: Keys.lastLowNotifyAt) }
    }

    @Published var lastHighNotifyAt: Date? {
        didSet { persistOptionalDate(lastHighNotifyAt, key: Keys.lastHighNotifyAt) }
    }

    @Published var wasBelowLower: Bool {
        didSet { UserDefaults.standard.set(wasBelowLower, forKey: Keys.wasBelowLower) }
    }

    @Published var wasAboveUpper: Bool {
        didSet { UserDefaults.standard.set(wasAboveUpper, forKey: Keys.wasAboveUpper) }
    }

    @Published var notificationsSnoozedUntil: Date? {
        didSet { persistOptionalDate(notificationsSnoozedUntil, key: Keys.notificationsSnoozedUntil) }
    }

    @Published var theme: ThemeColors

    @Published var customAccent: Color {
        didSet {
            let c = NSColor(customAccent).usingColorSpace(.sRGB) ?? .systemBlue
            UserDefaults.standard.set(Double(c.redComponent), forKey: Keys.customAccentR)
            UserDefaults.standard.set(Double(c.greenComponent), forKey: Keys.customAccentG)
            UserDefaults.standard.set(Double(c.blueComponent), forKey: Keys.customAccentB)
            if useCustomAccent {
                theme = ThemeColors(accent: customAccent, background: selectedPreset.background)
            }
        }
    }

    private init() {
        let defaults = UserDefaults.standard
        lowerThreshold = defaults.object(forKey: Keys.lowerThreshold) as? Int ?? 20
        upperThreshold = defaults.object(forKey: Keys.upperThreshold) as? Int ?? 80
        launchAtLogin = defaults.object(forKey: Keys.launchAtLogin) as? Bool ?? false
        notificationsEnabled = defaults.object(forKey: Keys.notificationsEnabled) as? Bool ?? true
        lastLowNotifyAt = defaults.object(forKey: Keys.lastLowNotifyAt) as? Date
        lastHighNotifyAt = defaults.object(forKey: Keys.lastHighNotifyAt) as? Date
        wasBelowLower = defaults.bool(forKey: Keys.wasBelowLower)
        wasAboveUpper = defaults.bool(forKey: Keys.wasAboveUpper)
        notificationsSnoozedUntil = defaults.object(forKey: Keys.notificationsSnoozedUntil) as? Date

        let langRaw = defaults.string(forKey: Keys.language) ?? AppLanguage.ja.rawValue
        language = AppLanguage(rawValue: langRaw) ?? .ja

        let glassRaw = defaults.object(forKey: Keys.glassIntensity) as? Int ?? GlassIntensity.medium.rawValue
        glassIntensity = GlassIntensity(rawValue: glassRaw) ?? .medium

        let presetRaw = defaults.string(forKey: Keys.preset) ?? NeoColorPreset.silver.rawValue
        selectedPreset = NeoColorPreset(rawValue: presetRaw) ?? .silver

        let r = defaults.object(forKey: Keys.customAccentR) as? Double ?? 0.66
        let g = defaults.object(forKey: Keys.customAccentG) as? Double ?? 0.66
        let b = defaults.object(forKey: Keys.customAccentB) as? Double ?? 0.68
        let preset = NeoColorPreset(rawValue: presetRaw) ?? .silver
        let useCustom = defaults.bool(forKey: Keys.useCustomAccent)

        useCustomAccent = useCustom
        theme = useCustom
            ? ThemeColors(accent: Color(red: r, green: g, blue: b), background: preset.background)
            : ThemeColors.from(preset: preset)
        customAccent = Color(red: r, green: g, blue: b)
    }

    func applyPreset(_ preset: NeoColorPreset) {
        useCustomAccent = false
        selectedPreset = preset
        theme = ThemeColors.from(preset: preset)
        customAccent = preset.accent
    }

    func applyCustomAccent(_ color: Color) {
        useCustomAccent = true
        customAccent = color
        theme = ThemeColors(accent: color, background: selectedPreset.background)
    }

    var isValidThresholds: Bool {
        lowerThreshold >= 5 && upperThreshold <= 100 && lowerThreshold < upperThreshold
    }

    var isNotificationSnoozed: Bool {
        guard let until = notificationsSnoozedUntil else { return false }
        return Date() < until
    }

    func clearExpiredNotificationSnooze() {
        guard let until = notificationsSnoozedUntil, Date() >= until else { return }
        notificationsSnoozedUntil = nil
    }

    func snoozeNotifications(hours: Double = 1) {
        notificationsSnoozedUntil = Date().addingTimeInterval(hours * 60 * 60)
    }

    func clearNotificationSnooze() {
        notificationsSnoozedUntil = nil
    }

    private func persistOptionalDate(_ date: Date?, key: String) {
        if let date {
            UserDefaults.standard.set(date, forKey: key)
        } else {
            UserDefaults.standard.removeObject(forKey: key)
        }
    }
}
