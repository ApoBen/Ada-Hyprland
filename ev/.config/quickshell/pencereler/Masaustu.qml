// Boş masaüstüne sağ tık menüsü. Duvar kâğıdının hemen üstünde saydam bir katman sağ tıkı yakalar; pencerelerin altında kalır.
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

Scope {
    id: masa
    required property var renk
    signal uygulamalar
    property var ekran: null  // menü açıkken açıldığı ekran
    property point yer
    readonly property string ev: Quickshell.env("HOME")
    // [simge, ad, komut]; boş satır = çizgi
    readonly property var maddeler: [
        [0xF003B, "Uygulamalar", null],
        [0xF024B, "Dosyalar", ["dolphin"]],
        [0xF018D, "Terminal", ["kitty", "-d", ev]],
        [],
        [0xF0100, "Ekran görüntüsü / kayıt", [ev + "/.local/bin/ekran", "ac"]],
        [0xF0570, "Pencere düzenleri", [ev + "/.local/bin/duzen"]],
        [],
        [0xF0976, "Sıradaki duvar kâğıdı", [ev + "/.local/bin/tema", "duvar"]],
        [0xF03D8, "Tema", [ev + "/.local/bin/tema"]],
        [0xF030C, "Kısayollar", [ev + "/.local/bin/ayarlar", "kısayollar"]],
        [0xF0493, "Ayarlar", [ev + "/.local/bin/ayarlar"]]
    ]
    function ac(e, x, y) { yer = Qt.point(x, y); ekran = e; }
    function sec(komut) { ekran = null; if (komut) Quickshell.execDetached(komut); else uygulamalar(); }

    IpcHandler {
        target: "masaustu"
        function ac(x: int, y: int): void { masa.ac(Quickshell.screens[0], x, y); }
        function kapat(): void { masa.ekran = null; }
    }

    Variants {
        model: Quickshell.screens
        PanelWindow {
            required property var modelData
            screen: modelData
            anchors { top: true; bottom: true; left: true; right: true }
            exclusionMode: ExclusionMode.Ignore
            color: "transparent"
            WlrLayershell.layer: WlrLayer.Bottom
            WlrLayershell.namespace: "masaustu"
            MouseArea { anchors.fill: parent; acceptedButtons: Qt.RightButton; onClicked: e => masa.ac(modelData, e.x, e.y) }
        }
    }

    LazyLoader {
        active: masa.ekran !== null
        PanelWindow {
            id: pencere
            screen: masa.ekran
            anchors { top: true; bottom: true; left: true; right: true }
            exclusionMode: ExclusionMode.Ignore
            color: "transparent"
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.namespace: "masaustu-menu"
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
            MouseArea {
                anchors.fill: parent; acceptedButtons: Qt.LeftButton | Qt.RightButton
                onClicked: e => { if (e.button === Qt.RightButton) masa.yer = Qt.point(e.x, e.y); else masa.ekran = null; }
            }
            Rectangle {
                x: Math.max(8, Math.min(masa.yer.x, pencere.width - width - 8))
                y: Math.max(8, Math.min(masa.yer.y, pencere.height - height - 8))
                width: 250; height: liste.height + 12; radius: 16
                focus: true; Keys.onEscapePressed: masa.ekran = null
                color: Qt.alpha(masa.renk.bg2, 0.96); border { width: 1; color: Qt.alpha(masa.renk.fg, 0.2) }
                MouseArea { anchors.fill: parent; acceptedButtons: Qt.LeftButton | Qt.RightButton }
                Column {
                    id: liste
                    x: 6; y: 6; width: parent.width - 12
                    Repeater {
                        model: masa.maddeler
                        Rectangle {
                            id: satir
                            required property var modelData
                            readonly property bool cizgi: modelData.length === 0
                            width: liste.width; height: cizgi ? 9 : 34; radius: 10
                            color: !cizgi && fare.containsMouse ? Qt.alpha(masa.renk.fg, 0.14) : "transparent"
                            Rectangle { visible: satir.cizgi; anchors.verticalCenter: parent.verticalCenter; x: 8; width: parent.width - 16; height: 1; color: Qt.alpha(masa.renk.fg, 0.15) }
                            Text { visible: !satir.cizgi; x: 10; anchors.verticalCenter: parent.verticalCenter; text: satir.cizgi ? "" : String.fromCodePoint(satir.modelData[0]); color: masa.renk.fg; font { family: "AtkynsonMono Nerd Font Propo"; pixelSize: 17 } }
                            Text { visible: !satir.cizgi; x: 40; anchors.verticalCenter: parent.verticalCenter; text: satir.cizgi ? "" : satir.modelData[1]; color: masa.renk.fg; font { family: "Noto Sans"; pixelSize: 13 } }
                            MouseArea { id: fare; anchors.fill: parent; enabled: !satir.cizgi; hoverEnabled: true; onClicked: masa.sec(satir.modelData[2]) }
                        }
                    }
                }
            }
        }
    }
}
