// Ürün ekleme / düzenleme ekranı: resimleri tek ekranda yönetir.
//  - Yeni resim seçme (çoklu, sürükle-bırak), önizleme, çıkarma
//  - Ana resim seçimi (resme tıklayarak)
//  - Düzenlemede: mevcut resimleri silmek için işaretleme (geri alınabilir) ve sürükleyerek sıralama
// Hiçbir değişiklik sunucuya hemen gitmez; hepsi "Kaydet" ile birlikte gönderilir.
(function () {
    const MAX_FILES = 20;
    const MAX_BYTES = 20 * 1024 * 1024;

    const root = document.getElementById("imageManager");
    if (!root) return;

    const form = root.closest("form");
    const input = document.getElementById("imageInput");
    const dropZone = document.getElementById("imageDropZone");
    const existingGrid = document.getElementById("existingImages");
    const newGrid = document.getElementById("imagePreview");
    const hint = document.getElementById("imageHint");
    const hiddenBox = document.getElementById("imageHiddenFields");
    const mainIndexInput = document.getElementById("mainImageIndex"); // yalnız ekleme ekranında

    // Mevcut resimler (yalnız düzenleme ekranında)
    let existing = JSON.parse(root.dataset.existing || "[]").map(x => ({ ...x, deleted: false }));
    let files = [];

    // Ana resim: { type: "e", id } mevcut ya da { type: "n", idx } yeni
    let main = null;
    const firstMain = existing.find(x => x.isMain);
    if (firstMain) main = { type: "e", id: firstMain.id };

    // ---------- yardımcılar ----------
    function isMain(type, key) {
        return main && main.type === type && (type === "e" ? main.id === key : main.idx === key);
    }

    // Ana resim silindiyse / çıkarıldıysa ilk uygun resme geç
    function ensureMain() {
        const valid = main && (main.type === "e"
            ? existing.some(x => x.id === main.id && !x.deleted)
            : main.idx < files.length);
        if (valid) return;
        const firstExisting = existing.find(x => !x.deleted);
        main = firstExisting ? { type: "e", id: firstExisting.id }
             : files.length ? { type: "n", idx: 0 }
             : null;
    }

    function syncInput() {
        const dt = new DataTransfer();
        files.forEach(f => dt.items.add(f));
        input.files = dt.files;
    }

    function hidden(name, value) {
        const h = document.createElement("input");
        h.type = "hidden";
        h.name = name;
        h.value = value;
        hiddenBox.appendChild(h);
    }

    function syncHidden() {
        if (mainIndexInput) mainIndexInput.value = main && main.type === "n" ? main.idx : 0;
        if (!hiddenBox) return;
        hiddenBox.innerHTML = "";
        existing.forEach(x => {
            hidden("ImageOrder", x.id);
            if (x.deleted) hidden("DeleteImageIds", x.id);
        });
        if (main) hidden("MainImageKey", main.type === "e" ? "e:" + main.id : "n:" + main.idx);
    }

    function tile({ src, alt, main: isMainTile, deleted, onClick, actionIcon, actionLabel, onAction, sortable }) {
        const item = document.createElement("div");
        item.className = "img-preview-item" + (isMainTile ? " is-main" : "") + (deleted ? " is-deleted" : "") + (sortable ? " is-sortable" : "");
        item.title = deleted ? "Kaydedince silinecek" : isMainTile ? "Ana resim" : "Ana resim yapmak için tıklayın";

        const img = document.createElement("img");
        img.alt = alt;
        img.src = src;
        img.loading = "lazy";

        const star = document.createElement("span");
        star.className = "img-preview-main";
        star.innerHTML = '<i class="bi bi-star-fill"></i> Ana';

        const del = document.createElement("span");
        del.className = "img-preview-deleted";
        del.innerHTML = '<i class="bi bi-trash"></i> Silinecek';

        const btn = document.createElement("button");
        btn.type = "button";
        btn.className = "img-preview-remove";
        btn.setAttribute("aria-label", actionLabel);
        btn.title = actionLabel;
        btn.innerHTML = `<i class="bi ${actionIcon}"></i>`;
        btn.addEventListener("click", e => { e.stopPropagation(); onAction(); });

        item.addEventListener("click", () => { if (!deleted) onClick(); });
        item.append(img, star, del, btn);
        return item;
    }

    // ---------- çizim ----------
    function render() {
        ensureMain();
        syncInput();
        syncHidden();

        if (existingGrid) {
            existingGrid.innerHTML = "";
            existing.forEach(x => {
                const el = tile({
                    src: x.thumb || x.path, alt: "Ürün resmi",
                    main: isMain("e", x.id), deleted: x.deleted, sortable: true,
                    onClick: () => { main = { type: "e", id: x.id }; render(); },
                    actionIcon: x.deleted ? "bi-arrow-counterclockwise" : "bi-x-lg",
                    actionLabel: x.deleted ? "Silmekten vazgeç" : "Resmi sil",
                    onAction: () => { x.deleted = !x.deleted; render(); }
                });
                el.dataset.id = x.id;
                existingGrid.appendChild(el);
            });
            document.getElementById("existingEmpty")?.classList.toggle("d-none", existing.length > 0);
        }

        newGrid.innerHTML = "";
        files.forEach((f, i) => {
            const url = URL.createObjectURL(f);
            const el = tile({
                src: url, alt: f.name,
                main: isMain("n", i), deleted: false,
                onClick: () => { main = { type: "n", idx: i }; render(); },
                actionIcon: "bi-x-lg", actionLabel: "Resmi çıkar",
                onAction: () => {
                    files.splice(i, 1);
                    if (main && main.type === "n") {
                        if (main.idx === i) main = null;
                        else if (main.idx > i) main.idx--;
                    }
                    render();
                }
            });
            el.querySelector("img").onload = () => URL.revokeObjectURL(url);
            el.classList.add("is-new");
            newGrid.appendChild(el);
        });

        const anyImage = files.length > 0 || existing.some(x => !x.deleted);
        hint.classList.toggle("d-none", !anyImage);
        const newTitle = document.getElementById("newImagesTitle");
        if (newTitle) newTitle.classList.toggle("d-none", files.length === 0);
    }

    // ---------- yeni dosya ekleme ----------
    function addFiles(list) {
        const rejected = [];
        for (const f of list) {
            if (!f.type.startsWith("image/")) { rejected.push(f.name + " (resim değil)"); continue; }
            if (f.size > MAX_BYTES) { rejected.push(f.name + " (20 MB'tan büyük)"); continue; }
            if (files.length >= MAX_FILES) { rejected.push(f.name + " (tek seferde en fazla " + MAX_FILES + " resim)"); continue; }
            if (files.some(x => x.name === f.name && x.size === f.size && x.lastModified === f.lastModified)) continue;
            files.push(f);
        }
        if (rejected.length) alert("Şu dosyalar eklenmedi:\n" + rejected.join("\n"));
        render();
    }

    input.addEventListener("change", () => addFiles(Array.from(input.files)));

    ["dragenter", "dragover"].forEach(ev => dropZone.addEventListener(ev, e => {
        e.preventDefault();
        dropZone.classList.add("is-dragover");
    }));
    ["dragleave", "drop"].forEach(ev => dropZone.addEventListener(ev, e => {
        e.preventDefault();
        dropZone.classList.remove("is-dragover");
    }));
    dropZone.addEventListener("drop", e => addFiles(Array.from(e.dataTransfer.files)));

    // ---------- mevcut resimleri sürükleyerek sıralama ----------
    if (existingGrid && window.Sortable) {
        new Sortable(existingGrid, {
            animation: 150,
            onEnd: () => {
                const ids = Array.from(existingGrid.children).map(el => parseInt(el.dataset.id));
                existing.sort((a, b) => ids.indexOf(a.id) - ids.indexOf(b.id));
                render();
            }
        });
    }

    // ---------- kaydet ----------
    form.addEventListener("submit", () => {
        const $form = window.jQuery ? window.jQuery(form) : null;
        if ($form && $form.valid && !$form.valid()) return;
        syncInput();
        syncHidden();
        const btn = document.getElementById("btnSaveProduct");
        const spinner = document.getElementById("saveSpinner");
        if (btn) setTimeout(() => { btn.disabled = true; }, 0);
        if (spinner) spinner.classList.remove("d-none");
    });

    render();
})();
