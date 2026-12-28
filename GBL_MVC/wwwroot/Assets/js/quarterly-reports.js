document.addEventListener("DOMContentLoaded", function () {
  var root = document.querySelector("[data-qr-reports]");
  if (!root) return;

  var yearSelect = root.querySelector("[data-qr-year]");
  var panels = Array.prototype.slice.call(root.querySelectorAll("[data-qr-panel]"));
  var wraps = Array.prototype.slice.call(root.querySelectorAll(".qr-table-wrap"));

  function updateTableFade(wrap) {
    var max = wrap.scrollWidth - wrap.clientWidth;
    var more = max > 2 && wrap.scrollLeft < max - 2;
    wrap.classList.toggle("has-more-right", more);
  }

  function updateTableFades() {
    wraps.forEach(updateTableFade);
  }

  function select(year) {
    panels.forEach(function (panel) {
      panel.hidden = panel.getAttribute("data-qr-panel") !== year;
    });
    updateTableFades();
    if (typeof ScrollTrigger !== "undefined") {
      requestAnimationFrame(function () {
        ScrollTrigger.refresh();
      });
    }
  }

  function initSelects(scope) {
    if (!scope) return;
    var openMenu = null;

    function closeSelect(wrap) {
      if (!wrap) return;
      wrap.classList.remove("is-open");
      var menu = wrap.querySelector(".cselect-menu");
      var trigger = wrap.querySelector(".cselect-trigger");
      if (menu) menu.hidden = true;
      if (trigger) trigger.setAttribute("aria-expanded", "false");
      if (openMenu === wrap) openMenu = null;
    }

    function openSelect(wrap) {
      if (openMenu && openMenu !== wrap) closeSelect(openMenu);
      wrap.classList.add("is-open");
      var menu = wrap.querySelector(".cselect-menu");
      var trigger = wrap.querySelector(".cselect-trigger");
      if (menu) menu.hidden = false;
      if (trigger) trigger.setAttribute("aria-expanded", "true");
      openMenu = wrap;
    }

    scope.querySelectorAll(".cselect").forEach(function (wrap) {
      var native = wrap.querySelector(".cselect-native");
      if (!native || wrap.dataset.cselectReady === "1") return;
      wrap.dataset.cselectReady = "1";

      var listId = (native.id || "cselect") + "-menu";
      var trigger = document.createElement("button");
      trigger.type = "button";
      trigger.className = "cselect-trigger";
      trigger.setAttribute("aria-haspopup", "listbox");
      trigger.setAttribute("aria-expanded", "false");
      trigger.setAttribute("aria-controls", listId);

      var valueEl = document.createElement("span");
      valueEl.className = "cselect-value";
      valueEl.textContent = native.options[native.selectedIndex]
        ? native.options[native.selectedIndex].text
        : "";

      var chevron = document.createElement("span");
      chevron.className = "cselect-chevron";
      chevron.setAttribute("aria-hidden", "true");
      trigger.appendChild(valueEl);
      trigger.appendChild(chevron);

      var menu = document.createElement("ul");
      menu.className = "cselect-menu";
      menu.id = listId;
      menu.setAttribute("role", "listbox");
      menu.hidden = true;

      Array.prototype.forEach.call(native.options, function (option, optionIndex) {
        var item = document.createElement("li");
        var btn = document.createElement("button");
        btn.type = "button";
        btn.className = "cselect-option";
        btn.setAttribute("role", "option");
        btn.setAttribute("data-value", option.value);
        btn.textContent = option.text;
        if (optionIndex === native.selectedIndex) {
          btn.setAttribute("aria-selected", "true");
          btn.classList.add("is-active");
        }
        btn.addEventListener("click", function () {
          native.value = option.value;
          native.dispatchEvent(new Event("change", { bubbles: true }));
          valueEl.textContent = option.text;
          menu.querySelectorAll(".cselect-option").forEach(function (el) {
            var selected = el === btn;
            el.classList.toggle("is-active", selected);
            el.setAttribute("aria-selected", selected ? "true" : "false");
          });
          closeSelect(wrap);
          trigger.focus();
        });
        item.appendChild(btn);
        menu.appendChild(item);
      });

      native.setAttribute("tabindex", "-1");
      native.setAttribute("aria-hidden", "true");
      wrap.classList.add("is-enhanced");
      wrap.appendChild(trigger);
      wrap.appendChild(menu);

      trigger.addEventListener("click", function () {
        if (wrap.classList.contains("is-open")) closeSelect(wrap);
        else openSelect(wrap);
      });
    });

    document.addEventListener("click", function (event) {
      if (!openMenu) return;
      if (!openMenu.contains(event.target)) closeSelect(openMenu);
    });

    document.addEventListener("keydown", function (event) {
      if (event.key === "Escape" && openMenu) {
        var trigger = openMenu.querySelector(".cselect-trigger");
        closeSelect(openMenu);
        if (trigger) trigger.focus();
      }
    });
  }

  if (yearSelect) {
    yearSelect.addEventListener("change", function () {
      select(yearSelect.value);
    });
    initSelects(root.querySelector(".cg-year-filter"));
    // Browsers can restore a previously chosen option on back navigation.
    if (panels.some(function (panel) {
      return panel.hidden === (panel.getAttribute("data-qr-panel") === yearSelect.value);
    })) {
      select(yearSelect.value);
    }
  }

  wraps.forEach(function (wrap) {
    wrap.addEventListener("scroll", function () { updateTableFade(wrap); }, { passive: true });
  });
  updateTableFades();

  window.addEventListener("resize", updateTableFades);
});
