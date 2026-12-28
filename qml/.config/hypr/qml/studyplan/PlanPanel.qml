import QtQuick

// Four-week calendar with the chosen day in detail beside it.
// Opens on today; click a day or use the arrow keys to look at another.
Rectangle {
    id: panel

    required property var plan
    property string error: ""
    signal closeRequested()

    readonly property var days: plan ? plan.days : []
    property string today: iso(new Date())
    property string selected: today
    readonly property int selIndex: days.findIndex(d => d.date === selected)
    readonly property var sel: selIndex >= 0 ? days[selIndex] : null

    readonly property int pad: 20
    readonly property int sideWidth: 330
    readonly property real cellWidth: (width - 3 * pad - sideWidth) / 7
    readonly property int rows: Math.max(1, Math.ceil(days.length / 7))
    readonly property real cellHeight: (height - grid.y - pad - 28 - hint.height - 10) / rows

    width: Math.min(parent ? parent.width - 60 : 1500, 1700)
    height: Math.min(parent ? parent.height - 60 : 900, 940)
    radius: Theme.windowRadius
    color: Theme.base
    border.width: 1
    border.color: Theme.surface1
    clip: true
    focus: true

    Keys.onEscapePressed: closeRequested()
    Keys.onLeftPressed: move(-1)
    Keys.onRightPressed: move(1)
    Keys.onUpPressed: move(-7)
    Keys.onDownPressed: move(7)
    Keys.onPressed: e => { if (e.key === Qt.Key_T) selected = today; }

    // Swallow clicks so they don't reach the backdrop.
    MouseArea { anchors.fill: parent }

    function iso(d) { return Qt.formatDate(d, "yyyy-MM-dd"); }
    function parse(s) { const p = s.split("-"); return new Date(+p[0], +p[1] - 1, +p[2]); }
    function daysUntil(s) { return Math.round((parse(s) - parse(today)) / 86400000); }
    function countdown(s) {
        const n = daysUntil(s);
        return n === 0 ? "today" : n === 1 ? "tomorrow" : n > 0 ? n + " days" : "past";
    }
    function accent(course) { return Theme.accent(plan && plan.courses[course] || "mauve"); }
    function move(n) {
        const i = selIndex < 0 ? 0 : selIndex + n;
        if (i >= 0 && i < days.length) selected = days[i].date;
    }

    Timer {
        interval: 30000; running: true; repeat: true
        onTriggered: {
            const t = panel.iso(new Date());
            if (t !== panel.today) {
                if (panel.selected === panel.today) panel.selected = t;
                panel.today = t;
            }
        }
    }

    // ---- Top bar -------------------------------------------------------
    Text {
        id: heading
        x: panel.pad; y: panel.pad
        height: 36
        verticalAlignment: Text.AlignVCenter
        text: "󰃭  " + (panel.plan ? panel.plan.title : "Study plan")
        font.family: Theme.font; font.pixelSize: Theme.fontLarge; font.bold: true
        color: Theme.text
    }
    Row {
        anchors.right: parent.right; anchors.rightMargin: panel.pad
        y: panel.pad
        spacing: 8
        ActionButton { label: "Today"; onClicked: panel.selected = panel.today }
        ActionButton { icon: "󰅖"; accent: Theme.red; onClicked: panel.closeRequested() }
    }

    Text {
        anchors.centerIn: parent
        visible: panel.error.length > 0
        z: 5
        text: panel.error
        font.family: Theme.font; font.pixelSize: Theme.fontMedium
        color: Theme.red
    }

    // ---- Calendar ------------------------------------------------------
    Item {
        id: grid
        x: panel.pad
        y: heading.y + heading.height + 14
        width: 7 * panel.cellWidth

        Repeater {
            model: ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"]
            delegate: Text {
                required property string modelData
                required property int index
                x: index * panel.cellWidth; width: panel.cellWidth; height: 24
                horizontalAlignment: Text.AlignHCenter
                text: modelData
                font.family: Theme.font; font.pixelSize: Theme.fontNormal; font.bold: true
                color: Theme.subtext0
            }
        }

        Repeater {
            model: panel.days
            delegate: Rectangle {
                id: cell
                required property var modelData
                required property int index
                readonly property bool isToday: modelData.date === panel.today
                readonly property bool isSel: modelData.date === panel.selected
                readonly property bool past: modelData.date < panel.today

                x: (index % 7) * panel.cellWidth + 3
                y: 28 + Math.floor(index / 7) * panel.cellHeight + 3
                width: panel.cellWidth - 6
                height: panel.cellHeight - 6
                radius: 10
                clip: true
                opacity: past ? 0.5 : 1
                color: isToday ? Theme.tint(Theme.mauve, 0.16) : mouse.containsMouse ? Theme.surface0 : Theme.mantle
                border.width: isSel ? 2 : isToday ? 1 : 0
                border.color: isSel ? Theme.text : Theme.mauve

                Text {
                    id: num
                    x: 10; y: 7
                    text: Qt.formatDate(panel.parse(cell.modelData.date), "d MMM")
                    font.family: Theme.font; font.pixelSize: Theme.fontNormal; font.bold: true
                    color: cell.isToday ? Theme.mauve : Theme.text
                }
                Text {
                    anchors.right: parent.right; anchors.rightMargin: 9
                    anchors.left: num.right; anchors.leftMargin: 6
                    anchors.baseline: num.baseline
                    horizontalAlignment: Text.AlignRight
                    elide: Text.ElideRight
                    text: cell.isToday ? "Today" : cell.modelData.tag || ""
                    font.family: Theme.font; font.pixelSize: Theme.fontSmall
                    color: cell.isToday ? Theme.mauve : Theme.subtext0
                }

                Column {
                    x: 10; y: 30
                    width: parent.width - 20
                    spacing: 5

                    Repeater {
                        model: [cell.modelData.morning, cell.modelData.evening].filter(s => s)
                        delegate: Column {
                            id: slot
                            required property var modelData
                            width: parent.width
                            Text {
                                width: parent.width
                                text: slot.modelData.course
                                font.family: Theme.font; font.pixelSize: Theme.fontNormal; font.bold: true
                                color: panel.accent(slot.modelData.course)
                                elide: Text.ElideRight
                            }
                            Text {
                                width: parent.width
                                text: slot.modelData.title
                                font.family: Theme.font; font.pixelSize: Theme.fontSmall
                                color: Theme.subtext0
                                wrapMode: Text.WordWrap
                                maximumLineCount: 3
                                elide: Text.ElideRight
                            }
                        }
                    }
                    Text {
                        visible: !!cell.modelData.exam
                        width: parent.width
                        text: "Exam period, until 14 Feb"
                        wrapMode: Text.WordWrap
                        font.family: Theme.font; font.pixelSize: Theme.fontNormal
                        color: Theme.red
                    }
                }

                Text {
                    visible: !!cell.modelData.due
                    x: 10
                    anchors.bottom: parent.bottom; anchors.bottomMargin: 7
                    width: parent.width - 20
                    text: "󰈻 " + (cell.modelData.due || []).join(", ")
                    font.family: Theme.font; font.pixelSize: Theme.fontSmall; font.bold: true
                    color: Theme.red
                    elide: Text.ElideRight
                }

                MouseArea {
                    id: mouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: panel.selected = cell.modelData.date
                }
            }
        }
    }

    // ---- Side: chosen day, key dates, questions ------------------------
    Column {
        id: side
        x: panel.width - panel.pad - panel.sideWidth
        y: grid.y
        width: panel.sideWidth
        spacing: 8

        Text {
            width: parent.width
            text: (panel.selected === panel.today ? "Today, " : "") + Qt.formatDate(panel.parse(panel.selected), "dddd d MMMM")
            font.family: Theme.font; font.pixelSize: 16; font.bold: true
            color: Theme.text
            wrapMode: Text.WordWrap
        }
        Text {
            width: parent.width
            visible: !panel.sel || (!panel.sel.morning && !panel.sel.evening)
            text: panel.sel && panel.sel.exam ? "Exam period. Follow the exam timetable." : "Nothing planned for this day."
            font.family: Theme.font; font.pixelSize: Theme.fontNormal
            color: Theme.subtext0
            wrapMode: Text.WordWrap
        }

        Repeater {
            model: {
                const out = [];
                if (panel.sel && panel.sel.morning) out.push(Object.assign({ time: panel.plan.morningTime }, panel.sel.morning));
                if (panel.sel && panel.sel.evening) out.push(Object.assign({ time: panel.plan.eveningTime }, panel.sel.evening));
                return out;
            }
            delegate: Rectangle {
                id: card
                required property var modelData
                width: side.width
                height: body.height + 20
                radius: 10
                color: Theme.tint(panel.accent(modelData.course), 0.13)
                Column {
                    id: body
                    x: 12; y: 10
                    width: parent.width - 24
                    spacing: 3
                    Text {
                        text: card.modelData.time + "  " + card.modelData.course
                        font.family: Theme.font; font.pixelSize: Theme.fontNormal; font.bold: true
                        color: panel.accent(card.modelData.course)
                    }
                    Text {
                        width: parent.width
                        text: card.modelData.title
                        font.family: Theme.font; font.pixelSize: Theme.fontMedium
                        color: Theme.text
                        wrapMode: Text.WordWrap
                    }
                    Text {
                        width: parent.width
                        visible: !!card.modelData.note
                        text: card.modelData.note || ""
                        font.family: Theme.font; font.pixelSize: 12
                        color: Theme.subtext0
                        wrapMode: Text.WordWrap
                    }
                }
            }
        }

        Item { width: 1; height: 4 }
        Text {
            text: "Key dates"
            font.family: Theme.font; font.pixelSize: Theme.fontMedium; font.bold: true
            color: Theme.text
        }
        Repeater {
            model: panel.plan ? panel.plan.keyDates.filter(k => k.date >= panel.today) : []
            delegate: Item {
                id: kd
                required property var modelData
                readonly property bool soon: panel.daysUntil(modelData.date) <= 3
                width: side.width
                height: Math.max(label.height, 16)
                Text {
                    id: when
                    width: 52
                    text: Qt.formatDate(panel.parse(kd.modelData.date), "d MMM")
                    font.family: Theme.font; font.pixelSize: 12; font.bold: true
                    color: kd.soon ? Theme.red : Theme.text
                }
                Text {
                    id: label
                    x: 56
                    width: parent.width - 56 - 66
                    text: kd.modelData.label
                    font.family: Theme.font; font.pixelSize: 12
                    color: Theme.text
                    wrapMode: Text.WordWrap
                }
                Text {
                    anchors.right: parent.right
                    text: panel.countdown(kd.modelData.date)
                    font.family: Theme.font; font.pixelSize: 12
                    color: kd.soon ? Theme.red : Theme.subtext0
                }
            }
        }

        Item { width: 1; height: 4 }
        Text {
            text: "Ask the class rep"
            font.family: Theme.font; font.pixelSize: Theme.fontMedium; font.bold: true
            color: Theme.text
        }
        Repeater {
            model: panel.plan ? panel.plan.ask : []
            delegate: Text {
                required property string modelData
                width: side.width
                text: "• " + modelData
                font.family: Theme.font; font.pixelSize: 12
                color: Theme.subtext0
                wrapMode: Text.WordWrap
            }
        }
    }

    Text {
        id: hint
        x: panel.pad
        width: grid.width
        anchors.bottom: parent.bottom; anchors.bottomMargin: 12
        horizontalAlignment: Text.AlignHCenter
        text: "In each day: morning 09:00 first, then evening 20:00  ·  Click or arrow keys to pick a day  ·  T for today  ·  Esc to close"
        font.family: Theme.font; font.pixelSize: Theme.fontSmall
        color: Theme.overlay1
        elide: Text.ElideRight
    }
}
