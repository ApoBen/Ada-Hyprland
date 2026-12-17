// Ekran görüntüsü / kayıt seçim ekranı (Super+S, S ya da Super+Print). Üstte tür, altta hedef; hedefe tıklayınca ~/.local/bin/ekran çalışır.
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Hyprland

Scope {
    id: ekran
    required property var renk
    property bool acik: false
    property string tur: "duzenle"
    property string donuk: ""  // tuşa basıldığı andaki görüntü; doluyken ekranları örter
    readonly property int solX: Math.min(...Quickshell.screens.map(s => s.x))
    readonly property int ustY: Math.min(...Quickshell.screens.map(s => s.y))
    // görüntüde örtü kalır, betik aynı donmuş görüntüden keser; video canlı ekrandan seçilir
    function calistir(...arg) { acik = false; if (arg[0] === "video" || arg[0] === "gif") donuk = ""; Quickshell.execDetached([Quickshell.env("HOME") + "/.local/bin/ekran", ...arg]); }

    IpcHandler {
        target: "ekran"
        function ac(): void { ekran.tur = "duzenle"; ekran.acik = true; }
        function kapat(): string { ekran.acik = false; return ekran.donuk ? "donuk" : ""; }
        function dondur(yol: string): void { ekran.donuk = ""; ekran.donuk = yol; }
        function coz(): void { ekran.donuk = ""; }
    }
    function vazgec() { acik = false; donuk = ""; }

    Variants {
        model: ekran.donuk ? Quickshell.screens : []
        PanelWindow {
            required property var modelData
            screen: modelData
            anchors { top: true; bottom: true; left: true; right: true }
            exclusionMode: ExclusionMode.Ignore
            color: "black"
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.namespace: "ekran-donuk"
            Image {
                x: ekran.solX - modelData.x; y: ekran.ustY - modelData.y
                width: Math.max(...Quickshell.screens.map(s => s.x + s.width)) - ekran.solX
                height: Math.max(...Quickshell.screens.map(s => s.y + s.height)) - ekran.ustY
                source: "file://" + ekran.donuk; cache: false; smooth: false
            }
            MouseArea { anchors.fill: parent; onClicked: ekran.vazgec() }  // betik yarıda kalırsa ekran örtülü kalmasın
        }
    }

    component Dugme: Rectangle {
        id: dugme
        property int simge
        property string yazi
        property bool secili: false
        signal bas
        width: 104; height: 84; radius: 14
        color: secili ? ekran.renk.fg : fare.containsMouse ? Qt.alpha(ekran.renk.fg, 0.18) : Qt.alpha(ekran.renk.fg, 0.07)
        Column {
            anchors.centerIn: parent; spacing: 6
            Text { anchors.horizontalCenter: parent.horizontalCenter; text: String.fromCodePoint(dugme.simge); color: dugme.secili ? ekran.renk.bg : ekran.renk.fg; font { family: "AtkynsonMono Nerd Font Propo"; pixelSize: 30 } }
            Text { anchors.horizontalCenter: parent.horizontalCenter; text: dugme.yazi; color: dugme.secili ? ekran.renk.bg : ekran.renk.fg; font { family: "Noto Sans"; pixelSize: 13 } }
        }
        MouseArea { id: fare; anchors.fill: parent; hoverEnabled: true; onClicked: dugme.bas() }
    }

    LazyLoader {
        active: ekran.acik
        PanelWindow {
            screen: Quickshell.screens.find(s => s.name === Hyprland.focusedMonitor?.name) ?? Quickshell.screens[0]
            anchors { top: true; bottom: true; left: true; right: true }
            exclusionMode: ExclusionMode.Ignore
            color: "#66000000"
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.namespace: "ekran-sec"
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
            MouseArea { anchors.fill: parent; onClicked: ekran.vazgec() }
            Rectangle {
                anchors.centerIn: parent
                width: icerik.width + 32; height: icerik.height + 32; radius: 22
                focus: true; Keys.onEscapePressed: ekran.vazgec()
                color: Qt.alpha(ekran.renk.bg2, 0.96); border { width: 1; color: Qt.alpha(ekran.renk.fg, 0.2) }
                MouseArea { anchors.fill: parent }  // kutunun boşluğuna tıklamak kapatmasın
                Column {
                    id: icerik
                    anchors.centerIn: parent; spacing: 14
                    Row {
                        anchors.horizontalCenter: parent.horizontalCenter; spacing: 8
                        Repeater {
                            model: [["duzenle", 0xF0100, "Görüntü"], ["video", 0xF0567, "Video"], ["gif", 0xF0D78, "GIF"]]
                            Dugme { required property var modelData; simge: modelData[1]; yazi: modelData[2]; secili: ekran.tur === modelData[0]; onBas: ekran.tur = modelData[0] }
                        }
                    }
                    Rectangle { width: parent.width; height: 1; color: Qt.alpha(ekran.renk.fg, 0.15) }
                    Row {
                        anchors.horizontalCenter: parent.horizontalCenter; spacing: 8
                        Repeater {
                            model: [["alan", 0xF019E, "Alan"], ["pencere", 0xF0614, "Pencere"], ["ekran", 0xF0379, "Ekran"]]
                            Dugme { required property var modelData; simge: modelData[1]; yazi: modelData[2]; onBas: ekran.calistir(ekran.tur, modelData[0]) }
                        }
                        Dugme { simge: 0xF113D; yazi: "Yazıyı kopyala"; onBas: ekran.calistir("yazi") }
                    }
                }
            }
        }
    }
}
