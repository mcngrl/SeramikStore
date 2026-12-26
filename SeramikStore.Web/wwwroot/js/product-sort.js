// Admin ürün sıralama ekranı (Views/Product/Sort).
// Dokunarak seç -> düğmelerle taşı; sürükle-bırak isteğe bağlı ek yöntemdir.
(function () {
    const category = document.getElementById("sortCategory");
    const grid = document.getElementById("sortGrid");
    const config = window.productSortConfig;

    let dirty = false;

    // Liste değiştirme (boş kategoride de çalışmalı)
    const currentCategory = category.value;
    category.addEventListener("change", () => {
        if (dirty && !confirm(config.texts.leave)) {
            category.value = currentCategory;
            return;
        }
        dirty = false; // beforeunload ikinci kez sormasın
        category.form.submit();
    });

    if (!grid) return;

    const actions = document.getElementById("sortActions");
    const countEl = document.getElementById("sortCount");
    const statusEl = document.getElementById("sortStatus");
    const saveBtn = document.getElementById("btnSortSave");
    const resetBtn = document.getElementById("btnSortReset");
    const positionForm = document.getElementById("sortPositionForm");
    const positionInput = document.getElementById("sortPosition");

    const cards = () => Array.from(grid.children);
    const ids = () => cards().map(c => Number(c.dataset.id));

    let savedIds = ids();
    let selected = []; // dokunma sırasıyla kartlar
    let saving = false;
    let draggedAt = 0;

    function setStatus(text, css) {
        statusEl.textContent = text;
        statusEl.className = "small me-auto " + (css || "text-muted");
    }

    function renderSelection() {
        cards().forEach(card => {
            const i = selected.indexOf(card);
            const pick = card.querySelector(".sort-card-pick");
            card.classList.toggle("is-selected", i >= 0);
            card.setAttribute("aria-selected", i >= 0 ? "true" : "false");
            pick.classList.toggle("d-none", i < 0);
            // Tek seçimde onay işareti, çoklu seçimde dokunma sırası
            pick.textContent = i < 0 ? "" : selected.length === 1 ? "✓" : i + 1;
        });
        actions.classList.toggle("d-none", selected.length === 0);
        countEl.textContent = selected.length;
    }

    function renderOrder() {
        const now = ids();
        cards().forEach((card, i) => { card.querySelector(".sort-card-no").textContent = i + 1; });
        dirty = now.some((id, i) => id !== savedIds[i]);
        saveBtn.disabled = !dirty || saving;
        resetBtn.disabled = !dirty || saving;
        if (!saving) setStatus(dirty ? config.texts.dirty : "", dirty ? "text-danger" : "");
    }

    function setOrder(list) {
        // Sadece yeri değişen kartlara dokun: odak ve kaydırma korunur
        list.forEach((card, i) => {
            if (grid.children[i] !== card) grid.insertBefore(card, grid.children[i] || null);
        });
        renderOrder();
    }

    function toggle(card) {
        selected = selected.includes(card) ? selected.filter(c => c !== card) : [...selected, card];
        renderSelection();
    }

    function clearSelection() {
        selected = [];
        renderSelection();
    }

    // Seçilenleri, dokunma sırasıyla, verilen sıra numarasından başlatır
    function moveTo(position) {
        const moved = selected;
        const rest = cards().filter(c => !moved.includes(c));
        const at = Math.min(Math.max(position - 1, 0), rest.length);
        setOrder([...rest.slice(0, at), ...moved, ...rest.slice(at)]);
        clearSelection();
        flash(moved);
    }

    // Seçilenleri bir adım kaydırır; seçim kalır ki art arda basılabilsin
    function step(direction) {
        const list = cards();
        if (direction > 0) list.reverse();
        for (let i = 1; i < list.length; i++) {
            if (selected.includes(list[i]) && !selected.includes(list[i - 1]))
                [list[i - 1], list[i]] = [list[i], list[i - 1]];
        }
        if (direction > 0) list.reverse();
        setOrder(list);
        const inOrder = list.filter(c => selected.includes(c));
        inOrder[direction < 0 ? 0 : inOrder.length - 1].scrollIntoView({ block: "nearest", behavior: "smooth" });
    }

    function flash(moved) {
        moved[0].scrollIntoView({ block: "nearest", behavior: "smooth" });
        moved.forEach(c => {
            c.classList.add("product-row-highlight");
            setTimeout(() => c.classList.remove("product-row-highlight"), 2500);
        });
    }

    grid.addEventListener("click", e => {
        const card = e.target.closest(".sort-card");
        if (!card || saving || Date.now() - draggedAt < 300) return; // bırakma sonrası gelen tıklama
        toggle(card);
    });

    grid.addEventListener("keydown", e => {
        if (e.key !== "Enter" && e.key !== " ") return;
        const card = e.target.closest(".sort-card");
        if (!card || saving) return;
        e.preventDefault();
        toggle(card);
    });

    document.getElementById("sortBar").addEventListener("click", e => {
        const btn = e.target.closest("[data-sort-move]");
        if (!btn || saving || !selected.length) return;
        switch (btn.dataset.sortMove) {
            case "first": moveTo(1); break;
            case "last": moveTo(Infinity); break;
            case "prev": step(-1); break;
            case "next": step(1); break;
        }
    });

    positionForm.addEventListener("submit", e => {
        e.preventDefault();
        const position = parseInt(positionInput.value, 10);
        if (saving || !selected.length || !(position >= 1)) return;
        positionInput.value = "";
        positionInput.blur(); // telefonda klavye kapansın
        moveTo(position);
    });

    document.getElementById("btnSortClear").addEventListener("click", clearSelection);

    resetBtn.addEventListener("click", () => {
        const byId = new Map(cards().map(c => [Number(c.dataset.id), c]));
        clearSelection();
        setOrder(savedIds.map(id => byId.get(id)));
    });

    let sortable = null;
    if (window.Sortable) {
        sortable = new Sortable(grid, {
            animation: 150,
            ghostClass: "is-ghost",
            forceFallback: true,       // her tarayıcıda aynı davranış + kenarda otomatik kaydırma
            fallbackTolerance: 5,      // küçük fare oynaması tıklamayı bozmasın
            delay: 250,                // dokunmatikte: kısa dokunuş seçer, kaydırma kaydırır, basılı tutmak sürükler
            delayOnTouchOnly: true,
            touchStartThreshold: 8,
            scrollSensitivity: 90,
            scrollSpeed: 14,
            onEnd: e => {
                if (e.oldIndex !== e.newIndex) draggedAt = Date.now();
                renderOrder();
            }
        });
    }

    saveBtn.addEventListener("click", async () => {
        if (saving || !dirty) return;
        const productIds = ids();

        saving = true;
        saveBtn.disabled = resetBtn.disabled = true;
        sortable?.option("disabled", true);
        setStatus(config.texts.saving);

        let error = null;
        try {
            const response = await fetch(config.saveUrl, {
                method: "POST",
                credentials: "same-origin",
                headers: { "Content-Type": "application/json", "RequestVerificationToken": config.token },
                body: JSON.stringify({ categoryId: config.categoryId, productIds })
            });
            // Oturum bitince sunucu giriş sayfasına yönlendirir (200 HTML)
            if (response.redirected) error = config.texts.expired;
            else if (!response.ok) error = config.texts.failed;
        } catch {
            error = config.texts.failed;
        }

        saving = false;
        sortable?.option("disabled", false);
        if (!error) {
            savedIds = productIds;
            clearSelection();
        }
        renderOrder();
        setStatus(error || "✓ " + config.texts.saved, error ? "text-danger" : "text-success");
    });

    window.addEventListener("beforeunload", e => {
        if (dirty) e.preventDefault();
    });

    renderOrder();
})();
