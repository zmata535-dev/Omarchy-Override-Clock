import QtQuick
import Quickshell
import Quickshell.Io
import qs.Commons
import qs.Commons as Commons
import qs.Ui
import "Model.js" as Model

// Date/time label for the bar, and the host for the calendar popup.
//
// Left click reveals the calendar — asking "what is the date?" is what a
// click on a clock means — right click walks the common label formats, and
// middle click opens the timezone picker.
BarWidget {
  id: root
  moduleName: "omarchy.clock"

  property date displayDate: clock.date

  readonly property string configuredFormat: vertical
    ? setting("verticalFormat", "HH\n—\nmm")
    : setting("format", "dddd HH:mm")
  readonly property string configuredAltFormat: vertical
    ? setting("verticalFormatAlt", "dd\nMMM\n'W'ww\n''yy")
    : setting("formatAlt", "d MMMM 'W'ww yyyy")

  readonly property var formatRing: Model.clockFormatRing(configuredFormat, configuredAltFormat, Model.clockFormats(vertical))

  property int blinkMode: 0
  property int blinkPhase: 0
  property int blinkElapsedSeconds: 0
  property int blinkFirstDurationSeconds: 1
  property int blinkSecondDurationSeconds: 1
  property bool blinkWaitingForSecond: false
  property int blinkLastSystemSecond: 0
  property color randomBlinkColor: "#ffffff"
  property color randomNativeBlinkColor: "#ffffff"
  property int randomSelectedMode: 0
  property color clockForeground: {
    var normalForeground = root.bar ? root.bar.barForeground : Commons.Color.bar.text
    if (blinkMode === 15) {
      if (randomSelectedMode === 1) return blinkPhase === 1 ? "#000000" : normalForeground
      if (randomSelectedMode === 2) return blinkPhase === 1 ? "#404040" : normalForeground
      if (randomSelectedMode === 3) return blinkPhase === 1 ? "#000000" : "#404040"
      if (randomSelectedMode === 4) return blinkPhase === 1 ? "#000000" : "#B0B0B0"
      if (randomSelectedMode === 5) return blinkPhase === 1 ? "#808080" : "#404040"
      if (randomSelectedMode === 6) return blinkPhase === 1 ? "#B0B0B0" : "#404040"
      if (randomSelectedMode === 7) return blinkPhase === 1 ? "#808080" : "#000000"
      if (randomSelectedMode === 8) return blinkPhase === 1 ? "#00000000" : "#808080"
      if (randomSelectedMode === 9) return blinkPhase === 1 ? "#00000000" : normalForeground
      if (randomSelectedMode === 10) return blinkPhase === 1 ? "#00000000" : "#000000"
      if (randomSelectedMode === 11) return blinkPhase === 1 ? "#00000000" : "#B0B0B0"
      if (randomSelectedMode === 12) return blinkPhase === 1 ? "#00000000" : "#404040"
      if (randomSelectedMode === 13) return blinkPhase === 1 ? "#00000000" : randomBlinkColor
      if (randomSelectedMode === 14) return blinkPhase === 1 ? randomNativeBlinkColor : randomBlinkColor
    }
    if (blinkMode === 1 && blinkPhase === 1) return "#000000"
    if (blinkMode === 2 && blinkPhase === 1) return "#404040"
    if (blinkMode === 3 && blinkPhase === 1) return "#000000"
    if (blinkMode === 3 && blinkPhase === 2) return "#404040"
    if (blinkMode === 4 && blinkPhase === 1) return "#000000"
    if (blinkMode === 4 && blinkPhase === 2) return "#B0B0B0"
    if (blinkMode === 5 && blinkPhase === 1) return "#808080"
    if (blinkMode === 5 && blinkPhase === 2) return "#404040"
    if (blinkMode === 6 && blinkPhase === 1) return "#B0B0B0"
    if (blinkMode === 6 && blinkPhase === 2) return "#404040"
    if (blinkMode === 7 && blinkPhase === 1) return "#808080"
    if (blinkMode === 7 && blinkPhase === 2) return "#000000"
    if (blinkMode === 8 && blinkPhase === 1) return "#00000000"
    if (blinkMode === 8 && blinkPhase === 2) return "#808080"
    if (blinkMode === 9 && blinkPhase === 1) return "#00000000"
    if (blinkMode === 9 && blinkPhase === 2) return normalForeground
    if (blinkMode === 10 && blinkPhase === 1) return "#00000000"
    if (blinkMode === 10 && blinkPhase === 2) return "#000000"
    if (blinkMode === 11 && blinkPhase === 1) return "#00000000"
    if (blinkMode === 11 && blinkPhase === 2) return "#B0B0B0"
    if (blinkMode === 12 && blinkPhase === 1) return "#00000000"
    if (blinkMode === 12 && blinkPhase === 2) return "#404040"
    if (blinkMode === 13 && blinkPhase === 1) return "#00000000"
    if (blinkMode === 13 && blinkPhase === 2) return randomBlinkColor
    if (blinkMode === 14 && blinkPhase === 1) return randomNativeBlinkColor
    if (blinkMode === 14 && blinkPhase === 2) return randomBlinkColor
    if (blinkMode === 15 && (blinkPhase === 1 || blinkPhase === 2)) return randomBlinkColor
    return normalForeground
  }
  Behavior on clockForeground {
    ColorAnimation {
      duration: root.blinkMode === 0 ? Style.duration(220) : 0
      easing.type: Easing.OutCubic
    }
  }

  // Modes 1 and 2 alternate their color with the normal bar color. Modes 3
  // through 12 alternate fixed colors. Modes 13 and 14 use random colors;
  // mode 15 randomly selects one of modes 1 through 14 when activated, then
  // keeps running that mode. Mode 0 restores the normal color. Durations are
  // whole seconds, default to one second, and start on a SystemClock tick.
  function setBlinkMode(mode, firstDurationSeconds, secondDurationSeconds) {
    var nextMode = Number(mode)
    if (nextMode === 0) {
      blinkMode = 0
      blinkPhase = 0
      blinkElapsedSeconds = 0
      blinkWaitingForSecond = false
      return true
    }
    if (nextMode < 1 || nextMode > 15 || Math.floor(nextMode) !== nextMode) return false

    var firstDuration = firstDurationSeconds === undefined ? 1 : Number(firstDurationSeconds)
    var secondDuration = secondDurationSeconds === undefined ? 1 : Number(secondDurationSeconds)
    var maxDuration = 2147483647
    if (!isFinite(firstDuration) || firstDuration < 1 || Math.floor(firstDuration) !== firstDuration || firstDuration > maxDuration) return false
    if (!isFinite(secondDuration) || secondDuration < 1 || Math.floor(secondDuration) !== secondDuration || secondDuration > maxDuration) return false

    blinkMode = nextMode
    blinkFirstDurationSeconds = firstDuration
    blinkSecondDurationSeconds = secondDuration
    blinkPhase = 0
    blinkElapsedSeconds = 0
    blinkWaitingForSecond = true
    blinkLastSystemSecond = new Date().getSeconds()
    if (nextMode === 13 || nextMode === 14) pickRandomBlinkColor()
    if (nextMode === 14) pickRandomNativeBlinkColor()
    if (nextMode === 15) chooseRandomPresetMode()
    return true
  }

  function onSystemClockChanged(date) {
    displayDate = date
    if (blinkMode === 0) return

    var currentSecond = date.getSeconds()
    if (currentSecond === blinkLastSystemSecond) return
    blinkLastSystemSecond = currentSecond

    if (blinkWaitingForSecond) {
      blinkWaitingForSecond = false
      blinkPhase = 1
      blinkElapsedSeconds = 0
      return
    }

    blinkElapsedSeconds++
    var phaseDuration = blinkPhase === 1 ? blinkFirstDurationSeconds : blinkSecondDurationSeconds
    if (blinkElapsedSeconds < phaseDuration) return

    blinkElapsedSeconds = 0
    if (blinkMode <= 2) blinkPhase = blinkPhase === 1 ? 0 : 1
    else blinkPhase = blinkPhase === 1 ? 2 : 1

    if ((blinkMode === 13 || blinkMode === 14) && blinkPhase === 2)
      pickRandomBlinkColor()
    if (blinkMode === 14 && blinkPhase === 1)
      pickRandomNativeBlinkColor()
    if (blinkMode === 15 && blinkPhase === 1) {
      if (randomSelectedMode === 13) pickRandomBlinkColor()
      if (randomSelectedMode === 14) {
        pickRandomBlinkColor()
        pickRandomNativeBlinkColor()
      }
    }
  }

  function pickRandomBlinkColor() {
    randomBlinkColor = Qt.rgba(Math.random(), Math.random(), Math.random(), 1)
  }

  function pickRandomNativeBlinkColor() {
    var palette = [
      root.bar ? root.bar.barForeground : Commons.Color.bar.text,
      "#B0B0B0",
      "#808080",
      "#404040",
      "#000000"
    ]
    randomNativeBlinkColor = palette[Math.floor(Math.random() * palette.length)]
  }

  function chooseRandomPresetMode() {
    if (randomSelectedMode >= 1 && randomSelectedMode <= 14) {
      var next = Math.floor(Math.random() * 13) + 1
      if (next >= randomSelectedMode) next++
      randomSelectedMode = next
    } else {
      randomSelectedMode = Math.floor(Math.random() * 14) + 1
    }
    if (randomSelectedMode === 13 || randomSelectedMode === 14) pickRandomBlinkColor()
    if (randomSelectedMode === 14) pickRandomNativeBlinkColor()
  }

  // What the bar shows is what shell.json stores, so a cycled format is the
  // format from then on rather than something that reverts on restart.
  readonly property string activeFormat: configuredFormat
  readonly property string displayText: formatted(displayDate)
  readonly property var verticalLines: displayText.split("\n")

  function refresh() {
    displayDate = new Date()
    if (panelLoader.item && panelLoader.item.refresh) panelLoader.item.refresh()
  }

  function cycleFormat() {
    var current = String(configuredFormat)
    var next = Model.nextClockFormat(formatRing, current)
    if (next === "" || next === current) return

    var entry = { id: root.moduleName }
    for (var key in root.settings) if (key !== "id") entry[key] = root.settings[key]
    entry[vertical ? "verticalFormat" : "format"] = next

    // Applied locally first so the label changes on the click itself; the
    // shell.json write comes back through the bar as the same value.
    root.settings = entry
    if (root.bar && root.bar.shell && typeof root.bar.shell.updateEntryInline === "function")
      root.bar.shell.updateEntryInline(root.moduleName, entry)
  }

  function formatted(date) {
    return Qt.formatDateTime(date, activeFormat.replace(/ww/g, Model.isoWeekLiteral(date.getFullYear(), date.getMonth(), date.getDate())))
  }

  // ---- Calendar popup. Shape contract for shell.summon/hide/toggle
  //      routing: Bar.findPanelWidget requires open/close/opened on the
  //      bar-widget root.
  readonly property bool opened: panelLoader.item ? panelLoader.item.opened === true : false

  function open() {
    if (panelLoader.item) panelLoader.item.open()
  }

  function close() {
    if (panelLoader.item) panelLoader.item.close()
  }

  function togglePanel() {
    if (panelLoader.item) panelLoader.item.toggle()
  }

  function toggleWeekStart() {
    if (panelLoader.item) panelLoader.item.toggleWeekStart()
  }

  // The clock fills more slot than it paints a mark for, at both
  // orientations: horizontally it is a text label in a padded slot, so the
  // dot takes the label width; vertically it is a stack of icon-sized lines,
  // so the dot takes one line — the same mark every icon widget gets, rather
  // than a rule running the height of the whole stack.
  readonly property real openPanelIndicatorWidth: button.labelWidth
  readonly property real openPanelIndicatorHeight: Math.max(Style.space(10), Math.round(Style.bar.iconSlot * 0.55))

  // Forwarded so this widget can stand in for the panel as the bar's popout
  // identity: Bar.requestPopout prefers closeForPopoutSwitch over close, and
  // KeyboardPanel reads popoutSwitchClosing back off its owner.
  readonly property bool popoutSwitchClosing: panelLoader.item ? panelLoader.item.popoutSwitchClosing === true : false

  function closeForPopoutSwitch() {
    if (panelLoader.item) panelLoader.item.closeForPopoutSwitch()
  }

  function injectPanel() {
    var target = panelLoader.item
    if (!target) return
    if ("bar" in target) target.bar = root.bar
    if ("settings" in target) target.settings = root.settings
    if ("anchorItem" in target) target.anchorItem = button
    if ("hostWidget" in target) target.hostWidget = root
  }

  implicitWidth: button.implicitWidth
  implicitHeight: button.implicitHeight

  onBarChanged: injectPanel()
  onSettingsChanged: injectPanel()

  SystemClock {
    id: clock
    precision: root.blinkMode === 0 ? SystemClock.Minutes : SystemClock.Seconds
    onDateChanged: root.onSystemClockChanged(date)
  }

  Loader {
    id: panelLoader
    active: true
    source: Qt.resolvedUrl("Panel.qml")
    visible: false
    onLoaded: {
      root.injectPanel()
      Qt.callLater(root.injectPanel)
    }
  }

  IpcHandler {
    target: "zm.clock"

    function refresh(): void { root.broadcast("refresh") }
    function cycleFormat(): void { root.cycleFormat() }
    function setBlinkMode(mode: int): void { root.setBlinkMode(mode) }
    function setBlinkModeWithDuration(mode: int, phaseDurationSeconds: int): void {
      root.setBlinkMode(mode, phaseDurationSeconds, phaseDurationSeconds)
    }
    function toggleWeekStart(): void { root.toggleWeekStart() }
    function open(): void { root.open() }
    function close(): void { root.close() }
    function show(): void { root.open() }
    function hide(): void { root.close() }
    function toggle(): void { root.togglePanel() }
  }

  WidgetButton {
    id: button
    anchors.fill: parent
    bar: root.bar
    foreground: root.clockForeground
    text: root.vertical ? "" : root.displayText
    labelVisible: !root.vertical
    hasVisualContent: root.vertical ? root.verticalLines.length > 0 : text !== ""
    fixedHeight: root.vertical ? root.verticalLines.length * Style.bar.iconSlot * 0.69 : -1
    fontSize: 16
    horizontalMargin: 8.75
    verticalPadding: 8.75

    onPressed: function(b) {
      if (b === Qt.RightButton) root.cycleFormat()
      else if (b === Qt.MiddleButton) { if (root.bar) root.bar.run("omarchy-menu-timezone") }
      else root.togglePanel()
    }

    Column {
      visible: root.vertical
      anchors.fill: parent

      Repeater {
        model: root.verticalLines

        OpticalGlyph {
          required property string modelData
          width: button.width
          height: Style.bar.iconSlot * 0.69
          text: modelData
          fontFamily: button.fontFamily
          fontSize: modelData.length > 3
            ? button.fontSize * 0.9
            : button.fontSize
          color: button.foreground
        }
      }
    }
  }
}
