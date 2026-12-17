// Pano geçmişi (Super+C): yaz = süz, Enter/tık = kopyala, Delete = o kaydı sil. Kayıtları cliphist tutar.
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Hyprland

Scope {
    id: pano
    required property var renk
    property bool acik: false
    property var kayitlar: []  // "numara\tönizleme" satırları
    property string ara: ""
    property int secili: 0
    readonly property var suzulen: {
        const a = ara.toLocaleLowerCase("tr");
        return kayitlar.filter(k => k.slice(k.indexOf("\t") + 1).toLocaleLowerCase("tr").includes(a)).slice(0, 200);
    }
    function ac() { ara = ""; secili = 0; acik = true; liste.running = true; }
    function yazi(k) {
        const y = k.slice(k.indexOf("\t") + 1), r = y.match(/^\[\[ binary data (.+?) (\w+) (\d+x\d+) \]\]$/);
        return r ? `Resim  ${r[3]}  ${r[2]}  ${r[1]}` : y;
    }
    // kayıt metni komuta parametre olarak gider, kabukta yorumlanmaz
    function calistir(komut, k) { Quickshell.execDetached(["sh", "-c", `printf '%s' "$1" | ${komut}`, "sh", k]); }
    function kopyala(k) { acik = false; if (k) calistir("cliphist decode | wl-copy", k); }
    function sil(k) { if (!k) return; calistir("cliphist delete", k); kayitlar = kayitlar.filter(x => x !== k); secili = Math.max(0, Math.min(secili, suzulen.length - 1)); }

    GlobalShortcut { name: "pano"; onPressed: pano.acik ? pano.acik = false : pano.ac() }
    Process {
        id: liste
        command: ["cliphist", "list"]
        stdout: StdioCollector { onStreamFinished: pano.kayitlar = text.split("\n").filter(x => x) }
    }

    LazyLoader {
        active: pano.acik
        PanelWindow {
            screen: Quickshell.screens.find(s => s.name === Hyprland.focusedMonitor?.name) ?? Quickshell.screens[0]
            anchors { top: true; bottom: true; left: true; right: true }
            exclusionMode: ExclusionMode.Ignore
            color: "transparent"
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.namespace: "pano"
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
            MouseArea { anchors.fill: parent; onClicked: pano.acik = false }

            Rectangle {
                anchors { horizontalCenter: parent.horizontalCenter; top: parent.top; topMargin: 160 }
                width: 680; height: 520; radius: 20
                color: Qt.alpha(pano.renk.bg2, 0.97)
                border { width: 1; color: Qt.alpha(pano.renk.border, 0.7) }
                MouseArea { anchors.fill: parent }

                TextInput {
                    id: kutu
                    anchors { top: parent.top; left: parent.left; right: parent.right; margins: 20 }
                    height: 28; focus: true; clip: true
                    color: pano.renk.fg; font { family: "Noto Sans"; pixelSize: 17 }
                    Component.onCompleted: forceActiveFocus()
                    onTextChanged: { pano.ara = text; pano.secili = 0; }
                    Keys.onPressed: e => {
                        const n = pano.suzulen.length;
                        if (e.key === Qt.Key_Escape) pano.acik = false;
                        else if (e.key === Qt.Key_Down) pano.secili = Math.min(n - 1, pano.secili + 1);
                        else if (e.key === Qt.Key_Up) pano.secili = Math.max(0, pano.secili - 1);
                        else if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter) pano.kopyala(pano.suzulen[pano.secili]);
                        else if (e.key === Qt.Key_Delete) pano.sil(pano.suzulen[pano.secili]);
                        else return;
                        e.accepted = true;
                    }
                    Text { text: "Panoda ara…"; visible: !kutu.text; color: Qt.alpha(pano.renk.fg, 0.4); font: kutu.font }
                }
                ListView {
                    anchors { top: kutu.bottom; topMargin: 12; left: parent.left; right: parent.right; bottom: alt.top; leftMargin: 10; rightMargin: 10; bottomMargin: 8 }
                    clip: true
                    model: pano.suzulen
                    currentIndex: pano.secili
                    highlightMoveDuration: 80
                    delegate: Rectangle {
                        id: satir
                        required property string modelData
                        required property int index
                        width: ListView.view.width; height: 36; radius: 10
                        color: index === pano.secili ? Qt.alpha(pano.renk.border, 0.6) : "transparent"
                        Text {
                            anchors { fill: parent; leftMargin: 12; rightMargin: 12 }
                            verticalAlignment: Text.AlignVCenter; elide: Text.ElideRight; textFormat: Text.PlainText
                            text: pano.yazi(satir.modelData)
                            color: pano.renk.fg; font { family: "Noto Sans"; pixelSize: 14 }
                        }
                        MouseArea { anchors.fill: parent; hoverEnabled: true; onPositionChanged: pano.secili = satir.index; onClicked: pano.kopyala(satir.modelData) }
                    }
                }
                Text {
                    id: alt
                    anchors { bottom: parent.bottom; bottomMargin: 14; horizontalCenter: parent.horizontalCenter }
                    text: "Enter kopyala   ·   Delete sil   ·   Esc kapat"
                    color: Qt.alpha(pano.renk.fg, 0.45); font { family: "Noto Sans"; pixelSize: 12 }
                }
            }
        }
    }
}
