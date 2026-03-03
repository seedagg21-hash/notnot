# 📝 notnot — (PWA Destekli Web Sürümü)

Bu proje Flutter kullanılarak geliştirilmiş tam özellikli bir **Dijital Planlayıcı & Kalem-Defter (Not)** uygulamasıdır. Hem iPad'lerde Apple Pencil ile, hem de PC'de Mouse/Stilus ile çalışabilecek PWA (Progressive Web App) yapısında tasarlanmıştır.

## 🌟 Öne Çıkan Özellikler

* **Offline Çalışma:** Tüm verilerinizi tarayıcının yerel depolama alanına (LocalStorage) JSON formatında kaydeder. Cihazınızda saklandığı için internet olmadan da sorunsuz planlama yapabilirsiniz.
* **Apple "Ana Ekrana Ekle" PWA Uyumlu:** iPad üzerinden herhangi bir tarayıcı kısıtlaması olmadan native bir uygulama gibi çalışır.
* **11 Farklı Çizim ve Yazım Aracı:** Kurşun kalemden dolma kaleme, saydam fosforlu kalemden akıllı şekil aracına kadar tam takım Paper/GoodNotes araçları mevcuttur.
* **Gelişmiş Kağıt Kalıpları:** Çizgili defterden boş kağıda, noktalı grid ekranından Cornell öğrenci bloklarına kadar ihtiyacınız olan her türlü formatı tek tıkla sayfalara uygulayabilirsiniz.
* **Akıllı To-Do İşleri:** Sayfalar üzerinde özgürce sürüklenebilir görev listesi eklerken planlarınızı takip edin.

---

## 🚀 Sistemi Bilgisayarınızda Geliştirme/Çalıştırma

Geliştirme ortamınızda Windows üzerinden Web uygulamasını test etmek çok kolaydır:

1. Flutter ortamınızı başlatmak için PowerShell'den konumunuza gidin:
```powershell
$env:PATH = "C:\flutter\bin;$env:PATH"
cd "C:\Users\Seda\OneDrive\Desktop\note"
```

2. Gereksinimleri indirin ve Chrome üzerinde anında başlatın:
```powershell
flutter pub get
flutter run -d chrome
```

---

## 📱 iPad Üzerine Sınırsız, Süresiz Ücretsiz Kurma (PWA) Yöntemi

Uygulamayı App Store'da yayınlamadan **tüm cihazlara** ulaştırabilirsiniz.

### 1) Web Build Alın
İlk olarak projeyi üretime hazır hale getirin (Release Build):
```powershell
flutter build web --release
```
_Bu komut, tüm web kodlarınızı en daraltılmış, performanslı haliyle `build/web` klasörüne çıkarır._

### 2) Vercel, Firebase veya GitHub Pages ile İnternete Yükleyin (Ücretsiz)
Bu işlem için Vercel veya Github Pages harika bir tercihtir. (Github kullanıyorsanız repo bağlamak veya Vercel'a `build/web` klasörünü atmak uygulamanızı yayına açar.)

### 3) iPad'de Sisteme Kurulum
Uygulamanın barındırıldığı URL'yi iPad'iniz üzerinde **Safari** uygulamasından açın.
1. Tarayıcıda aşağıda/yukarıda bulunan **Paylaş** (kare ve yukarı ok ikonu) tuşuna dokunun.
2. Aşağı kaydırıp **"Ana Ekrana Ekle"** (Add to Home Screen) tuşuna basın.
3. Ekrandaki adı onaylayın ("notnot").
4. **Bitti!** Geri çıktığınızda uygulamayı bir Apple Store oyunu / programı gibi göreceksiniz; adres çubuğu, tabları silinmiş gerçek hissettiren offline bir aplikasyona dönüşmüştür.

---

## 🛠️ Klasör ve Mimari (Türkçe Açıklamalar Mevcuttur)

Kodlar profesyonel Clean Architecture (Temiz Mimari) desenlerine göre okunabilir yapıda yazılmıştır ve detaylı Türkçe yorum satırları mevcuttur.

* **`lib/`**: Ana kodların bulunduğunu klasördür.
  * **`core/`**: Uygulama içi sabitler, renkler, temalar.
  * **`features/`**: Her özellik kendi dünyasındadır (Bknz: `planner`, `editor`, `settings`, `library`).
  * **`editor/presentation/widgets/drawing_canvas.dart`**: Kalem/Ink motorunun bulunduğu ve çizimlerin yapıldığı en kritik kanvas kodlarıdır. Mükemmel bir dolma kalem veya şekil matematiği burada yatar.

_Teşekkürler, harika planlar yapmanız dileğiyle!_
