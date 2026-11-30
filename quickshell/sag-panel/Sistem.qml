// Sistem bilgisi: kullanıcı, OS, WM, uptime, CPU/RAM/disk. Yalnızca etkinken yoklar.
import QtQuick
import Quickshell
import Quickshell.Io

Item {
    id: s
    property bool etkin: false
    readonly property string kullanici: Quickshell.env("USER") || "kullanıcı"
    readonly property string wm: Quickshell.env("XDG_CURRENT_DESKTOP") || "Wayland"
    property string os: "Linux"
    property real cpu: 0
    property real ram: 0
    property real disk: 0
    property real uptimeSn: 0
    readonly property string uptimeKisa: {
        const g = Math.floor(uptimeSn / 86400), sa = Math.floor(uptimeSn % 86400 / 3600), dk = Math.floor(uptimeSn % 3600 / 60);
        const p = [];
        if (g > 0) p.push(g + " gün");
        if (sa > 0) p.push(sa + " sa");
        if (g === 0) p.push(dk + " dk");
        return p.join(" ");
    }

    property var oncekiCpu: null

    Process {
        id: p
        command: ["sh", "-c",
            "head -1 /proc/stat; awk '/^MemTotal/{print $2} /^MemAvailable/{print $2}' /proc/meminfo; " +
            "cut -d' ' -f1 /proc/uptime; df --output=size,used -B1 / | tail -1; . /etc/os-release; echo \"$PRETTY_NAME\""]
        stdout: StdioCollector {
            onStreamFinished: {
                const l = text.split("\n");
                if (l.length < 6) return;
                const c = l[0].trim().split(/\s+/).slice(1).map(Number);
                const toplam = c.reduce((x, y) => x + y, 0);
                const bos = c[3] + (c[4] || 0);
                if (s.oncekiCpu) {
                    const dt = toplam - s.oncekiCpu[0], db = bos - s.oncekiCpu[1];
                    if (dt > 0) s.cpu = Math.max(0, Math.min(1, 1 - db / dt));
                }
                s.oncekiCpu = [toplam, bos];
                const mt = parseFloat(l[1]), ma = parseFloat(l[2]);
                if (mt > 0) s.ram = 1 - ma / mt;
                s.uptimeSn = parseFloat(l[3]);
                const d = l[4].trim().split(/\s+/).map(Number);
                if (d[0] > 0) s.disk = d[1] / d[0];
                if (l[5].trim() !== "") s.os = l[5].trim();
            }
        }
    }
    Timer {
        interval: 2000; repeat: true; triggeredOnStart: true
        running: s.etkin
        onTriggered: if (!p.running) p.running = true
    }
}
