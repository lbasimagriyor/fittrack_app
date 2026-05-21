# FitTrack App

## Proje Adı
FitTrack App

## Proje Amacı
FitTrack App, kullanıcıların antrenman kayıtlarını düzenli şekilde tutmasını, temel performans metriklerini takip etmesini ve biyometrik verilere göre günlük makro hedeflerini hesaplamasını sağlayan Flutter tabanlı bir mobil uygulamadır.

Uygulama, ders kapsamındaki yazılım geliştirme kriterlerine uygun şekilde OOP, modüler tasarım, hata yönetimi ve dokümantasyon odaklı geliştirilmiştir.

## Kapsam
- Antrenman ekleme, set/tekrar/kilo kaydı ve arşiv görüntüleme
- Temel metrik takibi (su tüketimi, XP vb.)
- Hedef bazlı makro hesaplama (yağ kaybı, kas kazanımı, rekompozisyon)

## Klasör Yapısı
- `docs/`: Gereksinim analizi ve UML dokümanları
- `docs/uml/`: Use Case ve Class Diagram dosyaları
- `lib/`: Flutter uygulama kaynak kodları
- `lib/src/models/`: Veri modelleri
- `lib/src/services/`: İş kuralları ve hesaplama servisleri

## Kurulum ve Çalıştırma
"uygulamayı direkt olarak main.dart ile çalıştırmanız gerekmektedir hepsi birbirine ve main darta bağlıdır."
1. Projeyi klonlayın:
   `git clone <repo-url>`
2. Proje klasörüne girin:
   `cd fittrack_app`
3. Bağımlılıkları yükleyin:
   `flutter pub get`
4. Uygulamayı başlatın:
   `flutter run`

## Proje Teslim Notu
- Proje Git ile versiyonlanmalıdır.
- En az 5 anlamlı commit önerilir.
- Proje GitHub, GitLab veya Bitbucket üzerinde yayınlanmalıdır.
