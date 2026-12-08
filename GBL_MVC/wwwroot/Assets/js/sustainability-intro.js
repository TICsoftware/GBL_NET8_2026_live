/**
 * Sustainability page-intro — landscape mantra panel
 * Background travels with scroll; quote rises in; body copy fills.
 */
document.addEventListener("DOMContentLoaded", function () {
  var section = document.querySelector(".page-intro-outer--mantra");
  if (!section) return;

  var img = section.querySelector(".page-intro-mantra__img");
  var quote = section.querySelector(".page-intro-mantra__quote");
  var title = section.querySelector(".page-intro-mantra__sanskrit");
  var copy = section.querySelector(".page-intro-mantra__copy");
  var reduceMotion = window.matchMedia("(prefers-reduced-motion: reduce)").matches;
  var isMobile = window.matchMedia("(max-width: 992px)").matches;
  var stScroller = isMobile ? window : document.documentElement;
  var COPY_FROM = "#B2B2B2";
  var COPY_TO = "#282B31";
  var TITLE_FROM = "#efefef";
  var TITLE_TO = "#212121";

  function wrapWords(el) {
    if (!el || el.dataset.introFill === "ready") return;
    var walker = document.createTreeWalker(el, NodeFilter.SHOW_TEXT, null);
    var nodes = [];
    while (walker.nextNode()) nodes.push(walker.currentNode);
    nodes.forEach(function (node) {
      var text = node.nodeValue;
      if (!text || !text.trim()) return;
      var frag = document.createDocumentFragment();
      text.split(/(\s+)/).forEach(function (part) {
        if (!part) return;
        if (/^\s+$/.test(part)) {
          frag.appendChild(document.createTextNode(part));
          return;
        }
        var span = document.createElement("span");
        span.className = "page-intro-fill-word";
        span.textContent = part;
        frag.appendChild(span);
      });
      node.parentNode.replaceChild(frag, node);
    });
    el.dataset.introFill = "ready";
  }

  if (typeof gsap === "undefined" || typeof ScrollTrigger === "undefined" || reduceMotion) {
    if (title) wrapWords(title);
    if (copy) wrapWords(copy);
    return;
  }

  gsap.registerPlugin(ScrollTrigger);

  if (img) {
    gsap.fromTo(
      img,
      { yPercent: -10 },
      {
        yPercent: 10,
        ease: "none",
        force3D: true,
        scrollTrigger: {
          trigger: section,
          scroller: stScroller,
          start: "top bottom",
          end: "bottom top",
          scrub: 1.2,
          invalidateOnRefresh: true,
        },
      }
    );
  }

  if (quote) {
    gsap.fromTo(
      quote,
      { y: 48, autoAlpha: 0.35 },
      {
        y: 0,
        autoAlpha: 1,
        ease: "none",
        force3D: true,
        scrollTrigger: {
          trigger: quote,
          scroller: stScroller,
          start: "top 88%",
          end: "top 52%",
          scrub: 1.25,
          invalidateOnRefresh: true,
        },
      }
    );
  }

  if (title) {
    wrapWords(title);
    var titleWords = title.querySelectorAll(".page-intro-fill-word");
    if (titleWords.length) {
      gsap.set(titleWords, { color: TITLE_FROM });
      gsap.to(titleWords, {
        color: TITLE_TO,
        stagger: 0.06,
        ease: "none",
        immediateRender: false,
        overwrite: "auto",
        scrollTrigger: {
          trigger: quote || title,
          scroller: stScroller,
          start: "top 82%",
          end: "bottom 48%",
          scrub: 1.15,
          invalidateOnRefresh: true,
        },
      });
    }
  }

  if (copy) {
    wrapWords(copy);
    var words = copy.querySelectorAll(".page-intro-fill-word");
    if (words.length) {
      gsap.set(words, { color: COPY_FROM });
      gsap.to(words, {
        color: COPY_TO,
        stagger: 0.06,
        ease: "none",
        immediateRender: false,
        overwrite: "auto",
        scrollTrigger: {
          trigger: copy,
          scroller: stScroller,
          start: "top 82%",
          end: "bottom 48%",
          scrub: 1.15,
          invalidateOnRefresh: true,
        },
      });
    }
  }
});
document.addEventListener("DOMContentLoaded", function () {
  var titles = document.querySelectorAll(".page-intro-inner .page-intro-mantra__sanskrit");
  if (!titles.length) return;
  if (window.matchMedia("(prefers-reduced-motion: reduce)").matches) return;
  if (typeof gsap === "undefined" || typeof ScrollTrigger === "undefined") return;

  var stScroller = window.matchMedia("(max-width: 992px)").matches
    ? window
    : document.documentElement;

  gsap.registerPlugin(ScrollTrigger);

  titles.forEach(function (title) {
    if (title.dataset.introFill === "ready") return;
    var walker = document.createTreeWalker(title, NodeFilter.SHOW_TEXT, null);
    var nodes = [];
    while (walker.nextNode()) nodes.push(walker.currentNode);
    nodes.forEach(function (node) {
      var text = node.nodeValue;
      if (!text || !text.trim()) return;
      var frag = document.createDocumentFragment();
      text.split(/(\s+)/).forEach(function (part) {
        if (!part) return;
        if (/^\s+$/.test(part)) {
          frag.appendChild(document.createTextNode(part));
          return;
        }
        var span = document.createElement("span");
        span.className = "page-intro-fill-word";
        span.textContent = part;
        frag.appendChild(span);
      });
      node.parentNode.replaceChild(frag, node);
    });
    title.dataset.introFill = "ready";

    var words = title.querySelectorAll(".page-intro-fill-word");
    if (!words.length) return;
    var trigger = title.closest(".page-intro-inner") || title;
    gsap.set(words, { color: "#efefef" });
    gsap.to(words, {
      color: "#212121",
      stagger: 0.06,
      ease: "none",
      immediateRender: false,
      overwrite: "auto",
      scrollTrigger: {
        trigger: trigger,
        scroller: stScroller,
        start: "top 82%",
        end: "bottom 48%",
        scrub: 1.15,
        invalidateOnRefresh: true,
      },
    });
  });
});
document.addEventListener("DOMContentLoaded", function () {
  var grids = Array.prototype.slice.call(
    document.querySelectorAll(".turningCommitment-cards-outer, .carbonCircularity-cards")
  );
  if (!grids.length) return;
  if (typeof Swiper === "undefined") return;

  var path = (location.pathname || "").replace(/\/+$/, "").toLowerCase();
  var isCsrInside = /^\/csr\/.+/.test(path);
  /* CSR inside pages match Our Focus Areas. Other pages keep their own timing. */
  var CARD_RISE = isCsrInside
    ? {
        y: 140,
        duration: 0.85,
        stagger: 0.1,
        scrub: 0.715,
        listStart: "top 90%",
        listEnd: "top 52.6%"
      }
    : {
        y: 140,
        duration: 0.85,
        stagger: 0.1,
        scrub: 0.4,
        listStart: "top 90%",
        listEnd: "top 68%"
      };

  var swipers = [];
  var riseTls = [];
  var sliderOn = null;
  var MOBILE_MAX = 767;

  /* Pages that show these cards stacked on mobile instead of as a slider.
     Add a path here to opt another page out; every other page keeps the slider. */
  var NO_MOBILE_SLIDER_PATHS = [
    "/careers/diversity-and-inclusion",
    "/careers/diversity"
  ];
  var noMobileSlider = NO_MOBILE_SLIDER_PATHS.indexOf(path) !== -1;
  if (noMobileSlider) {
    grids.forEach(function (grid) {
      grid.classList.add("is-stacked-mobile");
      var section = grid.closest("section");
      if (section) section.classList.add("has-stacked-cards");
    });
  }

  function cardsIn(grid) {
    return grid.querySelectorAll(".turningCommitment-card, .carbonCircularity-card");
  }

  function killRises() {
    riseTls.forEach(function (tl) {
      if (tl.scrollTrigger) tl.scrollTrigger.kill();
      tl.kill();
    });
    riseTls = [];
  }

  function playCardRise() {
    if (typeof gsap === "undefined" || typeof ScrollTrigger === "undefined") return;
    if (window.matchMedia("(prefers-reduced-motion: reduce)").matches) return;

    gsap.registerPlugin(ScrollTrigger);
    killRises();

    var stScroller = window.matchMedia("(max-width: 992px)").matches
      ? window
      : document.documentElement;

    grids.forEach(function (grid, index) {
      var cards = cardsIn(grid);
      if (!cards.length) return;
      gsap.set(cards, { clearProps: "transform,opacity,visibility" });

      /* Each group rises only once its own top enters the viewport. */
      var tl = gsap.timeline({
        defaults: { force3D: true, ease: "power2.out" },
        scrollTrigger: {
          id: "turning-commitment-card-rise-" + index,
          trigger: grid,
          scroller: stScroller,
          start: CARD_RISE.listStart,
          end: CARD_RISE.listEnd,
          scrub: CARD_RISE.scrub,
          invalidateOnRefresh: true
        }
      });

      Array.prototype.forEach.call(cards, function (card, i) {
        tl.fromTo(
          card,
          { autoAlpha: 0, y: CARD_RISE.y },
          {
            autoAlpha: 1,
            y: 0,
            duration: CARD_RISE.duration,
            immediateRender: true
          },
          i * CARD_RISE.stagger
        );
      });
      riseTls.push(tl);
    });
  }

  function isMobileView() {
    return window.innerWidth <= MOBILE_MAX;
  }

  function enableSliders() {
    if (noMobileSlider) return;
    grids.forEach(function (grid, index) {
      if (swipers[index]) return;
      var section = grid.closest("section") || grid.parentElement;
      swipers[index] = new Swiper(grid, {
        slidesPerView: 1,
        spaceBetween: 16,
        watchOverflow: true,
        pagination: {
          el: section.querySelector(".turningCommitment-pagination, .carbonCircularity-pagination"),
          clickable: true,
        },
        navigation: {
          nextEl: section.querySelector(".turningCommitment-nav--next, .carbonCircularity-nav--next"),
          prevEl: section.querySelector(".turningCommitment-nav--prev, .carbonCircularity-nav--prev"),
        },
      });
    });
  }

  function disableSliders() {
    swipers.forEach(function (swiper) {
      if (swiper) swiper.destroy(true, true);
    });
    swipers = [];
  }

  function syncMode() {
    var mobile = isMobileView();
    if (mobile === sliderOn) return;
    sliderOn = mobile;
    if (mobile) enableSliders();
    else disableSliders();
    playCardRise();
    if (typeof ScrollTrigger !== "undefined") ScrollTrigger.refresh();
  }

  syncMode();
  window.addEventListener("resize", function () {
    syncMode();
  });
});
