pragma Singleton

import QtQml
import Yasb
import "YacsRelease.js" as Release

QtObject {
    id: root

    readonly property string releasesUrl: "https://github.com/iztlinxy/IztliDots/releases"
    readonly property string apiUrl: "https://api.github.com/repos/iztlinxy/IztliDots/releases"
    readonly property bool managedInstall: FileStore.exists(Qt.resolvedUrl("../../.yacs-files").toString())
    readonly property string installedVersion: installed?.value ?? ""
    readonly property string latestVersion: latest?.version.value ?? ""
    readonly property bool checking: request !== null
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
    property var request: null

    readonly property Timer timeout: Timer {
        interval: 15000
        onTriggered: {
            const pending = root.request
            root.finish("The GitHub release check timed out.")
            pending?.abort()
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
        timeout.restart()
        requestPage(1, null)
    }

    function finish(message: string) {
        timeout.stop()
        error = message
        request = null
    }

    function requestPage(page: int, best: var) {
        const pending = new XMLHttpRequest()
        request = pending
        pending.onreadystatechange = () => {
            if (pending !== root.request || pending.readyState !== XMLHttpRequest.DONE) return
            if (pending.status !== 200) {
                root.finish(pending.status === 404 ? "The YACS releases are unavailable on GitHub."
                    : "Could not check for YACS releases on GitHub.")
                return
            }

            let releases
            try {
                releases = JSON.parse(pending.responseText)
            } catch (error) {
                root.finish("GitHub returned an unreadable release list.")
                return
            }
            if (!Array.isArray(releases)) {
                root.finish("GitHub returned an unreadable release list.")
                return
            }

            const newest = Release.newestRelease(releases, !!root.installed?.beta, best)
            if (/<[^>]+>;\s*rel="next"/.test(pending.getResponseHeader("Link") || "")) {
                root.requestPage(page + 1, newest)
                return
            }
            root.latest = newest
            root.checked = new Date()
            root.finish("")
        }

        try {
            pending.open("GET", apiUrl + "?per_page=100&page=" + page)
            pending.setRequestHeader("Accept", "application/vnd.github+json")
            pending.setRequestHeader("User-Agent", "YACS-Updates")
            pending.send()
        } catch (error) {
            finish("Could not check for YACS releases on GitHub.")
        }
    }
}
