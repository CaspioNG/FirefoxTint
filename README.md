# Firefox Tint

A Safari-inspired CSS theme for Firefox on macOS. New Tab looks glassy, the address bar stays centered, and the tab row hides when only one tab is open.

[**Download for macOS (v1.2.0)**](https://github.com/CaspioNG/FirefoxTint/releases/download/v1.2.0/FirefoxTint.zip) · [Install](#install) · [Uninstall](#uninstall) · [Windows 11 preview](#windows-11-preview)

No extension required. Tested on macOS with Firefox 162.0.1.

| New Tab | Regular website |
| --- | --- |
| [![Translucent New Tab with Favorites and the tab row hidden](docs/dark.webp)](docs/dark.webp) | [![Firefox website with a solid toolbar and centered address](docs/web.webp)](docs/web.webp) |

Tint has toolbar color presets for Kick, Twitch, Gmail, X and GitHub. Dark mode also includes Reddit and YouTube. Other sites use the default toolbar color.

## Install

1. Unzip the download. In `about:addons`, select **Themes → System theme — auto**. Use horizontal tabs for the layout shown.
2. [Note your four current settings](docs/setup.md#before-installing) so you can restore them later.
3. In `about:profiles`, find the profile in use. Click **Show in Finder** beside **Root Directory**, then quit Firefox with **⌘Q**.
4. If you already have `chrome` or `user.js`, [back up and merge](docs/setup.md#install). Otherwise, copy both from the unzipped `FirefoxTint` folder beside `prefs.js`.
5. Reopen Firefox and press **⌘T** to see the tab row.

## Uninstall

Quit Firefox, remove only Tint’s files or merged lines and restore your backups. Reopen Firefox, [restore the four settings](docs/setup.md#update-or-remove) in `about:config` and restart.

## What’s new in v1.2.0 for macOS

- Tabs resize as you close one, even when the pointer stays still.
- Gmail’s landing page and inbox share one toolbar color.
- Reddit’s new dark preset checks the tab icon so unrelated thread titles stay neutral.
- Favorites sit closer together on wide New Tab pages.

## Windows 11 preview

[Download the Windows preview](https://github.com/CaspioNG/FirefoxTint/releases/download/v1.1.0/FirefoxTint-Windows-Preview.zip) · [Windows setup and transparency](docs/windows.md)

Simulated on macOS. Native Windows testing is pending.

[Troubleshooting](docs/setup.md#troubleshooting) · [Feedback](https://github.com/CaspioNG/FirefoxTint/issues)
