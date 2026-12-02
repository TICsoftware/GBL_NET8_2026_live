document.addEventListener("DOMContentLoaded", function () {
  var grid = document.querySelector(".product-filter-grid");
  if (!grid) return;

  window.bindProductCardHover = function () {};
});

document.addEventListener("DOMContentLoaded", function () {
  /* Same travel-on-scroll as industries-script.js desktop CARD_RISE. */
  var CARD_RISE = {
    y: 140,
    duration: 0.85,
    stagger: 0.1,
    scrub: 0.4,
    listStart: "top 90%",
    listEnd: "top 68%"
  };

  var grid = document.querySelector(".product-filter-grid");
  if (!grid) return;
  if (typeof gsap === "undefined" || typeof ScrollTrigger === "undefined") {
    // Hover still works; expose a no-op refresh that only binds hover.
    window.refreshProductCardAnimation = function () {
      if (typeof window.bindProductCardHover === "function") {
        window.bindProductCardHover();
      }
    };
    return;
  }
  if (window.matchMedia("(prefers-reduced-motion: reduce)").matches) {
    window.refreshProductCardAnimation = function () {
      if (typeof window.bindProductCardHover === "function") {
        window.bindProductCardHover();
      }
    };
    return;
  }

  gsap.registerPlugin(ScrollTrigger);

  var useNativeScroll = window.matchMedia("(max-width: 992px)").matches;
  var stScroller = useNativeScroll ? window : document.documentElement;
  var triggerPrefix = "product-card-";

  function allCards() {
    return Array.from(grid.querySelectorAll(".product-card"));
  }

  function visibleCards() {
    return allCards().filter(function (card) {
      return !card.hidden;
    });
  }

  function killCardTriggers() {
    ScrollTrigger.getAll().forEach(function (st) {
      var id = (st.vars && st.vars.id) || st.id || "";
      if (String(id).indexOf(triggerPrefix) === 0) st.kill();
    });
  }

  function columns() {
    if (window.matchMedia("(max-width: 767px)").matches) return 1;
    if (window.matchMedia("(max-width: 1279px)").matches) return 2;
    return 3;
  }

  function cardParts(card) {
    var parts = Array.from(card.children);
    return parts.length ? parts : [card];
  }

  function releaseCardLink(card) {
    card.style.visibility = "visible";
    card.style.opacity = "1";
    card.style.pointerEvents = "auto";
  }

  function setup(cards) {
    killCardTriggers();
    if (!cards.length) return;

    var cols = columns();
    for (var r = 0; r < cards.length; r += cols) {
      var row = cards.slice(r, r + cols);
      var rowIndex = r / cols;
      var tl = gsap.timeline({
        defaults: { force3D: true, ease: "power2.out" },
        scrollTrigger: {
          id: triggerPrefix + "rise-row-" + rowIndex,
          trigger: row[0],
          scroller: stScroller,
          start: CARD_RISE.listStart,
          end: CARD_RISE.listEnd,
          scrub: CARD_RISE.scrub,
          invalidateOnRefresh: true
        }
      });

      row.forEach(function (card, i) {
        releaseCardLink(card);
        tl.fromTo(
          cardParts(card),
          { y: CARD_RISE.y },
          {
            y: 0,
            duration: CARD_RISE.duration,
            immediateRender: true
          },
          i * CARD_RISE.stagger
        );
      });
    }
  }

  function refreshTriggers() {
    ScrollTrigger.refresh();
  }

  function rebuild() {
    if (typeof window.bindProductCardHover === "function") {
      window.bindProductCardHover();
    }
    allCards().forEach(function (card) {
      gsap.set(card, { clearProps: "transform,opacity,visibility" });
    });
    setup(visibleCards());
    requestAnimationFrame(refreshTriggers);
  }

  window.refreshProductCardAnimation = rebuild;

  setup(visibleCards());
  requestAnimationFrame(refreshTriggers);
  window.addEventListener("load", refreshTriggers);
  window.setTimeout(refreshTriggers, 400);

  (function suppressHoverWhileScrolling() {
    var velocityMin = 0.2;
    var wheelIdleMs = 80;
    var timer = null;
    var lenisBound = false;

    function setScrolling(on) {
      grid.classList.toggle("is-scrolling", !!on);
    }

    function onLenisScroll(e) {
      var velocity = Math.abs((e && e.velocity) || 0);
      if (velocity > velocityMin) {
        if (timer) {
          window.clearTimeout(timer);
          timer = null;
        }
        setScrolling(true);
        return;
      }
      setScrolling(false);
    }

    function onWheel() {
      setScrolling(true);
      if (timer) window.clearTimeout(timer);
      timer = window.setTimeout(function () {
        if (!window.lenis || Math.abs(window.lenis.velocity || 0) <= velocityMin) {
          setScrolling(false);
        }
        timer = null;
      }, wheelIdleMs);
    }

    function bindLenis() {
      if (lenisBound || !window.lenis || typeof window.lenis.on !== "function") return;
      window.lenis.on("scroll", onLenisScroll);
      lenisBound = true;
    }

    bindLenis();
    if (!lenisBound) {
      window.setTimeout(bindLenis, 0);
      window.setTimeout(bindLenis, 100);
    }

    window.addEventListener("wheel", onWheel, { passive: true });
    window.addEventListener(
      "scroll",
      function () {
        if (lenisBound) return;
        setScrolling(true);
        if (timer) window.clearTimeout(timer);
        timer = window.setTimeout(function () {
          setScrolling(false);
          timer = null;
        }, wheelIdleMs);
      },
      { passive: true }
    );
  })();
});
