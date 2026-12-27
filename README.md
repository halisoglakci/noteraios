# NoteraIOS
BLM4587 IOS ile Mobil Uygulama Geliştirme Dersi Kapmasında Yapacağımız Proje


Drive: https://drive.google.com/drive/u/0/folders/1VvZCKuhacbCiWKU3zfzJhPx6HI3XusmY


## 1. Hafta – Proje Planlama ve Geliştirme Ortamının Hazırlanması

### Haftalık Planda Belirlenen Görevler

- Flutter ve Dart geliştirme ortamının hazırlanması.
- Android Studio ve emülatör kurulumunun gerçekleştirilmesi.
- GitHub deposunun ve mobil proje yapısının oluşturulması.
- Uygulamanın ekran akışlarının ve temel mimarisinin planlanması.
- Web API ihtiyaçlarının belirlenmesi.
- İlk Flutter uygulamasının çalıştırılması.

### Gerçekleştirilen Çalışmalar

- Flutter ve Dart geliştirme ortamı hazırlandı.
- Android Studio ve Android emülatörü yapılandırıldı.
- NoteraIOS GitHub deposu oluşturuldu.
- Alper tarafından `notera_mobile` isimli Flutter projesinin temel yapısı oluşturuldu. Bu kapsamda gerekli başlangıç dosyaları ve platform yapılandırmaları otomatik olarak oluşturuldu.
- İlk Flutter uygulaması emülatör üzerinde çalıştırılarak geliştirme ortamı kontrol edildi.
- Mobil uygulamanın, NoteraWEB projesinde geliştirilecek ortak ASP.NET Core Web API üzerinden sunucu ile iletişim kurması planlandı.

### Karşılaşılan Sorunlar ve Çözümleri

- Geliştirme ortamının doğru şekilde yapılandırıldığından emin olmak için `flutter doctor` ve `flutter devices` komutları kullanılarak gerekli kontroller gerçekleştirildi.
- WEB ve mobil projelerinin daha düzenli yönetilebilmesi için tek depo yerine iki ayrı GitHub deposu kullanılmasına karar verildi.

<br>
<br>
<br>


## 2. Hafta – Mobil Arayüz ve Ekran Geçişleri

### Haftalık Planda Belirlenen Görevler

- Mobil uygulamanın temel arayüz yapısının oluşturulması.
- Giriş, ana ekran ve şarkı listeleme ekranlarının hazırlanması.
- Navigator kullanılarak ekran geçişlerinin sağlanması.
- Song veri modelinin oluşturulması.
- Örnek şarkı verilerinin hazırlanması.
- Web API bağlantısı için temel adres yapılandırmasının oluşturulması.

### Gerçekleştirilen Çalışmalar

- Flutter'ın varsayılan başlangıç uygulaması kaldırılarak Notera'ya özel uygulama yapısı oluşturuldu.
- Kullanıcı adı ve şifre alanlarını içeren giriş ekranı tasarlandı.
- Ana ekran ve şarkı listeleme ekranı oluşturuldu.
- `Navigator.push()` ve `Navigator.pushReplacement()` kullanılarak ekranlar arasındaki geçişler sağlandı.
- Şarkı bilgilerinin düzenli bir yapıda tutulabilmesi için `Song` veri modeli oluşturuldu.
- Şarkı listeleme ekranında kullanılmak üzere örnek şarkı verileri hazırlandı ve `ListView.builder` ile listelendi.
- Sonraki haftalarda gerçekleştirilecek Web API entegrasyonu için `ApiConfig` sınıfı oluşturuldu.

**Ekran Geçişleri**

```dart
Navigator.push(
  context,
  MaterialPageRoute(
    builder: (context) => const SongListScreen(),
  ),
);
```

home_screen.dart dosyasında kullanılan Navigator.push() yapısı sayesinde ana ekrandan şarkı listeleme ekranına geçiş yapılması ve kullanıcının önceki ekrana geri dönebilmesi sağlandı.

### Karşılaşılan Sorunlar ve Çözümleri

- Web API entegrasyonu henüz gerçekleştirilmediği için arayüz geliştirme sürecinde geçici örnek şarkı verileri kullanıldı.
- Android emülatöründe `localhost` adresinin emülatörün kendisini ifade etmesi nedeniyle ileride bilgisayarda çalışacak Web API'ye erişim için `10.0.2.2` adresi kullanılarak temel API yapılandırması hazırlandı.

---


<br>
<br>
<br>
