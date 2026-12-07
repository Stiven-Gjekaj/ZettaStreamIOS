import XCTest

/// The checks of the roadmap before 1.0.0: live TV, the player options and keys, Picture in
/// Picture, the next episode, the profile editor, and backup. They need real sources and the
/// network. Run them as `EndToEndTests`, with `TEST_RUNNER_ZS_E2E_SOURCES`. With no sources,
/// they are skipped.
final class DeviceChecks: XCTestCase {
    private var app: XCUIApplication!

    override func setUpWithError() throws {
        continueAfterFailure = false
        guard let sources = ProcessInfo.processInfo.environment["ZS_E2E_SOURCES"], !sources.isEmpty else {
            throw XCTSkip("ZS_E2E_SOURCES is not set.")
        }
        app = XCUIApplication()
        // The test of the controls taps several of them. The other tests keep the time of a viewer.
        if name.contains("testThePlayerOptions") { app.launchEnvironment["ZS_OVERLAY_SECONDS"] = "30" }
        // The countdown test reads the time slider, and it must see the countdown before the next
        // episode starts. It plays a local video in place of the stream, because a torrent from the
        // network did not play reliably on CI. The video is 40 minutes long, as an episode is. In a
        // short video, the steps of 10 seconds go past 97 percent to the end.
        if name.contains("testTheNextEpisodeCountdown") {
            app.launchEnvironment["ZS_OVERLAY_SECONDS"] = "30"
            app.launchEnvironment["ZS_COUNTDOWN_SECONDS"] = "60"
            let video = try XCTUnwrap(Bundle(for: Self.self).path(forResource: "countdown-test", ofType: "mp4"), "The test video is not in the test bundle.")
            app.launchEnvironment["ZS_TEST_VIDEO"] = video
        }
        app.launch()
        let main = app.buttons["Main"].firstMatch
        if main.waitForExistence(timeout: 15) { main.tap() }
        wait(app.tabBars.firstMatch, 10, "The tabs")
        try addSources(sources)
    }

    /// Adds the sources one time. A later test finds them on the device.
    private func addSources(_ sources: String) throws {
        app.tabBars.buttons["Settings"].tap()
        let row = app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Sources'")).firstMatch
        wait(row, 10, "The Sources row")
        guard row.label.contains("0 sources") else { return }
        row.tap()
        let editor = app.textViews.firstMatch
        wait(editor, 10, "The source editor")
        editor.tap()
        editor.typeText(sources)
        app.buttons["Save"].tap()
        app.navigationBars.buttons.firstMatch.tap()
    }

    private func wait(_ element: XCUIElement, _ seconds: TimeInterval, _ what: String) {
        XCTAssertTrue(element.waitForExistence(timeout: seconds), "\(what) does not show.")
    }

    private func shot(_ name: String) {
        let attachment = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }

    private var player: XCUIElement { app.otherElements["player"] }

