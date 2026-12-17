// Adanın bir yanındaki müzik dalgası: en yeni ses adanın dibinde doğar, dışa doğru akıp söner.
import QtQuick
import QtQuick.Shapes

Item {
    id: dalga
    property var ornekler: []        // 0..1, ilk eleman en yeni
    property color renk1: "white"
    property color renk2: "gray"
    property real faz: 0
    property bool solda: false
    function cizgi(guc, kayma) {
        const n = ornekler.length, p = [Qt.point(0, 0)];
        for (let i = 0; i < n; i++) {
            const t = i / (n - 1), zarf = Math.sin(Math.PI * Math.min(1, (t + 0.08) / 0.3) / 2) * (1 - t) ** 0.8;
            p.push(Qt.point(t * width, height * guc * zarf * (0.12 + 0.88 * ornekler[i]) * (0.72 + 0.28 * Math.sin(t * 16 - faz + kayma))));
        }
        p.push(Qt.point(width, 0), Qt.point(0, 0));
        return p;
    }
    transform: Scale { origin.x: dalga.width / 2; xScale: dalga.solda ? -1 : 1 }
    component Renk: LinearGradient {
        property real opak: 1
        x1: 0; y1: 0; x2: dalga.width; y2: 0
        GradientStop { position: 0; color: Qt.alpha(dalga.renk1, opak) }
        GradientStop { position: 0.6; color: Qt.alpha(dalga.renk2, opak * 0.85) }
        GradientStop { position: 1; color: Qt.alpha(dalga.renk2, 0) }
    }
    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer
        ShapePath { strokeWidth: -1; fillGradient: Renk { opak: 0.35 } PathPolyline { path: dalga.cizgi(1, 2.4) } }
        ShapePath { strokeWidth: -1; fillGradient: Renk { opak: 0.95 } PathPolyline { path: dalga.cizgi(0.72, 0) } }
    }
}
