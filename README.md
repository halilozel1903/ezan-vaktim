<div align="center">

<img src="App/Assets.xcassets/AppIcon.appiconset/icon_128x2.png" width="112" alt="Ezan Vaktim icon">

# Ezan Vaktim

**Prayer times on your Mac desktop, at a glance.**

[![CI](https://github.com/halilozel1903/ezan-vaktim/actions/workflows/ci.yml/badge.svg)](https://github.com/halilozel1903/ezan-vaktim/actions/workflows/ci.yml)
[![Release](https://img.shields.io/github/v/release/halilozel1903/ezan-vaktim)](https://github.com/halilozel1903/ezan-vaktim/releases/latest)
![macOS 14+](https://img.shields.io/badge/macOS-14%2B-000000?logo=apple&logoColor=white)
![SwiftUI and WidgetKit](https://img.shields.io/badge/SwiftUI-WidgetKit-F05138?logo=swift&logoColor=white)
[![License: MIT](https://img.shields.io/badge/license-MIT-green)](LICENSE)

**English** · [Türkçe](README.tr.md)

<img src="docs/images/medium-14.png" width="340" alt="Medium widget in the afternoon"> <img src="docs/images/medium-22.png" width="340" alt="Medium widget at night">

</div>

Ezan Vaktim is a macOS widget and menu bar app that shows the time left until the next prayer. The sky behind the mosque follows the day: the sun and the moon cross it, and the windows light up in the evening.

The interface is in Turkish, and the times follow the method used in Türkiye.

## Features

- **Live countdown** to the next prayer, in the widget and in the menu bar.
- **Four widget sizes.** The large one lists the next seven days.
- **Clear colors:** green is the current prayer, gold is the next one, and past ones are dimmed.
- **Kerahat times** are marked while they last.
- **Follows your location,** so the times stay right when you travel.
- **Works offline.** The times are calculated on your Mac.
- **No account, no ads, no analytics.**

## Widget sizes

| Small | Medium |
| :---: | :---: |
| <img src="docs/images/small-7.png" width="160" alt="Small widget at dawn"> <img src="docs/images/small-17.png" width="160" alt="Small widget before sunset"> | <img src="docs/images/medium-17.png" width="340" alt="Medium widget before sunset"> |

| Large | Extra large |
| :---: | :---: |
| <img src="docs/images/large-22.png" width="300" alt="Large widget with seven days"> | <img src="docs/images/extra-large-22.png" width="520" alt="Extra large widget with today and seven days"> |

## Install

You need macOS 14 Sonoma or later, on Apple silicon or Intel.

1. Download `EzanVaktim.zip` from the [latest release](https://github.com/halilozel1903/ezan-vaktim/releases/latest) and unzip it.
2. Move `EzanVaktim.app` to your **Applications** folder and open it.
3. The app is not notarized by Apple, so macOS blocks it the first time. Go to **System Settings → Privacy & Security** and choose **Open Anyway**.
4. Allow location access when the app asks. Without it, you see the times for Istanbul.

**To add the widget,** right-click the desktop, choose **Edit Widgets** and search for **Ezan Vaktim**.

## Build from source

You need Xcode 16 or later (tested with 26 and 27). You don't need an Apple developer account.

```bash
git clone https://github.com/halilozel1903/ezan-vaktim.git
cd ezan-vaktim
./install.sh
```

The script builds the app, installs it to `~/Applications` and opens it. You can also open `EzanVaktim.xcodeproj` in Xcode.

To run the tests:

```bash
swift test
```

## Use the prayer times in your own app

The calculation is also a Swift package without dependencies. In Xcode, choose **File → Add Package Dependencies** and enter the address of this repository, or add it to `Package.swift`:

```swift
.package(url: "https://github.com/halilozel1903/ezan-vaktim.git", from: "1.0.0")
```

Then add the `PrayerTimes` product to your target:

```swift
import PrayerTimes

let ankara = PrayerMoment(latitude: 39.93, longitude: 32.86)

print(ankara.next.name)              // Öğle
print(Int(ankara.remaining / 60))    // minutes left

for prayer in Prayer.allCases {
    print(prayer.name, ankara.day.time(prayer))
}
```

The times are for the current time zone. For a place in another one, pass `timeZone:`.

## How the times are calculated

The app works out the position of the sun for your location and applies the values used in Türkiye:

| Time | Rule |
| --- | --- |
| İmsak | Sun 18° below the horizon |
| Güneş (sunrise) | Sunrise, 7 minutes earlier |
| Öğle | Solar noon, 5 minutes later |
| İkindi | Shadow equal to the object's height plus its noon shadow, 4 minutes later |
| Akşam | Sunset, 7 minutes later |
| Yatsı | Sun 17° below the horizon |

> [!IMPORTANT]
> This is not an official timetable. For Istanbul, the times were compared with those of the [Diyanet](https://namazvakitleri.diyanet.gov.tr/) on 11 days in different months, and the largest difference was 2 minutes. Leave a few minutes of margin for fasting and prayer, and follow your local authority where the times differ.

Outside Türkiye, the app uses the same method, which may not be the one your community follows. The Hijri date uses the Umm al-Qura calendar and can differ by a day.

## Privacy

Your location stays on your Mac, rounded to about 1 km. The app sends it only to Apple's geocoding service, to find the name of your district.

## Questions

<details>
<summary><b>Why does it ask for my location again after an update?</b></summary>

The app is not signed with a paid Apple developer certificate, so macOS treats each new version as a new app.
</details>

<details>
<summary><b>The widget shows gray boxes or an old design.</b></summary>

macOS shows gray boxes while it loads a widget. If they stay, or if the widget looks old after an update, remove it and add it again.
</details>

<details>
<summary><b>How do I uninstall it?</b></summary>

Quit the app from its menu bar panel and move `EzanVaktim.app` to the Trash. The saved place is in `~/Library/Application Support/EzanVakti`.
</details>

## Project structure

| Folder | Contents |
| --- | --- |
| [`Shared`](Shared) | Prayer times, and the views used by both the app and the widget |
| [`Widget`](Widget) | The WidgetKit extension |
| [`App`](App) | The menu bar app, which follows your location |
| [`Tests`](Tests) | Tests of the prayer times |

## Contributing

Issues and pull requests are welcome. Start with the [contributing guide](CONTRIBUTING.md). Changes in each version are in the [changelog](CHANGELOG.md).

## License

[MIT](LICENSE) © Halil Özel
