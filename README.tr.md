<div align="center">

<img src="App/Assets.xcassets/AppIcon.appiconset/icon_128x2.png" width="112" alt="Ezan Vaktim simgesi">

# Ezan Vaktim

**Namaz vakitleri Mac masaüstünde, tek bakışta.**

[![CI](https://github.com/halilozel1903/ezan-vaktim/actions/workflows/ci.yml/badge.svg)](https://github.com/halilozel1903/ezan-vaktim/actions/workflows/ci.yml)
[![Sürüm](https://img.shields.io/github/v/release/halilozel1903/ezan-vaktim?label=s%C3%BCr%C3%BCm)](https://github.com/halilozel1903/ezan-vaktim/releases/latest)
![macOS 14+](https://img.shields.io/badge/macOS-14%2B-000000?logo=apple&logoColor=white)
![SwiftUI ve WidgetKit](https://img.shields.io/badge/SwiftUI-WidgetKit-F05138?logo=swift&logoColor=white)
[![Lisans: MIT](https://img.shields.io/badge/lisans-MIT-green)](LICENSE)

[English](README.md) · **Türkçe**

<img src="docs/images/medium-14.png" width="340" alt="Öğleden sonra orta boy widget"> <img src="docs/images/medium-22.png" width="340" alt="Gece orta boy widget">

</div>

Ezan Vaktim, sıradaki vakte ne kadar kaldığını gösteren bir macOS widget'ı ve menü çubuğu uygulamasıdır. Caminin arkasındaki gökyüzü günü takip eder: güneş ve ay ilerler, akşam olunca pencereler aydınlanır.

## Özellikler

- **Canlı geri sayım:** Sıradaki vakte kalan süre hem widget'ta hem menü çubuğunda.
- **Dört widget boyu:** Büyük boy, önündeki yedi günü alt alta gösterir.
- **Anlaşılır renkler:** Yeşil içinde bulunduğun vakit, altın sarısı sıradaki vakit; geçen vakitler soluk.
- **Kerahat vakitleri** sürdükleri sırada belirtilir.
- **Konumunu takip eder:** Başka bir şehre gittiğinde vakitler de değişir.
- **İnternetsiz çalışır:** Vakitler Mac'inde hesaplanır.
- **Hesap yok, reklam yok, takip yok.**

## Widget boyları

| Küçük | Orta |
| :---: | :---: |
| <img src="docs/images/small-7.png" width="160" alt="Sabaha karşı küçük widget"> <img src="docs/images/small-17.png" width="160" alt="Gün batımından önce küçük widget"> | <img src="docs/images/medium-17.png" width="340" alt="Gün batımından önce orta boy widget"> |

| Büyük | Çok büyük |
| :---: | :---: |
| <img src="docs/images/large-22.png" width="300" alt="Yedi günü gösteren büyük widget"> | <img src="docs/images/extra-large-22.png" width="520" alt="Bugünü ve yedi günü gösteren çok büyük widget"> |

## Kurulum

macOS 14 Sonoma veya üstü gerekir. Apple silicon ve Intel Mac'lerde çalışır.

1. [Son sürümden](https://github.com/halilozel1903/ezan-vaktim/releases/latest) `EzanVaktim.zip` dosyasını indirip aç.
2. `EzanVaktim.app`'i **Uygulamalar** klasörüne taşı ve çalıştır.
3. Uygulama Apple tarafından onaylanmış (notarized) olmadığı için macOS ilk açılışta engeller. **Sistem Ayarları → Gizlilik ve Güvenlik** bölümünden **Yine de Aç**'ı seç.
4. Konum izni istediğinde izin ver. İzin vermezsen İstanbul'un vakitlerini görürsün.

**Widget'ı eklemek için** masaüstüne sağ tıkla, **Araç Takımlarını Düzenle**'yi seç ve **Ezan Vaktim**'i ara.

## Kaynaktan derleme

Xcode 16 veya üstü yeterli (26 ve 27 ile denendi); Apple geliştirici hesabı gerekmez.

```bash
git clone https://github.com/halilozel1903/ezan-vaktim.git
cd ezan-vaktim
./install.sh
```

Betik uygulamayı derler, `~/Applications` klasörüne kurar ve açar. İstersen `EzanVaktim.xcodeproj` dosyasını Xcode'da da açabilirsin.

Testleri çalıştırmak için:

```bash
swift test
```

## Vakitleri kendi uygulamanda kullan

Vakit hesabı, başka pakete ihtiyaç duymayan bir Swift paketi olarak da kullanılabilir. Xcode'da **File → Add Package Dependencies**'i seçip bu deponun adresini gir ya da `Package.swift` dosyana ekle:

```swift
.package(url: "https://github.com/halilozel1903/ezan-vaktim.git", from: "1.0.0")
```

Ardından `PrayerTimes` ürününü hedefine ekle:

```swift
import PrayerTimes

let ankara = PrayerMoment(latitude: 39.93, longitude: 32.86)

print(ankara.next.name)              // Öğle
print(Int(ankara.remaining / 60))    // kalan dakika

for prayer in Prayer.allCases {
    print(prayer.name, ankara.day.time(prayer))
}
```

Saatler, geçerli saat dilimine göredir. Başka bir saat dilimindeki yer için `timeZone:` ver.

## Vakitler nasıl hesaplanıyor?

Uygulama, bulunduğun yere göre güneşin konumunu hesaplar ve Türkiye'de kullanılan değerleri uygular:

| Vakit | Kural |
| --- | --- |
| İmsak | Güneş ufkun 18° altında |
| Güneş | Gün doğumundan 7 dakika önce |
| Öğle | Güneşin tepe noktasından 5 dakika sonra |
| İkindi | Gölge, cismin boyu ile öğle gölgesinin toplamına ulaştıktan 4 dakika sonra |
| Akşam | Gün batımından 7 dakika sonra |
| Yatsı | Güneş ufkun 17° altında |

> [!IMPORTANT]
> Bu resmî bir takvim değildir. İstanbul vakitleri, farklı aylardan 11 günde [Diyanet](https://namazvakitleri.diyanet.gov.tr/) vakitleriyle karşılaştırıldı; en büyük fark 2 dakikaydı. Oruç ve namaz için birkaç dakika pay bırak, fark olduğunda resmî vakitlere uy.

Türkiye dışında da aynı yöntem kullanılır; bulunduğun yerdeki uygulama farklı olabilir. Hicri tarih Ümmülkurâ takvimine göredir ve bir gün oynayabilir.

## Gizlilik

Konumun yaklaşık 1 km'ye yuvarlanarak yalnızca Mac'inde saklanır. İlçenin adını bulmak için sadece Apple'ın konum servisine gönderilir.

## Sık sorulanlar

<details>
<summary><b>Güncellemeden sonra neden yeniden konum izni istiyor?</b></summary>

Uygulama ücretli bir Apple geliştirici sertifikasıyla imzalı değil. Bu yüzden macOS her yeni sürümü yeni bir uygulama sayıyor.
</details>

<details>
<summary><b>Widget'ta gri kutular ya da eski tasarım görünüyor.</b></summary>

macOS, widget yüklenirken gri kutular gösterir. Kutular kalırsa veya güncellemeden sonra eski tasarım görünürse widget'ı kaldırıp yeniden ekle.
</details>

<details>
<summary><b>Nasıl kaldırırım?</b></summary>

Menü çubuğundaki panelden uygulamayı kapat ve `EzanVaktim.app`'i Çöp Sepeti'ne taşı. Kayıtlı konum `~/Library/Application Support/EzanVakti` klasöründedir.
</details>

## Proje yapısı

| Klasör | İçerik |
| --- | --- |
| [`Shared`](Shared) | Vakit hesabı, uygulama ile widget'ın ortak görünümleri |
| [`Widget`](Widget) | WidgetKit eklentisi |
| [`App`](App) | Konumunu takip eden menü çubuğu uygulaması |
| [`Tests`](Tests) | Vakit hesabının testleri |

## Katkı

Hata bildirimleri ve pull request'ler memnuniyetle karşılanır. Önce [katkı rehberine](CONTRIBUTING.md) göz at. Sürümlerdeki değişiklikler [değişiklik günlüğünde](CHANGELOG.md).

## Lisans

[MIT](LICENSE) © Halil Özel
