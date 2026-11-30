#!/usr/bin/env python3
# Profil fotoğrafı için dosya seçici: xdg-desktop-portal FileChooser.OpenFile.
# Seçilen yolu stdout'a yazar; iptalde boş çıkar.
import sys
import dbus
from dbus.mainloop.glib import DBusGMainLoop
from gi.repository import GLib
from urllib.parse import unquote

DBusGMainLoop(set_as_default=True)
bus = dbus.SessionBus()
loop = GLib.MainLoop()
sonuc = []

portal = bus.get_object("org.freedesktop.portal.Desktop", "/org/freedesktop/portal/desktop")
chooser = dbus.Interface(portal, "org.freedesktop.portal.FileChooser")

ad = bus.get_unique_name()[1:].replace(".", "_")
jeton = "sagpanel%d" % GLib.get_monotonic_time()
istek_yolu = "/org/freedesktop/portal/desktop/request/%s/%s" % (ad, jeton)

def cevap(kod, sonuclar):
    if kod == 0:
        for u in sonuclar.get("uris", []):
            if str(u).startswith("file://"):
                sonuc.append(unquote(str(u)[7:]))
    loop.quit()

bus.add_signal_receiver(cevap, "Response", "org.freedesktop.portal.Request",
                        path=istek_yolu)

secenekler = {
    "handle_token": jeton,
    "modal": False,
    "filters": dbus.Array([dbus.Struct((
        "Resim dosyaları",
        dbus.Array([
            dbus.Struct((0, "image/png"), signature="us"),
            dbus.Struct((0, "image/jpeg"), signature="us"),
            dbus.Struct((0, "image/webp"), signature="us"),
            dbus.Struct((0, "image/gif"), signature="us"),
        ], signature="(us)")), signature="sa(us)")], signature="(sa(us))"),
}
chooser.OpenFile("", "Profil fotoğrafı seç", dbus.Dictionary(secenekler, signature="sv"))
GLib.timeout_add_seconds(300, loop.quit)
loop.run()
if sonuc:
    print(sonuc[0])
