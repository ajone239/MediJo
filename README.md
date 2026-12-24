# MediJo: A simple mediation journal

## UX Flow plan

- open to a "start meditation screen" with time picker and access to menu and start button.
- if select and start go into time screen (ui darkens and arc time counter ticks down)
- when time finishes go to a journal screen with meta data collection
- save the meta and return to start
- if menu open a floating menu island on top of the start screen with two tabs: "settings" and "past sits"
- settings has well settings
- past sits has calm un gamified streak stats and export of journal entries.

# Meditation app

## Setup
- [x] Project scaffold + justfile (reuse CalTrack setup)
- [x] Entitlements: background audio, notifications
- [-] SwiftData model: `Sit` (date, duration, completed, journal fields)

## Root
- [x] `SessionPhase` enum: `.start` / `.running` / `.journaling`
- [x] Root view switches on phase, `withAnimation` + `.transition(.opacity)`
- [x] Persist last-used duration via `@AppStorage`

## Display
- [x] Switch to glass (iOS 26)

## Start screen
- [x] Wheel `Picker` for duration
- [x] Start button -> `.running`
- [x] Menu button (top corner)
- [ ] quick configs for
    + [ ] helper haptics
    + [ ] ring at the end or no
- [ ] instructions screen popup

## Timer screen
- [x] Store end `Date` on start — never decrement a counter
- [x] `TimelineView(.animation)` drives the arc
- [ ] Arc: `Circle().trim(from:to:)` + rounded `StrokeStyle` + `.rotationEffect`
- [ ] Darken: `.statusBarHidden()`, `.persistentSystemOverlays(.hidden)`
- [x] `isIdleTimerDisabled = true` on appear, false on disappear
- [x] Haptics on ending
- [ ] Ending bell via `AVAudioSession` (`.playback` category)
- [ ] Handle scenePhase background/resume
- [x] Cancel / early-exit path -> .canceling
- [x] On complete -> `.journaling`

## Journal screen
- [x] `Form` with metadata fields
- [x] `TextField(axis: .vertical)` for notes
- [x] `@FocusState` autofocus, `.scrollDismissesKeyboard(.interactively)`
- [x] Save -> write `Sit` -> back to `.start`
- [ ] support tagging?
- [ ] happy tracker
- [ ] style

## Menu island
- [x] `ZStack` overlay + `@Namespace` / `matchedGeometryEffect` from menu button
- [x] Segmented `Picker`: Settings | Past sits
- [x] Tap-outside + swipe to dismiss
- [ ] Decide: island vs `.sheet` + `.presentationDetents` fallback

## Settings and info
- [ ] `Form` + `Section`, backed by `@AppStorage`
- [ ] Bell sound picker with preview playback
- [ ] Haptics toggle
- [ ] Warm-up / interval bells
- [ ] copyright
- [ ] privacy?
- [ ] information

## Past sits
- [ ] Streak stats — calm, no badges or pressure language
- [ ] Swift Charts: `BarMark` weekly minutes
- [ ] `LazyVGrid` calendar heatmap (optional)
- [ ] Entry list -> `NavigationStack` drill-in to single sit
- [ ] Export via `ShareLink` + `Transferable` (or `.fileExporter`)
- [x] clear
- [x] confirm for clear!!

## Pure logic (Foundation only, no SwiftUI)
- [ ] `streak(sits:asOf:calendar:) -> Int`
- [ ] `remaining(endsAt:now:) -> TimeInterval`
- [ ] `SitPolicy`: does an abandoned sit count?
- [ ] `JournalExporter`: sits -> CSV/JSON
- [ ] Tests: DST, timezone change, 11:58pm boundary, missed day

## Open questions
- [ ] Is locking mid-sit supported? Decide before building the timer

    No, k

- [ ] Does an abandoned sit break the streak, pause it, or count?
- [ ] Journal fields — which metadata actually gets collected?
