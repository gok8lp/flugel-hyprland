#!/usr/bin/env python3
"""sol-panel yerlesim betigi.
  yerlesim.sh liste        -> etkin calisma alani icin onerileri JSON olarak yazar
  yerlesim.sh oto          -> listenin ilk onerisini uygular
  yerlesim.sh <duzen-adi>  -> verilen duzeni uygular
  yerlesim.sh dose         -> "Dosemeye don": floating'leri kaldirir, calisma alani layout'unu dwindle'a dondurur
Mekanik: pencereler GERCEK dosenir. Calisma alani layout'u Hyprland Lua ozel layout'una (duzen.lua, 'lua:sol-duzen4-a/b')
cevrilir; hedef dikdortgenleri layout'un kendisi hesaplar (gaps/reserved dahil). Floating yapilmaz; onceden floating
yapilmis pencereler dosemeye geri alinir. Super+Ctrl+... ile pencere tasininca layout esit izgaraya duser."""
import json, math, os, subprocess, sys, time

STATE = os.path.join(os.environ.get("XDG_RUNTIME_DIR", "/tmp"), "sol-panel-yerlesim.json")


def hc(*a):
    return subprocess.run(["hyprctl", *a], capture_output=True, text=True).stdout


def hj(*a):
    try:
        return json.loads(hc("-j", *a))
    except Exception:
        return None


def dispatch(expr):
    subprocess.run(["hyprctl", "dispatch", expr], capture_output=True, text=True)


def css_first(opt, default):
    j = hj("getoption", opt)
    try:
        return int(str(j["css"]).split()[0])
    except Exception:
        return default


def load_state():
    try:
        return json.load(open(STATE))
    except Exception:
        return {}


# ---------- duzen uretimi: dikdortgenler [x,y,w,h] (0..1), ilki = ana pencere ----------
def stack(x, y, w, h, k):
    return [[x, y + h * i / k, w, h / k] for i in range(k)]


def cols(x, y, w, h, k):
    return [[x + w * i / k, y, w / k, h] for i in range(k)]


def layouts(n):
    L = []

    def add(i, ad, r):
        L.append({"id": i, "ad": ad, "rects": r})

    if n == 1:
        add("tam", "Tam ekran", [[0, 0, 1, 1]])
        add("orta-70", "Ortada %70", [[.15, 0, .7, 1]])
        add("sol-yarim", "Sol yarım", [[0, 0, .5, 1]])
    elif n == 2:
        add("yan-50-50", "Yan yana 50/50", [[0, 0, .5, 1], [.5, 0, .5, 1]])
        add("yan-65-35", "Yan yana 65/35", [[0, 0, .65, 1], [.65, 0, .35, 1]])
        add("yan-35-65", "Yan yana 35/65", [[.35, 0, .65, 1], [0, 0, .35, 1]])
        add("ust-alt", "Üst-alt", [[0, 0, 1, .5], [0, .5, 1, .5]])
    elif n == 3:
        add("sol-buyuk-2", "Sol büyük, sağda iki", [[0, 0, .6, 1]] + stack(.6, 0, .4, 1, 2))
        add("uc-sutun", "Üç sütun", cols(0, 0, 1, 1, 3))
        add("ust-buyuk-2", "Üstte büyük, altta iki", [[0, 0, 1, .6]] + cols(0, .6, 1, .4, 2))
        add("orta-buyuk-2", "Ortada büyük", [[.25, 0, .5, 1], [0, 0, .25, 1], [.75, 0, .25, 1]])
        add("sag-buyuk-2", "Sağ büyük, solda iki", [[.4, 0, .6, 1]] + stack(0, 0, .4, 1, 2))
    elif n == 4:
        add("izgara-2x2", "2x2 ızgara", [[0, 0, .5, .5], [.5, 0, .5, .5], [0, .5, .5, .5], [.5, .5, .5, .5]])
        add("sol-buyuk-3", "Sol büyük, sağda üç", [[0, 0, .55, 1]] + stack(.55, 0, .45, 1, 3))
        add("dort-sutun", "Dört sütun", cols(0, 0, 1, 1, 4))
        add("ust-buyuk-3", "Üstte büyük, altta üç", [[0, 0, 1, .55]] + cols(0, .55, 1, .45, 3))
    elif n >= 5:
        add("ana-yigin", "Ana + yığın", [[0, 0, .6, 1]] + stack(.6, 0, .4, 1, n - 1))
        c = math.ceil(math.sqrt(n))
        r = math.ceil(n / c)
        g, left = [], n
        for row in range(r):
            k = min(c, left)
            g += cols(0, row / r, 1, 1 / r, k)
            left -= k
        add("izgara", "Izgara", [[a, b, w, h] for a, b, w, h in g])
        add("sutunlar", "Sütunlar", cols(0, 0, 1, 1, n))
        l = math.ceil((n - 1) / 2)
        add("ortali-ana", "Ortalanmış ana",
            [[.25, 0, .5, 1]] + stack(0, 0, .25, 1, l) + stack(.75, 0, .25, 1, n - 1 - l))
    return L


