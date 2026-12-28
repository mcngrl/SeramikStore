// Please see documentation at https://learn.microsoft.com/aspnet/core/client-side/bundling-and-minification
// for details on configuring this project to bundle and minify static web assets.

// Write your JavaScript code.

// Home page banners: only the first one loads immediately; fetch the rest once the page has loaded
// so the carousel never slides to a blank image.
window.addEventListener('load', function () {
    document.querySelectorAll('.home-carousel img[loading="lazy"]').forEach(function (img) {
        img.loading = 'eager';
    });
});

// Home page banner videos: only the visible slide's video is downloaded and played.
// The photo stays when the visitor saves data, prefers reduced motion, or the video cannot play.
window.addEventListener('load', function () {
    const carousel = document.querySelector('.home-carousel');
    if (!carousel || !carousel.querySelector('.carousel-video')) return;

    if (window.matchMedia('(prefers-reduced-motion: reduce)').matches) return;
    if (navigator.connection && navigator.connection.saveData) return;

    let pausedByVisitor = false;
    let onScreen = true;

    function update() {
        carousel.querySelectorAll('.carousel-item').forEach(function (slide) {
            const video = slide.querySelector('.carousel-video');
            if (!video) return;

            const shouldPlay = slide.classList.contains('active') && onScreen && !pausedByVisitor;
            if (!shouldPlay) {
                video.pause();
                return;
            }
            if (!video.src) video.src = video.dataset.src;
            video.play().catch(function () { /* blocked or interrupted: the photo stays */ });
        });
    }

    carousel.querySelectorAll('.carousel-item').forEach(function (slide) {
        const video = slide.querySelector('.carousel-video');
        const toggle = slide.querySelector('.carousel-video-toggle');
        if (!video || !toggle) return;

        function showState(playing) {
            toggle.firstElementChild.className = playing ? 'bi bi-pause-fill' : 'bi bi-play-fill';
            toggle.setAttribute('aria-label', playing ? toggle.dataset.labelPause : toggle.dataset.labelPlay);
        }

        video.muted = true; // the attribute alone is not enough for autoplay in every browser
        video.addEventListener('playing', function () {
            video.classList.add('is-playing');
            toggle.classList.remove('d-none');
            showState(true);
        });
        video.addEventListener('pause', function () { showState(false); });
        toggle.addEventListener('click', function () {
            pausedByVisitor = !video.paused;
            update();
        });
    });

    carousel.addEventListener('slid.bs.carousel', update);

    if ('IntersectionObserver' in window) {
        new IntersectionObserver(function (entries) {
            onScreen = entries[entries.length - 1].isIntersecting;
            update();
        }).observe(carousel);
    }
    update();
});
