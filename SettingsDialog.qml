import QtQuick
import qs.Commons
import qs.Ui

// Modal for the menu's look. Edits `config` (a JsonAdapter) in place, so every
// change shows at once; the owner saves it.
BorderSurface {
  id: root

  property var config: null
  property var defaults: ({})
  property color foreground: Commons.Color.foreground
  property color accent: Commons.Color.accent
  property color selectedText: "#ffffff"
  property string fontFamily: Style.font.family
  property var buttons: []
  property var buttonDefs: ({})
  // Rows of `rows` first, then one per button.
  property int cursor: 0
  signal closed()

  // Order matters: the keyboard cursor walks these, then the buttons.
  readonly property var rows: [
    { key: "layout", label: "View", choices: [["list", "\u2630  List"], ["grid", "\u{F0570}  Grid"]] },
    { key: "compact", label: "Compact" },
    { key: "width", label: "Width", min: 480, max: 900, step: 20 },
    { key: "scale", label: "Item size", min: 0.85, max: 1.3, step: 0.05, percent: true },
    { key: "radius", label: "Corner radius", min: 0, max: 30, step: 2 },
    { key: "opacity", label: "Opacity", min: 0.6, max: 1, step: 0.05, percent: true },
    { key: "dim", label: "Background dim", min: 0, max: 0.6, step: 0.05, percent: true },
    { key: "animations", label: "Animations" },
    { key: "sections", label: "Section titles" },
    { key: "bubbles", label: "Round buttons" }
  ]

  function set(row, value) {
    if (row.min !== undefined)
      value = Math.round(Math.max(row.min, Math.min(row.max, value)) * 100) / 100
    root.config[row.key] = value
  }

  function step(row, direction) {
    if (row.choices) set(row, row.choices[direction > 0 ? 1 : 0][0])
    else if (row.min !== undefined) set(row, root.config[row.key] + direction * row.step)
    else set(row, direction > 0)
  }

  function toggleButton(index) {
    var list = root.buttons.map(function(b) { return { id: b.id, on: b.on } })
    list[index].on = !list[index].on
    root.config.buttons = list
  }

  function moveButton(index, direction) {
    var to = index + direction
    if (to < 0 || to >= root.buttons.length) return
    var list = root.buttons.slice()
    list.splice(to, 0, list.splice(index, 1)[0])
    root.config.buttons = list
    root.cursor = rows.length + to
  }

  function reset() {
    root.config.buttons = []
    for (var i = 0; i < rows.length; i++) root.config[rows[i].key] = root.defaults[rows[i].key]
  }

  function handleKey(event) {
    var row = rows[cursor]
    var button = cursor - rows.length
    var count = rows.length + buttons.length
    if (event.key === Qt.Key_Escape) root.closed()
    else if (event.key === Qt.Key_Up) cursor = (cursor + count - 1) % count
    else if (event.key === Qt.Key_Down || event.key === Qt.Key_Tab) cursor = (cursor + 1) % count
    else if (button >= 0) {
      if (event.key === Qt.Key_Left) moveButton(button, -1)
      else if (event.key === Qt.Key_Right) moveButton(button, 1)
      else if (event.key === Qt.Key_Space || event.key === Qt.Key_Return) toggleButton(button)
    }
    else if (event.key === Qt.Key_Left) step(row, -1)
    else if (event.key === Qt.Key_Right) step(row, 1)
    else if ((event.key === Qt.Key_Space || event.key === Qt.Key_Return) && !row.choices && row.min === undefined)
      set(row, !root.config[row.key])
  }

  width: Style.space(760)
  height: header.height + Math.max(left.implicitHeight, right.implicitHeight) + footer.height + Style.space(52)
  // Small screens shrink the whole dialog rather than clip it.
  scale: parent ? Math.min(1, (parent.width - Style.space(24)) / width, (parent.height - Style.space(24)) / height) : 1

  // Clicks inside the dialog must not reach the click-away area behind it.
  MouseArea { anchors.fill: parent }

  Item {
    id: header
    x: Style.space(20)
    y: Style.space(14)
    width: parent.width - Style.space(40)
    height: Style.space(34)

    Text {
      textFormat: Text.PlainText
      anchors.verticalCenter: parent.verticalCenter
      text: "Menu settings"
      color: root.foreground
      font.family: root.fontFamily
      font.pixelSize: Style.font.title
      font.bold: true
    }

    PanelActionButton {
      anchors.right: parent.right
      anchors.verticalCenter: parent.verticalCenter
      iconText: "\u{F0156}"
      tooltipText: "Close (Esc)"
      foreground: root.foreground
      fontFamily: root.fontFamily
      onClicked: root.closed()
    }
  }

  Column {
    id: left
    anchors.top: header.bottom
    anchors.topMargin: Style.space(12)
    x: Style.space(20)
    width: (parent.width - Style.space(56)) / 2
    spacing: Style.space(14)

    Group {
      title: "Layout"
      Repeater { model: 4; SettingRow { required property int index; at: index } }
    }
    Group {
      title: "Appearance"
      Repeater { model: 4; SettingRow { required property int index; at: index + 4 } }
    }
  }

  Column {
    id: right
    anchors.top: left.top
    anchors.left: left.right
    anchors.leftMargin: Style.space(16)
    width: left.width
    spacing: Style.space(14)

    Group {
      title: "Content"
      Repeater { model: 2; SettingRow { required property int index; at: index + 8 } }
    }

    Group {
      title: "Buttons"
      Repeater {
        model: root.buttons

        Line {
          id: entry
          required property var modelData
          required property int index
          at: root.rows.length + index
          icon: root.buttonDefs[modelData.id].icon
          label: root.buttonDefs[modelData.id].name
          faded: !modelData.on

          Row {
            anchors.right: parent.right
            anchors.rightMargin: Style.space(8)
            anchors.verticalCenter: parent.verticalCenter
            spacing: Style.space(2)

            PanelActionButton {
              anchors.verticalCenter: parent.verticalCenter
              iconText: "\u{F0143}"
              tooltipText: "Move up"
              enabled: entry.index > 0
              opacity: enabled ? 0.8 : 0.2
              foreground: root.foreground
              fontFamily: root.fontFamily
              onClicked: root.moveButton(entry.index, -1)
            }

            PanelActionButton {
              anchors.verticalCenter: parent.verticalCenter
              iconText: "\u{F0140}"
              tooltipText: "Move down"
              enabled: entry.index < root.buttons.length - 1
              opacity: enabled ? 0.8 : 0.2
              foreground: root.foreground
              fontFamily: root.fontFamily
              onClicked: root.moveButton(entry.index, 1)
            }

            ToggleSwitch {
              anchors.verticalCenter: parent.verticalCenter
              checked: entry.modelData.on
              foreground: root.foreground
              accent: root.accent
              onToggled: root.toggleButton(entry.index)
            }
          }
        }
      }
    }
  }

  Item {
    id: footer
    x: Style.space(20)
    anchors.bottom: parent.bottom
    anchors.bottomMargin: Style.space(14)
    width: parent.width - Style.space(40)
    height: Style.space(32)

    Text {
      textFormat: Text.PlainText
      anchors.centerIn: parent
      text: "\u2191\u2193 select   \u2190\u2192 change or move   Space toggle   Esc close"
      color: root.foreground
      opacity: 0.4
      font.family: root.fontFamily
      font.pixelSize: Style.font.caption
    }

    Button {
      anchors.left: parent.left
      anchors.verticalCenter: parent.verticalCenter
      text: "Reset"
      bordered: true
      foreground: root.foreground
      fontFamily: root.fontFamily
      onClicked: root.reset()
    }

    Button {
      anchors.right: parent.right
      anchors.verticalCenter: parent.verticalCenter
      text: "Done"
      bordered: true
      active: true
      foreground: root.foreground
      accent: root.accent
      fontFamily: root.fontFamily
      onClicked: root.closed()
    }
  }

  // A titled inset card, as in macOS System Settings.
  component Group: Column {
    property string title: ""
    default property alias content: body.data

    width: parent.width
    spacing: Style.space(6)

    Text {
      textFormat: Text.PlainText
      leftPadding: Style.space(12)
      text: parent.title
      color: root.foreground
      opacity: 0.5
      font.family: root.fontFamily
      font.pixelSize: Style.font.bodySmall
      font.bold: true
    }

    Rectangle {
      width: parent.width
      height: body.implicitHeight + Style.space(8)
      radius: Style.space(12)
      color: Util.alpha(root.foreground, 0.05)

      Column {
        id: body
        x: Style.space(4)
        y: Style.space(4)
        width: parent.width - Style.space(8)
      }
    }
  }

  component Line: Rectangle {
    id: line
    property int at: 0
    property string icon: ""
    property string label: ""
    property bool faded: false

    width: parent ? parent.width : 0
    height: Style.space(36)
    radius: Style.space(8)
    color: root.cursor === at ? Util.alpha(root.foreground, 0.08) : "transparent"

    HoverHandler { onHoveredChanged: if (hovered) root.cursor = line.at }

    Text {
      textFormat: Text.PlainText
      anchors.left: parent.left
      anchors.leftMargin: Style.space(8)
      anchors.verticalCenter: parent.verticalCenter
      text: (line.icon ? line.icon + "   " : "") + line.label
      color: root.foreground
      opacity: line.faded ? 0.45 : 1
      font.family: root.fontFamily
      font.pixelSize: Style.font.body
    }
  }

  component SettingRow: Line {
    id: setting
    readonly property var row: root.rows[at]
    readonly property var value: root.config ? root.config[row.key] : undefined
    label: row.label

    // Segmented control.
    Rectangle {
      visible: !!setting.row.choices
      anchors.right: parent.right
      anchors.rightMargin: Style.space(8)
      anchors.verticalCenter: parent.verticalCenter
      width: segments.implicitWidth + Style.space(4)
      height: segments.implicitHeight + Style.space(4)
      radius: Style.space(8)
      color: Util.alpha(root.foreground, 0.08)

      Row {
        id: segments
        anchors.centerIn: parent

        Repeater {
          model: setting.row.choices || []
          Button {
            required property var modelData
            text: modelData[1]
            active: setting.value === modelData[0]
            foreground: root.foreground
            accent: root.accent
            fontFamily: root.fontFamily
            fontSize: Style.font.bodySmall
            onClicked: root.set(setting.row, modelData[0])
          }
        }
      }
    }

    Row {
      visible: setting.row.min !== undefined
      anchors.right: parent.right
      anchors.rightMargin: Style.space(8)
      anchors.verticalCenter: parent.verticalCenter
      spacing: Style.space(8)

      PanelSlider {
        width: Style.space(130)
        anchors.verticalCenter: parent.verticalCenter
        minimum: setting.row.min || 0
        maximum: setting.row.max || 1
        step: setting.row.step || 0.05
        value: Number(setting.value) || 0
        fillColor: root.accent
        knobColor: root.foreground
        trackColor: Util.alpha(root.foreground, 0.15)
        onMoved: function(v) { root.set(setting.row, v) }
        onReleased: function(v) { root.set(setting.row, v) }
      }

      Text {
        textFormat: Text.PlainText
        width: Style.space(38)
        anchors.verticalCenter: parent.verticalCenter
        horizontalAlignment: Text.AlignRight
        text: setting.row.percent ? Math.round(setting.value * 100) + "%" : String(setting.value)
        color: root.foreground
        opacity: 0.6
        font.family: root.fontFamily
        font.pixelSize: Style.font.bodySmall
      }
    }

    ToggleSwitch {
      visible: !setting.row.choices && setting.row.min === undefined
      anchors.right: parent.right
      anchors.rightMargin: Style.space(8)
      anchors.verticalCenter: parent.verticalCenter
      checked: setting.value === true
      foreground: root.foreground
      accent: root.accent
      onToggled: root.set(setting.row, !setting.value)
    }
  }
}
