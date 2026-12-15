---
paths:
  - "SeramikStore.Web/Views/**/*.cshtml"
---

# Razor view kuralları

- Ekranda görünen metinleri `@L["..."]` ile yerelleştir (IStringLocalizer). Sabit metin yalnızca açıkça istenirse.
- Stil için Bootstrap 5 sınıflarını kullan; inline `style` yazma.
- İkonlar için Bootstrap Icons (`bi bi-...`) tercih et.
- Sayfaya özel JavaScript'i `@section Scripts { }` içine koy.
