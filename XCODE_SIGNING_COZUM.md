# Xcode Signing Sorunu Çözümü

## SORUN
"Automatic signing is disabled" hatası alıyorsunuz. Bu, Xcode'da otomatik signing'in kapalı olduğu anlamına gelir.

## ÇÖZÜM ADIMLARI

### ADIM 1: Xcode'da Projeyi Açın
```bash
cd ios
open Runner.xcworkspace
```
⚠️ **ÖNEMLİ**: `.xcworkspace` dosyasını açın, `.xcodeproj` değil!

### ADIM 2: Signing Ayarlarını Kontrol Edin

1. Xcode'da sol panelden **Runner** projesini seçin
2. **TARGETS** altından **Runner**'ı seçin
3. **Signing & Capabilities** sekmesine gidin
4. **Automatically manage signing** kutusunu işaretleyin ✅
5. **Team** kısmından Apple Developer hesabınızı seçin
6. **Bundle Identifier**: `com.ciftcirehberi.app` olduğunu kontrol edin

### ADIM 3: Build Configuration Kontrolü

1. Üst menüden **Product** > **Scheme** > **Edit Scheme**
2. **Archive** sekmesini seçin
3. **Build Configuration**: **Release** olmalı
4. **Close**

### ADIM 4: Archive Oluşturma

1. Üst menüden **Product** > **Destination** > **Any iOS Device** seçin
2. **Product** > **Archive** seçin
3. Archive tamamlanınca **Distribute App** butonuna tıklayın
4. **App Store Connect** seçin
5. **Upload** seçin
6. **Automatically manage signing** seçin
7. **Upload** butonuna tıklayın

## ALTERNATİF: Terminal ile (Xcode'da Açmadan)

Eğer Xcode'da açmak istemiyorsanız, önce Xcode'da bir kez signing ayarlarını yapmanız gerekiyor. Sonra:

```bash
flutter build ipa --release
```

komutu çalışacaktır.

## HIZLI ÇÖZÜM

1. `cd ios && open Runner.xcworkspace`
2. Runner > Signing & Capabilities > **Automatically manage signing** ✅
3. Team seçin
4. Xcode'da **Product** > **Archive**
5. **Distribute App** > **App Store Connect** > **Upload**


