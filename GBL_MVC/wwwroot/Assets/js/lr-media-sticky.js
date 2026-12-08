/* Adds .ld-split--media-sticky when .lr-copy is more than 20% taller than .lr-media. */
document.addEventListener("DOMContentLoaded", function () {
  var stickyQuery = window.matchMedia("(min-width: 992px)");

  function syncStickyMedia() {
    document.querySelectorAll(".ld-split").forEach(function (split) {
      var media = split.querySelector(".lr-media");
      var copy = split.querySelector(".lr-copy");
      if (!media || !copy || !stickyQuery.matches) {
        split.classList.remove("ld-split--media-sticky");
        return;
      }
      var mediaHeight = media.getBoundingClientRect().height;
      var copyHeight = copy.getBoundingClientRect().height;
      split.classList.toggle("ld-split--media-sticky", mediaHeight > 0 && copyHeight > mediaHeight * 1.2);
    });
  }

  syncStickyMedia();
  window.addEventListener("load", syncStickyMedia);
  window.addEventListener("resize", syncStickyMedia);
  stickyQuery.addEventListener("change", syncStickyMedia);
  if (window.ResizeObserver) {
    document.querySelectorAll(".ld-split .lr-copy, .ld-split .lr-media").forEach(function (el) {
      new ResizeObserver(syncStickyMedia).observe(el);
    });
  }
});
