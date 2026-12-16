import Yasb

QuickLaunchSearch {
    maxResults: 40
    providers: {
        const config = {}
        const disabled = ["bookmarks", "clipboard_history", "color", "binance", "currency", "dev_tools",
            "emoji", "file_search", "github_notifications", "hacker_news", "ip_info", "kill_process",
            "port_viewer", "settings", "snippets", "ssh", "system_commands", "unit_converter", "vscode",
            "web_search", "window_switcher", "windows_terminal", "world_clock", "wsl"]
        disabled.forEach(name => config[name] = { enabled: false })
        config.apps = { enabled: true, prefix: "*", show_recent: false, show_description: true }
        config.calculator = { enabled: true, prefix: "=" }
        return config
    }
}
