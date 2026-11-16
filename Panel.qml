import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import qs.Commons
import qs.Commons as Commons
import qs.Ui
import "Model.js" as Model

// Arch Breaker 2 in the bar. The button is the game's logo; the panel shows today's
// Daily best and the Endless top 5 from the game's save file, and launches the
// game straight into a mode. Left click opens the panel, middle click starts
// today's Daily right away.
Panel {
  id: root
  moduleName: "rseaver06-ui.arch-breaker-2"
  ipcTarget: "rseaver06-ui.arch-breaker-2"
  manageIpc: false

  readonly property string savePath: Quickshell.env("HOME") + "/.local/share/arch-breaker-2/save.json"
  readonly property var modes: ["daily", "endless", "versus"]

  property var scores: ({ todayBest: 0, top: [] })
  property bool installed: true
  property int cursor: 0
  property bool cursorActive: false
  property bool installing: false

  readonly property color foreground: bar ? bar.foreground : Commons.Color.foreground
  readonly property color dim: Qt.darker(foreground, 1.55)
  readonly property string fontFamily: bar ? bar.fontFamily : Style.font.family

  Commons.Translations { id: strings; directory: Qt.resolvedUrl("i18n") }

  function play(mode) {
    if (modes.indexOf(mode) < 0) return
    if (!installed) return
    Util.execArgv(["arch-breaker-2", "--mode", mode])
    root.close()
  }

  // Opens a terminal running install-game.sh (it may need a password for
  // pygame), then keeps checking until the game shows up.
  function installGame() {
    if (installed) return
    var script = decodeURIComponent(String(Qt.resolvedUrl("install-game.sh")).replace(/^(file|qs):\/\//, ""))
    Util.execArgv(["xdg-terminal-exec", "--app-id=org.omarchy.terminal", "--title=Arch Breaker 2 install", "-e", "bash", script])
    installing = true
    root.close()
  }

  function activateCursor() {
    if (!installed) installGame()
    else play(modes[cursor])
  }

  function refresh() {
    saveFile.reload()
    installCheck.running = false
    installCheck.running = true
  }

  implicitWidth: button.implicitWidth
  implicitHeight: button.implicitHeight

  onOpenedChanged: if (opened) {
    cursorActive = false
    cursor = 0
    refresh()
    Qt.callLater(function() { if (panel.loadedContent) panel.loadedContent.forceActiveFocus() })
  }

  FileView {
    id: saveFile
    path: root.savePath
    watchChanges: true
    printErrors: false
    onFileChanged: reload()
    onLoaded: root.scores = Model.parseSave(text())
    onLoadFailed: root.scores = Model.parseSave("")
  }

  Process {
    id: installCheck
    command: ["bash", "-lc", "command -v arch-breaker-2 >/dev/null"]
    onExited: function(exitCode) {
      root.installed = exitCode === 0
      if (root.installed) root.installing = false
    }
  }

  // While an install is running, look for the game every few seconds.
  // Gives up after ten minutes; opening the panel checks again anyway.
  Timer {
    id: installPoll
    interval: 3000
    repeat: true
    running: root.installing && !root.installed
    property int ticks: 0
    onRunningChanged: ticks = 0
    onTriggered: {
      if (++ticks > 200) { root.installing = false; return }
      installCheck.running = false
      installCheck.running = true
    }
  }

  Component.onCompleted: installCheck.running = true

  ShellIpc {
    target: root.ipcTarget
    function open(): void { root.open() }
    function close(): void { root.close() }
    function show(): void { root.open() }
    function hide(): void { root.close() }
    function toggle(): void { root.toggle() }
    function daily(): void { root.play("daily") }
    function endless(): void { root.play("endless") }
    function versus(): void { root.play("versus") }
  }

  BarIconButton {
    id: button
    anchors.fill: parent
    bar: root.bar
    tooltipText: ""
    iconComponent: Component {
      Item {
        Logo {
          compact: true
          size: Style.bar.iconCanvas
          x: Math.round((parent.width - width) / 2)
          y: Math.round((parent.height - height) / 2)
          color: root.barForeground
        }
      }
    }
    onPressed: function(buttonCode) {
      if (buttonCode === Qt.MiddleButton) root.play("daily")
      else root.toggle()
    }
  }

  KeyboardPanel {
    id: panel
    anchorItem: button
    owner: root
    bar: root.bar
    open: root.opened
    focusTarget: panel.loadedContent
    contentWidth: panel.fittedContentWidth(Style.space(320))
    contentHeight: panel.fittedContentHeight(panel.loadedContentHeight, Style.space(520))

    content: PanelKeyCatcher {
      implicitHeight: column.implicitHeight
      anchors.fill: parent
      onMoveRequested: function(dx, dy) {
        if (!root.cursorActive) { root.cursorActive = true; return }
        if (dy !== 0 && root.installed) root.cursor = Math.max(0, Math.min(root.modes.length - 1, root.cursor + dy))
      }
      onActivateRequested: if (root.cursorActive) root.activateCursor()
      onCloseRequested: root.close()
      onTabRequested: function(direction) { root.switchPanel(direction) }
      onTextKey: function(t) {
        var k = String(t).toLowerCase()
        if (k === "d") root.play("daily")
        else if (k === "e") root.play("endless")
        else if (k === "v") root.play("versus")
      }

      Column {
        id: column
        width: parent.width
        spacing: Style.space(12)

        PanelHero {
          width: parent.width
          title: strings.t("title")
          meta: root.scores.todayBest > 0
            ? strings.t("todayBest").arg(Commons.I18n.formatNumber(root.scores.todayBest, 0))
            : strings.t("noDailyYet")
          foreground: root.foreground
          fontFamily: root.fontFamily
          iconComponent: Component {
            Logo {
              size: Style.font.display
              color: root.foreground
              accent: Commons.Color.accent
            }
          }
        }

        Column {
          visible: !root.installed
          width: parent.width
          spacing: Style.space(4)

          PlainText {
            width: parent.width
            text: root.installing ? strings.t("installing") : strings.t("notInstalled")
            color: root.dim
            font.pixelSize: Style.font.bodySmall
            wrapMode: Text.WordWrap
          }

          PlayRow {
            rowIndex: 0
            glyph: "󰇚"
            label: strings.t("installGame")
            help: strings.t("installHelp")
            onActivated: root.installGame()
          }
        }

        Column {
          visible: root.installed
          width: parent.width
          spacing: Style.space(4)

          PlayRow { rowIndex: 0; glyph: "󰃭"; label: strings.t("playDaily"); help: strings.t("playDailyHelp"); onActivated: root.play("daily") }
          PlayRow { rowIndex: 1; glyph: "󰑖"; label: strings.t("playEndless"); help: strings.t("playEndlessHelp"); onActivated: root.play("endless") }
          PlayRow { rowIndex: 2; glyph: "󰖺"; label: strings.t("playVersus"); help: strings.t("playVersusHelp"); onActivated: root.play("versus") }
        }

        PanelSeparator { foreground: root.foreground }

        Column {
          width: parent.width
          spacing: Style.space(6)

          PanelSectionHeader {
            text: strings.t("topScores")
            foreground: root.foreground
            fontFamily: root.fontFamily
          }

          PlainText {
            visible: root.scores.top.length === 0
            width: parent.width
            text: strings.t("noScores")
            color: root.dim
            font.pixelSize: Style.font.bodySmall
            horizontalAlignment: Text.AlignHCenter
          }

          Repeater {
            model: root.scores.top
            RowLayout {
              required property var modelData
              required property int index
              width: column.width
              spacing: Style.space(8)

              PlainText {
                text: Commons.I18n.formatNumber(index + 1, 0)
                color: root.dim
                font.pixelSize: Style.font.bodySmall
                Layout.preferredWidth: Style.space(14)
              }
              PlainText {
                text: Commons.I18n.formatNumber(modelData.score, 0)
                font.pixelSize: Style.font.body
                Layout.fillWidth: true
              }
              PlainText {
                text: strings.t("scoreMeta").arg(Commons.I18n.formatNumber(modelData.level, 0)).arg(String(modelData.seed))
                color: root.dim
                font.pixelSize: Style.font.caption
              }
            }
          }
        }

        PlainText {
          visible: root.installed
          width: parent.width
          text: strings.t("keysHint")
          color: root.dim
          font.pixelSize: Style.font.caption
          horizontalAlignment: Text.AlignHCenter
        }
      }
    }
  }

  component PlainText: Text {
    textFormat: Text.PlainText
    color: root.foreground
    font.family: root.fontFamily
    elide: Text.ElideRight
  }

  component PlayRow: CursorSurface {
    id: row
    signal activated()
    property int rowIndex: 0
    property string glyph: ""
    property string label: ""
    property string help: ""

    width: parent ? parent.width : 0
    hasCursor: root.cursorActive && root.cursor === rowIndex
    foreground: root.foreground
    implicitHeight: rowContent.implicitHeight + Style.spacing.rowPaddingX

    MouseArea {
      anchors.fill: parent
      hoverEnabled: true
      cursorShape: Qt.PointingHandCursor
      onEntered: { root.cursorActive = true; root.cursor = row.rowIndex }
      onClicked: row.activated()
    }

    RowLayout {
      anchors.left: parent.left
      anchors.right: parent.right
      anchors.verticalCenter: parent.verticalCenter
      anchors.leftMargin: Style.space(10)
      anchors.rightMargin: Style.space(10)
      spacing: Style.space(10)

      PlainText {
        text: row.glyph
        font.pixelSize: Style.font.heading
        Layout.alignment: Qt.AlignVCenter
      }

      ColumnLayout {
        id: rowContent
        Layout.fillWidth: true
        spacing: Style.space(1)
        PlainText {
          Layout.fillWidth: true
          text: row.label
          font.pixelSize: Style.font.body
        }
        PlainText {
          Layout.fillWidth: true
          text: row.help
          color: root.dim
          font.pixelSize: Style.font.caption
        }
      }
    }
  }
}
