/**
 * About Us page
 * Card and heading animations come from card-animation.js and title-animation.js.
 * This file adds the soft image parallax and the mobile card sliders.
 */

/* Soft image parallax */
document.addEventListener("DOMContentLoaded", function () {
  if (window.matchMedia("(prefers-reduced-motion: reduce)").matches) return;
  if (typeof gsap === "undefined" || typeof ScrollTrigger === "undefined") return;

  gsap.registerPlugin(ScrollTrigger);

  var stScroller = window.matchMedia("(max-width: 992px)").matches
    ? window
    : document.documentElement;

  document.querySelectorAll(".about-parallax").forEach(function (wrap) {
    var img = wrap.querySelector("img");
    if (!img) return;
    gsap.fromTo(
      img,
      { yPercent: -10 },
      {
        yPercent: 10,
        ease: "none",
        force3D: true,
        scrollTrigger: {
          trigger: wrap,
          scroller: stScroller,
          start: "top bottom",
          end: "bottom top",
          scrub: 0.8,
          invalidateOnRefresh: true,
        },
      }
    );
  });
});

/* Mobile card sliders: same behaviour as the CSR and Sustainability cards */
document.addEventListener("DOMContentLoaded", function () {
  if (typeof Swiper === "undefined") return;

  var mobile = window.matchMedia("(max-width: 767px)");
  var reduceMotion = window.matchMedia("(prefers-reduced-motion: reduce)").matches;
  var swipers = [];

  function sync() {
    if (mobile.matches && !swipers.length) {
      document.querySelectorAll(".about-slider").forEach(function (el) {
        var controls = el.nextElementSibling;
        swipers.push(new Swiper(el, {
          slidesPerView: 1,
          spaceBetween: 16,
          speed: reduceMotion ? 0 : 300,
          watchOverflow: true,
          pagination: {
            el: controls.querySelector(".about-slider__pagination"),
            clickable: true,
          },
          navigation: {
            prevEl: controls.querySelector(".about-slider__nav--prev"),
            nextEl: controls.querySelector(".about-slider__nav--next"),
          },
        }));
      });
    } else if (!mobile.matches && swipers.length) {
      swipers.forEach(function (swiper) { swiper.destroy(true, true); });
      swipers = [];
    } else {
      return;
    }
    if (typeof ScrollTrigger !== "undefined") ScrollTrigger.refresh();
  }

  sync();
  mobile.addEventListener("change", sync);
});
