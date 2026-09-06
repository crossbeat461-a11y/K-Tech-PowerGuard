import Foundation
import IOKit
import IOKit.ps

struct BatterySnapshot: Equatable {
    let levelPercent: Int
    let isCharging: Bool
    let isPresent: Bool
    let cycleCount: Int?
    let designCapacityMilliampHours: Int?
}

enum BatteryService {
    static func currentSnapshot() -> BatterySnapshot {
        let health = smartBatteryHealth()
        guard let info = IOPSCopyPowerSourcesInfo()?.takeRetainedValue(),
              let sources = IOPSCopyPowerSourcesList(info)?.takeRetainedValue() as? [CFTypeRef],
              let source = sources.first,
              let description = IOPSGetPowerSourceDescription(info, source)?.takeUnretainedValue() as? [String: Any]
        else {
            return BatterySnapshot(
                levelPercent: 0,
                isCharging: false,
                isPresent: false,
                cycleCount: health.cycleCount,
                designCapacityMilliampHours: health.designCapacity
            )
        }

        let capacity = description[kIOPSCurrentCapacityKey] as? Int ?? 0
        let maxCapacity = description[kIOPSMaxCapacityKey] as? Int ?? 100
        let percent = maxCapacity > 0 ? Int((Double(capacity) / Double(maxCapacity)) * 100) : 0
        let state = description[kIOPSPowerSourceStateKey] as? String ?? ""
        let isCharging = (description[kIOPSIsChargingKey] as? Bool)
            ?? (state == kIOPSACPowerValue)
        let cycle = health.cycleCount ?? intValue(description, keys: ["CycleCount", "Cycle Count"])
        let design = health.designCapacity ?? designCapacity(from: description)

        return BatterySnapshot(
            levelPercent: min(100, max(0, percent)),
            isCharging: isCharging,
            isPresent: true,
            cycleCount: cycle,
            designCapacityMilliampHours: design
        )
    }

    private static func designCapacity(from description: [String: Any]) -> Int? {
        guard let value = intValue(description, keys: ["DesignCapacity", "Design Capacity"]) else { return nil }
        return value > 100 ? value : nil
    }

    private static func intValue(_ dictionary: [String: Any], keys: [String]) -> Int? {
        for key in keys {
            if let number = dictionary[key] as? Int {
                return number
            }
            if let number = dictionary[key] as? NSNumber {
                return number.intValue
            }
        }
        return nil
    }

    private static func smartBatteryHealth() -> (cycleCount: Int?, designCapacity: Int?) {
        let service = IOServiceGetMatchingService(kIOMainPortDefault, IOServiceMatching("AppleSmartBattery"))
        guard service != 0 else { return (nil, nil) }
        defer { IOObjectRelease(service) }

        var properties: Unmanaged<CFMutableDictionary>?
        let result = IORegistryEntryCreateCFProperties(service, &properties, kCFAllocatorDefault, 0)
        guard result == KERN_SUCCESS, let dictionary = properties?.takeRetainedValue() as? [String: Any] else {
            return (nil, nil)
        }

        let cycle = intValue(dictionary, keys: ["CycleCount"])
        let design = intValue(dictionary, keys: ["DesignCapacity"]).flatMap { $0 > 100 ? $0 : nil }
        return (cycle, design)
    }
}
