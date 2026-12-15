---
paths:
  - "SeramikStore.Web/Controllers/**/*.cs"
---

# Controller kuralları

- Controller ince olsun: iş mantığı Services katmanına gider.
- POST action'larında `[ValidateAntiForgeryToken]` kullan ve `ModelState.IsValid` kontrol et.
- View'a Entity değil ViewModel gönder (`SeramikStore.Web.ViewModels`).
- Async metotları `async/await` ile yaz, `.Result` / `.Wait()` kullanma.
