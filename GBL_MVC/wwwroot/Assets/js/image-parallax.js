/* ---------------------------------------
   IMAGE PARALLAX — site-wide
   Markup: <div class="parallax-wrap"><img class="parallax-img" ...></div>
   (see .parallax-wrap / .parallax-img / .bg-parallax-section in common-style.css)
--------------------------------------- */
document.addEventListener('DOMContentLoaded', function () {
  const reduceMotion = window.matchMedia('(prefers-reduced-motion: reduce)').matches;

  if (reduceMotion || typeof gsap === 'undefined' || typeof ScrollTrigger === 'undefined') {
    return;
  }

  gsap.registerPlugin(ScrollTrigger);

  gsap.utils.toArray('.parallax-wrap').forEach(function (wrap) {
    // Enlarge section owns motion on desktop — skip y-parallax there
    if (wrap.classList.contains('enlarge-wrapper')) return;
    if (wrap.closest('.ourPhilosophy')) return;
    if (wrap.closest('.storiesofChange')) return;
    // Former sticky columns: image stays still. Other .parallax-wrap blocks keep moving.
    if (wrap.dataset.parallax === 'off') return;

    const img = wrap.querySelector('.parallax-img');
    if (!img) return;

    var isMobileView = window.matchMedia('(max-width: 992px)').matches;
    var stScroller = isMobileView ? window : document.documentElement;

    // Balanced travel (covers overflow:hidden + height:130% CSS)
    // data-parallax-travel sets a gentler travel for images sized with less extra height
    const travel = parseFloat(wrap.dataset.parallaxTravel) || 12;
    gsap.fromTo(
      img,
      { yPercent: -travel },
      {
        yPercent: travel,
        ease: 'none',
        force3D: true,
        scrollTrigger: {
          trigger: wrap,
          scroller: stScroller,
          start: 'top bottom',
          end: 'bottom top',
          scrub: 0.8,
          invalidateOnRefresh: true,
        },
      }
    );
  });
});
