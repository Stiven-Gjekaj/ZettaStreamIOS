import Foundation
import ZettaCore

/// The facts about this device that decide Lite mode, read one time at the start.
enum DeviceInfo {
    static let memoryBytes = ProcessInfo.processInfo.physicalMemory

    /// True for a device with little memory. See `Lite.isWeak`.
    static let weak = Lite.isWeak(memoryMb: memoryBytes / 1_048_576)

    /// One line for Settings, such as "iOS 16.7, 2.0 GB of memory, 6 cores, iPhone10,4".
    static let summary = Lite.summary(system: system, memoryBytes: memoryBytes,
                                      cores: ProcessInfo.processInfo.activeProcessorCount, model: model)

    /// The version of iOS, such as "16.7". ProcessInfo gives it on each thread, and UIDevice only on the main thread.
    private static var system: String {
        let version = ProcessInfo.processInfo.operatingSystemVersion
        return version.patchVersion > 0
            ? "\(version.majorVersion).\(version.minorVersion).\(version.patchVersion)"
            : "\(version.majorVersion).\(version.minorVersion)"
    }

    /// The model code, such as "iPhone10,4". The simulator gives the code of the device that it shows.
    private static var model: String {
        if let simulated = ProcessInfo.processInfo.environment["SIMULATOR_MODEL_IDENTIFIER"] { return simulated }
        var info = utsname()
        uname(&info)
        return withUnsafeBytes(of: &info.machine) { String(decoding: $0.prefix { $0 != 0 }, as: UTF8.self) }
    }

    /// Lite mode for the settings `settings`.
    static func lite(_ settings: ViewerSettings) -> Bool {
        Lite.resolve(settings.liteMode, weak: weak)
    }
}
