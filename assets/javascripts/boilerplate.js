/* Fitur kecil dokumentasi Boilerplate:
   1. Nama proyek yang diketik pembaca dipakai di semua contoh perintah.
   2. Daftar periksa mengingat langkah yang sudah dicentang.
   Semuanya tersimpan di browser pembaca, tidak dikirim ke mana pun. */
(function () {
  "use strict";

  var PLACEHOLDER = "nama-proyek";
  var KEY_NAME = "bp-nama-proyek";

  // localStorage bisa diblokir (mode privat), jadi selalu dibungkus.
  function load(key) {
    try { return window.localStorage.getItem(key) || ""; } catch (e) { return ""; }
  }
  function save(key, value) {
    try { window.localStorage.setItem(key, value); } catch (e) { /* abaikan */ }
  }

  // Aturan yang sama dengan sanitasi nama di start.sh
  function sanitize(raw) {
    return raw
      .replace(/[A-Z]/g, function (c) { return c.toLowerCase(); })
      .replace(/[ _]/g, "-")
      .replace(/[^a-z0-9-]/g, "")
      .replace(/-+/g, "-")
      .replace(/^-|-$/g, "");
  }

  // Kumpulkan potongan teks di dalam <code> yang memuat nama contoh
  function collect(root) {
    var found = [];
    root.querySelectorAll("code").forEach(function (code) {
      var walker = document.createTreeWalker(code, NodeFilter.SHOW_TEXT);
      while (walker.nextNode()) {
        var node = walker.currentNode;
        if (node.nodeValue.indexOf(PLACEHOLDER) !== -1) {
          found.push({ node: node, text: node.nodeValue });
        }
      }
    });
    return found;
  }

  function apply(items, name) {
    items.forEach(function (item) {
      item.node.nodeValue = item.text.split(PLACEHOLDER).join(name || PLACEHOLDER);
    });
  }

  function setupTerminal(root, items) {
    var input = root.querySelector("#bp-project");
    if (!input) return false;
    var note = root.querySelector("#bp-note");
    var defaultNote = note.textContent;

    function render() {
      var raw = input.value;
      var name = sanitize(raw);
      root.querySelectorAll("[data-bp]").forEach(function (el) {
        el.textContent = el.getAttribute("data-bp")
          .split("{n}").join(name || PLACEHOLDER)
          .split("{y}").join(String(new Date().getFullYear()));
      });
      var invalid = raw.length > 0 && !name;
      note.setAttribute("data-error", String(invalid));
      if (invalid) {
        note.textContent = "Nama ini kosong setelah dirapikan. Pakai huruf, angka, atau tanda hubung.";
      } else if (raw && raw !== name) {
        note.textContent = "start.sh merapikan nama ini menjadi " + name + ".";
      } else {
        note.textContent = defaultNote;
      }
      save(KEY_NAME, name);
      apply(items, name);
    }

    input.value = load(KEY_NAME);
    input.addEventListener("input", render);
    render();
    return true;
  }

  function setupNameField(root, items) {
    var title = root.querySelector("h1");
    if (!items.length || !title) return;
    var box = document.createElement("div");
    box.className = "bp-name";
    box.innerHTML =
      '<label for="bp-name-input">Nama proyekmu</label>' +
      '<input id="bp-name-input" type="text" autocomplete="off" spellcheck="false" placeholder="' + PLACEHOLDER + '">' +
      "<span>Contoh perintah di halaman ini ikut menyesuaikan.</span>";
    title.insertAdjacentElement("afterend", box);
    var input = box.querySelector("input");
    input.value = load(KEY_NAME);
    apply(items, input.value);
    input.addEventListener("input", function () {
      var name = sanitize(input.value);
      save(KEY_NAME, name);
      apply(items, name);
    });
    input.addEventListener("change", function () { input.value = sanitize(input.value); });
  }

  function setupChecklist(box) {
    var key = "bp-daftar-" + box.getAttribute("data-key");
    var boxes = Array.prototype.slice.call(box.querySelectorAll('input[type="checkbox"]'));
    var done = load(key).split(",");
    var bar = document.createElement("div");
    bar.className = "bp-check__bar";
    bar.innerHTML = "<i></i>";
    var text = document.createElement("p");
    text.className = "bp-check__text";
    text.setAttribute("aria-live", "polite");
    box.prepend(bar, text);

    function render() {
      var checked = boxes.filter(function (b) { return b.checked; }).length;
      bar.firstChild.style.width = (checked / boxes.length) * 100 + "%";
      text.textContent = checked === boxes.length
        ? "Semua langkah selesai."
        : checked + " dari " + boxes.length + " langkah selesai. Centang untuk menandai.";
    }

    boxes.forEach(function (b, i) {
      b.checked = done.indexOf(String(i)) !== -1;
      b.setAttribute("aria-label", "Tandai langkah " + (i + 1) + " selesai");
      b.addEventListener("change", function () {
        save(key, boxes.map(function (x, n) { return x.checked ? n : ""; })
          .filter(function (x) { return x !== ""; }).join(","));
        render();
      });
    });
    render();
  }

  function init() {
    var root = document.querySelector(".md-content");
    if (!root) return;
    var items = collect(root);
    if (!setupTerminal(root, items)) setupNameField(root, items);
    root.querySelectorAll(".bp-check").forEach(setupChecklist);
  }

  if (document.readyState === "loading") {
    document.addEventListener("DOMContentLoaded", init);
  } else {
    init();
  }
})();
