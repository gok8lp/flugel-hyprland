#!/usr/bin/env python3
"""Hava verisini yerel Dux/DMS arka ucundan (unix soket, weather.get) okur ve sade JSON basar.
Koordinat: ~/.config/dms/settings.json / ~/.local/state/dms/session.json içinde kayıtlıysa o; yoksa Dux'un
kendi varsayılanı (üst çubuğun gösterdiği konum). Kişisel veri başka yere gönderilmez."""
import glob, json, os, socket, sys

def koordinat():
    for yol in ("~/.config/dms/settings.json", "~/.local/state/dms/session.json"):
        try:
            d = json.load(open(os.path.expanduser(yol)))
            a = d.get("weatherCoordinates")
            if a:
                la, lo = [float(x) for x in a.split(",")]
                return la, lo, d.get("weatherLocation") or ""
        except Exception:
            pass
    return 40.7128, -74.0060, "New York, NY"   # Dux varsayılanı

try:
    la, lo, sehir = koordinat()
    soketler = glob.glob(os.environ["XDG_RUNTIME_DIR"] + "/dms-*.sock")
    s = socket.socket(socket.AF_UNIX); s.settimeout(25); s.connect(soketler[0])
    f = s.makefile("rw"); f.readline()
    f.write(json.dumps({"id": 7, "method": "weather.get", "params": {"latitude": la, "longitude": lo, "providers": ["openmeteo"]}}) + "\n"); f.flush()
    while True:
        r = json.loads(f.readline())
        if r.get("id") == 7: break
    fc = r["result"]["forecast"]; c = fc["current"]; dl = fc["daily"]
    print(json.dumps({
        "ok": True, "sehir": sehir, "temp": c["temperature_2m"], "hissedilen": c.get("apparent_temperature"),
        "nem": c.get("relative_humidity_2m"), "ruzgar": c.get("wind_speed_10m"), "basinc": c.get("surface_pressure"),
        "gunduz": bool(c.get("is_day", 1)), "kod": c.get("weather_code", 0),
        "dogus": dl["sunrise"][0][11:16], "batis": dl["sunset"][0][11:16],
        "gunler": [{"t": dl["time"][i], "k": dl["weather_code"][i], "mn": dl["temperature_2m_min"][i], "mx": dl["temperature_2m_max"][i]} for i in range(min(6, len(dl["time"])))]
    }))
except Exception as e:
    print(json.dumps({"ok": False, "hata": str(e)}))
