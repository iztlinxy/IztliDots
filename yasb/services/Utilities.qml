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
    readonly property ObsStudio recorder: ObsStudio {
        host: "127.0.0.1"
        port: 4455
        password: Environment.value("OBS_PASSWORD")
    }

    function openScreenRecorder() {
        if (!Qt.openUrlExternally("ms-screenclip://capture/video?user-agent=IztliDots")) snippingTool.start()
    }
}
