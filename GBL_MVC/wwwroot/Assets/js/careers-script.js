document.addEventListener("DOMContentLoaded", function () {
  initPeopleOfSlider();
  initPeopleModal();

  var el = document.querySelector(".whyJoin-cards-outer");
  if (!el) return;

  function placeFill(card, e) {
    var media = card.querySelector(".whyJoin-card__media");
    var cardRect = card.getBoundingClientRect();
    var mediaRect = media ? media.getBoundingClientRect() : null;
    var top = mediaRect ? Math.max(0, mediaRect.bottom - cardRect.top) : cardRect.height * 0.46;
    var fillW = cardRect.width;
    var fillH = Math.max(0, cardRect.height - top);
    var x = e ? e.clientX - cardRect.left : fillW / 2;
    var y = e ? e.clientY - cardRect.top - top : fillH / 2;
    x = Math.min(Math.max(x, 0), fillW);
    y = Math.min(Math.max(y, 0), fillH);
    var radius = Math.ceil(Math.hypot(Math.max(x, fillW - x), Math.max(y, fillH - y))) + 16;
    card.style.setProperty("--fill-top", top + "px");
    card.style.setProperty("--hx", x + "px");
    card.style.setProperty("--hy", y + "px");
    card.style.setProperty("--hr", radius + "px");
  }

  el.querySelectorAll(".whyJoin-card").forEach(function (card) {
    placeFill(card, null);
    card.addEventListener("mouseenter", function (e) {
      placeFill(card, e);
      card.classList.add("is-filled");
    });
    card.addEventListener("mouseleave", function () {
      card.classList.remove("is-filled");
    });
  });

  window.addEventListener("resize", function () {
    el.querySelectorAll(".whyJoin-card").forEach(function (card) {
      placeFill(card, null);
    });
  });

  if (typeof Swiper === "undefined") return;

  var swiper = null;
  var MOBILE_MAX = 767;

  function isMobileView() {
    return window.innerWidth <= MOBILE_MAX;
  }

  function enableSlider() {
    if (swiper) return;
    swiper = new Swiper(el, {
      slidesPerView: 1,
      spaceBetween: 16,
      watchOverflow: true,
      pagination: {
        el: ".whyJoin-pagination",
        clickable: true,
      },
      navigation: {
        nextEl: ".whyJoin-nav--next",
        prevEl: ".whyJoin-nav--prev",
      },
    });
  }

  function disableSlider() {
    if (!swiper) return;
    swiper.destroy(true, true);
    swiper = null;
  }

  function syncMode() {
    if (isMobileView()) enableSlider();
    else disableSlider();
  }

  syncMode();
  window.addEventListener("resize", function () {
    syncMode();
  });
});

function peopleInset() {
  var vw = document.documentElement.clientWidth;
  if (vw <= 992) return 24;
  return Math.max(24, (vw - Math.min(vw * 0.9, 1680)) / 2);
}

function peopleFixSnaps(sw) {
  if (!sw.slides || !sw.slides.length) return;

  sw.wrapperEl.style.marginLeft = "0px";

  var inset = peopleInset();
  var view = sw.size;
  var slides = sw.slides;
  var last = slides[slides.length - 1];
  var edge = 32;
  var end = view - edge - (last.offsetLeft + last.offsetWidth);

  var endSnap = -end;
  var snaps = [];

  for (var i = 0; i < slides.length; i++) {
    var desired = i === 0 ? inset : 28;
    var snap = Math.min(slides[i].offsetLeft - desired, endSnap);
    if (snap < -inset) snap = -inset;
    if (!snaps.length || snap > snaps[snaps.length - 1] + 1) snaps.push(snap);
  }

  if (!snaps.length || snaps[snaps.length - 1] < endSnap - 1) snaps.push(endSnap);
  sw.snapGrid = snaps;
}