    /// Taps a control of the player until `done` is true. The controls hide 4 seconds after they
    /// show, and on a slow machine a query and a tap can take longer than that. So each try reads
    /// the place of the button and taps there. When the controls are hidden, that tap goes to the
    /// video and shows them, and the next try taps the button.
    private func tapControl(_ button: XCUIElement, _ what: String, until done: () -> Bool) {
        for _ in 0..<6 where !done() {
            (place(of: button) ?? player.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.3))).tap()
            sleep(1)
        }
        XCTAssertTrue(done(), "\(what) does not work.")
    }

    /// The middle of `element` on the screen, or nil when it is not on the screen.
    /// A hidden control of the player has no place.
    private func place(of element: XCUIElement) -> XCUICoordinate? {
        let frame = element.exists ? element.frame : .null
        guard frame.minX.isFinite, !frame.isEmpty else { return nil }
        return app.coordinate(withNormalizedOffset: .zero).withOffset(CGVector(dx: frame.midX, dy: frame.midY))
    }

    /// Waits until the video plays: the time slider shows only with a known length.
    /// The player can try several streams first.
    private func waitUntilPlaying(_ seconds: TimeInterval = 180) {
        wait(player, 120, "The player")
        let end = Date().addingTimeInterval(seconds)
        while Date() < end {
            if !app.sliders.firstMatch.exists { player.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.3)).tap() }
            if app.sliders.firstMatch.waitForExistence(timeout: 3) { return }
            sleep(5)
        }
        XCTFail("The video does not play.")
    }

    private func closePlayer() {
        tapControl(app.buttons["Close"], "The Close button") { !player.exists }
        XCTAssertTrue(player.waitForNonExistence(timeout: 10), "The player does not close.")
    }

    func testLiveTvShowsTheChannelsAndPlaysOne() {
        app.tabBars.buttons["Live TV"].tap()
        // The playlists and the guides load first. A query while they load can time out on a slow machine.
        sleep(20)
        let channel = app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH 'channel:'")).firstMatch
        wait(channel, 120, "A channel")
        sleep(5)
        shot("live")
        channel.tap()
        wait(player, 30, "The player of a channel")
        sleep(10)
        shot("live-player")
        XCTAssertEqual(app.state, .runningForeground)
        closePlayer()
    }

    func testThePlayerOptionsKeysAndPictureInPicture() {
        app.tabBars.buttons["Home"].tap()
        let poster = app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH 'card:'")).firstMatch
        wait(poster, 90, "A poster on Home")
        poster.tap()
        let play = app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Watch' OR label BEGINSWITH 'Resume'")).firstMatch
        wait(play, 30, "The Play button")
        play.tap()
        waitUntilPlaying()

        let delay = app.staticTexts["Subtitle delay"]
        tapControl(app.buttons["Options"], "The Options button") { delay.waitForExistence(timeout: 2) }
        shot("options")
        XCTAssertTrue(app.staticTexts["Subtitle size"].exists)
        app.buttons["Done"].tap()

        // A key of the keyboard reaches the player: the number 5 goes to the middle of the video.
        // The test reads the time slider. The message of the key shows for 2.5 seconds only, and
        // on a slow machine one query can take longer than that.
        app.typeKey("5", modifierFlags: [])
        let slider = app.sliders.firstMatch
        if place(of: slider) == nil { player.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.3)).tap() }
        let end = Date().addingTimeInterval(20)
        var position = slider.exists ? slider.normalizedSliderPosition : -1
        while abs(position - 0.5) > 0.05 && Date() < end {
            sleep(1)
            position = slider.exists ? slider.normalizedSliderPosition : -1
        }
        XCTAssertEqual(position, 0.5, accuracy: 0.05, "The number key does not go to the middle of the video.")
        shot("number-key")

        // The button shows only when the stream can play in a small window. The test cannot see
        // the small window, so it taps one time, when the controls show.
        let pip = app.buttons["Picture in Picture"]
        if !pip.exists || place(of: pip) == nil { player.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.3)).tap() }
        if pip.exists, pip.isEnabled, let button = place(of: pip) {
            button.tap()
            sleep(3)
            shot("picture-in-picture")
            app.activate()
            sleep(2)
        }
        XCTAssertEqual(app.state, .runningForeground)

        // The Escape of XCUITest does not reach the app in the simulator, while the other keys
        // do, so the player closes with its button here. See docs/decisions.md.
        closePlayer()
    }

    func testTheNextEpisodeCountdownShowsNearTheEnd() {
        app.tabBars.buttons["Search"].tap()
        let field = app.textFields.firstMatch
        wait(field, 5, "The search field")
        field.tap()
        field.typeText("Breaking Bad\n")
        let card = app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH 'card:tt'")).firstMatch
        wait(card, 60, "A result")
        card.tap()
        let play = app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Watch S' OR label BEGINSWITH 'Resume S'")).firstMatch
        wait(play, 30, "The Play button of an episode")
        play.tap()
        waitUntilPlaying()

        // The search, the episode, and its streams come from the add-ons of the sources. The video
        // that plays is the local test video, so the test does not need a torrent.
        // 9 goes to 90 percent. Then L goes 10 seconds on at each press, up to 97 percent. The
        // video then plays to the countdown. A press after the countdown can go past the end, and
        // then the next episode starts. The keys give the same seeks as the viewer.
        app.typeKey("9", modifierFlags: [])
        let countdown = app.staticTexts.matching(NSPredicate(format: "label BEGINSWITH 'Next episode in'")).firstMatch
        let slider = app.sliders.firstMatch
        for _ in 0..<60 where !countdown.exists {
            if place(of: slider) == nil { player.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.3)).tap() }
            guard slider.exists, slider.normalizedSliderPosition < 0.97 else { break }
            app.typeKey("l", modifierFlags: [])
            sleep(2)
        }
        wait(countdown, 180, "The countdown to the next episode")
        shot("countdown")
        app.buttons["Cancel"].tap()
        XCTAssertTrue(countdown.waitForNonExistence(timeout: 5))
        closePlayer()
    }

    func testTheProfileEditorShowsPicturesAndSavesAName() {
        app.tabBars.buttons["Settings"].tap()
        app.staticTexts["Switch profile"].tap()
        wait(app.buttons["Edit profiles"], 10, "Edit profiles")
        app.buttons["Edit profiles"].tap()
        app.buttons["Edit Main"].firstMatch.tap()
        let avatar = app.buttons["avatar"].firstMatch
        wait(avatar, 60, "A profile picture")
        shot("pictures")
        let name = app.textFields.firstMatch
        name.tap()
        name.typeText("s")
        avatar.tap()
        app.buttons["Save"].tap()
        wait(app.buttons["Edit Mains"].firstMatch, 10, "The new name")
        // The name goes back, so that the next run finds the profile.
        app.buttons["Edit Mains"].firstMatch.tap()
        let field = app.textFields.firstMatch
        wait(field, 10, "The name field")
        field.tap()
        field.typeText(XCUIKeyboardKey.delete.rawValue)
        app.buttons["No picture"].tap()
        app.buttons["Save"].tap()
        wait(app.buttons["Edit Main"].firstMatch, 10, "The first name")
    }

    func testBackUpOpensTheFileExporter() {
        app.tabBars.buttons["Settings"].tap()
        let backUp = app.staticTexts["Back up"]
        for _ in 0..<6 where !backUp.isHittable { app.swipeUp() }
        backUp.tap()
        // The system sheet asks where to keep the file.
        // iOS 27 shows the exporter in the app with "DOCPicker" names. An older iOS can name its
        // buttons Save, Move, or Cancel, or show it from a system process.
        let names = "identifier BEGINSWITH 'DOC' OR label IN {'Save', 'Move', 'Cancel'}"
        let system = XCUIApplication(bundleIdentifier: "com.apple.springboard")
        var shown = false
        let end = Date().addingTimeInterval(60)
        while !shown && Date() < end {
            shown = app.buttons.matching(NSPredicate(format: names)).firstMatch.exists
                || system.buttons.matching(NSPredicate(format: names)).firstMatch.exists
            if !shown { usleep(500_000) }
        }
        XCTAssertTrue(shown, "The file exporter does not show.")
        shot("backup")
        app.swipeDown(velocity: .fast)
        sleep(2)
        XCTAssertEqual(app.state, .runningForeground)
    }
}
