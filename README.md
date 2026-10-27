# Ember

A standalone Apple Watch habit streak tracker. Log a habit with one tap, watch the ring close,
keep the streak alive, and celebrate milestones. Duolingo streaks, Activity rings and a calendar,
on the wrist.

## What is here

| Folder | Purpose |
| --- | --- |
| `StreakKit/` | Pure Swift package: day keys, streak rules, milestones, month and heatmap grids. Unit tested, no UI. |
| `Shared/` | SwiftData models, the store, colours and App Intents. Compiled into both the app and the widget. |
| `Ember/` | The watch app: Today list, habit detail with calendar, add/edit form, ring and celebration animations, reminders. |
| `EmberWidget/` | WidgetKit complication (circular, corner, rectangular, inline). Rectangular has a button that logs today. |
| `project.yml` | XcodeGen spec. The `.xcodeproj` is generated from it. |

## First-time setup

1. Install Xcode 16.2 or later, then accept the licence and install the watchOS simulator runtime:

   ```bash
   sudo xcodebuild -license accept && sudo xcodebuild -runFirstLaunch && xcodebuild -downloadPlatform watchOS
   ```

2. Install XcodeGen and generate the project:

   ```bash
   brew install xcodegen && xcodegen generate
   ```

3. Open `Ember.xcodeproj`, pick an Apple Watch simulator and run the `Ember` scheme.

## Building for the simulator from the command line

Xcode signs simulator builds for you. From the terminal, sign ad hoc so the App Group
entitlement is embedded (without it the store falls back to Application Support and the
widget cannot see it):

```bash
xcodebuild -project Ember.xcodeproj -scheme Ember -destination 'generic/platform=watchOS Simulator' \
  -derivedDataPath build CODE_SIGN_STYLE=Manual CODE_SIGN_IDENTITY="-" CODE_SIGNING_REQUIRED=NO DEVELOPMENT_TEAM= build
xcrun simctl install booted build/Build/Products/Debug-watchsimulator/Ember.app
```

## Running the tests

StreakKit tests run anywhere Swift runs:

```bash
cd StreakKit && swift test
```

They are also part of the `Ember` scheme, so Command-U in Xcode runs them.

## Demo data

Launch with the `--seed-sample` argument to fill an empty store with three habits:

```bash
xcrun simctl launch booted com.patrickyao.Ember --seed-sample
```

"Meditate" sits at six days, so logging it reaches the one-week milestone and shows the celebration.

## Streak rules

- A day is a calendar day in the watch's current time zone. `StreakPolicy.dayStartHour` moves the
  boundary later (3 means a 2am log counts for the day before). The app uses midnight.
- The current streak must include today, or yesterday while today is still open. The row shows
  "at risk" in that state.
- Yesterday can be backfilled from the calendar, behind a confirmation. Older days cannot.
- Milestones: 3, 7, 14, 21, 30, 50, 75, 100, 150, 200, 250, 300, 365, 500, 730, 1000, then every year.

## Verified in the simulator (Apple Watch Series 10, watchOS 11.2)

- Today list, one-tap logging with ring close and particle burst, "at risk" state.
- One-week milestone celebration with the rolling count and confetti.
- Habit detail: ring button, stat tiles, month grid with backfill, 12-week heatmap.
- Add/edit form with icon and colour pickers, reminder time picker, notification permission prompt.
- Smart Stack widget reads the shared store and shows the live streak. To add it: swipe up on the
  watch face, touch and hold, tap +, choose Ember.
- Not verified: tapping the widget's log button in the simulator opened the app instead of running
  the intent in place. Apple documents Button intents as supported in all watchOS 11 widget families,
  so check this on a real watch before relying on it.

## Before shipping to a real watch

- Set your team in Xcode's Signing settings (or `DEVELOPMENT_TEAM` in `project.yml`).
- Change the bundle identifiers in `project.yml` and the group id in `Shared/AppGroup.swift` together.
- The App Group capability must be enabled for both targets on the developer portal.
- A free Apple ID can run the app on your own watch; TestFlight and CloudKit sync need the paid program.
