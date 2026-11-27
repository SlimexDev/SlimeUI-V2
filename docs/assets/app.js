(function () {
    "use strict";
    var root = document.documentElement;
    function store(key, value) {
        try {
            if (value === undefined) return localStorage.getItem(key);
            localStorage.setItem(key, value);
        } catch (e) { return null; }
    }

    // ---------- Language (VI / EN) ----------
    function setLang(lang) {
        root.classList.remove("lang-vi", "lang-en");
        root.classList.add("lang-" + lang);
        root.lang = lang;
        document.title = lang === "vi" ? "SlimeUI 2 · Thư viện UI cho script Roblox" : "SlimeUI 2 · UI library for Roblox scripts";
        document.querySelectorAll("[data-lang]").forEach(function (b) {
            b.classList.toggle("on", b.dataset.lang === lang);
            b.setAttribute("aria-pressed", b.dataset.lang === lang ? "true" : "false");
        });
        store("slimeui2-lang", lang);
    }
    var params = new URLSearchParams(location.search);
    var lang = params.get("lang") || store("slimeui2-lang") || ((navigator.language || "").toLowerCase().indexOf("vi") === 0 ? "vi" : "en");
    setLang(lang === "vi" ? "vi" : "en");
    document.querySelectorAll("[data-lang]").forEach(function (b) {
        b.addEventListener("click", function () { setLang(b.dataset.lang); });
    });

    // ---------- Look (Slime / Tech) and palette ----------
    var PALETTES = {
        Slime: [
            { name: "Slime", a: "#3ddc97", b: "#22d3ee", ink: "#03140e", text: "#74f0bd" },
            { name: "Berry", a: "#ff6fb1", b: "#b07bff", ink: "#2a0618", text: "#ffa3cf" },
            { name: "Honey", a: "#ffc23d", b: "#ff8a3d", ink: "#2a1500", text: "#ffd98a" },
            { name: "Ocean", a: "#4fb8ff", b: "#57e3e0", ink: "#03182a", text: "#9ad6ff" }
        ],
        Tech: [
            { name: "Matrix", a: "#3ddc97", b: "#22d3ee", ink: "#03140e", text: "#74f0bd" },
            { name: "Ember", a: "#ff8a3d", b: "#ffcf5a", ink: "#1c0c02", text: "#ffb27f" },
            { name: "Neon", a: "#ff5fb0", b: "#a77bff", ink: "#1d0613", text: "#ff9fd0" },
            { name: "Ice", a: "#6cc6ff", b: "#a5f3fc", ink: "#03121f", text: "#a9d8ff" }
        ]
    };
    var MASCOT = '<svg viewBox="0 0 24 24" aria-hidden="true"><path d="M12 2.5c5.2 0 9 3.7 9 8.7 0 3.1-1.5 4.6-1.5 6.7 0 1.9.8 3-.6 3.9-1.6 1-2.5-1-3.9-1-1.6 0-2 2.1-4.1 1.7-1.9-.4-1.2-2.5-2.6-3.5C5 17.8 3 16.2 3 11.4 3 6.2 6.9 2.5 12 2.5z" fill="FILL"></path><ellipse cx="9.4" cy="10.6" rx="1.35" ry="1.5" fill="INK"></ellipse><ellipse cx="14.6" cy="10.6" rx="1.35" ry="1.5" fill="INK"></ellipse></svg>';
    function hexA(hex, a) {
        var n = parseInt(hex.slice(1), 16);
        return "rgba(" + (n >> 16) + "," + ((n >> 8) & 255) + "," + (n & 255) + "," + a + ")";
    }
    var look = store("slimeui2-look") === "Tech" ? "Tech" : "Slime";
    var pal = {};
    function applyPalette(p) {
        pal[look] = p.name;
        root.style.setProperty("--a", p.a);
        root.style.setProperty("--b", p.b);
        root.style.setProperty("--ink", p.ink);
        root.style.setProperty("--atext", p.text);
        root.style.setProperty("--soft", hexA(p.a, look === "Tech" ? 0.1 : 0.12));
        root.style.setProperty("--aline", hexA(p.a, 0.32));
        document.querySelectorAll(".sw").forEach(function (b) { b.classList.toggle("on", b.dataset.p === p.name); });
        var code = document.getElementById("palette-code");
        if (code) code.textContent = p.name;
        document.querySelectorAll(".mascot-fill").forEach(function (el) { el.setAttribute("fill", "url(#mgrad)"); });
        var g = document.getElementById("mgrad");
        if (g) {
            g.children[0].setAttribute("stop-color", p.a);
            g.children[1].setAttribute("stop-color", p.b);
        }
        document.querySelectorAll(".mascot-eye").forEach(function (el) { el.setAttribute("fill", p.ink); });
    }
    function buildSwatches() {
        var box = document.getElementById("swatches");
        if (!box) return;
        box.innerHTML = "";
        PALETTES[look].forEach(function (p) {
            var b = document.createElement("button");
            b.type = "button";
            b.className = "sw";
            b.dataset.p = p.name;
            var art = look === "Tech"
                ? '<span class="chip" style="background:linear-gradient(135deg,' + p.a + "," + p.b + ')"></span>'
                : MASCOT.replace("FILL", p.a).replace(/INK/g, p.ink);
            b.innerHTML = art + "<span>" + p.name + "</span>";
            b.addEventListener("click", function () { applyPalette(p); });
            box.appendChild(b);
        });
    }
    function setLook(name) {
        look = name;
        root.classList.toggle("look-tech", name === "Tech");
        document.querySelectorAll("[data-look]").forEach(function (b) {
            b.classList.toggle("on", b.dataset.look === name);
            b.setAttribute("aria-pressed", b.dataset.look === name ? "true" : "false");
        });
        document.querySelectorAll(".style-code").forEach(function (el) { el.textContent = name; });
        buildSwatches();
        var list = PALETTES[name];
        var keep = list.filter(function (p) { return p.name === pal[name]; })[0] || list[0];
        applyPalette(keep);
        document.querySelectorAll(".pv-row small.state").forEach(function (el) {
            var on = el.closest(".pv-row").querySelector(".tg").classList.contains("on");
            el.textContent = on ? "Running" : "Off";
            el.classList.toggle("on", on);
        });
        store("slimeui2-look", name);
    }
    document.querySelectorAll("[data-look]").forEach(function (b) {
        b.addEventListener("click", function () { setLook(b.dataset.look); });
    });

    // ---------- Interactive previews ----------
    document.querySelectorAll(".tg").forEach(function (t) {
        t.addEventListener("click", function () {
            t.classList.toggle("on");
            t.setAttribute("aria-pressed", t.classList.contains("on") ? "true" : "false");
            var st = t.closest(".pv-row") && t.closest(".pv-row").querySelector("small.state");
            if (st) {
                st.textContent = t.classList.contains("on") ? "Running" : "Off";
                st.classList.toggle("on", t.classList.contains("on"));
            }
        });
    });
    document.querySelectorAll(".seg").forEach(function (seg) {
        var pill = seg.querySelector("i");
        seg.querySelectorAll("button").forEach(function (b, i) {
            b.addEventListener("click", function () {
                seg.querySelectorAll("button").forEach(function (x) { x.classList.toggle("on", x === b); });
                pill.style.transform = "translateX(" + i * 100 + "%)";
            });
        });
    });
    var slider = document.querySelector(".sl-track[data-min]");
    if (slider) {
        var min = +slider.dataset.min, max = +slider.dataset.max;
        var fill = slider.querySelector(".sl-fill"), thumb = slider.querySelector(".sl-thumb");
        var val = document.getElementById("sl-val");
        var drag = false;
        function setX(x) {
            var r = slider.getBoundingClientRect();
            var p = Math.min(1, Math.max(0, (x - r.left) / r.width));
            fill.style.width = thumb.style.left = p * 100 + "%";
            val.textContent = Math.round(min + (max - min) * p);
        }
        slider.addEventListener("pointerdown", function (e) { drag = true; slider.setPointerCapture(e.pointerId); setX(e.clientX); });
        slider.addEventListener("pointermove", function (e) { if (drag) setX(e.clientX); });
        slider.addEventListener("pointerup", function () { drag = false; });
    }
    // island: cycle idle -> live -> note
    var isl = document.getElementById("island");
    var islBtns = document.querySelectorAll("[data-island]");
    function showIsland(mode) {
        if (!isl) return;
        isl.querySelectorAll("[data-mode]").forEach(function (el) { el.style.display = el.dataset.mode === mode ? "contents" : "none"; });
        isl.classList.toggle("note", mode === "note");
        var m = isl.querySelector(".mascot");
        if (m) m.style.display = mode === "note" ? "none" : "";
        islBtns.forEach(function (b) { b.classList.toggle("on", b.dataset.island === mode); });
    }
    islBtns.forEach(function (b) { b.addEventListener("click", function () { showIsland(b.dataset.island); }); });
    showIsland("idle");

    setLook(look);

    // ---------- Mobile nav ----------
    var menuBtn = document.querySelector(".menu-btn");
    if (menuBtn) menuBtn.addEventListener("click", function () { document.body.classList.toggle("nav-open"); });
    document.querySelectorAll(".sidenav a").forEach(function (a) {
        a.addEventListener("click", function () { document.body.classList.remove("nav-open"); });
    });

    // ---------- Lua highlight ----------
    var KEYWORDS = "local|function|end|if|then|else|elseif|for|in|do|while|repeat|until|return|and|or|not|nil|true|false|break";
    var GLOBALS = "SlimeUI|Window|Enum|Color3|Vector2|UDim2|game|workspace|task|math|string|table|print|loadstring|readfile|ipairs|pairs|getgenv";
    var TOKEN = new RegExp(
        "(--\\[\\[[\\s\\S]*?\\]\\]|--[^\\n]*)" +
        "|(\"(?:\\\\.|[^\"\\\\])*\"|'(?:\\\\.|[^'\\\\])*')" +
        "|\\b(" + KEYWORDS + ")\\b" +
        "|\\b(\\d+(?:\\.\\d+)?)\\b" +
        "|\\b(" + GLOBALS + ")\\b" +
        "|([A-Za-z_]\\w*)(?=\\s*[({\"])",
        "g");
    function esc(s) { return s.replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;"); }
    function highlight(code) {
        var out = "", last = 0, m;
        TOKEN.lastIndex = 0;
        while ((m = TOKEN.exec(code))) {
            out += esc(code.slice(last, m.index));
            var cls = m[1] ? "c" : m[2] ? "s" : m[3] ? "k" : m[4] ? "n" : m[5] ? "g" : "f";
            out += '<span class="t-' + cls + '">' + esc(m[0]) + "</span>";
            last = TOKEN.lastIndex;
        }
        return out + esc(code.slice(last));
    }
    document.querySelectorAll("pre > code.lua").forEach(function (el) { el.innerHTML = highlight(el.textContent); });

    // ---------- Copy buttons ----------
    document.querySelectorAll("pre").forEach(function (pre) {
        var btn = document.createElement("button");
        btn.className = "copy";
        btn.type = "button";
        var label = '<span class="vi">Sao chép</span><span class="en">Copy</span>';
        btn.innerHTML = label;
        btn.addEventListener("click", function () {
            var text = pre.querySelector("code").textContent;
            var done = function () {
                btn.classList.add("done");
                btn.innerHTML = '<span class="vi">Đã chép</span><span class="en">Copied</span>';
                setTimeout(function () { btn.classList.remove("done"); btn.innerHTML = label; }, 1600);
            };
            if (navigator.clipboard && navigator.clipboard.writeText) {
                navigator.clipboard.writeText(text).then(done, function () {});
            }
        });
        pre.appendChild(btn);
    });

    // ---------- Active section in the sidebar ----------
    var links = Array.prototype.slice.call(document.querySelectorAll(".sidenav a[href^='#']"));
    var targets = links.map(function (a) { return document.querySelector(a.getAttribute("href")); }).filter(Boolean);
    if ("IntersectionObserver" in window && targets.length) {
        var observer = new IntersectionObserver(function (entries) {
            entries.forEach(function (entry) {
                if (entry.isIntersecting) {
                    links.forEach(function (a) { a.classList.toggle("active", a.getAttribute("href") === "#" + entry.target.id); });
                }
            });
        }, { rootMargin: "-20% 0px -70% 0px" });
        targets.forEach(function (t) { observer.observe(t); });
    }
})();
