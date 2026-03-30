# iOS Build ve Yayınlama Rehberi

## ÖN HAZIRLIKLAR

### 1. Apple Developer Hesabı
- Apple Developer Program üyeliği gerekli (yıllık $99)
- App Store Connect hesabı oluşturulmalı

### 2. Xcode Kurulumu
- En son Xcode versiyonu kurulu olmalı
- Command Line Tools kurulu olmalı: `xcode-select --install`

### 3. Gerekli Bilgiler
- **Bundle Identifier**: `com.ciftcirehberi.app` (zaten ayarlı)
- **App Name**: Çiftçi Defteri
- **Version**: 1.1.1 (pubspec.yaml'dan alınır)
- **Build Number**: 14 (pubspec.yaml'dan alınır)

---

## ADIM ADIM BUILD SÜRECİ

### ADIM 1: Xcode'da Projeyi Açın
```bash
cd ios
open Runner.xcodeproj
```

### ADIM 2: Signing & Capabilities Ayarları

1. Xcode'da sol panelden **Runner** projesini seçin
2. **TARGETS** altından **Runner**'ı seçin
3. **Signing & Capabilities** sekmesine gidin
4. **Automatically manage signing** işaretli olmalı
5. **Team** kısmından Apple Developer hesabınızı seçin
6. **Bundle Identifier** kontrol edin: `com.ciftcirehberi.app`

### ADIM 3: Build Ayarlarını Kontrol Edin

1. **General** sekmesinde:
   - **Display Name**: Çiftçi Defteri
   - **Version**: 1.1.1 (otomatik pubspec.yaml'dan gelir)
   - **Build**: 14 (otomatik pubspec.yaml'dan gelir)
   - **Minimum Deployments**: iOS 15.0

2. **Build Settings** sekmesinde:
   - **iOS Deployment Target**: 15.0
   - **Code Signing Identity**: Apple Distribution (Release için)

### ADIM 4: App Store Connect'te Uygulama Oluşturma

1. [App Store Connect](https://appstoreconnect.apple.com) sitesine giriş yapın
2. **My Apps** > **+** butonuna tıklayın
3. **New App** formunu doldurun:
   - **Platform**: iOS
   - **Name**: Çiftçi Defteri
   - **Primary Language**: Turkish (Türkçe)
   - **Bundle ID**: `com.ciftcirehberi.app` (önceden oluşturulmuş olmalı)
   - **SKU**: Benzersiz bir kod (örn: ciftcirehberi-001)
   - **User Access**: Full Access

### ADIM 5: Flutter Clean ve Pod Install

```bash
# Proje root dizininde
flutter clean
cd ios
pod deintegrate
pod install
cd ..
```

### ADIM 6: Archive Oluşturma (Xcode ile)

**Yöntem 1: Xcode GUI ile**
1. Xcode'da üst menüden **Product** > **Scheme** > **Runner** seçin
2. **Product** > **Destination** > **Any iOS Device** seçin
3. **Product** > **Archive** seçin
4. Archive tamamlanınca **Organizer** penceresi açılır

**Yöntem 2: Terminal ile**
```bash
flutter build ipa --release
```

Bu komut otomatik olarak:
- Release build oluşturur
- Archive yapar
- IPA dosyası oluşturur
- Çıktı: `build/ios/ipa/cifci_rehberi.ipa`

### ADIM 7: Archive'i App Store'a Yükleme

**Yöntem 1: Xcode Organizer ile**
1. Archive tamamlandıktan sonra **Distribute App** butonuna tıklayın
2. **App Store Connect** seçin
3. **Upload** seçin
4. **Automatically manage signing** seçin
5. **Upload** butonuna tıklayın
6. Yükleme tamamlanana kadar bekleyin

**Yöntem 2: Transporter ile**
1. Mac App Store'dan **Transporter** uygulamasını indirin
2. Oluşturulan `.ipa` dosyasını Transporter'a sürükleyin
3. **Deliver** butonuna tıklayın

**Yöntem 3: Terminal ile (xcrun altool)**
```bash
xcrun altool --upload-app \
  --type ios \
  --file build/ios/ipa/cifci_rehberi.ipa \
  --username "your-apple-id@email.com" \
  --password "app-specific-password"
```

### ADIM 8: App Store Connect'te Uygulama Bilgilerini Doldurma

1. **App Information**:
   - Uygulama adı, alt başlık, kategori vb.

2. **Pricing and Availability**:
   - Fiyatlandırma (ücretsiz)
   - Ülkeler

3. **App Privacy**:
   - Veri toplama politikası (bu uygulama veri toplamıyor)

4. **Version Information**:
   - **Screenshots**: Farklı cihaz boyutları için (iPhone, iPad)
   - **Description**: Uygulama açıklaması
   - **Keywords**: Arama anahtar kelimeleri
   - **Support URL**: Destek sayfası
   - **Marketing URL**: (opsiyonel)
   - **Promotional Text**: (opsiyonel)

5. **App Review Information**:
   - **Contact Information**: İletişim bilgileri
   - **Demo Account**: (gerekirse)
   - **Notes**: İnceleme için notlar

6. **Version Release**:
   - Otomatik yayınlama veya manuel onay

### ADIM 9: İnceleme için Gönderme

1. Tüm bilgileri doldurduktan sonra **Submit for Review** butonuna tıklayın
2. Export Compliance sorularını yanıtlayın:
   - **Does your app use encryption?**: Hayır (basit bir defter uygulaması)
3. **Submit** butonuna tıklayın

---

## ÖNEMLİ NOTLAR

### Bundle Identifier
- `com.ciftcirehberi.app` olarak ayarlı
- App Store Connect'te bu Bundle ID ile bir App ID oluşturulmalı

### Versiyon ve Build Number
- **Version**: `pubspec.yaml` dosyasındaki `version: 1.1.1+14` kısmından alınır
- İlk sayı (1.1.1) = Version
- İkinci sayı (+14) = Build Number
- Her yeni build için build number artırılmalı

### Signing
- **Development**: Geliştirme için
- **Distribution**: App Store için (Apple Distribution sertifikası)

### TestFlight (Opsiyonel)
- Beta test için TestFlight kullanılabilir
- Archive'i yükledikten sonra TestFlight sekmesinden beta testçiler eklenebilir

---

## HIZLI KOMUTLAR

```bash
# Clean build
flutter clean

# Pod install
cd ios && pod install && cd ..

# Release build ve IPA oluştur
flutter build ipa --release

# Sadece build (IPA olmadan)
flutter build ios --release

# Xcode'da aç
cd ios && open Runner.xcodeproj
```

---

## SORUN GİDERME

### "No signing certificate found"
- Apple Developer hesabınızda sertifika oluşturun
- Xcode'da **Automatically manage signing** aktif olmalı

### "Bundle identifier already exists"
- App Store Connect'te bu Bundle ID ile uygulama zaten var
- Ya mevcut uygulamayı kullanın ya da farklı Bundle ID kullanın

### "Invalid provisioning profile"
- Xcode'da **Signing & Capabilities** > **Team** seçin
- **Automatically manage signing** aktif olmalı

---

## SONRAKI ADIMLAR

1. ✅ Archive oluştur
2. ✅ App Store Connect'e yükle
3. ✅ Uygulama bilgilerini doldur
4. ✅ İnceleme için gönder
5. ⏳ Apple'ın incelemesini bekle (genellikle 1-3 gün)
6. ✅ Onaylandıktan sonra yayınla


