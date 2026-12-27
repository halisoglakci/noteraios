# NoteraIOS
BLM4587 IOS ile Mobil Uygulama Geliştirme Dersi Kapmasında Yapacağımız Proje


Drive: https://drive.google.com/drive/u/0/folders/1VvZCKuhacbCiWKU3zfzJhPx6HI3XusmY

<br>
<br>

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


<br>
<br>


## 3. Hafta – Web API Entegrasyonu ve Şarkı Listeleme

### Haftalık Planda Belirlenen Görevler

- Mobil uygulamanın ASP.NET Core Web API ile bağlantısının sağlanması.
- API üzerinden gelen JSON verilerinin uygulamada kullanılabilir hale getirilmesi.
- Veritabanındaki şarkıların mobil uygulamada listelenmesi.
- Şarkı arama özelliğinin geliştirilmesi.
- Şarkı detay ekranının oluşturulması.
- Veri yükleme ve hata durumlarının yönetilmesi.

### Gerçekleştirilen Çalışmalar

**Alper Karan**

- API üzerinden gelecek JSON verilerinin `Song` nesnelerine dönüştürülmesi için `fromJson()` metodu oluşturuldu.
- `FutureBuilder` kullanılarak asenkron veri yükleme, yükleniyor ve hata durumlarının yönetilmesi sağlandı.
- Şarkı detay ekranı oluşturuldu ve listeden seçilen şarkının bilgilerinin bu ekrana aktarılması sağlandı.
- Projeye ait Google Drive bağlantısı README dosyasına eklendi.

**Halis Oğlakcı**

- Web API ile iletişim kurulabilmesi için `http` paketi projeye eklendi.
- `ApiConfig` sınıfındaki API adresi gerçek sunucu adresine göre güncellendi.
- Geçici örnek veriler yerine PostgreSQL veritabanındaki şarkıların Web API üzerinden alınarak listelenmesi sağlandı.
- Şarkı ve sanatçı adına göre dinamik arama özelliği geliştirildi.
- API bağlantısı ve şarkı listeleme işlemleri Android emülatörü üzerinde test edildi.

**Web API Bağlantısı – `song_list_screen.dart`**

```dart
final response = await http.get(
  Uri.parse('${ApiConfig.baseUrl}/songs')
);
```

`song_list_screen.dart` dosyasında kullanılan bu yapı sayesinde Web API'ye GET isteği gönderilerek veritabanındaki şarkı bilgilerinin mobil uygulamaya alınması sağlandı.

**JSON Veri Dönüşümü – `song.dart`**

```dart
factory Song.fromJson(Map<String, dynamic> json) {
  return Song(
    id: json['id'] ?? 0,
    title: json['title'] ?? 'Bilinmeyen Şarkı',
    artist: json['artist'] ?? 'Bilinmeyen Sanatçı',
  );
}
```

`song.dart` dosyasında oluşturulan `fromJson()` metodu sayesinde API üzerinden gelen JSON verilerinin uygulamada kullanılabilecek `Song` nesnelerine dönüştürülmesi sağlandı.

### Karşılaşılan Sorunlar ve Çözümleri

- PostgreSQL servisinin çalışmaması nedeniyle alınan HTTP 500 hatası, veritabanının başlatılmasıyla giderildi.
- API bağlantısında kullanılacak port numarası, sunucunun çalıştığı `5039` portuna göre güncellendi.
- Gerçek API bağlantısı tamamlanana kadar arayüz geliştirme çalışmalarının sürdürülebilmesi için geçici asenkron veri simülasyonu kullanıldı.
- Arama sırasında gereksiz API isteklerinin önüne geçmek için şarkılar `initState()` içerisinde yüklenerek mevcut liste üzerinden filtreleme yapıldı.


<br>
<br>


## 4. Hafta – Müzik Tanıma Ekranı ve Ses Kaydı

### Haftalık Planda Belirlenen Görevler

- Mobil uygulamanın sınıf içi gösterime hazırlanması.
- Android emülatörü üzerinde temel uygulama akışının gösterilmesi.
- Müzik tanıma ekranının ilk taslağının oluşturulması.
- Mikrofondan ses kaydı alınabilmesi için teknik denemelerin gerçekleştirilmesi.

