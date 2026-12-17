// Firefox Tint for macOS. Firefox reads these preferences at startup.
user_pref("toolkit.legacyUserProfileCustomizations.stylesheets", true);
user_pref("browser.theme.native-theme", true);
user_pref("widget.macos.titlebar-blend-mode.behind-window", true);
// Firefox applies this to every tab. Set false for native page backgrounds.
user_pref("browser.tabs.allow_transparent_browser", true);
