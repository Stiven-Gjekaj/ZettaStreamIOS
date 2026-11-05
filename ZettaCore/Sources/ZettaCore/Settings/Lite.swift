/// Lite mode makes the app lighter for a weak device. Auto turns it on for a device with little memory.
/// The values are the values of the Android app, so that a backup works in both apps.
public enum LiteMode: String, CaseIterable, Sendable, Codable {
    case auto = "Auto", on = "On", off = "Off"

    public var label: String { rawValue }
}

/// The rules of Lite mode, as in the Android app 1.7.0. Lite mode keeps the home banner still,
/// loads smaller images, and uses black side bars in place of the ambient blur.
public enum Lite {
    /// Below this much memory, a device is weak. The oldest iPhones of iOS 16 have 2 GB.
    public static let weakMemoryMb: UInt64 = 2_500

    /// The largest size of the home banner image in Lite mode, in pixels.
    public static let coverPixels = 960
    /// The largest size of a poster in Lite mode, in pixels. A card is at most about 160 points wide.
    public static let posterPixels = 480

    public static func isWeak(memoryMb: UInt64) -> Bool {
        memoryMb < weakMemoryMb
    }

    /// Lite mode is on when the viewer says so, or for Auto on weak hardware.
    public static func resolve(_ mode: LiteMode, weak: Bool) -> Bool {
        switch mode {
        case .auto: weak
        case .on: true
        case .off: false
        }
    }

    /// The side bars that the player uses. The ambient fill copies frames while the video plays,
    /// so Lite mode leaves the bars black.
    public static func sideBars(_ chosen: SideBars, lite: Bool) -> SideBars {
        lite && chosen == .ambient ? .black : chosen
    }

    /// One line about the device for Settings, such as "iOS 16.7, 2.0 GB of memory, 6 cores, iPhone10,4".
    public static func summary(system: String, memoryBytes: UInt64, cores: Int, model: String) -> String {
        let gb = Double(memoryBytes) / 1_073_741_824
        let memory = (gb * 10).rounded() / 10
        return "iOS \(system), \(memory) GB of memory, \(cores) cores, \(model)"
    }
}
