import QtQuick
import Quickshell
import Quickshell.Io
import qs.Commons as Commons
import qs.Ui

BarWidget {
  id: root
  moduleName: "kevin.maki-watch"

  property var items: []

  function clean(value) {
    var s = String(value === null || value === undefined ? "" : value)
    s = s.replace(/[<>&"'\n\r\t]/g, " ").replace(/\s+/g, " ").trim().slice(0, 40)
    return s === "" ? "--" : s
  }

  function refresh() {
    if (!statusProc.running) statusProc.running = true
  }

  function openWindow(windowName) {
    openProc.command = ["bash", "-lc",
      "tmux has-session -t maki 2>/dev/null && tmux select-window -t " + shellQuote("maki:" + windowName) + " 2>/dev/null; " +
      "omarchy-launch-or-focus-tui --app-id=org.omarchy.maki -- tmux attach-session -t maki"]
    openProc.running = true
  }

  function shellQuote(s) {
    return "'" + String(s).replace(/'/g, "'\\''") + "'"
  }

  function summaryText() {
    if (!items || items.length === 0) return "maki: no projects"
    return items.map(function(it) {
      var state = it.running ? "running" : "stopped"
      return it.name + ": " + state + " · " + it.title + " (" + it.updatedAgo + ")"
    }).join("\n")
  }

  Component.onCompleted: refresh()

  Timer {
    interval: 5000
    running: true
    repeat: true
    triggeredOnStart: true
    onTriggered: root.refresh()
  }

  Process {
    id: statusProc
    command: ["bash", Quickshell.env("HOME") + "/.config/omarchy/plugins/kevin.maki-watch/status.sh"]
    stdout: StdioCollector {
      waitForEnd: true
      onStreamFinished: {
        var lines = String(text || "").trim().split("\n")
        var next = []
        for (var i = 0; i < lines.length; i++) {
          var line = lines[i]
          if (!line) continue
          var parts = line.split("\t")
          if (parts.length < 6) continue
          next.push({
            name: clean(parts[0]),
            window: parts[1],
            cwd: parts[2],
            running: parts[3] === "1",
            title: clean(parts[4]),
            updatedAgo: clean(parts[5])
          })
        }
        root.items = next
      }
    }
  }

  Process { id: openProc }

  implicitWidth: row.implicitWidth
  implicitHeight: row.implicitHeight

  Row {
    id: row
    spacing: Commons.Style.space(4)

    Repeater {
      model: root.items
      delegate: WidgetButton {
        required property var modelData
        bar: root.bar
        text: (modelData.running ? "● " : "○ ") + modelData.name
        fontSize: Commons.Style.font.caption
        horizontalMargin: 4
        tooltipText: modelData.name + " (" + modelData.window + ")\n" +
          (modelData.running ? "running" : "stopped") + "\n" +
          modelData.title + "\n" + modelData.updatedAgo + "\n" + modelData.cwd
        onPressed: root.openWindow(modelData.window)
      }
    }

    WidgetButton {
      visible: !root.items || root.items.length === 0
      bar: root.bar
      text: "maki --"
      fontSize: Commons.Style.font.caption
      horizontalMargin: 4
      tooltipText: "No maki projects configured"
      onPressed: root.refresh()
    }
  }
}