function initPeopleModal() {
  var modal = document.getElementById("people-modal");
  var root = document.querySelector(".peopleOf");
  if (!modal || !root || typeof modal.showModal !== "function") return;

  var panel = modal.querySelector(".leader-modal__panel");
  var photo = modal.querySelector("[data-people-modal-photo]");
  var nameEl = modal.querySelector("[data-people-modal-name]");
  var quoteEl = modal.querySelector("[data-people-modal-quote]");
  var storyEl = modal.querySelector("[data-people-modal-story]");
  var scroller = modal.querySelector(".leader-modal__scroll");
  var closing = false;
  var closeTimer = 0;
  var pointerX = 0;

  function lockPage() {
    document.documentElement.style.overflow = "hidden";
    if (window.lenis && typeof window.lenis.stop === "function") window.lenis.stop();
  }

  function unlockPage() {
    if (window.lenis && typeof window.lenis.start === "function") window.lenis.start();
    document.documentElement.style.overflow = "";
  }

  function fill(card) {
    var image = card.querySelector(".peopleOf-card__media img");
    var title = card.querySelector("h3");
    var quote = card.querySelector(".peopleOf-card__quote");
    var story = card.querySelector(".peopleOf-card__story");
    photo.src = image ? image.currentSrc || image.src : "";
    photo.alt = image ? image.alt : "";
    nameEl.textContent = title ? title.textContent.trim() : "";
    quoteEl.textContent = quote ? quote.textContent.trim() : "";
    storyEl.innerHTML = story ? story.innerHTML : "";
  }

  function finishClose() {
    window.clearTimeout(closeTimer);
    closing = false;
    if (modal.open) modal.close();
    modal.classList.remove("is-open", "is-closing");
    unlockPage();
  }

  function openModal(card) {
    window.clearTimeout(closeTimer);
    closing = false;
    fill(card);
    if (!modal.open) {
      modal.showModal();
      lockPage();
    }
    if (scroller) scroller.scrollTop = 0;
    modal.classList.remove("is-closing", "is-open");
    void modal.offsetWidth;
    requestAnimationFrame(function () {
      if (closing || !modal.open) return;
      modal.classList.add("is-open");
    });
  }

  function closeModal() {
    if (!modal.open || closing) return;
    if (window.matchMedia("(prefers-reduced-motion: reduce)").matches) {
      finishClose();
      return;
    }
    closing = true;
    modal.classList.remove("is-open");
    closeTimer = window.setTimeout(finishClose, 640);
  }

  root.addEventListener("pointerdown", function (event) {
    pointerX = event.clientX;
  });

  root.addEventListener("click", function (event) {
    if (Math.abs(event.clientX - pointerX) > 8) return;
    var card = event.target.closest(".peopleOf-card");
    if (!card || !root.contains(card)) return;
    openModal(card);
  });

  root.addEventListener("keydown", function (event) {
    if (event.key !== "Enter" && event.key !== " ") return;
    var card = event.target.closest(".peopleOf-card");
    if (!card) return;
    event.preventDefault();
    openModal(card);
  });

  modal.querySelectorAll("[data-people-close]").forEach(function (el) {
    el.addEventListener("click", closeModal);
  });

  modal.addEventListener("cancel", function (event) {
    event.preventDefault();
    closeModal();
  });

  if (panel) {
    panel.addEventListener("transitionend", function (event) {
      if (event.target !== panel || event.propertyName !== "transform") return;
      if (closing) finishClose();
    });
  }
}

function initPeopleOfSlider() {
  var root = document.querySelector(".peopleOf");
  if (!root) return;

  var el = root.querySelector(".peopleOf-swiper");
  if (el && typeof Swiper !== "undefined") {
    new Swiper(el, {
      slidesPerView: 1.15,
      spaceBetween: 16,
      slidesOffsetBefore: peopleInset(),
      watchOverflow: true,
      speed: 500,
      roundLengths: true,
      navigation: {
        nextEl: ".peopleOf-btn--next",
        prevEl: ".peopleOf-btn--prev",
      },
      breakpoints: {
        768: {
          slidesPerView: 2.15,
          spaceBetween: 20,
          slidesOffsetBefore: peopleInset(),
        },
        1200: {
          slidesPerView: 3.55,
          spaceBetween: 36,
          slidesOffsetBefore: peopleInset(),
        },
      },
      on: {
        init: function (sw) {
          peopleFixSnaps(sw);
        },
        update: function (sw) {
          peopleFixSnaps(sw);
        },
        resize: function (sw) {
          var inset = peopleInset();
          sw.params.slidesOffsetBefore = inset;
          if (sw.params.breakpoints) {
            Object.keys(sw.params.breakpoints).forEach(function (key) {
              sw.params.breakpoints[key].slidesOffsetBefore = inset;
            });
          }
          sw.update();
        },
      },
    });
  }
}
