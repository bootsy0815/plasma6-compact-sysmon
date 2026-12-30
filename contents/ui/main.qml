import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PlasmaComponents
import org.kde.ksysguard.sensors as Sensors

PlasmoidItem {
    id: root
    preferredRepresentation: fullRepresentation

    Sensors.Sensor { id: cpuUsage; sensorId: "cpu/all/usage"; updateRateLimit: 1000 }
    Sensors.Sensor { id: cpuTemp; sensorId: "cpu/all/averageTemperature"; updateRateLimit: 1000 }
    Sensors.Sensor { id: gpuUsage; sensorId: "gpu/gpu0/usage"; updateRateLimit: 1000 }
    Sensors.Sensor { id: gpuTemp; sensorId: "gpu/gpu0/temperature"; updateRateLimit: 1000 }
    Sensors.Sensor { id: ramUsed; sensorId: "memory/physical/used"; updateRateLimit: 1000 }
    Sensors.Sensor { id: ramTotal; sensorId: "memory/physical/total"; updateRateLimit: 5000 }
    Sensors.Sensor { id: cpuFreq; sensorId: "cpu/all/averageFrequency"; updateRateLimit: 1000 }
    Sensors.Sensor { id: cpuMaxFreq; sensorId: "cpu/all/maximumFrequency"; updateRateLimit: 5000 }
    Sensors.Sensor { id: vramUsed; sensorId: "gpu/gpu0/usedVram"; updateRateLimit: 1000 }
    Sensors.Sensor { id: vramTotal; sensorId: "gpu/gpu0/totalVram"; updateRateLimit: 5000 }
    readonly property real cpuGHz: cpuFreq.value ? (cpuFreq.value > 100000 ? cpuFreq.value / 1e9 : cpuFreq.value / 1e3) : 0
    readonly property real cpuMaxGHz: (cpuMaxFreq.value && cpuMaxFreq.value > 0) ? (cpuMaxFreq.value > 100000 ? cpuMaxFreq.value / 1e9 : cpuMaxFreq.value / 1e3) : 5.0
    readonly property real cpuFreqPercent: Math.min(Math.max((cpuGHz / cpuMaxGHz) * 100, 2), 100)
    readonly property real vramUsedGB: vramUsed.value ? vramUsed.value / 1073741824.0 : 0
    readonly property real vramTotalGB: vramTotal.value ? vramTotal.value / 1073741824.0 : 0
    readonly property real vramPercent: vramTotalGB > 0 ? (vramUsedGB / vramTotalGB) * 100 : 0

    readonly property real ramUsedGB: ramUsed.value !== undefined ? (ramUsed.value / 1073741824.0) : 0
    readonly property real ramTotalGB: ramTotal.value !== undefined ? (ramTotal.value / 1073741824.0) : 0
    readonly property real ramPercent: ramTotalGB > 0 ? (ramUsedGB / ramTotalGB) * 100.0 : 0

    property var cpuHistory: []
    property var gpuHistory: []
    property var ramHistory: []

    Timer {
        interval: 1000
        running: true
        repeat: true
        onTriggered: {
            var c = cpuUsage.value !== undefined ? cpuUsage.value : 0;
            var g = gpuUsage.value !== undefined ? gpuUsage.value : 0;
            var r = root.ramPercent;

            var ch = root.cpuHistory.slice();
            ch.push(c);
            if (ch.length > 40) ch.shift();
            root.cpuHistory = ch;

            var gh = root.gpuHistory.slice();
            gh.push(g);
            if (gh.length > 40) gh.shift();
            root.gpuHistory = gh;

            var rh = root.ramHistory.slice();
            rh.push(r);
            if (rh.length > 40) rh.shift();
            root.ramHistory = rh;
        }
    }

    component HardwareCard: Rectangle {
        property string title: ""
        property real usage: 0
        property real temp: 0
        property bool isMemory: false
        property string memText: ""
        property bool hasSubBar: false
        property string subLabel: ""
        property string subText: ""
        property real subPercent: 0
        property color subColor: accentColor
        property color accentColor: "#00d2ff"
        property var history: []

        readonly property real s: container.s
        Layout.fillWidth: true
        Layout.fillHeight: true
        radius: Math.max(3, 14 * s)
        color: Qt.rgba(0.11, 0.12, 0.15, 0.85)
        border.color: Qt.rgba(1, 1, 1, 0.12)
        border.width: 1

        RowLayout {
            anchors.fill: parent
            anchors.margins: Math.max(3, 12 * s)
            spacing: Math.max(4, 12 * s)

            Item {
                Layout.preferredWidth: Math.max(16, 76 * s)
                Layout.preferredHeight: Math.max(16, 76 * s)

                Canvas {
                    id: gaugeCanvas
                    anchors.fill: parent
                    property real val: usage
                    onValChanged: requestPaint()

                    onPaint: {
                        var ctx = getContext("2d");
                        ctx.reset();
                        var cx = width / 2;
                        var cy = height / 2;
                        var r = Math.max(2, width / 2 - Math.max(2, 7 * s));
                        var startAngle = 0.75 * Math.PI;
                        var endAngle = 2.25 * Math.PI;

                        ctx.beginPath();
                        ctx.arc(cx, cy, r, startAngle, endAngle);
                        ctx.lineWidth = Math.max(1.5, 7 * s);
                        ctx.lineCap = "round";
                        ctx.strokeStyle = "rgba(255, 255, 255, 0.12)";
                        ctx.stroke();

                        var progress = Math.min(Math.max(val / 100.0, 0), 1);
                        var currentAngle = startAngle + progress * (endAngle - startAngle);
                        ctx.beginPath();
                        ctx.arc(cx, cy, r, startAngle, currentAngle);
                        ctx.lineWidth = Math.max(1.5, 7 * s);
                        ctx.lineCap = "round";
                        ctx.strokeStyle = accentColor;
                        ctx.stroke();
                    }
                }

                Column {
                    anchors.centerIn: parent
                    spacing: -2
                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: Math.round(usage) + "%"
                        color: "white"
                        font.pixelSize: Math.max(5, Math.round(17 * s))
                        font.bold: true
                    }
                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: title
                        color: "#aaaaaa"
                        font.pixelSize: Math.max(4, Math.round(10 * s))
                        font.bold: true
                    }
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: 6

                RowLayout {
                    Layout.fillWidth: true
                    Text {
                        text: isMemory ? "BELEGT" : "TEMPERATUR"
                        color: "#999999"
                        font.pixelSize: Math.max(4, Math.round(9 * s))
                        font.bold: true
                    }
                    Item { Layout.fillWidth: true }
                    Text {
                        text: isMemory ? memText : (Math.round(temp) + " °C")
                        color: isMemory
                               ? (usage > 88 ? "#ff4b4b" : (usage > 75 ? "#ffb84d" : "#4dff88"))
                               : (temp > 80 ? "#ff4b4b" : (temp > 65 ? "#ffb84d" : "#4dff88"))
                        font.pixelSize: isMemory ? 13 : 15
                        font.bold: true
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    height: Math.max(2, 5 * s)
                    radius: Math.max(1, 2.5 * s)
                    color: Qt.rgba(1, 1, 1, 0.1)

                    Rectangle {
                        height: parent.height
                        radius: 3
                        width: parent.width * (isMemory
                               ? Math.min(Math.max(usage / 100.0, 0.02), 1.0)
                               : Math.min(Math.max((temp - 25) / 75.0, 0.05), 1.0))
                        color: isMemory
                               ? (usage > 88 ? "#ff4b4b" : (usage > 75 ? "#ffb84d" : accentColor))
                               : (temp > 80 ? "#ff4b4b" : (temp > 65 ? "#ffb84d" : accentColor))
                        Behavior on width { NumberAnimation { duration: 400 } }
                    }
                }

                RowLayout {
                    Layout.fillWidth: true; visible: hasSubBar
                    Text { text: subLabel; color: "#999999"; font.pixelSize: Math.max(4, Math.round(9 * s)); font.bold: true }
                    Item { Layout.fillWidth: true }
                    Text { text: subText; color: subColor; font.pixelSize: Math.max(4, Math.round(11 * s)); font.bold: true }
                }
                Rectangle {
                    Layout.fillWidth: true; height: Math.max(2, 4.5 * s); radius: Math.max(1, 2.2 * s); visible: hasSubBar; color: Qt.rgba(1,1,1,0.1)
                    Rectangle { height: parent.height; radius: 2.5; color: subColor; width: parent.width * Math.min(Math.max(subPercent / 100, 0.02), 1) }
                }
                Canvas {
                    id: graphCanvas
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    property var points: history
                    onPointsChanged: requestPaint()

                    onPaint: {
                        var ctx = getContext("2d");
                        ctx.reset();
                        if (points.length < 2) return;

                        var stepX = width / 39.0;
                        ctx.beginPath();
                        ctx.moveTo(0, height);

                        for (var i = 0; i < points.length; i++) {
                            var x = i * stepX;
                            var y = height - (Math.min(points[i], 100) / 100.0) * (height - 4);
                            ctx.lineTo(x, y);
                        }

                        ctx.strokeStyle = accentColor;
                        ctx.lineWidth = 2;
                        ctx.stroke();

                        ctx.lineTo((points.length - 1) * stepX, height);
                        ctx.closePath();
                        ctx.fillStyle = Qt.rgba(accentColor.r, accentColor.g, accentColor.b, 0.18);
                        ctx.fill();
                    }
                }
            }
        }
    }

    fullRepresentation: Item {
        id: container
        Layout.minimumWidth: 30
        Layout.minimumHeight: 30
        Layout.preferredWidth: 340
        Layout.preferredHeight: 390
        readonly property real s: Math.max(0.1, Math.min(width / 320.0, height / 390.0))

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: Math.max(2, 6 * container.s)
            spacing: Math.max(2, 8 * container.s)

            HardwareCard {
                title: "CPU"
                usage: cpuUsage.value !== undefined ? cpuUsage.value : 0
                temp: cpuTemp.value !== undefined ? cpuTemp.value : 0
                accentColor: "#00d2ff"; hasSubBar: true; subLabel: "TAKT"; subText: root.cpuGHz.toFixed(2) + " GHz"; subPercent: root.cpuFreqPercent; subColor: "#38bdf8"
                history: root.cpuHistory
            }

            HardwareCard {
                title: "GPU"
                usage: gpuUsage.value !== undefined ? gpuUsage.value : 0
                temp: gpuTemp.value !== undefined ? gpuTemp.value : 0
                accentColor: "#a855f7"; hasSubBar: true; subLabel: "VRAM"; subText: root.vramUsedGB.toFixed(1) + " / " + root.vramTotalGB.toFixed(1) + " GB"; subPercent: root.vramPercent; subColor: "#c084fc"
                history: root.gpuHistory
            }

            HardwareCard {
                title: "RAM"
                isMemory: true
                usage: root.ramPercent
                memText: root.ramUsedGB.toFixed(1) + " / " + root.ramTotalGB.toFixed(1) + " GB"
                accentColor: "#10b981"
                history: root.ramHistory
            }
        }
    }
}