### Gerçekleştirilen Çalışmalar

- Müzik tanıma özelliği için `RecognitionScreen` ekranı oluşturuldu.
- Ana ekrana müzik tanıma ekranına geçiş sağlayan bir buton eklendi.
- Ses kaydetme, dosya yönetimi ve ses oynatma işlemleri için `record`, `path_provider` ve `audioplayers` paketleri projeye eklendi.
- Android platformunda mikrofon erişimi için gerekli izin tanımlandı.
- Ses kaydını başlatma ve durdurma özellikleri geliştirildi.
- Kaydedilen sesin M4A formatında geçici bir dosyada saklanması sağlandı.
- Kullanıcının kaydettiği sesi uygulama içerisinde dinleyebilmesi sağlandı.

**Ses Kaydetme – `recognition_screen.dart`**

```dart
final directory = await getTemporaryDirectory();
final path = '${directory.path}/notera_recording.m4a';

await recorder.start(
  const RecordConfig(encoder: AudioEncoder.aacLc),
  path: path,
);
```

`recognition_screen.dart` dosyasında kullanılan bu yapı sayesinde mikrofondan alınan sesin AAC kodlamasıyla M4A formatında geçici bir dosyaya kaydedilmesi sağlandı.

**Ses Oynatma – `recognition_screen.dart`**

```dart
await player.stop();
await player.play(DeviceFileSource(recordedFilePath!));
```

`recognition_screen.dart` dosyasında kullanılan bu yapı sayesinde kaydedilen ses dosyasının uygulama içerisinde dinlenebilmesi sağlandı.

### Karşılaşılan Sorunlar ve Çözümleri

- Android emülatöründe mikrofon üzerinden alınan sesin duyulmaması sorunu, emülatörün `Enable Host Microphone Access` ayarının etkinleştirilmesiyle giderildi.
- Mikrofon erişimi için `AndroidManifest.xml` dosyasına `RECORD_AUDIO` izni eklendi ve uygulama içerisinde izin kontrolü gerçekleştirildi.
- Ses dosyasının oluşturulamaması veya oynatılamaması gibi durumlar için dosya kontrolleri ve hata yönetimi eklendi.


<br>
<br>


## 5. Hafta – Müzik Tanıma API Entegrasyonu

### Haftalık Planda Belirlenen Görevler

- Mikrofon erişim izinlerinin düzenlenmesi.
- Kısa süreli ses kaydı alınabilmesi için kayıt sisteminin geliştirilmesi.
- Kaydedilen ses dosyasının Web API üzerinden sunucuya gönderilmesi.
- Harici müzik tanıma servisinden gelen şarkı bilgilerinin mobil uygulamada gösterilmesi.
- Müzik tanıma işleminin test edilmesi.

### Gerçekleştirilen Çalışmalar

**Alper Karan**

- Mikrofon izin kontrolü ve kullanıcı bilgilendirme mekanizmaları geliştirildi.
- Minimum 3, maksimum 10 saniyelik ses kayıt sistemi oluşturuldu.
- Kayıt süresinin ekranda gösterilmesi ve maksimum süre sonunda kaydın otomatik olarak durdurulması sağlandı.
- Ses kaydını dinleme, durdurma ve temizleme özellikleri geliştirildi.
- Her ses kaydı için benzersiz dosya adı oluşturulması sağlandı.
- Android platformunda internet erişim izni tanımlandı.
- Müzik tanıma ekranının görsel tasarımı iyileştirildi.

**Halis Oğlakcı**

- Müzik tanıma API'si ile iletişim kurulabilmesi için `RecognitionService` sınıfı oluşturuldu.
- Kaydedilen ses dosyasının multipart POST isteğiyle Web API'ye gönderilmesi sağlandı.
- API üzerinden gelen sonuçların işlenebilmesi için `RecognitionResult` veri modeli oluşturuldu.
- Müzik tanıma sonuç ekranı oluşturularak şarkı adı, sanatçı, albüm ve Notera arşiv durumunun gösterilmesi sağlandı.
- Müzik tanıma işlemi sırasında yükleniyor göstergesi ve buton kontrolleri eklendi.
- Ses oynatma ayarları iyileştirildi.
- Sunucu bağlantısı, zaman aşımı ve HTTP hataları için hata yönetimi geliştirildi.
- Müzik tanıma sistemi Android emülatörü üzerinde test edildi.

