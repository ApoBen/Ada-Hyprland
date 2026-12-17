// Tüm uygulamalar: aramaya "all" yazınca açılır. Yaz = süz, ok tuşları = gez, Enter/tık = aç.
// Bir uygulamayı ötekinin üstüne sürükle = klasör. Klasörler ~/.config/uygulama-klasorleri.json içinde.
// Vicinae'de kapatılan girdiler (yardım dosyaları, kaldırıcılar) burada da görünmez.
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Hyprland
import "klasor.js" as Klasor

Scope {
    id: uyg
    required property var renk
    property bool acik: false
    property string ara: ""
    property string klasor: ""      // açık klasör, "" = ana ekran
    property var klasorler: ({})
    property bool yazilabilir: false  // dosya okunamadıysa üstüne yazma
    property string suruklenen: ""
    property string hedef: ""
    property var gizli: ({})
    readonly property var tum: {
        const gorulen = {};
        return [...DesktopEntries.applications.values]
            .filter(d => !gizli[sade(d.id)])
            .sort((x, y) => x.name.localeCompare(y.name, "tr"))
            .filter(d => { const k = d.name + d.execString; return gorulen[k] ? false : gorulen[k] = true; });
    }
    readonly property var kimlik: { const y = {}; for (const d of tum) y[d.id] = d; return y; }
    // "k:Klasör adı" ve "a:uygulama kimliği"; aramada klasörler düzleşir
    readonly property var liste: {
        const a = ara.toLocaleLowerCase("tr");
        if (a) return tum.filter(d => [d.name, d.genericName, ...d.keywords].join(" ").toLocaleLowerCase("tr").includes(a)).map(d => "a:" + d.id);
        if (klasor) return icerik(klasor).map(d => "a:" + d.id);
        const dolu = {};
        for (const ad in klasorler) for (const id of klasorler[ad]) dolu[id] = true;
        return Object.keys(klasorler).filter(ad => icerik(ad).length).sort((x, y) => x.localeCompare(y, "tr")).map(ad => "k:" + ad)
            .concat(tum.filter(d => !dolu[d.id]).map(d => "a:" + d.id));
    }
    function icerik(ad) { const ids = klasorler[ad] ?? []; return tum.filter(d => ids.includes(d.id)); }
    function kaydet(ks) {
        klasorler = ks;
        if (klasor && !(klasor in ks)) klasor = "";
        if (yazilabilir) klasorDosyasi.setText(JSON.stringify(ks, null, 2) + "\n");
        else console.warn("klasörler kaydedilmedi: uygulama-klasorleri.json bozuk");
    }
    // Sürüklenen uygulama bırakıldı. nereye: "k:..", "a:..", "disari" ya da "" (boşluk)
    function birak(ne, nereye) {
        const id = ne.slice(2);
        if (nereye === ne) return;
        if (klasor) { if (nereye === "disari") kaydet(Klasor.cikar(klasorler, id)); return; }
        if (nereye.startsWith("k:")) kaydet(Klasor.koy(klasorler, id, nereye.slice(2)));
        else if (nereye.startsWith("a:")) {
            const ad = Klasor.bosAd(klasorler, "Yeni Klasör");
            kaydet(Klasor.koy(Klasor.koy(klasorler, nereye.slice(2), ad), id, ad));
            klasor = ad;
        }
    }
    function adlandir(yeni) {
        yeni = yeni.trim();
        if (!klasor || !yeni || yeni === klasor) return;
        const eski = klasor, ad = Klasor.bosAd(klasorler, yeni);
        const ks = Klasor.adlandir(klasorler, eski, ad);
        klasor = ad; kaydet(ks);
    }
    function sec(k) { if (!k) return; if (k.startsWith("k:")) klasor = k.slice(2); else ac(kimlik[k.slice(2)]); }
    // Alt klasördeki girdiler Vicinae'de noktayla, Quickshell'de tireyle ayrılıyor.
    function sade(id) { return id.replace(/[-.\/]/g, "."); }
    function ac(d) {
        acik = false;
        if (!d) return;
        if (d.runInTerminal) Quickshell.execDetached({ command: ["kitty", ...d.command], workingDirectory: d.workingDirectory });
        else d.execute();
    }

    function degistir() { ara = ""; klasor = ""; suruklenen = ""; acik = !acik; }
    GlobalShortcut { name: "uygulamalar"; onPressed: uyg.degistir() }
    FileView {
        path: Quickshell.env("HOME") + "/.config/vicinae/settings.json"
        watchChanges: true
        onFileChanged: reload()
        onLoaded: {
            try {
                const g = JSON.parse(text().replace(/^\s*\/\/.*$/gm, "")).providers?.applications?.entrypoints ?? {};
                const y = {};
                for (const k in g) if (g[k].enabled === false) y[sade(k)] = true;
                uyg.gizli = y;
            } catch (e) { console.warn("vicinae ayarı okunamadı, tüm uygulamalar gösterilecek:", e); }
        }
    }

    FileView {
        id: klasorDosyasi
        path: Quickshell.env("HOME") + "/.config/uygulama-klasorleri.json"
        onLoaded: {
            try {
                const ks = JSON.parse(text());
                if (!Klasor.gecerli(ks)) throw "biçim yanlış";
                uyg.klasorler = ks; uyg.yazilabilir = true;
            } catch (e) { uyg.yazilabilir = false; console.warn("uygulama-klasorleri.json okunamadı:", e); }
        }
        onLoadFailed: h => uyg.yazilabilir = h === FileViewError.FileNotFound
    }

    LazyLoader {
        active: uyg.acik
        PanelWindow {
            id: pencere
            property bool dagitSor: false
            function geri() { if (uyg.klasor && !uyg.ara) uyg.klasor = ""; else uyg.acik = false; }
            Connections {
                target: uyg
                function onKlasorChanged() { izgara.currentIndex = 0; pencere.dagitSor = false; kutu.text = ""; adKutu.text = uyg.klasor; kutu.forceActiveFocus(); }
            }
            screen: Quickshell.screens.find(s => s.name === Hyprland.focusedMonitor?.name) ?? Quickshell.screens[0]
            anchors { top: true; bottom: true; left: true; right: true }
            exclusionMode: ExclusionMode.Ignore
            color: Qt.alpha(uyg.renk.bg2, 0.88)
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.namespace: "uygulamalar"
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
            MouseArea { anchors.fill: parent; onClicked: pencere.geri() }

            TextInput {
                id: kutu
                anchors { top: parent.top; topMargin: 70; horizontalCenter: parent.horizontalCenter }
                width: 500; height: 36; clip: true; focus: true
                opacity: uyg.klasor && !text ? 0 : 1  // klasör adının üstünde imleç görünmesin; visible odağı düşürürdü
                horizontalAlignment: TextInput.AlignHCenter
                color: uyg.renk.fg; font { family: "Noto Sans"; pixelSize: 22 }
                Component.onCompleted: forceActiveFocus()
                onTextChanged: { uyg.ara = text; izgara.currentIndex = 0; }
                Keys.onPressed: e => {
                    if (e.key === Qt.Key_Escape) pencere.geri();
                    else if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter) uyg.sec(uyg.liste[izgara.currentIndex]);
                    else if (e.key === Qt.Key_Down) izgara.moveCurrentIndexDown();
                    else if (e.key === Qt.Key_Up) izgara.moveCurrentIndexUp();
                    else if (e.key === Qt.Key_Left) izgara.moveCurrentIndexLeft();
                    else if (e.key === Qt.Key_Right) izgara.moveCurrentIndexRight();
                    else return;
                    e.accepted = true;
                }
                Text { anchors.centerIn: parent; text: uyg.tum.length + " uygulama, yazarak ara"; visible: !kutu.text && !uyg.klasor; color: Qt.alpha(uyg.renk.fg, 0.4); font: kutu.font }
            }
            TextInput {
                id: adKutu
                anchors.centerIn: kutu
                width: Math.max(160, contentWidth + 20); horizontalAlignment: TextInput.AlignHCenter
                visible: uyg.klasor && !uyg.ara; maximumLength: 40; selectByMouse: true
                color: uyg.renk.fg; font { family: "Noto Sans"; pixelSize: 24; bold: true }
                onActiveFocusChanged: if (activeFocus) selectAll()
                onEditingFinished: { uyg.adlandir(text); text = uyg.klasor; kutu.forceActiveFocus(); }
                Keys.onEscapePressed: { text = uyg.klasor; kutu.forceActiveFocus(); }
            }
            Text {
                anchors { top: kutu.bottom; topMargin: 2; horizontalCenter: parent.horizontalCenter }
                visible: uyg.klasor && !uyg.ara
                text: uyg.suruklenen ? "Klasörden çıkarmak için buraya bırak" : pencere.dagitSor ? "Emin misin? Dağıtmak için bir daha tıkla" : "Ada tıkla: yeniden adlandır   ·   Buraya tıkla: klasörü dağıt"
                color: Qt.alpha(uyg.renk.fg, uyg.hedef === "disari" ? 1 : 0.45); font { family: "Noto Sans"; pixelSize: 13 }
                MouseArea { anchors.fill: parent; onClicked: pencere.dagitSor ? uyg.kaydet(Klasor.dagit(uyg.klasorler, uyg.klasor)) : pencere.dagitSor = true }
            }
            GridView {
                id: izgara
                anchors { top: kutu.bottom; topMargin: 34; bottom: parent.bottom; bottomMargin: 40; horizontalCenter: parent.horizontalCenter }
                width: cellWidth * 10; cellWidth: 160; cellHeight: 138
                clip: true
                model: ScriptModel { values: uyg.liste }
                delegate: Item {
                    id: hucre
                    required property string modelData
                    required property int index
                    readonly property bool klasorMu: modelData.startsWith("k:")
                    readonly property var uygulama: klasorMu ? null : uyg.kimlik[modelData.slice(2)] ?? null
                    width: 160; height: 138
                    opacity: uyg.suruklenen === modelData ? 0.25 : 1
                    Rectangle {
                        anchors { fill: parent; margins: 6 }
                        radius: 16
                        color: hucre.GridView.isCurrentItem && !uyg.suruklenen ? Qt.alpha(uyg.renk.border, 0.55) : "transparent"
                        border { width: uyg.hedef === hucre.modelData ? 2 : 0; color: uyg.renk.fg }
                    }
                    Image {
                        visible: !hucre.klasorMu
                        anchors { top: parent.top; topMargin: 20; horizontalCenter: parent.horizontalCenter }
                        width: 56; height: 56; sourceSize: Qt.size(112, 112); asynchronous: true
                        source: hucre.uygulama ? Quickshell.iconPath(hucre.uygulama.icon, "application-x-executable") : ""
                    }
                    Rectangle {
                        visible: hucre.klasorMu
                        anchors { top: parent.top; topMargin: 16; horizontalCenter: parent.horizontalCenter }
                        width: 64; height: 64; radius: 18
                        color: Qt.alpha(uyg.renk.fg, 0.1); border { width: 1; color: Qt.alpha(uyg.renk.fg, 0.2) }
                        Grid {
                            anchors.centerIn: parent; columns: 2; spacing: 4
                            Repeater {
                                model: hucre.klasorMu ? uyg.icerik(hucre.modelData.slice(2)).slice(0, 4) : []
                                Image { required property var modelData; width: 22; height: 22; sourceSize: Qt.size(44, 44); asynchronous: true; source: Quickshell.iconPath(modelData.icon, "application-x-executable") }
                            }
                        }
                    }
                    Text {
                        anchors { top: parent.top; topMargin: 84; left: parent.left; right: parent.right; margins: 12 }
                        horizontalAlignment: Text.AlignHCenter; wrapMode: Text.Wrap; maximumLineCount: 2; elide: Text.ElideRight; textFormat: Text.PlainText
                        text: hucre.klasorMu ? hucre.modelData.slice(2) : hucre.uygulama?.name ?? ""; color: uyg.renk.fg; font { family: "Noto Sans"; pixelSize: 13 }
                    }
                    MouseArea {
                        property point ilk
                        property bool surdu: false
                        anchors.fill: parent; hoverEnabled: true; preventStealing: true
                        onPressed: e => { ilk = Qt.point(e.x, e.y); surdu = false; }
                        onPositionChanged: e => {
                            if (!pressed) { izgara.currentIndex = hucre.index; return; }
                            if (!surdu && (hucre.klasorMu || uyg.ara || Math.hypot(e.x - ilk.x, e.y - ilk.y) < 12)) return;
                            surdu = true; uyg.suruklenen = hucre.modelData;
                            const p = mapToItem(izgara, e.x, e.y);
                            hayalet.x = izgara.x + p.x - 28; hayalet.y = izgara.y + p.y - 28;
                            const i = p.y < 0 ? -1 : izgara.indexAt(p.x + izgara.contentX, p.y + izgara.contentY);
                            uyg.hedef = uyg.klasor ? (p.y < 0 ? "disari" : "") : i >= 0 && uyg.liste[i] !== hucre.modelData ? uyg.liste[i] : "";
                        }
                        onReleased: {
                            if (!surdu) return;
                            const ne = uyg.suruklenen, nereye = uyg.hedef;
                            uyg.suruklenen = ""; uyg.hedef = "";
                            Qt.callLater(() => uyg.birak(ne, nereye));  // bırakma bu hücreyi silebilir, önce olay bitsin
                        }
                        onCanceled: { uyg.suruklenen = ""; uyg.hedef = ""; }
                        onClicked: if (!surdu) uyg.sec(hucre.modelData)
                    }
                }
            }
            Image {
                id: hayalet
                visible: uyg.suruklenen !== ""
                width: 56; height: 56; sourceSize: Qt.size(112, 112); opacity: 0.9
                source: visible ? Quickshell.iconPath(uyg.kimlik[uyg.suruklenen.slice(2)]?.icon ?? "", "application-x-executable") : ""
            }
        }
    }
}
