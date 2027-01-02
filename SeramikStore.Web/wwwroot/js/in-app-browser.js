// Instagram linkleri kendi iç tarayıcısında açar; site bunu engelleyemez.
// Orada müşteriye sayfayı Chrome'da (Android) / Safari'de (iPhone) açma düğmesi gösterilir.
(function () {
    const banner = document.getElementById("inAppBrowserBanner");
    const ua = navigator.userAgent;
    if (!banner || !/Instagram/i.test(ua)) return;

    const platform = /Android/i.test(ua) ? "android" : /iPhone|iPad|iPod/i.test(ua) ? "ios" : null;
    if (!platform) return;

    const CLOSED_KEY = "inAppBrowserBannerClosed";
    try { if (sessionStorage.getItem(CLOSED_KEY)) return; } catch { /* depolama kapalı olabilir */ }

    const page = location.host + location.pathname + location.search;
    const open = document.getElementById("inAppBrowserOpen");
    open.href = platform === "android"
        ? "intent://" + page + "#Intent;scheme=https;package=com.android.chrome;end"
        : "x-safari-https://" + page;

    open.addEventListener("click", () => {
        // Tarayıcı açıldıysa bu sayfa arka plana geçer; geçmediyse elle açma yolunu göster
        setTimeout(() => {
            if (!document.hidden) document.getElementById("inAppBrowserHint").classList.remove("d-none");
        }, 1500);
    });

    document.getElementById("inAppBrowserClose").addEventListener("click", () => {
        banner.classList.add("d-none");
        try { sessionStorage.setItem(CLOSED_KEY, "1"); } catch { /* yalnızca bu sayfada kapanır */ }
    });

    banner.querySelector(`[data-platform="${platform}"]`).classList.remove("d-none");
    banner.classList.remove("d-none");
})();
