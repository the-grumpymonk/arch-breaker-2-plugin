import QtQuick

// The Arch Breaker 2 logo: a wall of bricks, the ball, and the paddle, the
// same design as the game's launcher icon (packaging/make_icon.py).
//
// compact: true is the bar version, drawn on a 16-unit pixel grid with a
// 3x2 wall so every edge lands on a whole pixel at bar size. Otherwise the
// full 4x3 wall from the launcher icon is drawn, rows fading like the
// original's warm-to-light gradient, ball and paddle in the accent color.
Item {
  id: root

  property real size: 16
  property bool compact: false
  property color color: "white"
  property color accent: color

  implicitWidth: size
  implicitHeight: size
  width: size
  height: size

  // Bar grid: 16 x 16 units.
  readonly property real unit: Math.max(1, Math.floor(size / 16))
  readonly property real gridOffset: Math.floor((size - unit * 16) / 2)

  // Full logo: the launcher icon's content box is 178 x 158 (x 40..218,
  // y 52..210 on its 256 canvas); scale it to fit and center it.
  readonly property real k: size / 178
  readonly property real fullOffsetY: (size - 158 * k) / 2

  Item {
    visible: root.compact
    anchors.fill: parent

    Repeater {
      model: 6
      Rectangle {
        required property int index
        readonly property int col: index % 3
        readonly property int row: Math.floor(index / 3)
        x: root.gridOffset + root.unit * (1 + col * 5)
        y: root.gridOffset + root.unit * (1 + row * 3)
        width: root.unit * 4
        height: root.unit * 2
        radius: root.unit * 0.5
        color: root.color
      }
    }
    Rectangle {
      x: root.gridOffset + root.unit * 7
      y: root.gridOffset + root.unit * 8
      width: root.unit * 2
      height: root.unit * 2
      radius: width / 2
      color: root.accent
    }
    Rectangle {
      x: root.gridOffset + root.unit * 4
      y: root.gridOffset + root.unit * 13
      width: root.unit * 8
      height: root.unit * 2
      radius: root.unit
      color: root.accent
    }
  }

  Item {
    visible: !root.compact
    anchors.fill: parent

    Repeater {
      model: 12
      Rectangle {
        required property int index
        readonly property int col: index % 4
        readonly property int row: Math.floor(index / 4)
        x: Math.round(col * 46 * root.k)
        y: Math.round(root.fullOffsetY + row * 28 * root.k)
        width: Math.round(40 * root.k)
        height: Math.max(1, Math.round(20 * root.k))
        radius: 5 * root.k
        color: root.color
        opacity: [1, 0.75, 0.5][row]
      }
    }
    Rectangle {
      width: Math.round(22 * root.k)
      height: width
      radius: width / 2
      x: Math.round(88 * root.k - width / 2)
      y: Math.round(root.fullOffsetY + 112 * root.k - height / 2)
      color: root.accent
    }
    Rectangle {
      x: Math.round(40 * root.k)
      y: Math.round(root.fullOffsetY + 144 * root.k)
      width: Math.round(96 * root.k)
      height: Math.max(1, Math.round(14 * root.k))
      radius: height / 2
      color: root.accent
    }
  }
}
