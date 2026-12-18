/* ---------------------------------------
   CARD_RISE — smooth travel on scroll
   Cards in a .card-list-items group share
   one scrub, with a delay between each.

   Scroll down: cards rise in.
   Scroll back: cards travel back down
   with the scroll (previous behaviour).

   Iframe cards (.latest-li-card) use a
   lighter Y so embeds stay stable.

   Story cards use stories-card-animation.js

   Load More / AJAX: call window.gblAnimateCardRise(cards)

   Optional per-list overrides:
   data-card-start / data-card-end on .card-list-items

   data-card-rows: same rise as the CSR approach cards
   ("Our approach to CSR is rooted in three beliefs").
   The whole card fades and rises, staggered across the grid.
--------------------------------------- */
(function () {
  const CARD_RISE = {
    y: 140,
    yIframe: 72,
    duration: 0.85,
    stagger: 0.1,
    scrub: 0.715,
    listStart: 'top 90%',
    listEnd: 'top 52.6%',
    soloStart: 'top 92%',
    soloEnd: 'top 76.6%',
  };

  function isStoryCard(el) {
    return el.classList.contains('story-card') || !!el.closest('.stories-grid');
  }

  function isIframeCard(el) {
    return el.classList.contains('latest-li-card') || !!el.querySelector('iframe');
  }

  function isPdfGrid(list) {
    return !!(list && (
      list.classList.contains('cg-docs__grid') ||
      list.classList.contains('cg-committees')
    ));
  }

  /*
   * Investor PDF grids: each row of 3 is its own scroll scrub, so it rises
   * on the way down and travels back on the way up. The li is the card box
   * that rises, not the title inside it.
   */
  var PDF_RISE = {
    y: 40,
    duration: 0.85,
    stagger: 0.1,
    rowDelay: 0.12,
    scrub: 0.65,
    start: 'top 100%',
    end: 'top 88%',
  };

  function pdfTargets(row) {
    return row.filter(function (li) { return li; });
  }

  function visiblePdfCards(list) {
    return Array.prototype.slice.call(list.children).filter(function (el) {
      return el.nodeType === 1 && el.classList.contains('card-rise') && !el.hidden;
    });
  }

  function gridColumns(list) {
    if (list && (list.classList.contains('cg-docs__grid') || list.classList.contains('cg-committees'))) {
      if (window.matchMedia('(max-width: 640px)').matches) return 1;
      if (window.matchMedia('(max-width: 900px)').matches) return 2;
      return 3;
    }
    if (window.matchMedia('(max-width: 640px)').matches) return 1;
    if (window.matchMedia('(max-width: 1100px)').matches) return 2;
    return 3;
  }

  var dynamicRiseId = 0;

  function isRowInView(el) {
    var rect = el.getBoundingClientRect();
    var vh = window.innerHeight || document.documentElement.clientHeight;
    return rect.top < vh * 0.9 && rect.bottom > vh * 0.08;
  }

  function isLinkNode(el) {
    return !!(el && el.matches && el.matches('a, button, .site-btn'));
  }

  /* Rise the card, not the link, so the link stays put and can be used
     while the rest of the card is still moving. */
  function motionNodes(card) {
    var nodes = [];
    function walk(el) {
      Array.from(el.children).forEach(function (child) {
        if (isLinkNode(child)) {
          Array.from(child.children).forEach(function (inner) {
            if (!isLinkNode(inner)) nodes.push(inner);
          });
          return;
        }
        if (child.querySelector && child.querySelector('a, button, .site-btn')) {
          walk(child);
          return;
        }
        nodes.push(child);
      });
    }
    walk(card);
    return nodes.length ? nodes : [card];
  }

  function releaseLinks(card) {
    var links = [];
    if (isLinkNode(card)) links.push(card);
    if (card.querySelectorAll) {
      card.querySelectorAll('a, button, .site-btn').forEach(function (el) {
        links.push(el);
      });
    }
    links.forEach(function (el) {
      el.style.visibility = 'visible';
      el.style.opacity = '1';
      el.style.pointerEvents = 'auto';
    });
  }

  function motionList(list) {
    var nodes = [];
    list.forEach(function (el) {
      motionNodes(el).forEach(function (node) { nodes.push(node); });
    });
    return nodes;
  }

  function syncScrollLayout() {
    if (window.lenis && typeof window.lenis.resize === 'function') {
      try {
        window.lenis.resize();
      } catch (err) {}
    }
    if (typeof ScrollTrigger !== 'undefined') {
      ScrollTrigger.refresh();
    }
  }

  function addRiseTweens(tl, row, immediateRender) {
    row.forEach(function (card, i) {
      var iframe = isIframeCard(card);
      releaseLinks(card);
      tl.fromTo(
        motionNodes(card),
        { y: iframe ? CARD_RISE.yIframe : CARD_RISE.y },
        {
          y: 0,
          duration: CARD_RISE.duration,
          immediateRender: !!immediateRender,
        },
        i * CARD_RISE.stagger
      );
    });
  }

  function listRiseRange(list) {
    return {
      start: (list && list.dataset.cardStart) || CARD_RISE.listStart,
      end: (list && list.dataset.cardEnd) || CARD_RISE.listEnd,
    };
  }

  /**
   * Same scrub as csr-script.js (.csr-approach .csr-grid):
   * the card fades and rises as one piece, staggered left to right.
   */
  function bindCsrApproachRise(list, cards, listIndex, stScroller) {
    var range = listRiseRange(list);
    var tl = gsap.timeline({
      defaults: { force3D: true, ease: 'power2.out' },
      scrollTrigger: {
        id: 'card-rise-row-' + listIndex,
        trigger: list,
        scroller: stScroller,
        start: range.start,
        end: range.end,
        scrub: CARD_RISE.scrub,
        invalidateOnRefresh: true,
      },
    });

    cards.forEach(function (card, i) {
      releaseLinks(card);
      tl.fromTo(
        card,
        { autoAlpha: 0, y: CARD_RISE.y },
        {
          autoAlpha: 1,
          y: 0,
          duration: CARD_RISE.duration,
          immediateRender: true,
        },
        i * CARD_RISE.stagger
      );
      card.dataset.cardRisePlayed = '1';
    });
  }

  /** Scrub rise — reverses on scroll up, plays again on scroll down. */
  function bindScrubRow(row, stScroller, options) {
    options = options || {};
    var list = row[0] && row[0].closest('.card-list-items');
    var range = listRiseRange(list);
    var tl = gsap.timeline({
      defaults: { force3D: true, ease: 'power2.out' },
      scrollTrigger: {
        id: 'card-rise-more-' + dynamicRiseId++,
        trigger: row[0],
        scroller: stScroller,
        start: range.start,
        end: range.end,
        scrub: CARD_RISE.scrub,
        invalidateOnRefresh: true,
      },
    });
    addRiseTweens(tl, row, options.immediateRender !== false);
    if (typeof options.progress === 'number') {
      tl.progress(options.progress);
    }
    return tl;
  }

  /**
   * After an intro, keep cards fully risen until the user scrolls up,
   * then link scrub so up/down animation works without a mid-range jump.
   */
  function armScrubAfterIntro(row, stScroller) {
    var list = row[0] && row[0].closest('.card-list-items');
    var range = listRiseRange(list);
    var rowId = 'card-rise-more-' + dynamicRiseId++;

    var tl = gsap.timeline({
      paused: true,
      defaults: { force3D: true, ease: 'power2.out' },
    });
    addRiseTweens(tl, row, false);
    tl.progress(1);
    gsap.set(row, { autoAlpha: 1, y: 0 });

    var lastProgress = null;
    var linked = false;

    ScrollTrigger.create({
      id: rowId,
      trigger: row[0],
      scroller: stScroller,
      start: range.start,
      end: range.end,
      invalidateOnRefresh: true,
      onUpdate: function (self) {
        if (linked) return;
        tl.progress(1);

        if (lastProgress === null) {
          lastProgress = self.progress;
          return;
        }

        /* User scrolled up — hand control to scrub. */
        if (self.progress < lastProgress - 0.03) {
          linked = true;
          self.kill();
          ScrollTrigger.create({
            id: rowId,
            trigger: row[0],
            scroller: stScroller,
            start: range.start,
            end: range.end,
            scrub: CARD_RISE.scrub,
            animation: tl,
            invalidateOnRefresh: true,
            immediateRender: false,
          });
          return;
        }

        lastProgress = Math.max(lastProgress, self.progress);
      },
      onRefresh: function () {
        if (!linked) tl.progress(1);
      },
    });
  }

  function hideCards(cards) {
    cards.forEach(function (card) {
      var nodes = motionNodes(card);
      gsap.killTweensOf(card);
      gsap.killTweensOf(nodes);
      var iframe = isIframeCard(card);
      gsap.set(nodes, {
        y: iframe ? CARD_RISE.yIframe : CARD_RISE.y,
        force3D: true,
      });
      releaseLinks(card);
    });
  }

  function playIntroThenScrub(row, stScroller) {
    hideCards(row);

    var intro = gsap.timeline({
      defaults: { force3D: true, ease: 'power2.out' },
    });
    row.forEach(function (card, i) {
      releaseLinks(card);
      intro.to(
        motionNodes(card),
        {
          y: 0,
          duration: CARD_RISE.duration,
          overwrite: 'auto',
        },
        i * CARD_RISE.stagger
      );
    });

    intro.eventCallback('onComplete', function () {
      armScrubAfterIntro(row, stScroller);
      syncScrollLayout();
    });
  }

  /**
   * Year filter / full grid replace: one staggered intro for every on-screen
   * card, then arm scrub so scroll up/down reverses without fighting old triggers.
   */
  function playFilterIntroThenScrub(cards, cols, stScroller) {
    var inView = [];
    var below = [];

    for (var r = 0; r < cards.length; r += cols) {
      var row = cards.slice(r, r + cols);
      if (isRowInView(row[0])) inView = inView.concat(row);
      else below = below.concat(row);
    }

    hideCards(cards);

    function armAllScrubs() {
      for (var i = 0; i < inView.length; i += cols) {
        armScrubAfterIntro(inView.slice(i, i + cols), stScroller);
      }
      for (var j = 0; j < below.length; j += cols) {
        bindScrubRow(below.slice(j, j + cols), stScroller);
      }
      syncScrollLayout();
    }

    if (!inView.length) {
      armAllScrubs();
      return;
    }

    var intro = gsap.timeline({
      defaults: { force3D: true, ease: 'power2.out' },
    });

    inView.forEach(function (card, i) {
      releaseLinks(card);
      intro.to(
        motionNodes(card),
        {
          y: 0,
          duration: CARD_RISE.duration,
          overwrite: 'auto',
        },
        /* One-by-one across every on-screen card. */
        i * CARD_RISE.stagger
      );
    });

    intro.eventCallback('onComplete', armAllScrubs);
  }

  function killListRiseTriggers(list) {
    if (!list || typeof ScrollTrigger === 'undefined') return;
    ScrollTrigger.getAll().forEach(function (st) {
      var id = String((st.vars && st.vars.id) || st.id || '');
      var trigger = st.trigger;
      var inList = trigger && (trigger === list || list.contains(trigger));
      if (!inList) return;
      if (trigger === list || id.indexOf('card-rise-') === 0) st.kill(false);
    });
  }

  function clearPdfRow(row) {
    var targets = pdfTargets(row);
    gsap.killTweensOf(targets);
    row.forEach(function (li) {
      gsap.killTweensOf(li);
      gsap.set(li, { clearProps: 'transform,opacity,visibility' });
      li.querySelectorAll('.cg-doc, .cg-doc__title, .cg-doc__icon').forEach(function (el) {
        gsap.killTweensOf(el);
        gsap.set(el, { clearProps: 'transform,opacity,visibility' });
      });
    });
    gsap.set(targets, { clearProps: 'transform,opacity,visibility' });
    return targets;
  }

  function chunkRows(cards, cols) {
    var rows = [];
    for (var r = 0; r < cards.length; r += cols) {
      rows.push(cards.slice(r, r + cols));
    }
    return rows;
  }

  /**
   * One scrubbed timeline per row of 3. The li is the card that rises,
   * so the title and icon stay inside the box.
   * Rows already settled in view play in one after another, then the same
   * scrub stays attached so a later pass from the top plays them again.
   */
  function bindPdfScrubRows(rows, stScroller, playSettledIntro) {
    var created = [];

    rows.forEach(function (row) {
      if (!row.length || !row[0]) return;
      var targets = clearPdfRow(row);
      var tl = gsap.timeline({
        paused: true,
        defaults: { force3D: true, ease: 'power2.out' },
      });

      targets.forEach(function (el, i) {
        releaseLinks(el);
        tl.fromTo(
          el,
          { y: PDF_RISE.y },
          {
            y: 0,
            duration: PDF_RISE.duration,
            immediateRender: false,
          },
          i * PDF_RISE.stagger
        );
      });

      gsap.set(targets, { y: PDF_RISE.y, force3D: true });

      var st = ScrollTrigger.create({
        id: 'card-rise-pdf-' + dynamicRiseId++,
        trigger: row[0],
        scroller: stScroller,
        start: PDF_RISE.start,
        end: PDF_RISE.end,
        scrub: PDF_RISE.scrub,
        animation: tl,
        invalidateOnRefresh: false,
        immediateRender: false,
      });

      created.push({ row: row, targets: targets, tl: tl, st: st });
    });

    if (window.lenis && typeof window.lenis.resize === 'function') {
      try {
        window.lenis.resize();
      } catch (err) {}
    }
    ScrollTrigger.refresh();

    if (!playSettledIntro) return;

    var introIndex = 0;
    created.forEach(function (item) {
      if (!item.st || item.st.progress < 0.92) return;
      if (!isRowInView(item.row[0])) return;

      var delay = introIndex * PDF_RISE.rowDelay;
      introIndex += 1;
      item.st.disable(false);
      item.tl.pause(0);
      item.tl.delay(delay);
      gsap.set(item.targets, { y: PDF_RISE.y, force3D: true });
      item.targets.forEach(releaseLinks);
      item.tl.play(0);
      item.tl.eventCallback('onComplete', function () {
        item.tl.delay(0);
        if (item.st && typeof item.st.enable === 'function') item.st.enable();
      });
    });
  }

  /**
   * Load More / year filter / AJAX cards.
   * options.replace = true for year filter (full grid rebuild).
   */
  window.gblAnimateCardRise = function (nodes, options) {
    options = options || {};
    var cards = Array.prototype.slice.call(nodes || []).filter(function (el) {
      return el && el.nodeType === 1 && !isStoryCard(el);
    });
    if (!cards.length) return;

    if (typeof gsap === 'undefined') {
      cards.forEach(function (card) {
        card.style.opacity = '1';
        card.style.transform = 'none';
        card.style.visibility = 'visible';
      });
      return;
    }

    if (window.matchMedia('(prefers-reduced-motion: reduce)').matches) {
      gsap.set(cards, { clearProps: 'transform,opacity,visibility' });
      return;
    }

    gsap.registerPlugin(ScrollTrigger);

    var list = cards[0].closest('.card-list-items') || cards[0].parentElement;
    var cols = gridColumns(list);
    var isMobile = window.matchMedia('(max-width: 992px)').matches;
    var stScroller = isMobile ? window : document.documentElement;

    var visibleInList = list
      ? Array.prototype.slice.call(list.querySelectorAll('.card-rise')).filter(function (el) {
          return !el.hidden && !isStoryCard(el);
        })
      : cards;
    var replacingAll =
      !!options.replace ||
      (visibleInList.length > 0 &&
        visibleInList.every(function (el) {
          return cards.indexOf(el) !== -1;
        }));

    if (replacingAll) {
      killListRiseTriggers(list);
    }

    function bindRows() {
      if (isPdfGrid(list)) {
        var colsNow = gridColumns(list);
        if (replacingAll) killListRiseTriggers(list);
        /* Appended rows stay on the scroll: one row rises on the way down
           and travels back down on the way up. No one-shot intro. */
        bindPdfScrubRows(
          chunkRows(replacingAll ? visiblePdfCards(list) : cards, colsNow),
          stScroller,
          !!replacingAll
        );
        return;
      }

      syncScrollLayout();

      if (replacingAll) {
        playFilterIntroThenScrub(cards, cols, stScroller);
        return;
      }

      for (var r = 0; r < cards.length; r += cols) {
        (function (row) {
          hideCards(row);
          if (isRowInView(row[0])) {
            playIntroThenScrub(row, stScroller);
          } else {
            bindScrubRow(row, stScroller);
          }
        })(cards.slice(r, r + cols));
      }

      requestAnimationFrame(syncScrollLayout);
    }

    requestAnimationFrame(function () {
      requestAnimationFrame(bindRows);
    });
  };

  document.addEventListener('DOMContentLoaded', function () {
    if (typeof gsap === 'undefined' || typeof ScrollTrigger === 'undefined') return;

    const reduceMotion = window.matchMedia('(prefers-reduced-motion: reduce)').matches;
    if (reduceMotion) return;

    gsap.registerPlugin(ScrollTrigger);

    const isMobile = window.matchMedia('(max-width: 992px)').matches;
    const stScroller = isMobile ? window : document.documentElement;

    /** Direct .card-rise children of one list (not nested lists, not stories). */
    function listCards(list) {
      return Array.from(list.querySelectorAll('.card-rise')).filter(function (el) {
        if (isStoryCard(el)) return false;
        if (el.hidden) return false;
        return el.closest('.card-list-items') === list;
      });
    }

    /** Grouped lists: one scrubbed timeline, stagger between cards in the row. */
    document.querySelectorAll('.card-list-items').forEach(function (list, listIndex) {
      /* Awards and certifications already reveal themselves, and their
         tracks scroll sideways. A vertical rise clips those cards on mobile. */
      if (list.classList.contains('awards-track') || list.classList.contains('certs-grid')) return;

      const cards = listCards(list);
      if (!cards.length) return;

      if (isPdfGrid(list)) {
        bindPdfScrubRows(chunkRows(cards, gridColumns(list)), stScroller, true);
        cards.forEach(function (card) {
          card.dataset.cardRisePlayed = '1';
        });
        return;
      }

      if (list.hasAttribute('data-card-rows')) {
        bindCsrApproachRise(list, cards, listIndex, stScroller);
        return;
      }

      const tl = gsap.timeline({
        defaults: { force3D: true, ease: 'power2.out' },
        scrollTrigger: {
          id: 'card-rise-list-' + listIndex,
          trigger: list,
          scroller: stScroller,
          /* Optional per-list override, e.g. data-card-end="top 75%" for a list
             that sits low in its section and would otherwise stop part-way. */
          start: list.dataset.cardStart || CARD_RISE.listStart,
          end: list.dataset.cardEnd || CARD_RISE.listEnd,
          scrub: CARD_RISE.scrub,
          invalidateOnRefresh: true,
        },
      });

      cards.forEach(function (card, i) {
        const iframe = isIframeCard(card);
        releaseLinks(card);
        tl.fromTo(
          motionNodes(card),
          { y: iframe ? CARD_RISE.yIframe : CARD_RISE.y },
          {
            y: 0,
            duration: CARD_RISE.duration,
            immediateRender: true,
          },
          i * CARD_RISE.stagger
        );
        card.dataset.cardRisePlayed = '1';
      });
    });

    /** Standalone .card-rise cards (not inside a .card-list-items group). */
    Array.from(document.querySelectorAll('.card-rise')).forEach(function (card, i) {
      if (isStoryCard(card)) return;
      if (card.closest('.card-list-items')) return;

      releaseLinks(card);
      gsap.fromTo(
        motionNodes(card),
        { y: CARD_RISE.y },
        {
          y: 0,
          ease: 'power2.out',
          force3D: true,
          immediateRender: true,
          scrollTrigger: {
            id: 'card-rise-solo-' + i,
            trigger: card,
            scroller: stScroller,
            start: CARD_RISE.soloStart,
            end: CARD_RISE.soloEnd,
            scrub: CARD_RISE.scrub,
            invalidateOnRefresh: true,
          },
        }
      );
      card.dataset.cardRisePlayed = '1';
    });

    /** Recalc start/end after layout, fonts, or iframe height change. */
    function refreshTriggers() {
      ScrollTrigger.refresh();
    }

    requestAnimationFrame(refreshTriggers);
    window.addEventListener('load', refreshTriggers);
    window.setTimeout(refreshTriggers, 400);
    window.setTimeout(refreshTriggers, 1200);

    document.querySelectorAll('.latest-li-card iframe').forEach(function (frame) {
      frame.addEventListener('load', refreshTriggers);
    });
  });
})();
