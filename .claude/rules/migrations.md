# SQL betikleri (DBScripter/Migrations)

- Veritabanı değişikliği her zaman yeni bir `DBScripter/Migrations/YYYYMMDD_KisaAd.sql` dosyasıyla yapılır; çalıştırılmış olabilecek eski betikler değiştirilmez.
- Yeni betik `DBScripter/Migrations/_TEMPLATE.sql` kopyalanarak yazılır. `@ScriptName` dosya adıyla birebir aynı olmalı ve her `GO`'dan sonra KONTROL bloğu tekrarlanmalı; betik kendini `dbo.SchemaMigration` tablosuna böyle güvenle kaydeder.
- Betik içinde bilerek hata vermek için `THROW` kullanılır (`RAISERROR` betiği durdurmaz); bölümlerin içinde ayrıca `BEGIN TRAN` / `COMMIT` / `ROLLBACK` kullanılmaz.
- Betik tekrar çalıştırılabilir (idempotent) olmalı, eski kodla da çalışmalı ve kod yayınlanmadan önce çalıştırılmalı.
- Başka bir betiğe bağlıysa şablondaki ön koşul kontrolü kullanılır.
- Bir prosedürü değiştirirken onu değiştiren en son betikteki sürümden başla, eski sürüme geri düşürme.
- Betiği kullanıcının veritabanında çalıştırma; hazır olunca hangi betiklerin hangi sırayla çalıştırılacağını kullanıcıya söyle.
