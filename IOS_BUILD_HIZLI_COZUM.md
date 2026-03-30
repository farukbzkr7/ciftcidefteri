# iOS Build - Hızlı Çözüm

## SORUN
"Automatic signing is disabled" hatası alıyorsunuz.

## EN KOLAY ÇÖZÜM: Xcode'da Açıp Ayarlayın

### Adım 1: Xcode'da Projeyi Açın
```bash
cd ios
open Runner.xcworkspace
```
⚠️ **ÖNEMLİ**: `.xcworkspace` dosyasını açın!

### Adım 2: Signing Ayarlarını Yapın

1. Sol panelden **Runner** projesini seçin
2. **TARGETS** > **Runner** seçin
3. **Signing & Capabilities** sekmesine gidin
4. ✅ **Automatically manage signing** işaretleyin
5. **Team** kısmından Apple Developer hesabınızı seçin
6. **Bundle Identifier**: `com.ciftcirehberi.app` kontrol edin

### Adım 3: Archive Oluşturun

1. Üst menüden **Product** > **Destination** > **Any iOS Device**
2. **Product** > **Archive**
3. Archive tamamlanınca **Distribute App**
4. **App Store Connect** seçin
5. **Upload** seçin
6. **Automatically manage signing** seçin
7. **Upload**

## ALTERNATİF: Flutter Komutu (Xcode Ayarlarından Sonra)

Xcode'da bir kez signing ayarlarını yaptıktan sonra:

```bash
flutter build ipa --release
```

komutu çalışacaktır.

## ÖNEMLİ NOTLAR

- ✅ Bundle ID oluşturuldu: `com.ciftcirehberi.app`
- ✅ CODE_SIGN_STYLE = Automatic eklendi (Release ve Debug)
- ✅ DEVELOPMENT_TEAM = RXQ23N77X4 ayarlı
- ⚠️ Xcode'da bir kez "Automatically manage signing" açmanız gerekiyor

## SONRAKI ADIM

Xcode'da projeyi açıp signing ayarlarını yapın, sonra archive oluşturun.