**Zamanlayıcılı Ses Kaydı – `recognition_screen.dart`**

```dart
_recordTimer = Timer.periodic(const Duration(seconds: 1), (timer) async {
  if (!mounted) {
    timer.cancel();
    return;
  }
  setState(() => _elapsedSeconds++);

  if (_elapsedSeconds >= _maxRecordSeconds) {
    await _stopRecording(autoStopped: true);
  }
});
```

`recognition_screen.dart` dosyasında kullanılan `Timer.periodic()` yapısı sayesinde kayıt süresinin takip edilmesi ve 10 saniye sonunda kaydın otomatik olarak durdurulması sağlandı.

**Müzik Tanıma API Bağlantısı – `recognition_service.dart`**

```dart
final uri = Uri.parse(
  '${ApiConfig.baseUrl}/recognition/identify',
);

final request = http.MultipartRequest('POST', uri);

request.files.add(
  await http.MultipartFile.fromPath('audioFile', filePath),
);
```

`recognition_service.dart` dosyasında kullanılan bu yapı sayesinde kaydedilen ses dosyasının multipart POST isteğiyle müzik tanıma API'sine gönderilmesi için gerekli istek hazırlandı.

### Karşılaşılan Sorunlar ve Çözümleri

- Kaydedilen sesin oynatılmasında yaşanan ses çıkışı sorunu, `AudioContext` kullanılarak Android ses ayarlarının düzenlenmesiyle giderildi.
- Çok kısa veya uzun ses kayıtlarının önüne geçmek için minimum ve maksimum kayıt süreleri belirlendi.
- Sunucu bağlantısı ve zaman aşımı gibi durumlar için kullanıcı bilgilendirme mekanizmaları oluşturuldu.
- Müzik tanıma işlemi devam ederken birden fazla isteğin gönderilmesini önlemek için ilgili butonlar geçici olarak devre dışı bırakıldı.


<br>
<br>


## 6. Hafta – Enstrüman Seçimi ve Nota Görüntüleme

### Haftalık Planda Belirlenen Görevler

- Nota ve enstrüman bilgilerinin Web API üzerinden alınması.
- Şarkıya ait enstrümanların mobil uygulamada listelenmesi.
- Enstrüman seçim özelliğinin geliştirilmesi.
- Seçilen enstrümana ait notaların görüntülenmesi.
- Nota bulunamadığı durumlarda kullanıcının bilgilendirilmesi.

### Gerçekleştirilen Çalışmalar

**Alper Karan**

- Nota ve enstrüman bilgilerinin tutulabilmesi için `SongNote` veri modeli oluşturuldu.
- Web API üzerinden nota bilgilerinin alınabilmesi için `NoteService` sınıfı oluşturuldu.
- Şarkı detay ekranına enstrüman seçim özelliği eklendi.
- Enstrümanların görselleri ve karar sesleriyle birlikte listelenmesi sağlandı.
- Seçilen enstrümana ait MusicXML nota içeriğinin Web API üzerinden alınması sağlandı.
- Nota görüntüleme ekranının temel yapısı oluşturuldu.
- Nota bulunamaması, bağlantı hataları ve tekrar deneme durumları için gerekli kontroller eklendi.

**Halis Oğlakcı**

- Mobil uygulamaya `webview_flutter` paketi eklendi.
- OpenSheetMusicDisplay (OSMD) kütüphanesinin mobil uygulamaya entegrasyonu gerçekleştirildi.
- MusicXML formatındaki nota verilerinin porteli nota olarak görüntülenmesi sağlandı.
- Flutter ve JavaScript arasında iletişim kuruldu.
- Notaların %50 ile %200 arasında yakınlaştırılabilmesi ve uzaklaştırılabilmesi sağlandı.
- Nota görüntüleme ekranına yatay kaydırma desteği eklendi.
- Nota yükleme ve görüntüleme hataları için kullanıcı bilgilendirme ve tekrar deneme mekanizmaları geliştirildi.

