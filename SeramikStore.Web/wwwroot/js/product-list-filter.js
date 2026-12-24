// Admin ürün listesi: tarayıcıda filtreleme + kaydedilen ürünün satırına odaklanma.
// Filtreler oturum boyunca hatırlanır (düzenleyip listeye dönünce kaybolmaz).
(function () {
    const STORAGE_KEY = "adminProductFilters";
    const highlightId = document.currentScript?.dataset.highlightId || "";

    const els = {
        text: document.getElementById("fText"),
        sale: document.getElementById("fSale"),
        stock: document.getElementById("fStock"),
        images: document.getElementById("fImages"),
        repro: document.getElementById("fRepro")
    };
    const clearBtn = document.getElementById("btnClearFilters");
    const countBadge = document.getElementById("productCount");
    const noResults = document.getElementById("noResults");
    const items = Array.from(document.querySelectorAll(".js-product-item"));
    const total = parseInt(countBadge.dataset.total) || 0;

    // Türkçe karakterlerden bağımsız arama: "hayal", "HAYAL", "Hayâl" aynı sonucu verir
    function fold(s) {
        return (s || "")
            .toLocaleLowerCase("tr-TR")
            .replace(/ı/g, "i").replace(/ğ/g, "g").replace(/ü/g, "u")
            .replace(/ş/g, "s").replace(/ö/g, "o").replace(/ç/g, "c")
            .normalize("NFD").replace(/[\u0300-\u036f]/g, "")
            .trim();
    }

    // Arama metni önceden hazırlanır
    items.forEach(el => { el._search = fold(el.dataset.search); });

    function current() {
        return {
            text: els.text.value,
            sale: els.sale.value,
            stock: els.stock.value,
            images: els.images.value,
            repro: els.repro.value
        };
    }

    function isActive(f) {
        return Object.values(f).some(v => v !== "");
    }

    function matches(el, f, words) {
        if (f.sale && el.dataset.sale !== f.sale) return false;
        if (f.images && el.dataset.images !== f.images) return false;
        if (f.repro && el.dataset.repro !== f.repro) return false;
        if (f.stock) {
            const s = el.dataset.stock;
            if (f.stock === "any" ? s === "out" : s !== f.stock) return false;
        }
        // Birden fazla kelime yazılırsa hepsi geçmeli ("tabak mavi")
        return words.every(w => el._search.includes(w));
    }

    function apply() {
        const f = current();
        const words = fold(f.text).split(/\s+/).filter(Boolean);
        const shownIds = new Set();

        items.forEach(el => {
            const ok = matches(el, f, words);
            el.classList.toggle("d-none", !ok);
            if (ok) shownIds.add(el.dataset.id);
        });

        const shown = shownIds.size;
        countBadge.textContent = isActive(f) ? `${shown} / ${total} ürün` : `${total} ürün`;
        noResults.classList.toggle("d-none", shown > 0);
        clearBtn.classList.toggle("d-none", !isActive(f));

        try { sessionStorage.setItem(STORAGE_KEY, JSON.stringify(f)); } catch { }
    }

    function restore() {
        try {
            const saved = JSON.parse(sessionStorage.getItem(STORAGE_KEY) || "null");
            if (!saved) return;
            Object.keys(els).forEach(k => { if (saved[k] != null) els[k].value = saved[k]; });
        } catch { }
    }

    function clearAll() {
        Object.values(els).forEach(el => { el.value = ""; });
        apply();
    }

    let timer;
    els.text.addEventListener("input", () => { clearTimeout(timer); timer = setTimeout(apply, 150); });
    ["sale", "stock", "images", "repro"].forEach(k => els[k].addEventListener("change", apply));
    clearBtn.addEventListener("click", clearAll);

    restore();
    apply();

    // Kaydedilen ürüne odaklan
    if (highlightId) {
        const targets = items.filter(el => el.dataset.id === highlightId);
        // Filtre yüzünden gizlendiyse filtreleri temizle ki satır görünsün
        if (targets.length && targets.every(el => el.classList.contains("d-none"))) clearAll();

        const visible = targets.find(el => el.offsetParent !== null);
        if (visible) {
            visible.scrollIntoView({ behavior: "smooth", block: "center" });
            visible.classList.add("product-row-highlight");
            setTimeout(() => visible.classList.remove("product-row-highlight"), 3000);
        }

        // Sayfa yenilenince tekrar yanıp sönmesin
        const url = new URL(window.location.href);
        url.searchParams.delete("highlight");
        history.replaceState(null, "", url.pathname + url.search);
    }
})();