# ---------- ortam ----------
def ortam():
    mons = hj("monitors") or []
    mon = next((m for m in mons if m.get("focused")), mons[0] if mons else None)
    if not mon:
        return None
    sp = (mon.get("specialWorkspace") or {}).get("name") or ""
    ws = sp if sp else mon["activeWorkspace"]["name"]
    if os.environ.get("SOL_WS"):  # yalnizca test icin
        ws, sp = os.environ["SOL_WS"], ""
    return mon, ws, bool(sp)


POPUP = os.path.join(os.environ.get("XDG_RUNTIME_DIR", "/tmp"), "sol-panel-popup.json")


def popup_adresleri():
    try:
        return set(json.load(open(POPUP)))
    except Exception:
        return set()


def pencereler(mon, ws, ozel):
    """Etkin alandaki tum eslenmis pencereler (dosili + yuzen); hizli erisim acilirlari,
    sabitlenmis, tam ekran ve sinifsiz/basliksiz yardimci pencereler haric."""
    pop = popup_adresleri()
    out = []
    for c in hj("clients") or []:
        if not c.get("mapped") or c.get("hidden"):
            continue
        if c["workspace"]["name"] != ws or c.get("fullscreen") or c.get("pinned"):
            continue
        if c["address"] in pop or c["class"] == "sol.panel.terminal":
            continue
        if not c["class"] or not c["title"]:
            continue
        out.append(c)
    aw = (hj("activewindow") or {}).get("address")
    out.sort(key=lambda c: (c["address"] != aw, c["at"][0], c["at"][1]))
    return out


def alan(mon):
    sc = mon.get("scale", 1) or 1
    W, H = mon["width"] / sc, mon["height"] / sc
    rl, rt, rr, rb = mon.get("reserved", [0, 0, 0, 0])
    go = css_first("general:gaps_out", 0)
    x0 = mon["x"] + rl + go
    y0 = mon["y"] + rt + go
    return x0, y0, W - rl - rr - 2 * go, H - rt - rb - 2 * go


def hedefler(mon, rects):
    gi = css_first("general:gaps_in", 0)
    x0, y0, aw, ah = alan(mon)
    out = []
    for fx, fy, fw, fh in rects:
        l = 0 if fx < 1e-6 else gi
        t = 0 if fy < 1e-6 else gi
        r = 0 if fx + fw > 1 - 1e-6 else gi
        b = 0 if fy + fh > 1 - 1e-6 else gi
        x = x0 + aw * fx + l
        y = y0 + ah * fy + t
        w = aw * fw - l - r
        h = ah * fh - t - b
        out.append([round(x), round(y), round(w), round(h)])
    return out


def duzen_adi(ws):
    for w in hj("workspaces") or []:
        if w.get("name") == ws:
            return w.get("tiledLayout", "")
    return ""


def etkin_id(ws, clients):
    st = load_state()
    if st.get("ws") != ws or not duzen_adi(ws).startswith("lua:sol-duzen"):
        return ""
    if set(st.get("adresler", [])) != {c["address"] for c in clients}:
        return ""
    if any(c["floating"] for c in clients):
        return ""
    return st.get("duzen", "")