**Nota API Bağlantısı – `note_service.dart`**

```dart
final uri = Uri.parse(
  '${ApiConfig.baseUrl}/notes/song/$songId/instrument/$instrumentId',
);

final response = await http
    .get(uri, headers: {'Accept': 'application/json'})
    .timeout(const Duration(seconds: 20));
```

`note_service.dart` dosyasındaki `getNoteByInstrument()` metodunda kullanılan bu yapı sayesinde seçilen şarkı ve enstrümana ait nota verilerinin Web API üzerinden alınması sağlandı.

**MusicXML Nota Görüntüleme – `note_viewer_screen.dart`**

```javascript
osmd = new opensheetmusicdisplay.OpenSheetMusicDisplay(
  document.getElementById('score'),
  {
    autoResize: false,
    drawTitle: false,
    backend: 'svg'
  }
);

await osmd.load(musicXml);
osmd.render();
```

`note_viewer_screen.dart` dosyasındaki `renderScore()` fonksiyonunda kullanılan bu yapı sayesinde MusicXML formatındaki nota verilerinin OSMD aracılığıyla porteli nota olarak görüntülenmesi sağlandı.

### Karşılaşılan Sorunlar ve Çözümleri

- MusicXML verilerinin ham metin olarak görüntülenmesi yerine porteli nota olarak gösterilebilmesi için WebView ve OSMD entegrasyonu gerçekleştirildi.
- Yakınlaştırma sırasında yaşanan yatay kaydırma sorunu, nota görüntüleme alanının genişliğinin yakınlaştırma oranına göre dinamik olarak düzenlenmesiyle giderildi.
- Enstrüman görsellerinin göreceli adreslerle gelmesi nedeniyle bu adresler sunucunun tam adresine dönüştürüldü.
- Nota içeriğinin bulunamaması veya yüklenememesi durumları için hata yönetimi ve tekrar deneme mekanizmaları oluşturuldu.
- Harici müzik tanıma servisindeki kota sorunu nedeniyle müzik tanıma sonuç ekranından nota ekranına geçiş testi ertelendi.


<br>
<br>


## 7. Hafta – Kullanıcı Sistemi, JWT ve Favoriler

### Haftalık Planda Belirlenen Görevler

- Kullanıcı kayıt ve giriş sisteminin geliştirilmesi.
- JWT tabanlı kimlik doğrulama sisteminin mobil uygulamaya entegre edilmesi.
- Kullanıcı oturumlarının güvenli şekilde yönetilmesi.
- Admin ve User rollerinin mobil uygulamaya entegre edilmesi.
- Şarkıları favorilere ekleme, favorilerden çıkarma ve listeleme özelliklerinin geliştirilmesi.

### Gerçekleştirilen Çalışmalar

**Halis Oğlakcı**

- Mobil uygulamanın kullanıcı sistemini destekleyebilmesi için ASP.NET Core Identity ve JWT altyapısı Web API tarafında yapılandırıldı.
- Mobil uygulamaya özel kayıt, giriş ve oturum doğrulama API uç noktaları oluşturuldu.
- Kullanıcı bilgilerinin ve rollerinin tutulabilmesi için `AppUser` veri modeli oluşturuldu.
- Kayıt, giriş, çıkış ve oturum doğrulama işlemlerinin yönetilebilmesi için `AuthService` sınıfı oluşturuldu.
- JWT token bilgilerinin cihazda güvenli şekilde saklanabilmesi için `flutter_secure_storage` paketi kullanıldı.
- Kullanıcı kayıt ve giriş ekranları geliştirildi. Form doğrulamaları ve şifre gösterme/gizleme özellikleri eklendi.
- Başarılı kayıt sonrasında otomatik giriş yapılması sağlandı.
- `AuthGate` yapısı oluşturularak uygulama açıldığında mevcut kullanıcı oturumunun doğrulanması sağlandı.
- Ana ekrana kullanıcı adı, e-posta, rol bilgisi ve çıkış yapma özellikleri eklendi.
- Admin ve User rollerinin farklı renk ve simgelerle gösterilmesi sağlandı.
- HTTP bağlantısından HTTPS bağlantısına geçildi ve ortak `ApiClient` sınıfı oluşturuldu.
- Mevcut şarkı listeleme, nota görüntüleme ve müzik tanıma servisleri HTTPS altyapısına uyumlu hale getirildi.

