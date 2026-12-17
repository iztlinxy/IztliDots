pragma Singleton

import Yasb

WallpaperLibrary {
    folders: {
        const path = Environment.value("YASB_WALLPAPERS_PATH").trim()
        return path ? [path] : []
    }
    transition: ""

    function imageUrl(path: string): url {
        if (!path) return ""
        const normalized = path.replace(/\\/g, "/")
        const encoded = normalized.split("/").map((part, index) =>
            index === 0 && /^[a-z]:$/i.test(part) ? part : encodeURIComponent(part)).join("/")
        return (normalized.startsWith("//") ? "file:" : "file:///") + encoded
    }
}
