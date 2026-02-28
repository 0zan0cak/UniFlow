# 🚀 UniFlow - GTU Öğrenci Asistanı

**UniFlow**, Gebze Teknik Üniversitesi (GTU) öğrencileri için geliştirilmiş, akademik süreci ve kampüs hayatını kolaylaştırmayı hedefleyen modern bir mobil asistandır. Flutter ile geliştirilen uygulama, Material 3 tasarım dilini ve kullanıcı dostu bir arayüzü temel alır.

## ✨ Öne Çıkan Özellikler

- **Akıllı Özet (Dashboard):** Günün saatine göre değişen dinamik karşılama mesajları ve günlük ders programı özeti.
- **Ağırlıklı Devamsızlık Takibi:** Derslerin saatlik bloklarına göre (1, 2 veya 3 saat) hassas devamsızlık hesaplama sistemi.
- **Akademik Yönetim:** Ders ekleme, vize/final/quiz ağırlıklarını belirleme ve geçme notu hesaplama.
- **Etkinlik ve Görev Takibi:** Quiz, ödev ve sınav tarihlerini takip etme, teslim tarihi yaklaşanlar için bildirim alma.
- **Haftalık Ders Programı:** Tüm haftanın ders çizelgesini tek bir ekranda görüntüleme.
- **Modern Tasarım:** Karanlık (Dark) ve Aydınlık (Light) mod desteği, Google Fonts (Outfit) entegrasyonu.
- **Veri Güvenliği:** Tüm veriler cihaz yerelinde SQLite (sqflite) veritabanında saklanır; internet gerektirmez.

## 🛠️ Kullanılan Teknolojiler

- **Framework:** Flutter
- **Dil:** Dart
- **Veritabanı:** SQLite (sqflite)
- **Tasarım:** Material 3, Google Fonts (Outfit)
- **Gereksinimler:** Android 5.0+ (Min SDK 21)

## 🚀 Kurulum

1.  Flutter SDK'nın bilgisayarınızda kurulu olduğundan emin olun.
2.  Depoyu klonlayın:
    ```bash
    git clone [https://github.com/0zan0cak/uniflow.git](https://github.com/0zan0cak/uniflow.git)
    ```
3.  Paketleri yükleyin:
    ```bash
    flutter pub get
    ```
4.  Uygulamayı çalıştırın:
    ```bash
    flutter run
    ```

## 📂 Proje Yapısı

- `lib/models/`: Veri modelleri (Course, Task, Schedule).
- `lib/screens/`: Uygulama ekranları (Dashboard, Academic, Events, vs.).
- `lib/services/`: Veritabanı (DBHelper) ve bildirim servisleri.
- `lib/widgets/`: Tekrar kullanılabilir UI bileşenleri.

---

_Geliştirici: [Ozan Ocak]_