**Alper Karan**

- Kullanıcıya özel favori kayıtlarının veritabanında tutulabilmesi için gerekli backend altyapısı oluşturuldu.
- Favori şarkı bilgilerinin tutulabilmesi için `FavoriteSong` veri modeli oluşturuldu.
- Favori işlemlerinin Web API üzerinden gerçekleştirilebilmesi için `FavoriteService` sınıfı oluşturuldu.
- Favori işlemlerinde JWT tabanlı kimlik doğrulama kullanıldı.
- Şarkı detay ekranına favorilere ekleme ve favorilerden çıkarma butonu eklendi.
- Şarkının mevcut favori durumuna göre kalp simgesinin dinamik olarak güncellenmesi sağlandı.
- Kullanıcıların favori şarkılarını görüntüleyebileceği Favorilerim ekranı oluşturuldu.
- Favoriler ekranından şarkı detayına geçiş, favorilerden çıkarma ve liste yenileme özellikleri geliştirildi.
- Favori listelerinin kullanıcıya özel olması ve web ile mobil uygulama arasında senkronize çalışması sağlandı.

**JWT Token Saklama – `auth_service.dart`**

```dart
final token = data['token'] as String;
final user = AppUser.fromJson(
  data['user'] as Map<String, dynamic>,
);

await _storage.write(
  key: _tokenKey,
  value: token,
);

return user;
```

`auth_service.dart` dosyasındaki `login()` metodunda kullanılan bu yapı sayesinde başarılı giriş sonrasında Web API tarafından üretilen JWT token cihazda güvenli şekilde saklanmaktadır.

**Favori İşlemlerinde Kimlik Doğrulama – `favorite_service.dart`**

```dart
Future<Map<String, String>> _getAuthHeaders() async {
  final token = await _authService.getToken();
  if (token == null || token.isEmpty) {
    throw Exception('Oturum bulunamadı. Lütfen tekrar giriş yapın.');
  }

  return {
    'Content-Type': 'application/json',
    'Authorization': 'Bearer $token',
  };
}
```

`favorite_service.dart` dosyasındaki `_getAuthHeaders()` metodu sayesinde favori işlemlerinde JWT token API isteğine eklenerek işlemin kimliği doğrulanmış kullanıcı adına gerçekleştirilmesi sağlanmaktadır.

### Karşılaşılan Sorunlar ve Çözümleri

- Kullanıcı bilgilerinin ve JWT token verilerinin güvenli şekilde iletilebilmesi için HTTP yerine HTTPS bağlantısına geçildi.
- Android emülatörünün yerel geliştirme sertifikasına güvenmemesi nedeniyle `ApiClient` sınıfı oluşturularak sertifikanın güvenilir olarak tanımlanması sağlandı.
- Android emülatörünün yerel HTTPS sunucusuna erişebilmesi için ADB Reverse yöntemi kullanıldı.
- Uygulama yeniden açıldığında kullanıcının tekrar giriş yapmak zorunda kalmaması için güvenli token depolama ve otomatik oturum doğrulama sistemi geliştirildi.
- Geçersiz veya süresi dolmuş oturumların yönetilebilmesi için HTTP 401 kontrolleri eklendi.
- Favori işlemleri sırasında tekrarlanan isteklerin önüne geçebilmek için işlem tamamlanana kadar ilgili butonlar devre dışı bırakıldı.
- Favori listesindeki değişikliklerin arayüze yansıtılabilmesi için dinamik durum güncelleme ve liste yenileme mekanizmaları kullanıldı.


<br>
<br>


## 8. Hafta – Admin Paneli ve Şarkı Yönetimi (CRUD)

### Haftalık Planda Belirlenen Görevler

