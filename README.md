# 🐠 Derin Deniz Altı Mürettebatı

> **Mobil Akvaryum AR Eğitim Oyunu** — Flutter ile geliştirilmiş, ARCore (Android) + ARKit (iOS) destekli, QR tabanlı artırılmış gerçeklik uygulaması.

[![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter)](https://flutter.dev)
[![Platform](https://img.shields.io/badge/Platform-Android%20%7C%20iOS-green)](https://github.com/Cihan9946/Guncel_Konular_411)
[![License](https://img.shields.io/badge/License-MIT-blue)](LICENSE)
[![Trello](https://img.shields.io/badge/Trello-Pano-0052CC?logo=trello)](https://trello.com/b/gF6UowlI/guncel-konular-dersi)

---

## 📋 İçindekiler

1. [Proje Hakkında](#-proje-hakkında)
2. [Ekip ve Roller](#-ekip-ve-uygulama-içi-roller)
3. [Proje Yapısı](#-proje-yapısı)
4. [Kurulum ve Çalıştırma](#-kurulum-ve-çalıştırma)
5. [Akvaryum QR İşaretçileri](#-akvaryum-qr-i̇şaretçileri)
6. [Oyun Akışı](#-oyun-akışı)
7. [Teknik Mimari](#-teknik-mimari)
8. [Belgeler](#-belgeler)
9. [Bağımlılıklar](#-bağımlılıklar)
10. [Test Etme](#-test-etme)
11. [Sık Sorulan Sorular](#-sık-sorulan-sorular)

---

## 🌊 Proje Hakkında

**Derin Deniz Altı Mürettebatı**, ilkokul öğrencilerinin (7–12 yaş) akvaryum ziyaretlerini etkileşimli ve oyunlaştırılmış bir deneyime dönüştürmek için tasarlanmış bir **Artırılmış Gerçeklik (AR)** uygulamasıdır.

Öğrenciler üç farklı rolle takım oluşturur, akvaryum camlarındaki QR kodlarını tarar ve ARCore/ARKit teknolojisi sayesinde gerçek mekânda 3D balık modellerini gözlemler, bilgi kartlarını okur ve bulmacaları çözerek puan kazanır.

**Temel özellikler:**
- 🎯 3 farklı rol ile kooperatif oyun (Kaptan, Gözcü, Biyolog)
- 📷 QR kod ile istasyon aktivasyonu (5 farklı bölge)
- 🐟 ARCore (Android) + ARKit (iOS) ile gerçek 3D balık modelleri (.glb)
- 🧩 DNA ve Habitat bulmacaları
- 💾 SQLite ile tamamen çevrimdışı (offline-first) skor sistemi
- 📊 Keşif günlüğü ve gerçek zamanlı puan takibi

---

## 👥 Ekip ve Uygulama İçi Roller

### Geliştirme Ekibi
| İsim | Rol |
|------|-----|
| Mustafa Cihan İncir| Proje Lideri / Flutter Geliştirici |
|Mustafa Cihan İncir | AR Entegrasyonu |
| Metahan Muşul | UI/UX Tasarım |

### Uygulama İçi Mürettebat Rolleri

| Rol | Emoji | Görev |
|-----|-------|-------|
| **Kaptan** | ⚓ | Haritadan istasyon seçer, takıma ipucu verir, skoru takip eder |
| **Gözcü** | 🔭 | Doğru akvaryum camını bulur, QR işaretçiyi tarar, ekibi yönlendirir |
| **Biyolog** | 🔬 | AR balıklara dokunur, bilgi toplar, DNA/Habitat bulmacaları çözer |

---

## 📁 Proje Yapısı

```
ar/
├── lib/
│   ├── main.dart                    # Uygulama giriş noktası
│   ├── data/
│   │   ├── ar_fish_placement.dart   # AR balık konumlama yardımcısı
│   │   ├── content_repository.dart  # JSON içerik okuma katmanı
│   │   ├── database_helper.dart     # SQLite CRUD operasyonları
│   │   └── fish_model_assets.dart   # GLB model dosyası eşleştirme
│   ├── models/
│   │   ├── ar_station.dart          # İstasyon veri modeli
│   │   ├── crew_role.dart           # Mürettebat rolü enum + uzantılar
│   │   ├── discovered_fish.dart     # Keşfedilen balık modeli
│   │   └── fish_species.dart        # Balık türü veri modeli
│   ├── providers/
│   │   └── game_provider.dart       # Global oyun durumu (ChangeNotifier)
│   ├── screens/
│   │   ├── splash_screen.dart       # Açılış ekranı
│   │   ├── team_setup_screen.dart   # Takım kurma + rol seçimi
│   │   ├── role_home_screen.dart    # Rol ana ekranı (görevler + skor)
│   │   ├── qr_scanner_screen.dart   # QR tarayıcı ekranı
│   │   ├── ar_experience_screen.dart# ARCore/ARKit 3D deneyim ekranı ⭐
│   │   ├── station_map_screen.dart  # Harita / istasyon seçim ekranı
│   │   └── discovery_log_screen.dart# Keşif günlüğü ekranı
│   ├── theme/
│   │   └── app_theme.dart           # Renk paleti, tipografi, tema
│   └── widgets/
│       ├── big_action_button.dart   # Ana eylem butonu bileşeni
│       ├── fish_info_sheet.dart     # Balık bilgi kartı (modal)
│       ├── puzzle_panel.dart        # DNA / Habitat bulmaca paneli
│       └── role_badge.dart          # Rol rozet bileşeni
├── assets/
│   ├── data/                        # JSON içerik dosyaları
│   └── qr/                          # QR kod görselleri
├── 3dmodelbalik/
│   ├── 1.balik/textured.glb         # 3D balık modeli 1
│   └── 2.balik/textured.glb         # 3D balık modeli 2
├── docs/                            # Proje dokümanları
│   ├── SWOT.pdf
│   ├── RAMS.pdf
│   ├── THS_report.pdf
│   ├── Requirements.pdf
│   └── UserScenario.pdf
├── Trello_link.txt                  # Proje yönetim panosu
├── pubspec.yaml                     # Bağımlılık tanımları
└── README.md                        # Bu dosya
```

---

## 🚀 Kurulum ve Çalıştırma

### Ön Gereksinimler

| Araç | Minimum Versiyon |
|------|-----------------|
| Flutter SDK | 3.22+ |
| Dart SDK | 3.8+ |
| Android Studio / VS Code | Güncel |
| Android cihaz (test) | API 26+ (Android 8.0+), ARCore destekli |
| iOS cihaz (test) | iOS 14+, ARKit destekli (iPhone 6s+) |

> ⚠️ **AR özelliği yalnızca fiziksel cihazda çalışır. Emülatör/simülatör kullanmayın.**

### Adım Adım Kurulum

```bash
# 1. Repoyu klonla
git clone https://github.com/Cihan9946/Guncel_Konular_411.git
cd Guncel_Konular_411

# 2. Bağımlılıkları yükle
flutter pub get

# 3. Cihazı bağla ve çalıştır
flutter devices           # Bağlı cihazları listele
flutter run               # Varsayılan cihazda çalıştır

# 4. Belirli cihaz için
flutter run -d <device-id>
```

### İzin Gereksinimleri

Uygulama ilk çalıştırmada aşağıdaki izinleri ister:

| İzin | Neden |
|------|-------|
| Kamera | QR tarama + AR kamera akışı |
| Depolama (Android <10) | SQLite veritabanı oluşturma |

---

## 📌 Akvaryum QR İşaretçileri

Akvaryum camlarına aşağıdaki kodları içeren QR etiketler yapıştırın. QR üretmek için herhangi bir ücretsiz QR oluşturucu kullanabilirsiniz (örn. qr-code-generator.com).

| QR İçeriği | Bölge | Açıklama |
|-----------|-------|----------|
| `DDM-REEF-01` | 🪸 Mercan Resifi | Tropikal mercan balıkları |
| `DDM-GRASS-02` | 🌿 Deniz Çayırı | Denizkızı, pisi balığı |
| `DDM-SAND-03` | 🏜️ Kumlu Dip | Pisbalığı, deniz yılanı |
| `DDM-ROCK-04` | 🪨 Kayalık Mağara | Ahtapot, levrek |
| `DDM-OPEN-05` | 🌊 Açık Su | Ton balığı, köpekbalığı |

> 💡 **İpucu:** Fiziksel akvaryum yoksa, QR kodları A4 kağıda yazdırıp düz bir yüzeye yapıştırarak da test edebilirsiniz.

---

## 🎮 Oyun Akışı

```
Uygulamayı Aç
     │
     ▼
Takım Adı Gir + Rol Seç (Kaptan / Gözcü / Biyolog)
     │
     ▼
Rol Ana Ekranı (görevler, skor, ipuçları)
     │
     ├─── Kaptan ──► Harita → İstasyon İpucu → Gözcüyü Yönlendir
     │
     ├─── Gözcü ───► QR Tara → İstasyon Aktive → AR Ekranı Açılır
     │
     └─── Biyolog ─► AR Düzleme Dokun → 3D Balık → Bilgi Kartı → Bulmaca → +Puan
          │
          └─── Keşif Günlüğü → Tüm bulunan balıklar listelenir
```

### Puan Sistemi

| Eylem | Puan |
|-------|------|
| Yeni balık keşfi | +25 puan |
| Bulmaca tamamlama | +50 puan |

---

## 🏗️ Teknik Mimari

### Teknoloji Yığını

| Katman | Teknoloji |
|--------|-----------|
| UI Framework | Flutter 3.x (Dart) |
| State Management | Provider (ChangeNotifier) |
| AR (Android) | ARCore via `ar_flutter_plugin_plus` |
| AR (iOS) | ARKit via `ar_flutter_plugin_plus` |
| QR Tarama | `mobile_scanner` v7 |
| Yerel Veritabanı | SQLite (`sqflite` v2) |
| 3D Modeller | GLB format (GLTF 2.0) |
| Animasyonlar | `flutter_animate` v4 |
| Fontlar | Google Fonts (Outfit) |

### Mimari Katmanlar

```
┌─────────────────────────────────────────────────────┐
│                   Screens (UI)                       │
│  splash → team_setup → role_home → qr → ar → log   │
├─────────────────────────────────────────────────────┤
│                  Providers (State)                   │
│              GameProvider (ChangeNotifier)           │
├──────────────────┬──────────────────────────────────┤
│   Data Layer     │         Models                   │
│ ContentRepository│  ArStation, FishSpecies,         │
│ DatabaseHelper   │  DiscoveredFish, CrewRole        │
├──────────────────┴──────────────────────────────────┤
│              Platform / Plugins                      │
│      ARCore (Android)  |  ARKit (iOS)               │
│      mobile_scanner    |  sqflite                   │
└─────────────────────────────────────────────────────┘
```

### Offline-First Veri Akışı

```
Kullanıcı Eylemi
     │
     ▼
GameProvider (RAM'de durum)
     │
     ▼
DatabaseHelper ──► SQLite (cihaz içi)
     │
     ▼
ContentRepository ──► assets/data/*.json (uygulama içi)
```

---

## 📄 Belgeler

Tüm proje belgeleri `docs/` klasöründedir:

| Belge | İçerik | Puan |
|-------|--------|------|
| [SWOT.pdf](docs/SWOT.pdf) | Güçlü/Zayıf yönler, Fırsatlar, Tehditler | 10 |
| [RAMS.pdf](docs/RAMS.pdf) | Güvenilirlik, Erişilebilirlik, Sürdürülebilirlik, Güvenlik | 5 |
| [THS_report.pdf](docs/THS_report.pdf) | Teknik & İnsan Güvenlik Raporu | 5 |
| [Requirements.pdf](docs/Requirements.pdf) | Fonksiyonel + Fonksiyonel Olmayan Gereksinimler (SRS) | 5 |
| [UserScenario.pdf](docs/UserScenario.pdf) | Kullanıcı Personaları ve Senaryo Anlatıları | 5 |
| [Trello_link.txt](Trello_link.txt) | Proje yönetim panosu linki | 2 |

🔗 **Trello:** https://trello.com/b/gF6UowlI/guncel-konular-dersi  
🔗 **GitHub:** https://github.com/Cihan9946/Guncel_Konular_411

---

## 📦 Bağımlılıklar

```yaml
dependencies:
  flutter: sdk: flutter
  provider: ^6.1.2           # State management
  mobile_scanner: ^7.0.1     # QR kod tarama
  sqflite: ^2.4.2            # SQLite veritabanı
  path: ^1.9.1               # Dosya yolu yardımcısı
  path_provider: ^2.1.5      # Platform klasörleri
  google_fonts: ^6.2.1       # Tipografi
  flutter_animate: ^4.5.2    # Animasyonlar
  uuid: ^4.5.1               # Benzersiz ID üretimi
  permission_handler: ^12.0.2# İzin yönetimi
  ar_flutter_plugin_plus: ^1.1.3  # ARCore + ARKit
  vector_math: ^2.1.4        # 3D matematiksel işlemler
```

Bağımlılıkları güncellemek için:
```bash
flutter pub upgrade
flutter pub get
```

---

## 🧪 Test Etme

### Hızlı Smoke Test

1. `flutter run` ile uygulamayı başlat
2. "Denizaltı-1" takım adını gir
3. **Biyolog** rolünü seç → **Göreve Başla!**
4. **QR Tara** butonuna bas → Kamerayı `DDM-REEF-01` içerikli QR'a tut
5. AR ekranında yatay zemine dokun → 3D balık görünmeli
6. Balığa dokun → Bilgi kartı açılmalı
7. **Keşfet** butonuna bas → +25 puan eklenmeli

### Birim Testleri

```bash
flutter test
```

### Belirli Cihazda Test

```bash
flutter run -d <android-device-id>   # Android
flutter run -d <ios-device-id>       # iOS
```

### Sorun Giderme

| Sorun | Çözüm |
|-------|-------|
| `ARCore not supported` | Cihaz listesi: developers.google.com/ar/devices |
| QR tarama açılmıyor | Kamera iznini manuel ver: Ayarlar → Uygulamalar |
| `flutter pub get` hatası | `flutter clean && flutter pub get` |
| 3D model görünmüyor | Yatay düzleme bak, yavaşça hareket ettir |
| iOS build hatası | `cd ios && pod install && cd ..` |

---

## 🗂️ Sık Sorulan Sorular

**S: Uygulama internetsiz çalışır mı?**  
C: Evet! Tüm içerik (balık bilgileri, istasyonlar) uygulama içinde; skorlar SQLite'ta saklanır.

**S: Hangi cihazlarda AR çalışır?**  
C: ARCore destekli Android (API 26+) ve ARKit destekli iOS (iPhone 6s+, iOS 14+) cihazlarda.

**S: QR etiketleri nereden basabilirim?**  
C: qr-code-generator.com veya benzeri ücretsiz servislerden. QR içeriği örn: `DDM-REEF-01`

**S: Yeni balık türü nasıl eklenir?**  
C: `assets/data/fish.json` dosyasına yeni balık objesi ekle. 3D model varsa `3dmodelbalik/` klasörüne `.glb` dosyasını koy ve `fish_model_assets.dart`'a eşleştirmeyi ekle.

**S: Takım skoru kayboldu, ne yapmalıyım?**  
C: Uygulamayı kapat/aç; SQLite veritabanı otomatik korunur. Uygulama silinirse veri kaybolur.

---

## 📜 Lisans

MIT License — Kaynak kodu açıktır, serbestçe kullanılabilir ve geliştirilebilir.

---

*Yazılım Mühendisliğinde Güncel Konular — Haziran 2026*  
*GitHub: [github.com/Cihan9946/Guncel_Konular_411](https://github.com/Cihan9946/Guncel_Konular_411)*


# 220541068 Mustafa Cihan İncir
# 220541024 Metehan Muşul
