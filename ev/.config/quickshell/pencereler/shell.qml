//@ pragma UseQApplication
// Tüm pencereler görünümü + Alt+Tab + sol üst sıcak köşe.
// Kısayollar hyprland.lua'da, renkler "tema" komutundan (renkler.json).
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Hyprland

ShellRoot {
    id: kok

    property bool acik: false
    property bool altTab: false
    property int secili: 0
    property var liste: []      // açılınca sabitlenir, gezinirken sıra oynamaz
    property var sonKullanilan: []  // en son kullanılan başta
    property var renk: ({ bg: "#1a1b26", bg2: "#16161e", fg: "#c0caf5", border: "#414868", accent: "#7aa2f7" })

    function pencereler() {
        const hepsi = ToplevelManager.toplevels.values;
        const sirali = sonKullanilan.filter(t => hepsi.includes(t));
        return sirali.concat(hepsi.filter(t => !sirali.includes(t)));
    }
    function ac(alt) {
        liste = pencereler();
        if (liste.length === 0) return;
        altTab = alt;
        secili = alt && liste.length > 1 ? 1 : 0;
        acik = true;
    }
    function kapat() { acik = false; }
    function gec(i) {
        const t = liste[i];
        kapat();
        if (t) Qt.callLater(() => t.activate());
    }
    function ilerle(n) { secili = (secili + n + liste.length) % liste.length; }
    function altTabBas(n) {
        if (acik) ilerle(n);
        else { ac(true); if (n < 0) secili = liste.length - 1; }
    }

    Connections {
        target: ToplevelManager
        function onActiveToplevelChanged() {
            const t = ToplevelManager.activeToplevel;
            if (t) kok.sonKullanilan = [t].concat(kok.sonKullanilan.filter(x => x !== t && x));
        }
    }
    Connections {
        target: ToplevelManager.toplevels
        function onValuesChanged() {
            if (!kok.acik) return;
            kok.liste = kok.liste.filter(t => ToplevelManager.toplevels.values.includes(t));
            if (kok.liste.length === 0) kok.kapat();
            else kok.secili = Math.min(kok.secili, kok.liste.length - 1);
        }
    }

    FileView {
        path: Qt.resolvedUrl("renkler.json")
        watchChanges: true
        onFileChanged: reload()
        onLoaded: kok.renk = JSON.parse(text())
    }

    Ada { renk: kok.renk }
    Pano { renk: kok.renk }
    Ekran { renk: kok.renk }
    Uygulamalar { id: uygulamalar; renk: kok.renk }
    Masaustu { renk: kok.renk; onUygulamalar: uygulamalar.degistir() }

    GlobalShortcut { name: "genel"; onPressed: kok.acik ? kok.kapat() : kok.ac(false) }
    GlobalShortcut { name: "sonraki"; onPressed: kok.altTabBas(1) }
    GlobalShortcut { name: "onceki"; onPressed: kok.altTabBas(-1) }
    GlobalShortcut { name: "birak"; onPressed: if (kok.acik && kok.altTab) kok.gec(kok.secili) }

    // Sıcak köşe: yalnız en soldaki ekranın sol üstü (diğerinde fare ekranlar arası geçerken tetiklenirdi)
    Variants {
        model: Quickshell.screens.filter(s => s.x === 0)
        PanelWindow {
            required property var modelData
            screen: modelData
            anchors { top: true; left: true }
            implicitWidth: 2
            implicitHeight: 2
            color: "transparent"
            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.namespace: "sicak-kose"
            MouseArea {
                anchors.fill: parent
                hoverEnabled: true
                onEntered: bekle.start()
                onExited: bekle.stop()
            }
            Timer {
                id: bekle
                interval: 120
                // tam ekran oyun/video sırasında tetiklenmesin
                onTriggered: if (!ToplevelManager.toplevels.values.some(t => t.fullscreen && t.screens.includes(modelData))) kok.acik ? kok.kapat() : kok.ac(false)
            }
        }
    }

    LazyLoader {
        active: kok.acik
        PanelWindow {
            id: pencere
            screen: Quickshell.screens.find(s => s.name === Hyprland.focusedMonitor?.name) ?? Quickshell.screens[0]
            anchors { top: true; bottom: true; left: true; right: true }
            exclusionMode: ExclusionMode.Ignore
            color: "transparent"
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.namespace: "pencereler"
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

            Rectangle {
                id: zemin
                anchors.fill: parent
                color: Qt.alpha(kok.renk.bg2, 0.82)
                focus: true

                readonly property int adet: kok.liste.length
                readonly property int sutun: Math.max(1, Math.ceil(Math.sqrt(adet)))
                readonly property int satir: Math.max(1, Math.ceil(adet / sutun))
                readonly property real hucreW: Math.min(620, (width - 120) / sutun)
                readonly property real hucreH: Math.min(420, (height - 120) / satir)

                Keys.onPressed: e => {
                    const yon = { [Qt.Key_Left]: -1, [Qt.Key_Right]: 1, [Qt.Key_Up]: -sutun, [Qt.Key_Down]: sutun,
                                  [Qt.Key_Tab]: 1, [Qt.Key_Backtab]: -1 }[e.key];
                    if (e.key === Qt.Key_Escape) kok.kapat();
                    else if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter || e.key === Qt.Key_Space) kok.gec(kok.secili);
                    else if (e.key === Qt.Key_Delete) kok.liste[kok.secili]?.close();
                    else if (Math.abs(yon ?? 0) === 1) kok.ilerle(yon);
                    else if (yon && kok.liste[kok.secili + yon]) kok.secili += yon;
                    e.accepted = true;
                }

                MouseArea { anchors.fill: parent; onClicked: kok.kapat() }

                Grid {
                    anchors.centerIn: parent
                    columns: zemin.sutun

                    Repeater {
                        model: kok.liste
                        Item {
                            id: hucre
                            required property var modelData
                            required property int index
                            readonly property bool secili: index === kok.secili
                            width: zemin.hucreW
                            height: zemin.hucreH

                            Rectangle {
                                anchors.fill: parent
                                anchors.margins: 10
                                radius: 10
                                color: hucre.secili ? Qt.alpha(kok.renk.border, 0.7) : Qt.alpha(kok.renk.bg, 0.7)
                                border.width: hucre.secili ? 2 : 1
                                border.color: hucre.secili ? kok.renk.accent : kok.renk.border

                                Item {
                                    id: alan
                                    anchors { fill: parent; margins: 10; bottomMargin: 38 }
                                    ScreencopyView {
                                        anchors.centerIn: parent
                                        captureSource: hucre.modelData
                                        live: true
                                        constraintSize: Qt.size(alan.width, alan.height)
                                    }
                                }
                                Row {
                                    anchors { bottom: parent.bottom; bottomMargin: 10; horizontalCenter: parent.horizontalCenter }
                                    spacing: 8
                                    Image {
                                        width: 20; height: 20
                                        sourceSize: Qt.size(20, 20)
                                        source: Quickshell.iconPath(DesktopEntries.heuristicLookup(hucre.modelData?.appId ?? "")?.icon ?? "", "application-x-executable")
                                    }
                                    Text {
                                        width: Math.min(implicitWidth, hucre.width - 80)
                                        text: hucre.modelData?.title || hucre.modelData?.appId || ""
                                        textFormat: Text.PlainText
                                        elide: Text.ElideRight
                                        color: kok.renk.fg
                                        font { family: "Noto Sans"; pixelSize: 14 }
                                    }
                                }
                            }
                            MouseArea {
                                anchors.fill: parent
                                hoverEnabled: true
                                acceptedButtons: Qt.LeftButton | Qt.MiddleButton
                                onPositionChanged: kok.secili = hucre.index
                                onClicked: m => m.button === Qt.MiddleButton ? hucre.modelData.close() : kok.gec(hucre.index)
                            }
                        }
                    }
                }
            }
        }
    }
}