- Admin rolüne sahip kullanıcılar için yönetici panelinin oluşturulması.
- Şarkı ekleme, listeleme, güncelleme ve silme işlemlerinin geliştirilmesi.
- Şarkı yönetimi ekranlarının Web API ile entegre edilmesi.
- Form ve API tarafında veri doğrulama işlemlerinin gerçekleştirilmesi.
- Yetkilendirme kontrollerinin gerçekleştirilmesi.
- Mobil ekranların farklı ekran boyutlarına uyumlu hale getirilmesi.

### Gerçekleştirilen Çalışmalar

**Halis Oğlakcı**

- Mobil uygulamaya özel şarkı yönetimi işlemleri için Web API tarafında `MobileAdminSongController` oluşturuldu.
- Şarkı yönetimi API uç noktaları JWT ve Admin rolü ile koruma altına alındı.
- `Song` veri modeli albüm, YouTube bağlantısı ve oluşturulma tarihi bilgilerini içerecek şekilde genişletildi.
- Şarkı listeleme, ekleme, güncelleme ve silme işlemlerinin gerçekleştirilebilmesi için `SongService` sınıfı oluşturuldu.
- Mobil uygulama ile Web API arasında JSON veri dönüşümleri gerçekleştirildi.
- HTTP durum kodlarına göre hata yönetimi ve kullanıcı bilgilendirme mekanizmaları geliştirildi.
- Şarkı yönetimi API işlemleri ve yetkilendirme kontrolleri test edildi.
- HTTPS bağlantısından kaynaklanan enstrüman görseli yükleme sorunu giderildi.
- Güvenli görsel yükleme işlemleri için `SecureNetworkImage` bileşeni oluşturuldu.

**Alper Karan**

- Admin rolüne sahip kullanıcılar için yönetici paneli oluşturuldu.
- Ana ekrana yalnızca Admin kullanıcılarının görebileceği yönetici paneli butonu eklendi.
- Şarkı yönetimi ekranı oluşturularak şarkıların listelenmesi ve aranması sağlandı.
- Şarkı adı, sanatçı ve albüm bilgilerine göre dinamik arama özelliği geliştirildi.
- Yeni şarkı ekleme ve mevcut şarkıları düzenleme işlemleri için ortak form ekranı oluşturuldu.
- Zorunlu alan, karakter sınırı ve YouTube bağlantısı doğrulamaları eklendi.
- Şarkı silme işlemlerinde kullanıcı onayı alınması sağlandı.
- Şarkı yönetimi işlemlerinden sonra listenin otomatik olarak güncellenmesi sağlandı.
- Oturum süresinin dolması durumunda kullanıcının giriş ekranına yönlendirilmesi sağlandı.
- Ekranların farklı ekran boyutlarına uyumluluğunu artırmak için kaydırılabilir arayüz yapıları kullanıldı.

**Şarkı Ekleme API İşlemi – `song_service.dart`**

```dart
final response = await client
    .post(
      Uri.parse(_baseUrl),
      headers: headers,
      body: jsonEncode(song.toJson()),
    )
    .timeout(_timeout);

_checkResponse(response, 201);

return Song.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
```

`song_service.dart` dosyasındaki `createSong()` metodunda kullanılan bu yapı sayesinde yeni şarkı bilgileri JWT korumalı POST isteğiyle Web API'ye gönderilmekte ve oluşturulan şarkı bilgileri mobil uygulamaya aktarılmaktadır.

**Şarkı Formu İşlem Kontrolü – `song_form_screen.dart`**

```dart
if (_isEditMode) {
  await _songService.updateSong(song);
} else {
  await _songService.createSong(song);
}
```

`song_form_screen.dart` dosyasındaki `_saveSong()` metodunda kullanılan bu yapı sayesinde aynı form ekranı üzerinden hem yeni şarkı ekleme hem de mevcut şarkıyı güncelleme işlemleri gerçekleştirilmektedir.

### Karşılaşılan Sorunlar ve Çözümleri

