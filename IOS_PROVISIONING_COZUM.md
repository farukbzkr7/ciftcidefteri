# iOS Provisioning Profile Sorunu Çözümü

## HATA AÇIKLAMASI

Bu hata şu anlama geliyor:
- Apple Developer hesabınızda `com.ciftcirehberi.app` Bundle ID'si için App ID oluşturulmamış
- Bu Bundle ID için Provisioning Profile oluşturulmamış
- Eğer Development build yapıyorsanız, kayıtlı cihaz yok

## ÇÖZÜM ADIMLARI

### ÇÖZÜM 1: App Store Build İçin (Önerilen)

App Store'a yüklemek için **cihaz gerekmez**, sadece **Distribution Profile** gerekir.

#### Adım 1: App Store Connect'te Bundle ID Oluşturma

1. [Apple Developer Portal](https://developer.apple.com/account/) sitesine giriş yapın
2. **Certificates, Identifiers & Profiles** sekmesine gidin
3. Sol menüden **Identifiers** seçin
4. **+** butonuna tıklayın
5. **App IDs** seçin ve **Continue**
6. **App** seçin ve **Continue**
7. Formu doldurun:
   - **Description**: Çiftçi Defteri
   - **Bundle ID**: `com.ciftcirehberi.app`
   - **Capabilities**: Gerekli olanları seçin (Maps, Location vb.)
8. **Continue** > **Register**

#### Adım 2: Xcode'da Otomatik Signing

1. Xcode'da projeyi açın: `cd ios && open Runner.xcodeproj`
2. Sol panelden **Runner** projesini seçin
3. **TARGETS** > **Runner** seçin
4. **Signing & Capabilities** sekmesine gidin
5. **Automatically manage signing** işaretli olmalı
6. **Team** kısmından Apple Developer hesabınızı seçin
7. Xcode otomatik olarak:
   - App ID oluşturacak (yoksa)
   - Distribution Profile oluşturacak
   - Sertifikaları yönetecek

#### Adım 3: Build Configuration'ı Release Yapın

1. Xcode'da üst menüden **Product** > **Scheme** > **Edit Scheme**
2. **Run** sekmesinde **Build Configuration** = **Release** seçin
3. **Archive** için de **Release** seçili olmalı

#### Adım 4: Archive Oluşturma

1. **Product** > **Destination** > **Any iOS Device** (cihaz bağlı olmasa bile)
2. **Product** > **Archive**
3. Archive tamamlanınca **Distribute App** butonuna tıklayın
4. **App Store Connect** seçin
5. **Upload** seçin
6. **Automatically manage signing** seçin
7. **Upload** butonuna tıklayın

### ÇÖZÜM 2: Flutter Komutu ile (Daha Kolay)

Eğer Xcode'da sorun yaşıyorsanız, Flutter komutu kullanın:

```bash
# Proje root dizininde
flutter clean
cd ios
pod install
cd ..

# Release build ve IPA oluştur
flutter build ipa --release
```

Bu komut:
- Otomatik olarak Release build yapar
- Signing'i otomatik yönetir
- IPA dosyası oluşturur: `build/ios/ipa/cifci_rehberi.ipa`

### ÇÖZÜM 3: Manuel Provisioning Profile Oluşturma

Eğer otomatik signing çalışmıyorsa:

#### Adım 1: App ID Oluşturma
1. [Apple Developer Portal](https://developer.apple.com/account/) > **Identifiers**
2. **+** > **App IDs** > **App**
3. Bundle ID: `com.ciftcirehberi.app`
4. Capabilities seçin
5. **Register**

#### Adım 2: Distribution Certificate
1. **Certificates** > **+**
2. **Apple Distribution** seçin
3. Certificate oluşturun ve indirin

#### Adım 3: Provisioning Profile
1. **Profiles** > **+**
2. **App Store** seçin
3. App ID: `com.ciftcirehberi.app` seçin
4. Certificate seçin
5. Profile adı verin
6. **Generate** ve indirin

#### Adım 4: Xcode'da Kullanma
1. İndirilen `.mobileprovision` dosyasını çift tıklayın (Xcode'a yüklenir)
2. Xcode'da **Signing & Capabilities** > **Provisioning Profile** seçin
3. İndirdiğiniz profile'ı seçin

---

## ÖNEMLİ NOTLAR

### Development vs Distribution

- **Development Profile**: Test için, cihaz gerektirir
- **Distribution Profile**: App Store için, cihaz gerektirmez ✅

### Otomatik Signing (Önerilen)

Xcode'un **Automatically manage signing** özelliği:
- App ID'yi otomatik oluşturur
- Provisioning Profile'ı otomatik oluşturur
- Sertifikaları otomatik yönetir
- Çok daha kolay! ✅

### Flutter Build Komutu

`flutter build ipa --release` komutu:
- Xcode ayarlarını otomatik kullanır
- Signing'i otomatik yönetir
- Manuel müdahale gerektirmez
- En kolay yöntem! ✅

---

## HIZLI ÇÖZÜM (Önerilen)

```bash
# 1. Clean
flutter clean

# 2. Pod install
cd ios
pod install
cd ..

# 3. Build IPA (otomatik signing)
flutter build ipa --release

# 4. IPA dosyası hazır: build/ios/ipa/cifci_rehberi.ipa
```

Sonra:
- Transporter uygulaması ile yükleyin
- Veya Xcode Organizer ile yükleyin

---

## SORUN DEVAM EDERSE

1. **Apple Developer hesabınızda Team seçili mi?**
   - Xcode > Preferences > Accounts > Apple ID ekleyin
   - Team seçin

2. **Bundle ID doğru mu?**
   - `com.ciftcirehberi.app` olmalı
   - App Store Connect'te oluşturulmuş olmalı

3. **Xcode'u güncelleyin**
   - En son Xcode versiyonunu kullanın

4. **Derived Data temizleyin**
   ```bash
   rm -rf ~/Library/Developer/Xcode/DerivedData
   ```


