# Firefox Tint · macOS

[Download](https://github.com/CaspioNG/FirefoxTint/releases/latest/download/FirefoxTint.zip) · [Quick install](https://github.com/CaspioNG/FirefoxTint#install) · Previewed on Firefox 162.0.1

## Before installing

In `about:config`, note each setting’s value and whether it’s at its default. Tint sets all four to `true` on startup.

```text
toolkit.legacyUserProfileCustomizations.stylesheets
browser.theme.native-theme
widget.macos.titlebar-blend-mode.behind-window
browser.tabs.allow_transparent_browser
```

Transparency applies to every tab. If pages without backgrounds are hard to read, set the last preference to `false` in `user.js` and restart. The Home toolbar stays translucent.

## Install

In `about:profiles`, open the active profile’s **Root Directory** in Finder. Quit Firefox with **⌘Q**. Back up any existing `chrome` folder and `user.js` outside your profile.

Copy the downloaded files into your profile beside `prefs.js`.

```text
Profile folder/
├── chrome/
│   ├── userChrome.css
│   └── userContent.css
└── user.js
```

If `chrome` exists, copy only the two CSS files after backing up the originals. For an existing `user.js`, merge the four preferences in a plain-text editor, keeping one line per setting.

## Troubleshooting

- **No change?** Check the folder layout, enable **System theme — auto** and restart Firefox. Try a regular window. Tint respects Reduce Transparency and Increase Contrast.
- **Missing tab row?** Open a second tab. Use horizontal tabs for the layout shown.
- **No Favorites?** Enable Shortcuts on New Tab and add a shortcut.
- **Toolbar color looks off?** Tint uses tab titles to choose colors for Kick, Twitch, Gmail, X, GitHub and YouTube. Renamed tabs, custom site themes and signed-in pages can look different.

## Update or remove

**Update** — Quit Firefox, back up the theme files and replace them with the new versions. Preserve unrelated settings.

**Remove** — Quit Firefox, remove only Tint’s files or merged lines and restore your backups. Reopen Firefox and restore the four settings in `about:config`. Use **Reset** for previous defaults. Restart Firefox. Removing `user.js` alone leaves saved settings in place.
