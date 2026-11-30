#!/usr/bin/env python3
"""sol-panel hizli erisim: terminal | dosya | claude  -> ekran ortasinda kucuk yuzen pencere."""
import json, os, subprocess, sys, time

OR_, OH = 0.55, 0.60


def hj(*a):
    try:
        return json.loads(subprocess.run(["hyprctl", "-j", *a], capture_output=True, text=True).stdout)
    except Exception:
        return None


def dispatch(expr):
    subprocess.run(["hyprctl", "dispatch", expr], capture_output=True, text=True)


def mon():
    ms = hj("monitors") or []
    m = next((m for m in ms if m.get("focused")), ms[0])
    sp = (m.get("specialWorkspace") or {}).get("name") or ""
    return m, (sp if sp else m["activeWorkspace"]["name"])


def geo(m):
    sc = m.get("scale", 1) or 1
    W, H = m["width"] / sc, m["height"] / sc
    w, h = round(W * OR_), round(H * OH)
    return round(m["x"] + (W - w) / 2), round(m["y"] + (H - h) / 2), w, h


def yerlestir(addr, m, ws=None):
    isaretle(addr)
    x, y, w, h = geo(m)
    sel = "address:" + addr
    if ws is not None:
        dispatch("hl.dsp.window.move({workspace='%s', follow=false, window='%s'})" % (ws, sel))
    c = next((c for c in hj("clients") or [] if c["address"] == addr), None)
    if c and c["floating"]:  # yüzen yok: döşemeye al
        dispatch("hl.dsp.window.float({action='disable', window='%s'})" % sel)
    dispatch("hl.dsp.focus({window='%s'})" % sel)


def isaretle(addr):
    p = os.path.join(os.environ.get("XDG_RUNTIME_DIR", "/tmp"), "sol-panel-popup.json")
    try:
        l = json.load(open(p))
    except Exception:
        l = []
    var = {c["address"] for c in hj("clients") or []}
    l = [a for a in l if a in var] + [addr]
    json.dump(l, open(p, "w"))


def adresler():
    return {c["address"] for c in hj("clients") or []}


def bekle(oncekiler, sinif=None, sn=10):
    t = time.time() + sn
    while time.time() < t:
        for c in hj("clients") or []:
            if c["address"] not in oncekiler and c.get("mapped") and (sinif is None or c["class"] == sinif):
                return c["address"]
        time.sleep(0.15)
    return None


def main():
    a = sys.argv[1] if len(sys.argv) > 1 else ""
    m, ws = mon()
    x, y, w, h = geo(m)
    if a == "terminal":
        # Ayri surec + ayirt edici app-id; pencere kurallari exec kuraliyla verilir (rules.lua gerekmez)
        r = "{float=false}"
        dispatch("hl.dsp.exec_cmd('ghostty --class=sol.panel.terminal --gtk-single-instance=false', %s)" % r)
    elif a == "dosya":
        once = adresler()
        subprocess.Popen(["dolphin", "--new-window"], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL,
                         start_new_session=True)
        ad = bekle(once, "org.kde.dolphin")
        if ad:
            yerlestir(ad, m)
    elif a == "claude":
        # Mevcut Claude pencerelerine dokunmadan: Chrome --app penceresi (yeni pencere adresten yakalanir)
        once = adresler()
        subprocess.Popen(["google-chrome-stable", "--app=https://claude.ai/new", "--class=sol.panel.claude"],
                         stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, start_new_session=True)
        ad = bekle(once, None, 15)
        if ad:
            yerlestir(ad, m)
    else:
        sys.exit("kullanim: hizli.py terminal|dosya|claude")


main()
