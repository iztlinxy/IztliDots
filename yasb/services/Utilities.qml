pragma Singleton

import QtQml
import Yasb

QtObject {
    // Keep only one request alive across monitors and panel closures.
    readonly property Process awake: Process {
        command: ["powershell.exe", "-NoProfile", "-NonInteractive", "-WindowStyle", "Hidden",
                  "-Command", FileStore.read(Qt.resolvedUrl("Keep-Awake.ps1").toString())]
        timeout: 3610000
        Component.onDestruction: if (running) kill()
    }
    readonly property Process snippingTool: Process {
        command: ["SnippingTool.exe"]
    }
}
