/**
 * Our Mission background — lighter parallax than the site-wide one, whose
 * travel would crop the landscape at the bottom of this image.
 */
document.addEventListener("DOMContentLoaded", function () {
  var section = document.querySelector(".our-mission");
  var img = section && section.querySelector(".our-mission__img");
  if (!img) return;
  if (window.matchMedia("(prefers-reduced-motion: reduce)").matches) return;
  if (typeof gsap === "undefined" || typeof ScrollTrigger === "undefined") return;

  gsap.registerPlugin(ScrollTrigger);

  gsap.fromTo(
    img,
    { yPercent: -3 },
    {
      yPercent: 3,
      ease: "none",
      force3D: true,
      scrollTrigger: {
        trigger: section,
        scroller: window.matchMedia("(max-width: 992px)").matches ? window : document.documentElement,
        start: "top bottom",
        end: "bottom top",
        scrub: 0.8,
        invalidateOnRefresh: true,
      },
    }
  );
});
