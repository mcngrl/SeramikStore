// Ürün ve banner formlarındaki video alanı (Views/Shared/_VideoPicker).
//  - Tür, boyut ve süreyi yüklemeden önce denetler; oran uymuyorsa sadece uyarır
//  - Seçilen videoyu gösterir ve istenirse kapak karesini alıp VideoPoster alanına koyar
// Asıl denetim sunucudadır (VideoFileStore); buradaki, boşuna yükleme beklenmesin diye.
(function () {
    const POSTER_MAX_SIDE = 1080;
    const RATIO_TOLERANCE = 0.05;

    document.querySelectorAll(".js-video-picker").forEach(function (root) {
        const input = root.querySelector(".js-video-input");
        const poster = root.querySelector(".js-video-poster");
        const preview = root.querySelector(".js-video-preview");
        const errorBox = root.querySelector(".js-video-error");
        const warningBox = root.querySelector(".js-video-warning");
        const clearButton = root.querySelector(".js-video-clear");
        const messages = JSON.parse(root.dataset.messages);
        const maxBytes = Number(root.dataset.maxBytes);
        const maxSeconds = Number(root.dataset.maxSeconds);
        const idealRatio = Number(root.dataset.ratio);
        const saved = { src: preview.getAttribute("src"), poster: preview.getAttribute("poster") };

        let objectUrl = null;
        let selection = 0; // geç gelen olaylar yeni seçimi etkilemesin

        function show(box, text) {
            box.textContent = text || "";
            box.classList.toggle("d-none", !text);
        }

        function setPreview(src, posterUrl) {
            if (posterUrl) preview.poster = posterUrl; else preview.removeAttribute("poster");
            if (src) preview.src = src; else preview.removeAttribute("src");
            preview.load();
            preview.classList.toggle("d-none", !src);
        }

        // Seçimi bırakır, kayıtlı video varsa ona döner
        function reset(errorText) {
            selection++;
            input.value = "";
            if (poster) poster.value = "";
            setPreview(saved.src, saved.poster);
            if (objectUrl) { URL.revokeObjectURL(objectUrl); objectUrl = null; }
            clearButton.classList.add("d-none");
            show(warningBox, "");
            show(errorBox, errorText);
        }

        function capturePoster(url, current) {
            const video = document.createElement("video");
            video.muted = true;
            video.playsInline = true;
            video.preload = "auto";
            video.addEventListener("loadeddata", function () {
                // İlk kare çoğu zaman siyah ya da bulanık olur
                video.currentTime = Math.min(0.5, video.duration / 2);
            }, { once: true });
            video.addEventListener("seeked", function () {
                const scale = Math.min(1, POSTER_MAX_SIDE / Math.max(video.videoWidth, video.videoHeight));
                const canvas = document.createElement("canvas");
                canvas.width = Math.round(video.videoWidth * scale);
                canvas.height = Math.round(video.videoHeight * scale);
                canvas.getContext("2d").drawImage(video, 0, 0, canvas.width, canvas.height);
                canvas.toBlob(function (blob) {
                    if (!blob || current !== selection) return;
                    const transfer = new DataTransfer();
                    transfer.items.add(new File([blob], "poster.jpg", { type: "image/jpeg" }));
                    poster.files = transfer.files;
                }, "image/jpeg", 0.9);
            }, { once: true });
            video.src = url;
        }

        input.addEventListener("change", function () {
            const file = input.files && input.files[0];
            if (!file) { reset(); return; }
            if (file.type !== "video/mp4" && !/\.mp4$/i.test(file.name)) { reset(messages.type); return; }
            if (file.size > maxBytes) { reset(messages.size); return; }

            const current = ++selection;
            const previousUrl = objectUrl;
            const url = objectUrl = URL.createObjectURL(file);
            if (poster) poster.value = "";
            show(errorBox, "");
            show(warningBox, "");

            const probe = document.createElement("video");
            probe.preload = "metadata";
            probe.muted = true;
            probe.addEventListener("error", function () {
                if (current === selection) reset(messages.unreadable);
            });
            probe.addEventListener("loadedmetadata", function () {
                if (current !== selection) return;
                if (!probe.videoWidth) { reset(messages.unreadable); return; }
                if (probe.duration > maxSeconds + 0.5) { reset(messages.duration); return; }

                const ratio = probe.videoWidth / probe.videoHeight;
                if (Math.abs(ratio / idealRatio - 1) > RATIO_TOLERANCE) show(warningBox, messages.ratio);
                if (poster) capturePoster(url, current);
            });
            probe.src = url;

            setPreview(url, null);
            clearButton.classList.remove("d-none");
            if (previousUrl) URL.revokeObjectURL(previousUrl);
        });

        clearButton.addEventListener("click", function () { reset(); });
    });
})();
