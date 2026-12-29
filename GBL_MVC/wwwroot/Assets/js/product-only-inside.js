/* ---------------------------------------
   PRODUCT INSIDE — media parallax only
   .product-inside-banner-outer .product-inside-banner__media img
--------------------------------------- */
document.addEventListener("DOMContentLoaded", function () {
  initProductBannerParallax();
  initPackagingSlider();
  initSdsDownload();
});

function initProductBannerParallax() {
  var section = document.querySelector(".product-inside-banner-outer");
  if (!section) return;

  var wrap = section.querySelector(".product-inside-banner__media");
  var img = wrap && wrap.querySelector("img");
  if (!img) return;

  var reduceMotion = window.matchMedia("(prefers-reduced-motion: reduce)").matches;
  if (reduceMotion || typeof gsap === "undefined" || typeof ScrollTrigger === "undefined") {
    return;
  }

  gsap.registerPlugin(ScrollTrigger);

  var isMobile = window.matchMedia("(max-width: 992px)").matches;
  var stScroller = isMobile ? window : document.documentElement;

  gsap.fromTo(
    img,
    { yPercent: -12 },
    {
      yPercent: 12,
      ease: "none",
      force3D: true,
      scrollTrigger: {
        trigger: wrap,
        scroller: stScroller,
        start: "top bottom",
        end: "bottom top",
        scrub: 0.8,
        invalidateOnRefresh: true
      }
    }
  );
}

function initPackagingSlider() {
  var block = document.querySelector(".packaging-application-outer .packaging-block");
  if (!block) return;

  var slider = block.querySelector(".packaging-swiper");
  var slides = slider ? slider.querySelectorAll(".swiper-slide") : [];
  var nav = block.querySelector(".packaging-block__nav");
  if (!slider || slides.length <= 2) return;
  if (typeof Swiper === "undefined") return;

  block.classList.add("is-slider");
  if (nav) nav.hidden = false;

  function createSlider() {
    if (slider.swiper) {
      slider.swiper.update();
      return slider.swiper;
    }

    return new Swiper(slider, {
      slidesPerView: 1,
      spaceBetween: 16,
      watchOverflow: true,
      observer: true,
      observeParents: true,
      observeSlideChildren: true,
      autoHeight: true,
      navigation: {
        prevEl: block.querySelector(".packaging-nav--prev"),
        nextEl: block.querySelector(".packaging-nav--next")
      },
      pagination: {
        el: block.querySelector(".packaging-pagination"),
        clickable: true
      },
      breakpoints: {
        700: {
          slidesPerView: 2,
          spaceBetween: 16,
          autoHeight: false
        }
      }
    });
  }

  var packagingSwiper;
  window.requestAnimationFrame(function () {
    packagingSwiper = createSlider();
  });

  window.addEventListener("load", function () {
    if (packagingSwiper && packagingSwiper.update) packagingSwiper.update();
  });

  window.addEventListener("resize", function () {
    if (packagingSwiper && packagingSwiper.update) packagingSwiper.update();
  });
}

