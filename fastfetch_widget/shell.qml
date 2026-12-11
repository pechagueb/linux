import QtQuick
import Quickshell
import Quickshell.Io

PanelWindow {
  id: root

  screen: Quickshell.screens[0]
  anchors {
    right: true
    top: true
  }
  margins {
    right: 24
    top: Math.max(16, (screen.height - implicitHeight) / 2)
  }
  implicitWidth: Math.min(screen.width * 0.34, 660)
  implicitHeight: Math.min(screen.height * 0.68, textOutput.implicitHeight + 36)
  color: "transparent"
  aboveWindows: false
  focusable: false
  exclusionMode: ExclusionMode.Ignore

  property string renderedOutput: ""

  function escapeHtml(text) {
    return text.replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;")
  }

  function ansiToHtml(input) {
    var output = ["<pre style='margin:0'>"]
    var color = "#d8d8d8"
    var bold = false
    var column = 0
    var cursor = /\u001b\[([0-9;]*)([A-Za-z])/g
    var previous = 0
    var match

    function appendText(value) {
      output.push(escapeHtml(value))
      var newline = value.lastIndexOf("\n")
      column = newline >= 0 ? value.length - newline - 1 : column + value.length
    }

    function setStyle() {
      output.push("</span><span style='color:" + color + ";" + (bold ? "font-weight:bold;" : "") + "'>")
    }

    while ((match = cursor.exec(input)) !== null) {
      appendText(input.slice(previous, match.index))
      previous = cursor.lastIndex

      if (match[2] === "G") {
        var target = Math.max(0, parseInt(match[1] || "1", 10) - 1)
        if (target > column) {
          var padding = " ".repeat(target - column)
          output.push(escapeHtml(padding))
          column = target
        }
      } else if (match[2] === "m") {
        var codes = (match[1] || "0").split(";").map(function(code) { return parseInt(code || "0", 10) })
        for (var i = 0; i < codes.length; i++) {
          var code = codes[i]
          if (code === 0) { color = "#d8d8d8"; bold = false }
          else if (code === 1) bold = true
          else if (code === 22) bold = false
          else if (code >= 90 && code <= 97) {
            var bright = ["#555555", "#ff5555", "#55ff55", "#ffff55", "#5555ff", "#ff55ff", "#55ffff", "#ffffff"]
            color = bright[code - 90]
          } else if (code >= 30 && code <= 37) {
            var normal = ["#000000", "#aa0000", "#00aa00", "#aa5500", "#0000aa", "#aa00aa", "#00aaaa", "#aaaaaa"]
            color = normal[code - 30]
          } else if (code === 39) color = "#d8d8d8"
          else if (code === 38 && codes[i + 1] === 2 && i + 4 < codes.length) {
            color = "rgb(" + codes[i + 2] + "," + codes[i + 3] + "," + codes[i + 4] + ")"
            i += 4
          } else if (code === 38 && codes[i + 1] === 5 && i + 2 < codes.length) {
            var index = codes[i + 2]
            if (index >= 232) {
              var gray = 8 + (index - 232) * 10
              color = "rgb(" + gray + "," + gray + "," + gray + ")"
            } else if (index >= 16) {
              var value = index - 16
              var levels = [0, 95, 135, 175, 215, 255]
              color = "rgb(" + levels[Math.floor(value / 36)] + "," + levels[Math.floor(value / 6) % 6] + "," + levels[value % 6] + ")"
            }
            i += 2
          }
        }
        setStyle()
      }
    }

    appendText(input.slice(previous))
    output.push("</span></pre>")
    return output.join("")
  }

  Rectangle {
    id: card
    width: root.width - 24
    height: root.height
    anchors.right: parent.right
    anchors.rightMargin: 12
    anchors.verticalCenter: parent.verticalCenter
    radius: 18
    color: "#ca111714"
    border.width: 1
    border.color: "#55ffffff"

    Text {
      id: textOutput
      anchors.centerIn: parent
      width: parent.width - 32
      textFormat: Text.RichText
      text: root.renderedOutput
      font.family: "JetBrainsMono Nerd Font Mono"
      font.pixelSize: 11
      color: "#d8d8d8"
      wrapMode: Text.NoWrap
    }
  }

  Process {
    id: fetch
    command: ["env", "-u", "NO_COLOR", "fastfetch", "--config", Quickshell.env("HOME") + "/.config/fastfetch/config.jsonc", "--logo", "none", "--pipe", "false"]

    stdout: StdioCollector {
      waitForEnd: true
      onStreamFinished: {
        root.renderedOutput = root.ansiToHtml(String(text || "").replace(/\r/g, "").slice(-20000))
      }
    }
  }

  Timer {
    interval: 5000
    repeat: true
    running: true
    triggeredOnStart: true
    onTriggered: if (!fetch.running) fetch.running = true
  }
}
