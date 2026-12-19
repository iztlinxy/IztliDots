pragma Singleton

import QtQml
import Yasb
import "YacsRelease.js" as Release

QtObject {
    id: root

    readonly property string releasesUrl: "https://github.com/iztlinxy/YACS/releases"
    readonly property bool managedInstall: FileStore.exists(Qt.resolvedUrl("../../.yacs-files").toString())
    readonly property string installedVersion: installed?.value ?? ""
    readonly property string latestVersion: latest?.version.value ?? ""
    readonly property bool checking: releaseCheck.running
    readonly property bool updateAvailable: !!installed && !!latest && Release.compareVersions(latest.version, installed) > 0
    readonly property string releaseUrl: latest ? releasesUrl + "/tag/" + latest.tag : releasesUrl
    readonly property string downloadUrl: {
        if (!updateAvailable) return ""
        const file = managedInstall ? "YACS-Setup-" + latest.tag + "-x64.exe" : "YACS-" + latest.tag + ".zip"
        return latest.assets.some(asset => asset?.name === file && asset.state === "uploaded")
            ? releasesUrl + "/download/" + latest.tag + "/" + file : ""
    }
    property string error: ""
    property date checked

    property var installed: null
    property var latest: null

    readonly property Process releaseCheck: Process {
        command: ["powershell.exe", "-NoProfile", "-NonInteractive", "-WindowStyle", "Hidden",
            "-Command", FileStore.read(Qt.resolvedUrl("Get-YacsReleases.ps1").toString())]
        format: "json"
        timeout: 65000
        onFinished: code => {
            // Process validated the JSON; parse its text to get JS arrays instead of QVariantLists.
            const response = JSON.parse(output)
            if (code !== 0) {
                if (!root.error) root.error = "The Windows release check could not read GitHub."
            } else if (response?.error) {
                root.error = response.error
            } else if (!Array.isArray(response?.releases)) {
                root.error = "The Windows release check returned an unreadable response."
            } else {
                root.latest = Release.newestRelease(response.releases, !!root.installed?.beta)
                root.checked = new Date()
            }
        }
        onFailed: message => {
            root.error = /timeout|timed out/i.test(message)
                ? "The Windows release check did not finish in time."
                : "Could not run the Windows release check."
        }
    }
    Component.onCompleted: check()

    function readInstalledVersion(): var {
        try {
            const file = Qt.resolvedUrl("../../version.json").toString()
            const manifest = JSON.parse(FileStore.read(file).replace(/^\uFEFF/, ""))
            return manifest?.name === "YACS" ? Release.parseVersion(manifest.version) : null
        } catch (error) {
            return null
        }
    }

    function check() {
        if (checking) return
        const version = readInstalledVersion()
        if (installed?.beta && !version?.beta) latest = null
        installed = version
        error = ""
        releaseCheck.run()
    }
}
