import Foundation
import Testing
@testable import ZettaCore

struct LiteTests {
    @Test func smallMemoryIsWeak() {
        #expect(Lite.isWeak(memoryMb: 2_048))
        #expect(Lite.isWeak(memoryMb: 2_499))
        #expect(!Lite.isWeak(memoryMb: 2_500))
        #expect(!Lite.isWeak(memoryMb: 6_144))
    }

    @Test func autoFollowsTheHardware() {
        #expect(Lite.resolve(.auto, weak: true))
        #expect(!Lite.resolve(.auto, weak: false))
    }

    @Test func onAndOffOverrideTheHardware() {
        #expect(Lite.resolve(.on, weak: false))
        #expect(!Lite.resolve(.off, weak: true))
    }

    @Test func liteModeMakesOnlyTheAmbientBarsBlack() {
        #expect(Lite.sideBars(.ambient, lite: true) == .black)
        #expect(Lite.sideBars(.ambient, lite: false) == .ambient)
        #expect(Lite.sideBars(.stretch, lite: true) == .stretch)
        #expect(Lite.sideBars(.black, lite: true) == .black)
    }

    @Test func theSummaryGivesTheSystemMemoryCoresAndModel() {
        #expect(Lite.summary(system: "16.7", memoryBytes: 2_147_483_648, cores: 6, model: "iPhone10,4")
            == "iOS 16.7, 2.0 GB of memory, 6 cores, iPhone10,4")
        #expect(Lite.summary(system: "27.0", memoryBytes: 7_900_000_000, cores: 6, model: "iPhone18,2")
            == "iOS 27.0, 7.4 GB of memory, 6 cores, iPhone18,2")
    }

    @Test func theSettingHasTheValuesOfTheAndroidApp() throws {
        let decoded = try JSONDecoder().decode(ViewerSettings.self, from: Data(#"{"liteMode":"On"}"#.utf8))
        #expect(decoded.liteMode == .on)
        let unknown = try JSONDecoder().decode(ViewerSettings.self, from: Data(#"{"liteMode":"Fast"}"#.utf8))
        #expect(unknown.liteMode == .auto)
        #expect(ViewerSettings().liteMode == .auto)
        #expect(LiteMode.allCases.map(\.rawValue) == ["Auto", "On", "Off"])
    }
}
