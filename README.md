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
| `EmberWidget/` | WidgetKit complications (circular, corner, rectangular, inline). Today shows every habit in one ring. Habit Streak shows one habit, and its rectangular size has a button that logs today. |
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

`--seed-showcase` loads one habit per flame stage instead, each a day short of its next milestone,
plus one whose streak is being held by a freeze. It is the quickest way to see every animation.

## Restoring missed days

If the app could not be opened for a few days, such as after the weekly signing ran out, a debug
build can mark past days done. Back up the watch data first, then launch it once with the days as
`yyyymmdd`:

```bash
xcrun devicectl device process launch --device <device id> --terminate-existing com.patrickyao.Ember -- --log-days 20261204,20261205
```

That logs every habit. Add `--log-habits "Zen,Read"` to pick habits by name. Days that are already
logged, not real dates, or in the future are skipped, so it is safe to run twice. In the simulator,
pass the same arguments to `xcrun simctl launch`. Used on a real watch on 7 Dec 2026.

## Streak rules

- A day is a calendar day in the watch's current time zone. `StreakPolicy.dayStartHour` moves the
  boundary later (3 means a 2am log counts for the day before). The app uses midnight.
- The current streak must include today, or yesterday while today is still open.
- Each habit gets two streak freezes per calendar week. The first two missed days of the week are
  frozen automatically, in a row or apart: the streak carries on, but frozen days are not counted. A
  third miss in the same week ends the streak. The week starts on the day set in the watch's region
  (Monday in Australia), and each week brings two new freezes, so misses either side of a week
  boundary draw on different weeks.
- Freezes are worked out from the logged days and never stored. Backfilling a frozen day hands the
  freeze back. No freeze is spent while there is no streak to protect.
- The row shows one snowflake for each freeze left this week, and "at risk" when today is not
  logged and both are gone. Frozen days show a snowflake in the month grid and a cyan outline
  in the heatmap.
- Yesterday can be backfilled from the calendar, behind a confirmation. Older days cannot.
- Milestones: 3, 7, 14, 21, 30, 50, 75, 100, 150, 200, 250, 300, 365, 500, 730, 1000, then every year.
- The streak flame grows in stages that start on milestone days: 1, 3, 7, 30 and 100. It flickers from
  one week, is grey at zero and icy blue while a freeze is holding the streak.
- Perfect days are the combined streak behind the Today complication. A day is perfect when every
  habit that existed that day was done, or had its miss covered by its own freeze. A day on which
  every habit was frozen keeps the run going but is not counted. A habit counts from the day it was
  created, so a new habit left undone on its first day ends the run. `PerfectDayCalculator` takes the
  freeze policy as a parameter: pass `.none` for the strict version, where only done counts.

## Verified in the simulator (Apple Watch Series 10, watchOS 11.2)

- Today list, one-tap logging with ring close and particle burst, "at risk" state.
- One-week milestone celebration with the rolling count and confetti.
- Habit detail: ring button, stat tiles, month grid with backfill, 12-week heatmap.
- Add/edit form with icon and colour pickers, reminder time picker, notification permission prompt.
- Smart Stack widget reads the shared store and shows the live streak. To add it: swipe up on the
  watch face, touch and hold, tap +, choose Ember.
- Streak freeze, checked 27 Nov 2026 with a copy of real watch data: row snowflake, "at risk" label,
  detail status lines, snowflakes in the month grid, outlines in the heatmap, and the freeze coming
  back after a backfill.
- Two freezes a week, checked 7 Dec 2026 the same way: two snowflakes in the row, the count in the
  detail line, and two frozen days in a row in the month grid and heatmap.
- Today complication, checked 29 Nov 2026 with a copy of real watch data on the Modular and Infograph
  faces: one segment per habit in the habit's colour, the count while habits are open, the flame and
  perfect-day count once all are done, on full-colour and tinted faces, in the circular, corner and
  rectangular sizes. It updates within seconds of logging in the app and stays on the face through a
  reinstall. On a real watch since 7 Dec 2026, where it looked right.
- The widget's log button runs in place on a real watch (checked 18 Nov 2026 on an Apple Watch SE,
  watchOS 11.6.2). In the simulator the same tap opens the app instead, so test it on a device.

## Running on your own watch

First run on 18 Nov 2026 on an Apple Watch SE (2nd generation), watchOS 11.6.2, with a free
Apple ID team. Once the one-time setup is done, this installs the current code:

```bash
scripts/install-on-watch.sh
```

One-time setup:

1. Add your Apple ID in Xcode (Settings, Accounts) and pick your team once in the Ember target's
   Signing & Capabilities tab. The team is then stored as `DEVELOPMENT_TEAM` in `project.yml`.
2. Plug in the iPhone paired with the watch, unlock it and trust the Mac. Turn on Developer Mode
   on the iPhone (Settings, Privacy & Security).
3. Open Xcode's Devices and Simulators window, then unplug and replug the iPhone. The watch asks
   to trust the Mac. Developer Mode only appears on the watch after the Mac has connected to it.

Things that cost time, so you do not repeat them:

- The Mac talks to the watch over Wi-Fi, never through the cable. They must be on the same network.
- Apple Watch SE models only use 2.4 GHz Wi-Fi. A 5 GHz-only network name will not even be listed
  on the watch. Join the router's 2.4 GHz network on the watch.
- While the iPhone is nearby the watch uses Bluetooth and lets its Wi-Fi sleep, so installs time
  out. Turn Bluetooth off in the iPhone's Settings app during an install, then turn it back on.
- `xcodebuild` with the watch as destination waits for the device and often times out. Building
  for `generic/platform=watchOS` and installing with `devicectl` (what the script does) is reliable.
- With a free Apple ID the app stops opening after seven days. Run the script again to renew it.
- Change the bundle identifiers in `project.yml` and the group id in `Shared/AppGroup.swift` together.
