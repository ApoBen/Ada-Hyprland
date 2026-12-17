// Üst ortadaki ada: boşta çalışma alanları + saat, üstüne gelince panel,
// ses/şarkı değişince ya da bildirim gelince kısa süreliğine kendini gösterir.
// Paneldeki öteki sayfalar: pencere düzenleri (~/.local/bin/duzen) ve ada ayarları (~/.config/ada.json).
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Hyprland
import Quickshell.Bluetooth
import Quickshell.Services.Mpris
import Quickshell.Services.Notifications
import Quickshell.Services.Pipewire
import Quickshell.Services.SystemTray
import Quickshell.Services.UPower

Scope {
    id: ada
    required property var renk
    readonly property string simge: "AtkynsonMono Nerd Font Propo"

    readonly property var cikis: Pipewire.defaultAudioSink
    readonly property real ses: cikis?.audio?.volume ?? 0
    readonly property bool sessiz: cikis?.audio?.muted ?? false
    readonly property var calan: {
        const p = Mpris.players.values;
        return p.find(x => x.isPlaying) ?? p.find(x => x.trackTitle) ?? null;
    }
    property real islemci: 0
    property real bellek: 0
    property string olay: ""   // "ses" | "sarki" | "bildirim": kısa süreli gösterim
    property var bildirim: null
    readonly property var bekleyen: bildirimler.trackedNotifications.values.filter(n => !n.transient).reverse()
    property bool oyun: false
    property int kayitSn: -1  // ekran kaydı kaç saniyedir sürüyor, -1 = kayıt yok ("ekran" komutu bildirir)
    readonly property string kayitYazi: `${Math.floor(kayitSn / 60)}:${String(kayitSn % 60).padStart(2, "0")}`
    Timer { interval: 1000; repeat: true; running: ada.kayitSn >= 0; onTriggered: ada.kayitSn++ }
    IpcHandler { target: "ada"; function kayit(suruyor: bool): void { ada.kayitSn = suruyor ? 0 : -1; } }

    // --- ayarlar: panelde ayar düğmesi ---
    FileView {
        path: Quickshell.env("HOME") + "/.config/ada.json"
        watchChanges: true
        onFileChanged: reload()
        onAdapterUpdated: writeAdapter()
        JsonAdapter {
            id: ayar
            property bool dalga: true
            property int dalgaSinir: 10       // dakika; daha uzun medya müzik sayılmaz, 0 = hepsi
            property bool kapakRengi: true
            property bool alanlar: true
            property bool saat: true
            property bool muzik: true
            property bool bildirim: true
            property bool pil: false
            property bool kart: true
            property bool sesOlayi: true
            property bool sarkiOlayi: true
            property int seriHiz: 115200
            property list<string> gizliTepsi: []
        }
    }

    // --- müzik dalgası ---
    // Spotify hep müziktir; ötekilerde video ile müziği süre ayırır, süresi bilinmeyen (canlı yayın) yalnız "hepsi"nde görünür
    readonly property bool muzikCaliyor: {
        if (!ayar.dalga || oyun || !calan?.isPlaying) return false;
        if (!ayar.dalgaSinir || /spotify/i.test(calan.identity + calan.dbusName)) return true;
        return calan.lengthSupported && calan.length > 0 && calan.length <= ayar.dalgaSinir * 60;
    }
    property var solDizi: Array(36).fill(0)
    property var sagDizi: Array(36).fill(0)
    property real faz: 0
    property real enAz: 0
    property real enCok: 0.05
    PwNodePeakMonitor { id: tepe; node: ada.cikis; enabled: ada.muzikCaliyor }
    Timer {
        interval: 33; repeat: true; running: ada.muzikCaliyor
        onTriggered: {
            const p = tepe.peaks, sol = p[0] ?? 0, sag = p[1] ?? sol, t = Math.max(sol, sag);
            // sesin düzeyine değil oynamasına bak: kısık seste de yüksek seste de dalga aynı canlılıkta
            ada.enCok = Math.max(t, ada.enCok * 0.995, 0.001);
            ada.enAz = Math.min(t, ada.enAz + (ada.enCok - ada.enAz) * 0.01);
            const olcek = (x, once) => once + ((Math.max(0, x - ada.enAz) / Math.max(0.001, ada.enCok - ada.enAz)) - once) * 0.45;
            ada.solDizi = [olcek(sol, ada.solDizi[0]), ...ada.solDizi.slice(0, -1)];
            ada.sagDizi = [olcek(sag, ada.sagDizi[0]), ...ada.sagDizi.slice(0, -1)];
            ada.faz += 0.22;
        }
    }
    readonly property string kapak: calan?.trackArtUrl ?? ""
    property url kapakDosyasi: ""
    onKapakChanged: {
        kapakDosyasi = "";
        if (kapak.startsWith("file://")) kapakDosyasi = kapak;
        else if (/^https?:\/\//.test(kapak)) { kapakIndir.running = false; kapakIndir.adres = kapak; kapakIndir.running = true; }
    }
    Process {
        id: kapakIndir
        property string adres
        readonly property string yol: Quickshell.env("XDG_RUNTIME_DIR") + "/ada-kapak"
        command: ["curl", "-sfL", "--proto", "=https,http", "--max-time", "10", "--max-filesize", "5000000", "-o", yol, "--", adres]
        onExited: kod => { if (kod === 0 && adres === ada.kapak) ada.kapakDosyasi = "file://" + yol + "?" + Date.now(); }
    }
    ColorQuantizer { id: nicele; source: ada.kapakDosyasi; depth: 3; rescaleSize: 48 }
    // Kapağın en canlı iki rengi, siyah üstünde görünecek kadar parlatılmış. Kapak yoksa şarkı adından sabit bir renk
    readonly property var dalgaRenkleri: {
        if (!ayar.kapakRengi) return [renk.fg, renk.border];
        const parlat = c => Qt.hsva(Math.max(0, c.hsvHue), c.hsvSaturation < 0.15 ? c.hsvSaturation : Math.max(0.5, c.hsvSaturation), Math.max(0.85, c.hsvValue), 1);
        const k = kapakDosyasi.toString() ? [...nicele.colors].sort((a, b) => b.hsvSaturation * b.hsvValue - a.hsvSaturation * a.hsvValue) : [];
        if (k.length) return [parlat(k[0]), parlat(k.find(c => Math.abs(c.hsvHue - k[0].hsvHue) > 0.06 && c.hsvSaturation > 0.25) ?? k[1] ?? k[0])];
        let h = 0;
        for (const x of calan?.trackTitle ?? "") h = (h * 31 + x.charCodeAt(0)) % 360;
        return [Qt.hsva(h / 360, 0.6, 1, 1), Qt.hsva(((h + 35) % 360) / 360, 0.75, 0.9, 1)];
    }

    // --- takılı kartlar (ESP32 vb.): ~/.local/bin/seri ---
    property var kartlar: []
    Process {
        id: kartBak
        running: true
        command: [Quickshell.env("HOME") + "/.local/bin/seri", "liste"]
        stdout: StdioCollector { onStreamFinished: {
            let y; try { y = JSON.parse(text); } catch (e) { return; }
            const yeni = y.some(k => !ada.kartlar.some(e => e.port === k.port));
            ada.kartlar = y;
            if (yeni) ada.goster("kart");
        } }
    }
    // pdeathsig: ada ölürse izleyici arkada kalmasın
    Process { running: true; command: ["setpriv", "--pdeathsig", "TERM", "stdbuf", "-oL", "udevadm", "monitor", "--udev", "--subsystem-match=tty"]; stdout: SplitParser { onRead: kartBekle.restart() } }
    Timer { id: kartBekle; interval: 400; onTriggered: kartBak.running = true }
    function seriAc(k) { Quickshell.execDetached([Quickshell.env("HOME") + "/.local/bin/seri", "ac", k.port, String(ayar.seriHiz)]); }

    property bool rahatsizEtme: false  // bildirimler adayı açmaz, panelde birikir; acil olanlar yine gelir
    property bool eskiRahatsizEtme: false
    readonly property var pilli: Bluetooth.devices.values.find(d => d.connected && d.batteryAvailable) ?? null
    readonly property int pil: pilli ? Math.round(pilli.battery * 100) : -1
    property bool pilUyarildi: false
    onPilChanged: {
        if (pil < 0 || pil > 25) pilUyarildi = false;
        else if (pil <= 20 && !pilUyarildi) {
            pilUyarildi = true;
            Quickshell.execDetached(["notify-send", "-u", "critical", "-i", "audio-headphones", "Pil azaldı", `${pilli.name}: %${pil}`]);
        }
    }
    property int eskiGuc: PowerProfile.Balanced
    property var duzenler: ({ acilis: "", duzenler: [] })
    property bool hazir: false // açılışta sahte ses/şarkı bildirimi çıkmasın

    function sesSimgesi() { return sessiz || ses === 0 ? "󰝟" : ses < 0.34 ? "󰕿" : ses < 0.67 ? "󰖀" : "󰕾"; }
    function goster(ne) { if (hazir) { olay = ne; olayBitti.restart(); } }
    function calistir(komut) { Quickshell.execDetached(["hyprctl", "dispatch", `hl.dsp.exec_cmd([[${komut}]])`]); }
    function alanaGec(n) { Quickshell.execDetached(["hyprctl", "dispatch", `hl.dsp.focus({ workspace = ${n} })`]); }

    function duzen(...arg) { Quickshell.execDetached([Quickshell.env("HOME") + "/.local/bin/duzen", ...arg]); }
    function bildirimAc(n) {
        const a = n.actions.find(a => a.identifier === "default"), sinif = n.desktopEntry;
        if (a) a.invoke(); else n.dismiss();
        // bildirimi gönderen dışarıdan metin: Lua'ya yalnız düz sınıf adı geçsin
        if (/^[\w.\-]+$/.test(sinif)) Quickshell.execDetached(["hyprctl", "dispatch", `hl.dsp.focus({ window = "class:(?i)${sinif}" })`]);
    }
    function bildirimResmi(n) { return n?.image || Quickshell.iconPath(n?.appIcon || DesktopEntries.heuristicLookup(n?.desktopEntry || n?.appName || "")?.icon || "", "dialog-information"); }
    // Oyun modu: bulanıklık ve animasyon kapalı, güç performansta, bildirimler sessiz; kapanınca eskisine döner
    function oyunModu() {
        oyun = !oyun;
        if (oyun) { eskiGuc = PowerProfiles.profile; eskiRahatsizEtme = rahatsizEtme; }
        rahatsizEtme = oyun || eskiRahatsizEtme;
        PowerProfiles.profile = oyun ? PowerProfile.Performance : eskiGuc;
        Quickshell.execDetached(["hyprctl", "eval", `hl.config({ animations = { enabled = ${!oyun} }, decoration = { blur = { enabled = ${!oyun} } } })`]);
    }

    GlobalShortcut { name: "oyun"; onPressed: ada.oyunModu() }
    FileView {
        path: Quickshell.env("HOME") + "/.config/duzenler.json"
        watchChanges: true
        onFileChanged: reload()
        onLoaded: { try { ada.duzenler = JSON.parse(text()); } catch (e) {} } // yazılırken yarım okunabilir, sonraki değişiklik düzeltir
    }
    NotificationServer {
        id: bildirimler
        keepOnReload: true
        bodySupported: true
        actionsSupported: true
        imageSupported: true
        onNotification: n => {
            n.tracked = true;
            n.closed.connect(() => { if (ada.bildirim === n) { ada.bildirim = null; if (ada.olay === "bildirim") ada.olay = ""; } });
            if (bildirimler.trackedNotifications.values.length > 20) bildirimler.trackedNotifications.values[0].dismiss();
            if (ada.rahatsizEtme && n.urgency !== NotificationUrgency.Critical) return;
            ada.bildirim = n;
            ada.olay = "bildirim";
            if (n.urgency === NotificationUrgency.Critical) olayBitti.stop(); else olayBitti.restart();
        }
    }

    onSesChanged: if (ayar.sesOlayi) goster("ses")
    onSessizChanged: if (ayar.sesOlayi) goster("ses")
    Connections {
        target: ada.calan
        function onPostTrackChanged() { if (ada.calan.isPlaying && ayar.sarkiOlayi) ada.goster("sarki"); }
    }
    Timer { id: olayBitti; interval: ada.olay === "bildirim" ? 6000 : ["sarki", "kart"].includes(ada.olay) ? 3000 : 1400; onTriggered: ada.olay = "" }
    Timer { interval: 3000; running: true; onTriggered: ada.hazir = true }

    PwObjectTracker { objects: [ada.cikis] }
    SystemClock { id: saat; precision: SystemClock.Minutes }

    FileView { id: stat; path: "/proc/stat"; blockLoading: true }
    FileView { id: mem; path: "/proc/meminfo"; blockLoading: true }
    Timer {
        property var once: [0, 0]
        interval: 2500; running: true; repeat: true; triggeredOnStart: true
        onTriggered: {
            stat.reload(); mem.reload();
            const s = stat.text().split("\n")[0].trim().split(/\s+/).slice(1, 9).map(Number);
            const top = s.reduce((a, b) => a + b, 0), bos = s[3] + s[4];
            if (top > once[0]) ada.islemci = 1 - (bos - once[1]) / (top - once[0]);
            once = [top, bos];
            const m = k => Number(mem.text().match(new RegExp(k + ":\\s+(\\d+)"))?.[1] ?? 1);
            ada.bellek = 1 - m("MemAvailable") / m("MemTotal");
        }
    }

    component Simge: Text { color: ada.renk.fg; font { family: ada.simge; pixelSize: 15 } }
    component Yazi: Text { color: ada.renk.fg; textFormat: Text.PlainText; elide: Text.ElideRight; font { family: "Noto Sans"; pixelSize: 13 } }
    component Dugme: Rectangle {
        id: dg
        property string ikon
        property string yazi
        property color on: ada.renk.fg
        signal bas()
        signal sag()
        implicitWidth: ic.implicitWidth + 20; implicitHeight: 30; radius: 15
        color: Qt.alpha(ada.renk.border, fare.containsMouse ? 0.9 : 0.4)
        Behavior on color { ColorAnimation { duration: 120 } }
        Row {
            id: ic
            anchors.centerIn: parent; spacing: 6
            Simge { text: dg.ikon; color: dg.on; visible: text; anchors.verticalCenter: parent.verticalCenter }
            Yazi { text: dg.yazi; visible: text; font.pixelSize: 12; anchors.verticalCenter: parent.verticalCenter }
        }
        MouseArea { id: fare; anchors.fill: parent; hoverEnabled: true; acceptedButtons: Qt.LeftButton | Qt.RightButton; onClicked: e => e.button === Qt.RightButton ? dg.sag() : dg.bas() }
    }
    component Secenek: Dugme { // açık / kapalı ya da bir listeden seçili
        property bool secili
        implicitHeight: 26
        opacity: secili ? 1 : 0.45
        border { width: secili ? 1.5 : 0; color: ada.renk.accent }
    }
    component SesCubugu: Rectangle {
        implicitHeight: 8; radius: 4
        color: Qt.alpha(ada.renk.border, 0.6)
        Rectangle {
            width: parent.width * Math.min(1, ada.ses); height: parent.height; radius: 4
            color: ada.sessiz ? ada.renk.border : ada.renk.accent
        }
        MouseArea {
            anchors.fill: parent; anchors.margins: -8
            function ayarla(x) { if (ada.cikis?.audio) ada.cikis.audio.volume = Math.max(0, Math.min(1, (x - 8) / parent.width)); }
            onPressed: e => ayarla(e.x)
            onPositionChanged: e => ayarla(e.x)
            onWheel: e => { if (ada.cikis?.audio) ada.cikis.audio.volume = Math.max(0, Math.min(1, ada.ses + (e.angleDelta.y > 0 ? 0.05 : -0.05))); }
        }
    }

    Variants {
        model: Quickshell.screens
        PanelWindow {
            id: pencere
            required property var modelData
            readonly property var ekran: Hyprland.monitorFor(modelData)
            readonly property bool odakta: ekran?.focused ?? false
            property bool genis: false
            property string sayfa: "ana"  // "ana" | "duzen" | "ayar"
            property bool adlaniyor: false
            onGenisChanged: if (!genis) { sayfa = "ana"; adlaniyor = false; }
            // ses/şarkı bildirimi yalnız kullanılan ekranda
            readonly property string mod: genis ? "panel" : odakta && ada.olay ? ada.olay : "bosta"

            screen: modelData
            anchors.top: true
            implicitWidth: 960  // ada + iki yanında dalga
            implicitHeight: 560
            exclusiveZone: 14  // pencereler adanın biraz altından başlar
            color: "transparent"
            WlrLayershell.layer: WlrLayer.Top  // tam ekran oyun/videonun altında kalır
            WlrLayershell.namespace: "ada"
            WlrLayershell.keyboardFocus: adlaniyor ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
            mask: Region { item: govde }

            // müzik dalgaları: her biri adanın boştaki eni kadar
            Repeater {
                model: [true, false]
                Dalga {
                    required property bool modelData
                    readonly property bool gorunur: ada.muzikCaliyor && !["panel", "bildirim"].includes(pencere.mod)
                        && !ToplevelManager.toplevels.values.some(t => t.fullscreen && t.screens.includes(pencere.modelData))
                    solda: modelData
                    x: solda ? govde.x - width + 1 : govde.x + govde.width - 1
                    width: bosta.implicitWidth + 32; height: 24
                    ornekler: !visible ? [0, 0] : solda ? ada.solDizi : ada.sagDizi
                    faz: visible ? ada.faz : 0
                    renk1: ada.dalgaRenkleri[0]; renk2: ada.dalgaRenkleri[1]
                    opacity: gorunur ? 1 : 0; visible: opacity > 0
                    Behavior on opacity { NumberAnimation { duration: 400 } }
                    Behavior on renk1 { ColorAnimation { duration: 800 } }
                    Behavior on renk2 { ColorAnimation { duration: 800 } }
                }
            }

            Rectangle {
                id: govde
                anchors { top: parent.top; horizontalCenter: parent.horizontalCenter }
                width: pencere.mod === "panel" ? 600 : pencere.mod === "bosta" ? bosta.implicitWidth + 32 : pencere.mod === "bildirim" ? 440 : 340
                height: pencere.mod === "panel" ? panel.implicitHeight + 32 : pencere.mod === "bosta" ? 24 : pencere.mod === "bildirim" ? bildirimKutu.implicitHeight + 24 : 44
                bottomLeftRadius: pencere.mod === "panel" ? 24 : 13
                bottomRightRadius: bottomLeftRadius
                color: Qt.alpha(ada.renk.bg2, 0.97)
                border { width: 1; color: Qt.alpha(ada.renk.border, 0.7) }
                clip: true
                Behavior on width { NumberAnimation { duration: 320; easing.type: Easing.OutBack; easing.overshoot: 0.7 } }
                Behavior on height { NumberAnimation { duration: 320; easing.type: Easing.OutBack; easing.overshoot: 0.7 } }

                HoverHandler {
                    onHoveredChanged: hovered ? (kapan.stop(), acil.start()) : (acil.stop(), kapan.start())
                }
                Timer { id: acil; interval: 120; onTriggered: if (pencere.mod !== "bildirim") pencere.genis = true }
                Timer { id: kapan; interval: 450; onTriggered: if (!pencere.adlaniyor) pencere.genis = false }

                // --- boşta ---
                Row {
                    id: bosta
                    anchors { top: parent.top; horizontalCenter: parent.horizontalCenter }
                    height: 24; spacing: 10
                    opacity: pencere.mod === "bosta" ? 1 : 0
                    visible: opacity > 0
                    Behavior on opacity { NumberAnimation { duration: 140 } }
                    Row {
                        visible: ayar.alanlar
                        anchors.verticalCenter: parent.verticalCenter; spacing: 5
                        Repeater {
                            model: Hyprland.workspaces.values.filter(w => w.id > 0)
                            Rectangle {
                                required property var modelData
                                readonly property bool burada: pencere.ekran?.activeWorkspace?.id === modelData.id
                                width: burada ? 18 : 7; height: 7; radius: 4
                                color: modelData.urgent ? ada.renk.red : burada ? ada.renk.accent : Qt.alpha(ada.renk.fg, 0.35)
                                Behavior on width { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }
                            }
                        }
                    }
                    Yazi { visible: ayar.saat; text: Qt.formatTime(saat.date, "HH:mm"); font { bold: true; pixelSize: 13 } anchors.verticalCenter: parent.verticalCenter }
                    Yazi { visible: ada.kayitSn >= 0; text: "● " + ada.kayitYazi; color: "#ff453a"; font { bold: true; pixelSize: 13 } anchors.verticalCenter: parent.verticalCenter }
                    Simge { visible: ayar.muzik && (ada.calan?.isPlaying ?? false); text: "󰝚"; color: ada.renk.magenta ?? ada.renk.accent; font.pixelSize: 13; anchors.verticalCenter: parent.verticalCenter }
                    Simge { visible: ayar.bildirim && (ada.bekleyen.length > 0 || ada.rahatsizEtme); text: ada.rahatsizEtme ? "󰂛" : "󰂚"; color: ada.renk.yellow ?? ada.renk.accent; font.pixelSize: 13; anchors.verticalCenter: parent.verticalCenter }
                    Yazi { visible: ayar.pil && ada.pil >= 0; text: ada.pil + "%"; color: ada.pil <= 20 ? ada.renk.red ?? ada.renk.accent : ada.renk.fg; font.pixelSize: 12; anchors.verticalCenter: parent.verticalCenter }
                    Repeater {
                        model: ayar.kart ? ada.kartlar : []
                        Row {
                            required property var modelData
                            anchors.verticalCenter: parent.verticalCenter; spacing: 4
                            Simge { text: "󰘚"; color: ada.renk.green ?? ada.renk.accent; font.pixelSize: 13; anchors.verticalCenter: parent.verticalCenter }
                            Yazi { text: parent.modelData.port.replace("/dev/tty", ""); font.pixelSize: 12; anchors.verticalCenter: parent.verticalCenter }
                        }
                    }
                    Simge { visible: ada.oyun; text: "󰊴"; color: ada.renk.green ?? ada.renk.accent; font.pixelSize: 13; anchors.verticalCenter: parent.verticalCenter }
                    Simge { visible: ada.sessiz; text: "󰝟"; color: ada.renk.red ?? ada.renk.accent; font.pixelSize: 13; anchors.verticalCenter: parent.verticalCenter }
                }

                // --- bildirim: sol tık aç, sağ tık kapat ---
                RowLayout {
                    id: bildirimKutu
                    anchors { top: parent.top; left: parent.left; right: parent.right; margins: 12; leftMargin: 16; rightMargin: 16 }
                    visible: pencere.mod === "bildirim"; spacing: 12
                    Image { Layout.preferredWidth: 36; Layout.preferredHeight: 36; sourceSize: Qt.size(72, 72); fillMode: Image.PreserveAspectFit; source: ada.bildirim ? ada.bildirimResmi(ada.bildirim) : "" }
                    ColumnLayout {
                        Layout.fillWidth: true; spacing: 2
                        Yazi { text: ada.bildirim?.summary ?? ""; font.bold: true; Layout.fillWidth: true }
                        Yazi { text: ada.bildirim?.body ?? ""; visible: text; color: Qt.alpha(ada.renk.fg, 0.75); wrapMode: Text.Wrap; maximumLineCount: 3; Layout.fillWidth: true }
                    }
                }
                MouseArea {
                    anchors.fill: parent; enabled: pencere.mod === "bildirim"; visible: enabled
                    acceptedButtons: Qt.LeftButton | Qt.RightButton
                    onClicked: e => { if (ada.bildirim) e.button === Qt.LeftButton ? ada.bildirimAc(ada.bildirim) : ada.bildirim.dismiss(); }
                }

                // --- ses değişti ---
                RowLayout {
                    anchors { fill: parent; leftMargin: 18; rightMargin: 18 }
                    visible: pencere.mod === "ses"; spacing: 12
                    Simge { text: ada.sesSimgesi(); font.pixelSize: 18 }
                    SesCubugu { Layout.fillWidth: true }
                    Yazi { text: Math.round(ada.ses * 100) + "%"; Layout.preferredWidth: 38; horizontalAlignment: Text.AlignRight }
                }

                // --- şarkı değişti ---
                RowLayout {
                    anchors { fill: parent; leftMargin: 18; rightMargin: 18 }
                    visible: pencere.mod === "sarki"; spacing: 10
                    Simge { text: "󰝚"; color: ada.renk.accent; font.pixelSize: 18 }
                    Yazi { text: [ada.calan?.trackTitle, ada.calan?.trackArtist].filter(x => x).join(" — "); Layout.fillWidth: true }
                }

                // --- kart takıldı ---
                RowLayout {
                    anchors { fill: parent; leftMargin: 18; rightMargin: 18 }
                    visible: pencere.mod === "kart"; spacing: 10
                    Simge { text: "󰘚"; color: ada.renk.green ?? ada.renk.accent; font.pixelSize: 18 }
                    Yazi { text: ada.kartlar.map(k => `${k.ad} · ${k.port}`).join(", "); Layout.fillWidth: true }
                }

                // --- panel ---
                ColumnLayout {
                    id: panel
                    anchors { top: parent.top; topMargin: 14; horizontalCenter: parent.horizontalCenter }
                    width: 600 - 36
                    spacing: 12
                    opacity: pencere.mod === "panel" ? 1 : 0
                    visible: opacity > 0
                    Behavior on opacity { NumberAnimation { duration: 180 } }

                    RowLayout {
                        Layout.fillWidth: true; spacing: 6
                        Yazi { text: Qt.formatTime(saat.date, "HH:mm"); font { bold: true; pixelSize: 24 } }
                        Yazi {
                            visible: ada.kayitSn >= 0; text: `● ${ada.kayitYazi}  durdur`; color: "#ff453a"; font { bold: true; pixelSize: 14 }
                            MouseArea { anchors.fill: parent; onClicked: Quickshell.execDetached([Quickshell.env("HOME") + "/.local/bin/ekran", "video"]) }
                        }
                        Yazi { text: saat.date.toLocaleDateString(Qt.locale("tr_TR"), "d MMMM dddd"); color: Qt.alpha(ada.renk.fg, 0.7); Layout.leftMargin: 6; Layout.fillWidth: true }
                        Dugme {
                            visible: ada.pil >= 0; implicitHeight: 26
                            ikon: "󰋋"; yazi: ada.pil + "%"; on: ada.pil <= 20 ? ada.renk.red ?? ada.renk.accent : ada.renk.fg
                            onBas: ada.calistir("$HOME/.local/bin/ayarlar bluetooth")
                        }
                        Dugme {
                            implicitHeight: 26
                            ikon: ada.rahatsizEtme ? "󰂛" : "󰂚"; yazi: ada.rahatsizEtme ? "sessiz" : ""; on: ada.rahatsizEtme ? ada.renk.yellow ?? ada.renk.accent : ada.renk.fg
                            onBas: ada.rahatsizEtme = !ada.rahatsizEtme
                        }
                        Dugme { implicitHeight: 26; ikon: "󰘮"; on: pencere.sayfa === "ayar" ? ada.renk.accent : ada.renk.fg; onBas: pencere.sayfa = pencere.sayfa === "ayar" ? "ana" : "ayar" }
                        Repeater {
                            model: SystemTray.items.values.filter(t => !ayar.gizliTepsi.includes(t.id))
                            MouseArea {
                                id: tepsi
                                required property var modelData
                                implicitWidth: 26; implicitHeight: 26
                                acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
                                onClicked: e => {
                                    const n = tepsi.mapToItem(null, 0, tepsi.height + 6);
                                    if (modelData.hasMenu && (e.button === Qt.RightButton || modelData.onlyMenu)) modelData.display(pencere, n.x, n.y);
                                    else if (e.button === Qt.MiddleButton) modelData.secondaryActivate();
                                    else modelData.activate();
                                }
                                Image { anchors.centerIn: parent; width: 18; height: 18; sourceSize: Qt.size(18, 18); source: tepsi.modelData.icon }
                            }
                        }
                    }

                    // düzenler sayfası
                    ColumnLayout {
                        Layout.fillWidth: true; spacing: 8
                        visible: pencere.sayfa === "duzen"
                        RowLayout {
                            Layout.fillWidth: true; spacing: 8
                            Dugme { ikon: "󰅁"; onBas: { pencere.sayfa = "ana"; pencere.adlaniyor = false; } }
                            Yazi { text: "Düzenler"; font { bold: true; pixelSize: 15 } Layout.fillWidth: true; visible: !pencere.adlaniyor }
                            Rectangle {
                                Layout.fillWidth: true; implicitHeight: 30; radius: 15; visible: pencere.adlaniyor
                                color: Qt.alpha(ada.renk.border, 0.4); border { width: 1; color: ada.renk.accent }
                                TextInput {
                                    id: adKutu
                                    anchors { fill: parent; leftMargin: 14; rightMargin: 14 }
                                    verticalAlignment: TextInput.AlignVCenter; clip: true; maximumLength: 24
                                    color: ada.renk.fg; font { family: "Noto Sans"; pixelSize: 13 }
                                    onVisibleChanged: if (visible) { text = ""; forceActiveFocus(); }
                                    onAccepted: { if (text.trim()) ada.duzen("kaydet", text.trim()); pencere.adlaniyor = false; }
                                    Keys.onEscapePressed: pencere.adlaniyor = false
                                    Yazi { text: "Ad yaz, Enter'a bas (aynı ad üstüne yazar)"; visible: !adKutu.text; color: Qt.alpha(ada.renk.fg, 0.45); anchors.verticalCenter: parent.verticalCenter }
                                }
                            }
                            Dugme { ikon: "󰐕"; yazi: "Ekrandaki hâli kaydet"; visible: !pencere.adlaniyor; onBas: pencere.adlaniyor = true }
                        }
                        Repeater { // shortcut: 8 düzenden sonrası adaya sığmaz, o zaman kaydırmalı liste gerekir
                            model: ada.duzenler.duzenler
                            RowLayout {
                                id: satir
                                required property var modelData
                                Layout.fillWidth: true; spacing: 6
                                Dugme { ikon: "󰐊"; yazi: satir.modelData.ad; on: ada.renk.accent; onBas: { ada.duzen("kur", satir.modelData.ad); pencere.genis = false; } }
                                Repeater {
                                    model: satir.modelData.uygulamalar
                                    MouseArea { // sönük = düzen kurulurken atlanır
                                        required property var modelData
                                        required property int index
                                        implicitWidth: 28; implicitHeight: 30
                                        onClicked: ada.duzen("uygulama", satir.modelData.ad, String(index))
                                        Image { anchors.centerIn: parent; width: 22; height: 22; sourceSize: Qt.size(44, 44); opacity: parent.modelData.acik ? 1 : 0.25
                                            // uygulama listesi geç yüklenir; values okununca simge de yenilenir
                                            source: Quickshell.iconPath(DesktopEntries.applications.values.find(d => d.id === parent.modelData.komut)?.icon ?? "", "application-x-executable") }
                                    }
                                }
                                Item { Layout.fillWidth: true }
                                Dugme {
                                    readonly property bool secili: ada.duzenler.acilis === satir.modelData.ad
                                    ikon: "󰐥"; yazi: "açılışta"; on: secili ? ada.renk.green ?? ada.renk.accent : Qt.alpha(ada.renk.fg, 0.45)
                                    onBas: ada.duzen("acilis", satir.modelData.ad)
                                }
                                Dugme {
                                    property bool emin: false
                                    ikon: "󰆴"; yazi: emin ? "sil?" : ""; on: emin ? ada.renk.red ?? ada.renk.accent : Qt.alpha(ada.renk.fg, 0.45)
                                    onBas: if (emin) ada.duzen("sil", satir.modelData.ad); else { emin = true; vazgec.start(); }
                                    Timer { id: vazgec; interval: 2500; onTriggered: parent.emin = false }
                                }
                            }
                        }
                        Yazi {
                            Layout.fillWidth: true; wrapMode: Text.Wrap; color: Qt.alpha(ada.renk.fg, 0.5); font.pixelSize: 12
                            text: ada.duzenler.duzenler.length ? "Uygulama simgesine basınca düzenden çıkar, tekrar basınca girer."
                                : "Pencereleri iki ekranda istediğin gibi diz, sonra kaydet. Adına basınca aynı düzen geri gelir."
                        }
                    }

                    // ada ayarları sayfası
                    ColumnLayout {
                        Layout.fillWidth: true; spacing: 8
                        visible: pencere.sayfa === "ayar"
                        component Baslik: Yazi { color: Qt.alpha(ada.renk.fg, 0.55); font.pixelSize: 12; Layout.topMargin: 4 }
                        RowLayout {
                            spacing: 8
                            Dugme { ikon: "󰅁"; onBas: pencere.sayfa = "ana" }
                            Yazi { text: "Ada ayarları"; font { bold: true; pixelSize: 15 } }
                        }
                        Baslik { text: "Müzik dalgası" }
                        RowLayout {
                            spacing: 6
                            Secenek { yazi: ayar.dalga ? "Açık" : "Kapalı"; secili: ayar.dalga; onBas: ayar.dalga = !ayar.dalga }
                            Secenek { visible: ayar.dalga; yazi: "Kapak rengi"; secili: ayar.kapakRengi; onBas: ayar.kapakRengi = !ayar.kapakRengi }
                        }
                        Baslik { visible: ayar.dalga; text: "Şundan kısaysa müzik say (uzunlar videodur)" }
                        RowLayout {
                            visible: ayar.dalga; spacing: 6
                            Repeater {
                                model: [5, 10, 20, 0]
                                Secenek { required property int modelData; yazi: modelData ? modelData + " dk" : "Süreye bakma"; secili: ayar.dalgaSinir === modelData; onBas: ayar.dalgaSinir = modelData }
                            }
                        }
                        Baslik { text: "Adada dursun" }
                        RowLayout {
                            spacing: 6
                            Repeater {
                                model: [["alanlar", "Alanlar"], ["saat", "Saat"], ["muzik", "Müzik"], ["bildirim", "Bildirim"], ["pil", "Kulaklık pili"], ["kart", "Kart"]]
                                Secenek { required property var modelData; yazi: modelData[1]; secili: ayar[modelData[0]]; onBas: ayar[modelData[0]] = !ayar[modelData[0]] }
                            }
                        }
                        Baslik { text: "Değişince ada açılıp göstersin" }
                        RowLayout {
                            spacing: 6
                            Repeater {
                                model: [["sesOlayi", "Ses düzeyi"], ["sarkiOlayi", "Şarkı adı"]]
                                Secenek { required property var modelData; yazi: modelData[1]; secili: ayar[modelData[0]]; onBas: ayar[modelData[0]] = !ayar[modelData[0]] }
                            }
                        }
                        Baslik { text: "Tepsi simgeleri (sönük olan gizli)"; visible: SystemTray.items.values.length > 0 }
                        RowLayout {
                            spacing: 8
                            Repeater {
                                model: SystemTray.items.values
                                MouseArea {
                                    id: tg
                                    required property var modelData
                                    readonly property bool gizli: ayar.gizliTepsi.includes(modelData.id)
                                    implicitWidth: 28; implicitHeight: 28
                                    onClicked: ayar.gizliTepsi = gizli ? [...ayar.gizliTepsi].filter(i => i !== modelData.id) : [...ayar.gizliTepsi, modelData.id]
                                    Image { anchors.centerIn: parent; width: 20; height: 20; sourceSize: Qt.size(20, 20); source: tg.modelData.icon; opacity: tg.gizli ? 0.25 : 1 }
                                }
                            }
                        }
                        Baslik { text: "Seri ekran hızı" }
                        RowLayout {
                            spacing: 6
                            Repeater {
                                model: [9600, 74880, 115200, 460800, 921600]
                                Secenek { required property int modelData; yazi: modelData; secili: ayar.seriHiz === modelData; onBas: ayar.seriHiz = modelData }
                            }
                        }
                    }

                    // takılı kartlar
                    Repeater {
                        model: pencere.sayfa === "ana" ? ada.kartlar : []
                        RowLayout {
                            id: ks
                            required property var modelData
                            Layout.fillWidth: true; spacing: 10
                            Simge { text: "󰘚"; color: ada.renk.green ?? ada.renk.accent; font.pixelSize: 18 }
                            Yazi { text: `${ks.modelData.ad} · ${ks.modelData.port}`; Layout.fillWidth: true }
                            Dugme { ikon: "󰆍"; yazi: "Seri ekran"; onBas: { ada.seriAc(ks.modelData); pencere.genis = false; } }
                        }
                    }

                    // bekleyen bildirimler
                    Repeater {
                        model: pencere.sayfa === "ana" ? ada.bekleyen.slice(0, 3) : []
                        RowLayout {
                            id: bs
                            required property var modelData
                            Layout.fillWidth: true; spacing: 10
                            Image { Layout.preferredWidth: 22; Layout.preferredHeight: 22; sourceSize: Qt.size(44, 44); fillMode: Image.PreserveAspectFit; source: ada.bildirimResmi(bs.modelData) }
                            Yazi {
                                text: [bs.modelData?.summary, bs.modelData?.body].filter(x => x).join(" — ").replace(/\s+/g, " "); Layout.fillWidth: true
                                MouseArea { anchors.fill: parent; onClicked: ada.bildirimAc(bs.modelData) }
                            }
                            Dugme { ikon: "󰅖"; implicitHeight: 24; onBas: bs.modelData.dismiss() }
                        }
                    }
                    Dugme {
                        visible: pencere.sayfa === "ana" && ada.bekleyen.length > 1; Layout.alignment: Qt.AlignRight
                        yazi: ada.bekleyen.length + " bildirimi temizle"; implicitHeight: 24
                        onBas: [...bildirimler.trackedNotifications.values].forEach(n => n.dismiss())
                    }

                    RowLayout {
                        Layout.fillWidth: true; spacing: 12
                        visible: !!ada.calan && pencere.sayfa === "ana"
                        Rectangle {
                            implicitWidth: 46; implicitHeight: 46; radius: 8; clip: true
                            color: Qt.alpha(ada.renk.border, 0.5)
                            Simge { anchors.centerIn: parent; text: "󰝚"; font.pixelSize: 20 }
                            Image { anchors.fill: parent; source: ada.calan?.trackArtUrl ?? ""; fillMode: Image.PreserveAspectCrop; sourceSize: Qt.size(92, 92); asynchronous: true }
                        }
                        ColumnLayout {
                            Layout.fillWidth: true; spacing: 2
                            Yazi { text: ada.calan?.trackTitle || ada.calan?.identity || ""; font.bold: true; Layout.fillWidth: true }
                            Yazi { text: ada.calan?.trackArtist ?? ""; color: Qt.alpha(ada.renk.fg, 0.65); font.pixelSize: 12; Layout.fillWidth: true }
                        }
                        Dugme { ikon: "󰒮"; visible: ada.calan?.canGoPrevious ?? false; onBas: ada.calan.previous() }
                        Dugme { ikon: ada.calan?.isPlaying ? "󰏤" : "󰐊"; on: ada.renk.accent; onBas: ada.calan.togglePlaying() }
                        Dugme { ikon: "󰒭"; visible: ada.calan?.canGoNext ?? false; onBas: ada.calan.next() }
                    }

                    RowLayout {
                        Layout.fillWidth: true; spacing: 12
                        visible: pencere.sayfa === "ana"
                        Simge {
                            text: ada.sesSimgesi(); font.pixelSize: 18
                            MouseArea { anchors.fill: parent; anchors.margins: -6; onClicked: if (ada.cikis?.audio) ada.cikis.audio.muted = !ada.sessiz }
                        }
                        SesCubugu { Layout.fillWidth: true }
                        Yazi { text: Math.round(ada.ses * 100) + "%"; Layout.preferredWidth: 38; horizontalAlignment: Text.AlignRight }
                    }

                    RowLayout {
                        Layout.fillWidth: true; spacing: 6
                        visible: pencere.sayfa === "ana"
                        Repeater {
                            model: 5
                            Dugme {
                                required property int index
                                readonly property bool burada: pencere.ekran?.activeWorkspace?.id === index + 1
                                yazi: index + 1
                                border { width: burada ? 1.5 : 0; color: ada.renk.accent }
                                onBas: ada.alanaGec(index + 1)
                            }
                        }
                        Item { Layout.fillWidth: true }
                        Dugme { ikon: "󰍛"; yazi: Math.round(ada.islemci * 100) + "%"; onBas: ada.calistir("$HOME/.local/bin/ayarlar sistem") }
                        Dugme { ikon: ""; yazi: Math.round(ada.bellek * 100) + "%"; onBas: ada.calistir("$HOME/.local/bin/ayarlar sistem") }
                        Dugme {
                            readonly property int p: PowerProfiles.profile
                            ikon: p === PowerProfile.Performance ? "󰓅" : p === PowerProfile.PowerSaver ? "󰌪" : "󰗑"
                            on: p === PowerProfile.Performance ? ada.renk.red ?? ada.renk.accent : ada.renk.fg
                            onBas: PowerProfiles.profile = p === PowerProfile.Performance ? PowerProfile.Balanced : PowerProfile.Performance
                        }
                        Dugme { ikon: "󰕮"; onBas: pencere.sayfa = "duzen" }
                        Dugme { ikon: "󰊴"; on: ada.oyun ? ada.renk.green ?? ada.renk.accent : ada.renk.fg; onBas: ada.oyunModu() }
                        Dugme { // tık: aç/kapat, sağ tık: aygıtlar
                            readonly property bool bagli: Bluetooth.devices.values.some(d => d.connected)
                            ikon: !Bluetooth.defaultAdapter?.enabled ? "󰂲" : bagli ? "󰂱" : "󰂯"
                            yazi: Bluetooth.defaultAdapter?.enabled ? "" : "kapalı"
                            on: !Bluetooth.defaultAdapter?.enabled ? Qt.alpha(ada.renk.fg, 0.5) : bagli ? ada.renk.accent : ada.renk.fg
                            onBas: if (Bluetooth.defaultAdapter) Bluetooth.defaultAdapter.enabled = !Bluetooth.defaultAdapter.enabled
                            onSag: ada.calistir("$HOME/.local/bin/ayarlar bluetooth")
                        }
                        Dugme { ikon: "󰒓"; onBas: ada.calistir("$HOME/.local/bin/ayarlar") }
                        Dugme { ikon: "󰌾"; onBas: ada.calistir("hyprlock") }
                    }
                }
            }
        }
    }
}
