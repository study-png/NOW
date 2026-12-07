import QtQuick
import QtQuick.Shapes

Item {
    id: root
    property string glyph: ""
    property color color: Tone.accentInk
    implicitWidth: 18
    implicitHeight: 18

    readonly property var outlines: ({
        timer: "M12 5.5a7.6 7.6 0 1 0 0 15.2a7.6 7.6 0 0 0 0-15.2m0 3.7v4.1l2.9 1.9M10 2.8h4m4.6 3.7l1.2-1.2",
        clock: "M12 3.5a8.5 8.5 0 1 0 0 17a8.5 8.5 0 0 0 0-17m0 4.3v4.6l2.8 1.9",
        list: "M7 4h10q3 0 3 3v10q0 3-3 3H7q-3 0-3-3V7q0-3 3-3m.5 5.9 1.2 1.1 1.9-2m2.5 1.5h3.4m-9 4.2h3.2m2.4 0h3.4",
        chart: "M4 19.5h16M7 16v-4m5 4V6m5 10V9",
        calendar: "M7 5h10q3 0 3 3v9q0 3-3 3H7q-3 0-3-3V8q0-3 3-3m1-2v4m8-4v4M4 10h16M8 14h1m3 0h1m3 0h.5",
        settings: "M10 3.7h4l.7 2 2 .9 2-.9 1.9 3.3-1.5 1.7V13l1.5 1.7-1.9 3.3-2-.9-2 .9-.7 2h-4l-.7-2-2-.9-2 .9-1.9-3.3 1.5-1.7v-2.3L3.4 9l1.9-3.3 2 .9 2-.9zM12 9.3a2.5 2.5 0 1 0 0 5a2.5 2.5 0 0 0 0-5",
        next: "M5 12h13m-5-5 5 5-5 5",
        back: "M19 12H6m5-5-5 5 5 5",
        up: "M12 19V5m-5.5 5.5L12 5l5.5 5.5",
        overlay: "M8 17H6q-2 0-2-2V7q0-2 2-2h12q2 0 2 2v2m-7 2.7h5q2 0 2 2v3q0 2-2 2h-5q-2 0-2-2v-3q0-2 2-2m1 3.6h3",
        expand: "M9 4.5H4.5V9M15 4.5h4.5V9m0 6v4.5H15m-6 0H4.5V15",
        play: "M8 5.5 18.5 12 8 18.5z",
        pause: "M9 6v12m6-12v12",
        stop: "M8.5 7h7q1.5 0 1.5 1.5v7q0 1.5-1.5 1.5h-7Q7 17 7 15.5v-7Q7 7 8.5 7z",
        reset: "M4.5 9a8 8 0 1 1 .4 6M4.3 4.8v4.8H9",
        plus: "M12 4.5v15m-7.5-7.5h15",
        check: "m5.7 12.1 4.1 4.1 8.5-8.7",
        close: "m6 6 12 12M18 6 6 18",
        edit: "m13.9 6.6 3.5 3.5M4.7 19.3l.8-4.3L16 4.4a1.8 1.8 0 0 1 2.5 0l1.1 1.1a1.8 1.8 0 0 1 0 2.5L9 18.5z",
        trash: "M4.6 7h14.8M10 3.8h4m-7 3.4 1 12h8l1-12m-6 3.7v4.9m2.5-4.9v4.9",
        sparkle: "M12 3c1 5 3.2 7.1 8 8-4.8.9-7 3.1-8 8-.9-4.9-3.1-7.1-8-8 4.9-.9 7.1-3 8-8m7 13v5m-2.5-2.5h5",
        target: "M12 3.7a8.3 8.3 0 1 0 8.3 8.3m-8.3-4.4a4.4 4.4 0 1 0 4.4 4.4m-4.4 0 7.5-7.5m-3 0h3v3",
        tune: "M4 6h5m4 0h7M4 12h10m4 0h2M4 18h3m4 0h9m-9-14a2 2 0 1 0 0 4 2 2 0 0 0 0-4m5 6a2 2 0 1 0 0 4 2 2 0 0 0 0-4m-7 6a2 2 0 1 0 0 4 2 2 0 0 0 0-4"
    })

    Shape {
        width: 24
        height: 24
        transform: Scale { xScale: root.width / 24; yScale: root.height / 24 }
        ShapePath {
            strokeWidth: root.glyph === "pause" ? 2.3 : 1.65
            strokeColor: root.color
            fillColor: root.glyph === "play" || root.glyph === "stop" ? root.color : "transparent"
            capStyle: ShapePath.RoundCap
            joinStyle: ShapePath.RoundJoin
            PathSvg { path: root.outlines[root.glyph] || "" }
        }
    }
}
