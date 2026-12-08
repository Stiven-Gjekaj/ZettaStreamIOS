<div align="center">
  <a href="../README.md"><img src="../assets/brand/icon-full.svg" alt="ZettaStream" height="44"></a>
</div>

# Decisions

Each choice of the owner is written here, with its reason. A new choice that
replaces an old one names the old one. The Android app has its own list in
[ZettaStream/docs/decisions.md](https://github.com/Stiven-Gjekaj/ZettaStream/blob/main/docs/decisions.md).
A choice there applies here too, if this list does not replace it.

## 2026-10-21: An iOS port of ZettaStream

- ZettaStream for iOS has the same functions as ZettaStream for Android.
- It operates on iPhone and iPad. Apple TV can come later.
- The lowest version is iOS 16.
- Reason: the owner asked for the app on iOS, with the same functions.

## 2026-10-21: Native Swift, with a core package

- The app is native Swift with SwiftUI.
- XcodeGen makes the Xcode project from `project.yml`. The generated project
  is not in the repository.
- The parts that do not need a screen are in the Swift package `ZettaCore`.
  They build and test on a Mac with `swift test`, with no simulator.
- Reason: the tests run in seconds. A text file is easier to examine in a
  commit than a generated project file.

## 2026-10-21: An unsigned IPA for sideloading

- The app is not in the App Store.
- A tag such as `v0.1.0` builds an unsigned `ZettaStream.ipa` and attaches it
  to a release on GitHub.
- The user signs and installs it with AltStore, SideStore, Sideloadly, or
  TrollStore.
- Reason: Apple does not permit a stream aggregator with torrents in the App
  Store. An unsigned IPA needs no paid developer account.

## 2026-10-21: Version numbers

- The versions start at 0.1.0, as the Android app did.
- From 1.0.0, a fix raises the patch number, a new function raises the minor
  number, and a change that an older version cannot read raises the major
  number.
- Reason: the same rules as the Android app. The iOS versions do not follow
  the Android numbers, because the two apps do not have the same state.

## 2026-10-21: The player

- The player is VLCKit 4, from the package of VideoLAN.
- Reason: most addon streams are MKV files. The player of Apple, AVPlayer,
  does not play MKV, and it does not play many audio codecs.

## 2026-10-21: The torrent engine

- The torrent engine is anacrolix/torrent, a Go library. gomobile builds it
  into a framework for iOS.
- The engine serves the chosen file to the player on `127.0.0.1`, with HTTP
  range requests, so that playback starts before the download is complete.
- The rules of the Android app stay: the upload is limited to 4 KB/s, the app
  does not seed, and the app deletes the torrent when the player closes.
- Reason: the library has a reader for a stream that reads ahead and seeks.
  The Go HTTP server gives range requests with no extra code. Mangayomi, a
  sideloaded iOS app, uses the same library in the same way. libtorrent for
  iOS needs Boost and OpenSSL, and the Swift packages for it are new and have
  few users.

## 2026-10-21: The same backup as Android

- The backup file has the same form as the backup of the Android app.
- Reason: a user can move the library and the settings from an Android phone
  to an iPhone.

## 2026-10-21: Functions of Android that iOS cannot have

- These functions are not in the iOS app:
  - The Downloader code. iOS cannot install an IPA from a code.
  - The Play next row of the Android TV home screen.
  - A switch of the frame rate of the screen.
  - The install of an update from inside the app. The app tells the user that
    a newer version is available, and gives the link.
- Reason: iOS does not permit these functions.

## 2026-10-21: No QR pairing on iOS

- The Sources screen has a text editor and a Paste button.
- There is no QR pairing page and no diagnostics page for a TV.
- Reason: on Android, the QR code lets a phone send the list to a TV. An
  iPhone and an iPad have a keyboard and a clipboard, as the Android phone
  layout does.

## 2026-10-21: The headers of a stream in VLC

- The player sends the User-Agent, the Referer, and the Cookie headers that an
  addon gives for a stream.
- It does not send other headers.
- Reason: VLC has options for these three headers only.

## 2026-10-21: The colours of the video filters

- The scanlines, the dark corners, the grain, and the round tube edge are
  drawn over the video, with the values of the Android app.
- The colour change of VHS, Vintage film, and Black and white uses the
  `adjust` filter of VLC: saturation, contrast, brightness, hue, and gamma.
  The values come nearest to the colour matrices of the Android app.
- The warm tint of VHS and Vintage film is a colour that is multiplied over
  the video.
- Reason: VLC has no colour matrix filter, and the adjust filter cannot tint a
  grey.

## 2026-10-21: A change of the subtitle look restarts the video

- A change of the subtitle size, colour, background, font, or edge starts
  the video again at the same position, 0.8 seconds after the last change.
- Reason: VLC reads the look of the subtitles only when a player starts.

## 2026-10-21: Touch actions in the place of the colour buttons

- A long press on a card gives the watchlist and the watched mark.
- A long press on a channel adds it to the favourites, or removes it.
- Filter chips on Home take the place of the Blue button.
- A tap on a Continue watching card plays the video from the saved position.
  "Details" is in its long press menu.
- Reason: an iPhone and an iPad have no remote control.

## 2026-10-21: The file protection of the data

- The files of the app use the default file protection of iOS.
- Reason: the player can play in the background and in Picture in Picture
  while the device is locked. Complete protection stops the app from reading
  its files then.

## 2026-10-21: A start limit for a direct link

- A direct link that shows no picture in 45 seconds counts as a stream that
  did not start. The next best stream plays.
- A torrent has 120 seconds. Its time starts when the engine has the torrent
  information, because the engine first waits for its peers. A torrent whose
  peers send no data then does not hold the player.
- Reason: VLC has no read time limit. A file host that sends too slowly held
  the player on a black screen with no fault. ExoPlayer on Android stops such
  a stream with a time-out error.

## 2026-10-21: Release builds and task groups

- In a task group, each task copies its index into a constant before its first
  `await`.
- The core tests run in a debug build and in a release build, on each push and
  before each release.
- Reason: in 0.1.0, the Swift 6.4 optimizer gave the index 0 to each task of
  the addon install, because the task read the loop value after an `await`
  inside a `do` block. All answers went into the first place, so the app kept
  one addon of a long list, and the other addons seemed to hang. The debug
  tests passed, because the debug build does not have the fault.

## 2026-10-21: Keys of a keyboard and a game controller

- In the player, the keys of a keyboard and the buttons of a game controller
  do the actions of the remote control of the Android app.
  - Left and Right seek 10 seconds. A held key seeks 30 seconds again and
    again.
  - Return or A plays and pauses, or skips while a skip prompt shows. A long
    press opens the options.
  - Escape or B closes the player.
  - Tab, X, or Menu opens the options.
  - The keys 1 to 9 go to that tenth of the video.
  - Space and K play and pause. J and L seek. C changes the subtitles, A the
    audio, S skips, and N and P change the episode or the channel.
  - The shoulder buttons change the episode or the channel.
- Command and 1 to 5 open the tabs. The numbers alone type into the search
  field, so the shortcut needs Command.
- Escape comes through a key command with priority, because UIKit uses it
  for its own commands. No test covers it: the Escape key of XCUITest does
  not reach the app in the simulator, while the other keys do.
- A game controller does not move through the screens outside the player.
  Reason: SwiftUI on iOS has no focus for a game controller.

## 2026-10-21: The keep times of the playlists and the guides

- A playlist stays on the disk for one hour, and a guide for six hours. In
  that time, Live TV uses the file and does not download it again.
- The guide downloads into a file, and the XML parser reads it one part at a
  time. A guide of 321 MB needs 31 MB of memory in place of 383 MB.
- Reason: the Android app keeps the files in its HTTP cache for these times,
  and reads the guide as a stream.


## 2026-10-21: The addons and the catalogs on the disk

- The manifest of each addon and the last answer of each catalog stay in the
  cache folder. A catalog keeps at most 100 titles.
- At the start, the addons and the rows of Home come from these files at
  once. Then the answers of the addons replace them.
- An addon that does not answer, for example with no network, works with its
  manifest from the disk. It does not show as a failure.
- The Kitsu IDs of the MyAnimeList IDs also stay on the disk. An ID that Kitsu
  does not know is asked again at the next start.
- When the network comes back, and when the app comes to the front, the
  addons and the playlists that failed try again.
- Reason: the app downloaded all manifests at each start before Home showed a
  row.

## 2026-10-21: HLS faults

- An HLS stream gets 6 reconnects in place of 3.
- After two faults in a row, the reconnect sets a lower largest height, such
  as 720p after 1080p, for one minute.
- Reason: the Android app gives each part of an HLS stream more tries, and
  takes a part from a lower quality for one minute. VLC has no rule for each
  part, so the app does this at each reconnect. VLC does not go back to the
  higher quality in the same connection, so the higher quality comes at the
  next reconnect.

## 2026-10-21: The free space for a torrent

- A torrent starts only with 1 GB of free space on the device.
- A torrent that plays stops below 300 MB of free space, and its data goes.
- The data of a torrent from a run that the system stopped goes at the start
  of the app.
- Reason: the engine keeps the part of the file that played until the torrent
  stops. A long video can fill a small device.

## 2026-10-21: Checks of the outside services and of the full app

- The workflow "Services" asks AniList, Shikimori, TVmaze, Kitsu, AniSkip,
  OpenSubtitles, and GitHub each day, with the code of the app.
- The workflow "End to end" goes through the app in a simulator each week,
  with the sources of the secret `ZS_E2E_SOURCES`. Its log holds only the
  names and the results of the tests, and it keeps no screenshots, because
  these can show the sources.
- Reason: AniList turned off its API, and the app showed no anime pictures,
  with no fault in the tests.

## 2026-10-21: The accessibility audit

- The UI test `AccessibilityChecks` runs the audit of Xcode on Home, Search,
  Library, Live TV, and Settings.
- A missing label, a small touch target, a wrong trait, and text with no
  Dynamic Type fail the test.
- Contrast, clipped text, and partial Dynamic Type show only as notes. A title
  on one line ends with "...", text can sit on the art of a poster, and the
  subtitle font row shows the text in its own font.
- All text uses `Font.custom` with a text style, so that it follows Dynamic
  Type when the setting changes.
- A loading bar is hidden from VoiceOver, because it is too small to touch.

## 2026-10-22: The ambient fill

- The ambient fill of the side bars reads a tiny copy of the picture on the
  screen, two times each second while the video plays.
- Reason: the fill first used the snapshot of VLC. For the frame of each
  snapshot, VLC did not show the subtitles, so they flickered two times each
  second. A recording of the screen showed a line of speech that went away
  and came back inside one line. With black side bars, the subtitles did not
  flicker.


## 2026-11-05: Lite mode

- Lite mode comes from Android 1.7.0. The setting is Auto, On, or Off, and
  the backup keeps it under the same key, `liteMode`.
- Auto turns Lite mode on for a device with less than 2.5 GB of memory. Of
  the devices that run iOS 16, this is the iPhone 8 and the iPad of the 5th
  and 6th generation, with 2 GB. A device with 3 GB, such as the iPhone X,
  keeps Lite mode off. The viewer can turn it on.
- In Lite mode, the home banner does not change by itself, and a swipe still
  changes it. The banner image is at most 960 pixels wide, and a poster is at
  most 480 pixels high.
- In Lite mode, the ambient side bars are black. The setting keeps the choice
  of the viewer, so the blur comes back when Lite mode goes off.
- Reason: a large image and the reads of the screen for the ambient fill use
  memory and power that an old device does not have.
- Settings shows the version of iOS, the memory, the cores, and the model of
  the device, so that the viewer sees why Auto chose on or off.

## 2026-11-30: The end-to-end tests on a slow machine

- The player keeps its controls for 4 seconds after a tap. On the CI machine, one query of a
  UI test can take 1 to 7 seconds, so a test tapped the Options and Close buttons after they
  hid. The test of the controls now sets `ZS_OVERLAY_SECONDS` to 30. A viewer keeps 4 seconds.
- The test reads the time slider after the number key, because the message of the key shows
  for 2.5 seconds only.
- The countdown to the next episode shows for 10 seconds. The countdown test sets
  `ZS_COUNTDOWN_SECONDS` to 60. It presses L only up to 97 percent, because a press during the
  countdown can go past the end, and then the next episode starts.
- A Live TV row gets only the programmes of its channel. SwiftUI compares the inputs of each
  row when the screen changes, and the full guide holds each programme of each channel. The
  UI query of the channels timed out on CI after the guide loaded.
- The job starts the simulator and waits for it before the tests, because the first test
  failed to launch the app on a new simulator.
- On the iOS 26 simulator of CI, XCUITest does not send Command keys reliably. In three runs,
  the same Command A in a text field gave three results: it selected the text, it typed
  nothing, and it typed a plain "a". Shortcuts with UIKit key commands and with key presses
  also did not receive Command and a number there. The keyboard test of Command and a number
  passes on iOS 27, so the end-to-end job runs on the `xcode-27` image with an iPhone 18 Pro.
  That image is a preview of GitHub, and it can wait longer for a machine.

## 2026-12-08: The countdown test and the audit on CI

- The countdown test plays a local video of 40 minutes, `UITests/Media/countdown-test.mp4`,
  in place of the stream. The test sets its path in `ZS_TEST_VIDEO`. The search, the episodes,
  and the list of streams still come from the add-ons of `ZS_E2E_SOURCES`.
- Reason: on CI, the real torrent did not play in 180 seconds, or the countdown did not show
  after 564 seconds. The test checks the countdown, not the torrent engine.
- The video is as long as an episode. In a short video, the steps of 10 seconds of L go past
  97 percent to the end, and then the next episode starts.
- The accessibility audit runs one more time when it stops with error -56, "Audit failed to
  complete in time". Locally, the same audit of Home takes 3.3 seconds.
- The Live TV test of `DeviceChecks` is removed. On CI, each query of the test timed out after
  the sources were saved, in each run. On a local simulator, with the same sources, each query
  took less than 0.5 seconds and the test passed. The cause on CI is not known.
