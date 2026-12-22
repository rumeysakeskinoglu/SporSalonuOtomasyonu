# 🏋️ Spor Salonu Otomasyonu (`SporSalonuDB`)

Bu proje, Veritabanı Yönetim Sistemleri (VTYS) dersi final projesi kapsamında geliştirilmiş **C# Windows Forms** ve **MS SQL Server** tabanlı bir spor salonu üye ve ölçüm takip otomasyonudur.

## 📸 Uygulama Ekran Görüntüsü
![Uygulama Ekran Görüntüsü](uygulama.png)

## ✨ Özellikler
* **İlişkisel Veritabanı (`SporSalonuDB`):** `Uyeler`, `Olcumler`, `Randevular` ve `IslemLoglari` tabloları Primary/Foreign Key ilişkileriyle bağlanmıştır.
* **Stored Procedure Kullanımı:** Tüm CRUD (ekleme, listeleme vb.) işlemleri doğrudan SQL sorgusu yazılmadan `CommandType.StoredProcedure` ile yapılmaktadır (`sp_UyeEkle`, `sp_UyeleriListele`, `sp_OlcumEkle` vb.).
* **Trigger & Indexing:** Üye eklendiğinde otomatik log kaydı (`trg_UyeEklendiLog`) ve ölçüm eklendiğinde otomatik **VKİ (Vücut Kitle İndeksi)** ve antrenman önerisi hesaplayan trigger'lar mevcuttur.
* **Görsel Arayüz & Doğrulama:** Telefon numarası girişinde sadece rakam kabul eden `KeyPress` kontrolü ve 11 hane sınırı (`MaxLength`) eklenmiştir.

## 🛠️ Kullanılan Teknolojiler
* **Dil / Arayüz:** C# (.NET Framework), Windows Forms
* **Veritabanı:** Microsoft SQL Server (SSMS / LocalDB)
* **Geliştirme Ortamı:** Visual Studio