- Web ve mobil uygulamaların farklı kimlik doğrulama yöntemleri kullanması nedeniyle mobil uygulamaya özel JWT korumalı şarkı yönetimi API'si oluşturuldu.
- HTTPS bağlantısına geçilmesinin ardından enstrüman görsellerinin yüklenememesi sorunu, ortak `ApiClient` altyapısını kullanan `SecureNetworkImage` bileşeniyle giderildi.
- Yetkisiz kullanıcıların şarkı yönetimi işlemlerini gerçekleştirmesini önlemek için hem API hem de mobil arayüz tarafında rol kontrolleri uygulandı.
- Geçersiz şarkı bilgilerinin kaydedilmesini önlemek için form ve API doğrulamaları gerçekleştirildi.
- Yanlışlıkla şarkı silinmesini önlemek için silme işlemi öncesinde onay penceresi eklendi.
- Küçük ekranlarda oluşabilecek taşma sorunlarını önlemek için kaydırılabilir ekran yapıları kullanıldı.


<br>
<br>


## 9. Hafta – Sistem Entegrasyonu, Final Testleri ve Dokümantasyon

### Haftalık Planda Belirlenen Görevler

- Mobil uygulamanın tüm bileşenlerinin birlikte çalışmasının kontrol edilmesi.
- Ses kaydından müzik tanımaya ve nota görüntülemeye kadar olan uygulama akışının test edilmesi.
- Kullanıcı sistemi ve yetkilendirme kontrollerinin gerçekleştirilmesi.
- Emülatör üzerinde uygulama testlerinin gerçekleştirilmesi.
- Karşılaşılan hataların belirlenmesi ve gerekli kontrollerin yapılması.
- GitHub deposunun ve README dosyasının düzenlenmesi.
- Final sunumu için hazırlık yapılması.

### Gerçekleştirilen Çalışmalar

**Halis Oğlakcı**

- Mobil uygulama ile Web API arasındaki bağlantılar kontrol edildi.
- Kullanıcı kayıt, giriş, çıkış ve oturum yönetimi işlemleri test edildi.
- JWT tabanlı kimlik doğrulama ve Admin/User yetkilendirme kontrolleri gerçekleştirildi.
- Yetkisiz kullanıcıların yönetici işlemlerine erişemediği kontrol edildi.
- Şarkı ekleme, listeleme, güncelleme ve silme işlemleri test edildi.
- Form doğrulamaları ve API hata yönetimi kontrol edildi.
- Ses kaydı, ses oynatma ve müzik tanıma işlemleri kontrol edildi.
- Proje dokümantasyonu ve GitHub deposunun düzenlenmesi üzerine çalışmalar gerçekleştirildi.

**Alper Karan**

- Şarkı listeleme, arama ve detay ekranları kontrol edildi.
- Favorilere ekleme, favorilerden çıkarma ve favori listeleme işlemleri test edildi.
- Enstrüman seçimi ve MusicXML nota görüntüleme özellikleri kontrol edildi.
- Nota yakınlaştırma, uzaklaştırma ve kaydırma özellikleri test edildi.
- Mobil arayüz, ekran geçişleri ve kullanıcı etkileşimleri kontrol edildi.

**Ortak Çalışmalar**

- Önceki haftalarda geliştirilen özelliklerin birbiriyle uyumluluğu kontrol edildi.
- Android emülatörü üzerinde genel uygulama testleri gerçekleştirildi.
- Web ve mobil uygulamaların ortak API ve veritabanı üzerinden çalışması kontrol edildi.
- Projenin final sunumu için hazırlıklar gerçekleştirildi.

### Gerçekleştirilen Testler ve Sonuçları

| Test Edilen Özellik | Sonuç |
|---|---|
| Kullanıcı kayıt ve giriş işlemleri | Başarılı |
| Oturum yönetimi ve JWT doğrulaması | Başarılı |
| Admin ve User yetkilendirme kontrolleri | Başarılı |
| Şarkı listeleme ve arama | Başarılı |
| Şarkı ekleme, güncelleme ve silme | Başarılı |
| Form ve API doğrulamaları | Başarılı |
| Favori işlemleri | Başarılı |
| Ses kaydı ve oynatma | Başarılı |
| Müzik tanıma | Kontrol edildi |
| Enstrüman seçimi ve nota görüntüleme | Başarılı |
| Nota yakınlaştırma, uzaklaştırma ve kaydırma | Başarılı |
| Web API bağlantısı | Başarılı |
| Ekran geçişleri ve arayüz kontrolleri | Başarılı |
