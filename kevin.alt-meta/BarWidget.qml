import QtQuick
import Quickshell
import Quickshell.Io
import qs.Commons
import qs.Ui

BarWidget {
  id: root
  moduleName: "kevin.alt-meta"

  property bool swapped: false
  property bool applying: false
  readonly property string label: swapped ? "⌨ ALT→META" : "⌨ META→ALT"
  readonly property string tooltip: swapped ? "Alt and Meta are swapped · click to restore" : "Alt and Meta are normal · click to swap"

  implicitWidth: button.implicitWidth
  implicitHeight: button.implicitHeight

  Process {
    id: applyProc
    onRunningChanged: if (!running) root.applying = false
  }

  function toggle() {
    if (applying || applyProc.running) return
    const next = !swapped
    applyProc.command = [
      "hyprctl", "eval",
      "hl.config({ input = { kb_options = \"" +
        (next ? "omarchy:shift_caps_compose,altwin:swap_alt_win" : "omarchy:shift_caps_compose") +
        "\" } })"
    ]
    swapped = next
    applying = true
    applyProc.running = true
  }

  WidgetButton {
    id: button
    anchors.fill: parent
    bar: root.bar
    text: root.label
    fontSize: Style.font.caption
    horizontalMargin: 6
    tooltipText: root.tooltip
    onPressed: root.toggle()
  }
}
