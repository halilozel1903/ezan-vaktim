# Contributing

Thank you for helping. Issues and pull requests can be in English or Turkish. / Katkıların için teşekkürler. İngilizce veya Türkçe yazabilirsin.

## Report a wrong time

Use the **Wrong prayer time** form. The place, the date and a link to the official time make it possible to check the calculation. A difference of 1–2 minutes from the Diyanet is expected.

## Change the code

1. Run the tests with `swift test`. They also run on Linux.
2. Build and install the app with `./install.sh`.
3. If you change how the widget looks, draw every size and add a picture to the pull request:

   ```bash
   ~/Applications/EzanVaktim.app/Contents/MacOS/EzanVaktim --previews previews
   ```

Keep a pull request to one change. Write commit messages in English, such as `Show the Hijri date in the medium widget`.

## Good to know

- The calculation in `Shared/PrayerTimes.swift` uses only Foundation and has no network access. Please keep it so.
- WidgetKit draws every timeline entry in advance, so more entries make the widget slower to appear.
- The app and the widget share the place through a file, not an app group. This is what lets anyone build it without a developer account.