function initSdsDownload() {
  var modal = document.getElementById("sds-download-modal");
  var form = document.getElementById("sdsDownloadForm");
  var links = document.querySelectorAll(".technical-Safety-outer [data-sds-download]");

  links.forEach(function (link) {
    link.addEventListener("click", function (event) {
      if (modal) return;
      event.preventDefault();
      var url = link.getAttribute("href");
      var filename = link.getAttribute("download") || "SDS.pdf";
      if (!url || url === "#") return;
      downloadSdsFile(url, filename);
    });
  });

  if (!modal || !form || typeof modal.showModal !== "function") return;

  var panel = modal.querySelector(".enquiry-modal__panel");
  var backdrop = modal.querySelector(".enquiry-modal__backdrop");
  var productLabel = modal.querySelector("[data-sds-product-label]");
  var pendingUrl = "";
  var pendingName = "SDS.pdf";
  var closing = false;
  var closeTimer = 0;

  function lockPage() {
    document.documentElement.style.overflow = "hidden";
    if (window.lenis && typeof window.lenis.stop === "function") window.lenis.stop();
  }

  function unlockPage() {
    if (window.lenis && typeof window.lenis.start === "function") window.lenis.start();
    document.documentElement.style.overflow = "";
  }

  function finishClose() {
    window.clearTimeout(closeTimer);
    closing = false;
    if (modal.open) modal.close();
    modal.classList.remove("is-closing", "is-open");
    if (panel) {
      panel.style.transition = "";
      panel.style.transform = "";
      panel.style.zoom = "";
    }
    if (backdrop) backdrop.style.opacity = "";
    unlockPage();
  }

  function openModal(trigger) {
    pendingUrl = (trigger && trigger.getAttribute("data-sds-url")) || "";
    pendingName = (trigger && trigger.getAttribute("data-sds-name")) || "SDS.pdf";
    if (productLabel && trigger) {
      productLabel.textContent = trigger.getAttribute("data-product-name") || productLabel.textContent;
    }
    window.clearTimeout(closeTimer);
    closing = false;
    if (!modal.open) {
      modal.showModal();
      lockPage();
    }
    modal.classList.remove("is-closing");
    void modal.offsetWidth;
    requestAnimationFrame(function () {
      if (closing || !modal.open) return;
      modal.classList.add("is-open");
    });
    var first = form.querySelector("input");
    if (first) window.setTimeout(function () { first.focus(); }, 280);
  }

  function closeModal() {
    if (!modal.open || closing) return;
    if (window.matchMedia("(prefers-reduced-motion: reduce)").matches || !modal.classList.contains("is-open")) {
      finishClose();
      return;
    }
    closing = true;
    modal.classList.add("is-closing");
    modal.classList.remove("is-open");
    closeTimer = window.setTimeout(finishClose, 320);
  }

  function setError(key, message) {
    var slot = form.querySelector('[data-sds-error="' + key + '"]');
    if (slot) slot.textContent = message || "";
  }

  function sanitizeSdsValue(type, value) {
    value = value || "";
    if (type === "name") return value.replace(/[^A-Za-z\s.]/g, "");
    if (type === "email") return value.replace(/[^A-Za-z0-9._%+\-@]/g, "");
    return value.replace(/[`^~<>{}]/g, "");
  }

  function applySdsFilter(el) {
    if (!el) return;
    var type = el.getAttribute("data-sds-filter");
    if (!type) return;
    var next = sanitizeSdsValue(type, el.value);
    if (el.value !== next) el.value = next;
  }

  form.querySelectorAll("[data-sds-filter]").forEach(function (el) {
    el.addEventListener("input", function () { applySdsFilter(el); });
    el.addEventListener("paste", function () {
      window.setTimeout(function () { applySdsFilter(el); }, 0);
    });
  });

  function validate() {
    form.querySelectorAll("[data-sds-filter]").forEach(applySdsFilter);

    var name = (form.FullName.value || "").trim();
    var company = (form.CompanyName.value || "").trim();
    var email = (form.CompanyEmail.value || "").trim();
    var state = (form.State.value || "").trim();
    var nameOk = /^(?=.*[a-zA-Z])[a-zA-Z][a-zA-Z\s.]*$/.test(name);
    var emailOk = /^[a-zA-Z0-9][a-zA-Z0-9._%+-]*[a-zA-Z0-9]@[a-zA-Z0-9][a-zA-Z0-9-]*[a-zA-Z0-9](?:\.[a-zA-Z0-9][a-zA-Z0-9-]*[a-zA-Z0-9])*\.[a-zA-Z]{2,}$/.test(email);
    var blocked = /[`^~<>{}]/;
    var termsOk = !!(form.AcceptTerms && form.AcceptTerms.checked);
    var robotOk = !!(form.NotRobot && form.NotRobot.checked);

    setError("name", name ? (nameOk ? "" : "Only alphabets, spaces and '.' are allowed") : "Please enter your name");
    setError("company", !company ? "Please enter company name" : (blocked.test(company) ? "Please enter valid characters." : ""));
    setError("email", email ? (emailOk ? "" : "Enter a valid company email ID") : "Please enter company email ID");
    setError("state", state && blocked.test(state) ? "Please enter valid characters." : "");
    setError("terms", termsOk ? "" : "Please accept the privacy policy and terms of use.");
    setError("robot", robotOk ? "" : "Please confirm you are not a robot.");

    return !!(name && nameOk && company && !blocked.test(company) && email && emailOk && !(state && blocked.test(state)) && termsOk && robotOk);
  }

  document.addEventListener("click", function (event) {
    var openBtn = event.target.closest("[data-sds-open]");
    if (openBtn) {
      event.preventDefault();
      openModal(openBtn);
      return;
    }
    var closeBtn = event.target.closest("[data-sds-close]");
    if (closeBtn && modal.contains(closeBtn)) {
      event.preventDefault();
      closeModal();
    }
  });

  modal.addEventListener("cancel", function (event) {
    event.preventDefault();
    closeModal();
  });

  modal.addEventListener("close", function () {
    unlockPage();
    modal.classList.remove("is-open", "is-closing");
  });

  form.addEventListener("submit", function (event) {
    event.preventDefault();
    if (!validate()) return;

    var submitBtn = form.querySelector('button[type="submit"]');
    var tokenInput = form.querySelector('input[name="__RequestVerificationToken"]');
    var body = new URLSearchParams(new FormData(form));
    body.set("AcceptTerms", form.AcceptTerms && form.AcceptTerms.checked ? "true" : "false");
    body.set("NotRobot", form.NotRobot && form.NotRobot.checked ? "true" : "false");
    setError("form", "");
    if (submitBtn) submitBtn.disabled = true;

    fetch(form.getAttribute("action") || "/products/sds-download", {
      method: "POST",
      credentials: "same-origin",
      headers: {
        "Content-Type": "application/x-www-form-urlencoded; charset=UTF-8",
        "RequestVerificationToken": tokenInput ? tokenInput.value : ""
      },
      body: body.toString()
    })
      .then(function (response) { return response.json(); })
      .then(function (data) {
        if (!data || !data.status) {
          var errors = (data && data.errors) || {};
          setError("name", errors.FullName || "");
          setError("company", errors.CompanyName || "");
          setError("email", errors.CompanyEmail || "");
          setError("state", errors.State || "");
          setError("terms", errors.AcceptTerms || "");
          setError("robot", errors.NotRobot || "");
          setError("form", (data && data.message) || "Something went wrong while submitting the download form.");
          return;
        }

        var url = data.url || pendingUrl;
        var filename = data.fileName || pendingName;
        form.reset();
        setError("name", "");
        setError("company", "");
        setError("email", "");
        setError("state", "");
        setError("terms", "");
        setError("robot", "");
        setError("form", "");
        finishClose();
        if (url && url !== "#") downloadSdsFile(url, filename);
      })
      .catch(function () {
        setError("form", "Something went wrong while submitting the download form.");
      })
      .finally(function () {
        if (submitBtn) submitBtn.disabled = false;
      });
  });
}

function downloadSdsFile(url, filename) {
  fetch(url, { credentials: "same-origin" })
    .then(function (response) {
      if (!response.ok) throw new Error("SDS file not found");
      return response.blob();
    })
    .then(function (blob) {
      triggerSdsBlobDownload(blob, filename);
    })
    .catch(function () {
      var fallback = document.createElement("a");
      fallback.href = url;
      fallback.setAttribute("download", filename);
      fallback.rel = "noopener";
      document.body.appendChild(fallback);
      fallback.click();
      fallback.remove();
    });
}

function triggerSdsBlobDownload(blob, filename) {
  var objectUrl = URL.createObjectURL(blob);
  var a = document.createElement("a");
  a.href = objectUrl;
  a.download = filename;
  document.body.appendChild(a);
  a.click();
  a.remove();
  window.setTimeout(function () {
    URL.revokeObjectURL(objectUrl);
  }, 1000);
}
