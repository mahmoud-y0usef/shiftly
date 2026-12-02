# Shiftly

A weekly shift roster for a small shop or cafe. Put staff on Morning, Midday and Evening shifts, see who is over their hours, and spot the shifts nobody covers.

**Live demo:** https://mahmoud-y0usef.github.io/shiftly/

![Roster](screenshots/desktop-roster.png)

## Features

- Seven days, three shifts a day, one person needed per shift (open shifts are marked and counted)
- A person can't take two overlapping shifts on the same day (Morning 8-14 and Midday 12-18 overlap, Morning and Evening don't)
- Weekly hour caps per person, shown as progress bars. The picker greys out anyone who can't take the shift and says why
- Remove someone from a shift with the x on their chip

| Picker | Phone |
|---|---|
| ![Picker](screenshots/desktop-picker.png) | ![Phone](screenshots/mobile-roster.png) |

## Stack

Flutter (web build) and Dart. The rules live in `lib/roster.dart` and are covered by 9 unit tests in `test/roster_test.dart`. Data is in memory with sample staff, there is no backend.

## Run it

```bash
flutter pub get
flutter test
flutter run -d chrome
flutter build web --release --base-href /shiftly/ -o docs
```

`docs/` is the GitHub Pages build. The CanvasKit runtime is loaded from Google's CDN to keep the repo small.