def lua_str(x):
    return json.dumps(x, ensure_ascii=False)


def cmd_liste():
    e = ortam()
    if not e:
        print(json.dumps({"n": 0, "ws": "", "etkin": "", "duzenler": []}))
        return
    mon, ws, ozel = e
    cl = pencereler(mon, ws, ozel)
    print(json.dumps({"n": len(cl), "ws": ws, "etkin": etkin_id(ws, cl), "duzenler": layouts(len(cl))},
                     ensure_ascii=False))


def unfloat(cl):
    for c in cl:
        if c["floating"]:
            dispatch("hl.dsp.window.float({action='disable', window='address:%s'})" % c["address"])


def cmd_uygula(ad):
    e = ortam()
    if not e:
        sys.exit("monitor yok")
    mon, ws, ozel = e
    cl = pencereler(mon, ws, ozel)
    L = layouts(len(cl))
    if not L:
        sys.exit("yerlestirilecek pencere yok")
    d = L[0] if ad == "oto" else next((x for x in L if x["id"] == ad), None)
    if d is None:
        sys.exit("bu pencere sayisi (%d) icin '%s' duzeni yok" % (len(cl), ad))
    unfloat(cl)  # onceden yuzen yapilmis pencereleri dosemeye geri al
    order = [c["address"] for c in cl]
    time.sleep(0.12)
    r = lua_uygula(ws, order, d["rects"])
    if os.environ.get("SOL_DEBUG"):
        print(r)
    json.dump({"ws": ws, "duzen": d["id"], "adresler": order, "rects": d["rects"]}, open(STATE, "w"))


def lua_uygula(ws, order, rects_list):
    # a ve b arasinda gecis yaparak yeniden hesaplat (dwindle'a donup hedef cogaltmasina yol acmadan)
    mevcut = duzen_adi(ws)
    hedef_layout = "lua:sol-duzen4-b" if mevcut == "lua:sol-duzen4-a" else "lua:sol-duzen4-a"
    rects = "{" + ",".join("{%s}" % ",".join(repr(round(v, 4)) for v in r) for r in rects_list) + "}"
    code = "\n" + open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "duzen.lua")).read()
    code += "\nSOL_DUZEN[%s] = {ilk = true, order = {%s}, rects = %s}\n" % (
        lua_str(ws), ",".join(lua_str(a) for a in order), rects)
    code += "hl.workspace_rule({workspace = %s, layout = '%s'})\n" % (lua_str(ws), hedef_layout)
    return hc("eval", code)


def cmd_geri():
    """Config yeniden yuklenince Hyprland calisma alani kurallarini ve Lua layout'larini sifirlar:
    kayitli duzen hala gecerliyse (ayni pencere kumesi, floating yok) yeniden kur."""
    st = load_state()
    ws = st.get("ws")
    if not ws or not st.get("rects") or duzen_adi(ws).startswith("lua:sol-duzen"):
        return
    cl = [c for c in (hj("clients") or []) if c.get("mapped") and c["workspace"]["name"] == ws
          and c["address"] in set(st["adresler"])]
    if {c["address"] for c in cl} != set(st["adresler"]) or any(c["floating"] for c in cl):
        return
    lua_uygula(ws, st["adresler"], st["rects"])


def cmd_dose():
    e = ortam()
    if not e:
        sys.exit("monitor yok")
    mon, ws, ozel = e
    cl = pencereler(mon, ws, ozel)
    unfloat(cl)
    hc("eval", "hl.workspace_rule({workspace = %s, layout = 'dwindle'})" % lua_str(ws))
    try:
        os.remove(STATE)
    except OSError:
        pass


if __name__ == "__main__":
    a = sys.argv[1] if len(sys.argv) > 1 else "liste"
    if a == "liste":
        cmd_liste()
    elif a == "geri":
        cmd_geri()
    elif a == "dose":
        cmd_dose()
    else:
        cmd_uygula(a)
