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
