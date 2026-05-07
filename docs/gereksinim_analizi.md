# Gereksinim Analizi Dokümanı

## 1. Proje Tanımı
FitTrack App, bireysel antrenman takibi ve temel beslenme planlaması için geliştirilmiş bir mobil uygulamadır. Uygulama; kullanıcıların antrenman verilerini saklamasına, geçmiş performansını izlemesine ve biyometrik bilgilere göre günlük makro ihtiyacını hesaplamasına olanak tanır.

## 2. Fonksiyonel Gereksinimler
- Kullanıcı antrenman kaydı oluşturabilmelidir.
- Kullanıcı egzersiz bazında set/tekrar/ağırlık bilgisi girebilmelidir.
- Kullanıcı geçmiş antrenman kayıtlarını listeleyebilmelidir.
- Uygulama hedef türüne göre makro hesaplaması yapabilmelidir.
- Uygulama su tüketimi ve XP gibi yardımcı metrikleri güncelleyebilmelidir.

## 3. Fonksiyonel Olmayan Gereksinimler
- Kod yapısı modüler olmalıdır.
- Kod okunabilirliği için anlamlı isimlendirme kullanılmalıdır.
- Hata yönetimi için `try-catch` yapıları bulunmalıdır.
- Tek dosyada aşırı kod yığılmasından kaçınılmalıdır.

## 4. OOP Gereksinimlerinin Karşılanması
### 4.1 Sınıf Yapıları
- `UserProfile`
- `MacroCalculatorService`
- `BmrStrategy`
- `MaleBmrStrategy`
- `FemaleBmrStrategy`
- `MacroResult`

### 4.2 Kalıtım ve Polymorphism
`BmrStrategy` soyut sınıfı üzerinden `MaleBmrStrategy` ve `FemaleBmrStrategy` sınıfları türetilmiştir. Aynı metodun (`calculateBmr`) farklı implementasyonları ile çok biçimlilik uygulanmıştır.

### 4.3 Encapsulation
`UserProfile` sınıfında kritik alanlar private olarak tutulmakta, erişim kontrollü getter/setter üzerinden sağlanmaktadır.

## 5. Hata Yönetimi
Makro hesaplama akışında olası geçersiz veriler `try-catch` ile yönetilmekte, hata durumları kullanıcıya arayüz üzerinden bildirilmektedir.

## 6. Teslim Çıktıları
- Gereksinim Analizi Dokümanı: `docs/gereksinim_analizi.md`
- Use Case Diyagramı: `docs/uml/use_case.puml`
- Class Diyagramı: `docs/uml/class_diagram.puml`
