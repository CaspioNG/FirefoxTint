# Firefox Tint

![Firefox Tint on macOS with a translucent New Tab page and a single toolbar](docs/dark.webp)

<p align="center">
  A Safari-inspired CSS theme for Firefox.<br>
  <a href="https://github.com/CaspioNG/FirefoxTint/releases/latest/download/FirefoxTint.zip"><strong>Download for macOS</strong></a> ·
  <a href="https://github.com/CaspioNG/FirefoxTint/releases/latest/download/FirefoxTint-Windows-Preview.zip"><strong>Download for Windows 11 (preview)</strong></a><br>
  <a href="#install">Mac setup</a> · <a href="#windows-11-preview">Windows setup</a> ·
  <a href="https://github.com/CaspioNG/FirefoxTint/issues">Feedback</a>
</p>

## Windows 11 preview

![Simulated Windows 11 New Tab page with right-aligned window controls and 37% tint opacity](docs/windows.webp)

Simulated on macOS at 37% opacity. Colors depend on your backdrop. Native Windows testing is pending.

1. Unzip the Windows download. In `about:addons`, select **Themes → System theme — auto**.
2. In `about:config`, set `toolkit.legacyUserProfileCustomizations.stylesheets` to `true`.
3. In `about:profiles`, click **Open Folder** beside the active profile’s **Root Directory**. Exit Firefox.
4. Copy `chrome` beside `prefs.js` and reopen Firefox. If `chrome` exists, [back up and merge](docs/windows.md#install).

For a custom tint, [enable transparency](docs/windows.md#optional-transparency) and open `Windows-opacity.html` from the ZIP.

## macOS

Open a second tab to show the tab row below the toolbar.

![Firefox Tint in light mode with three tabs and a row of Favorites](docs/light.webp)

With one tab, the row folds away. The toolbar turns solid on websites.

![The Firefox website with a compact toolbar and centered address](docs/web.webp)

![YouTube with a matching dark toolbar and three tabs](docs/youtube.webp)

<a id="install"></a>

## Install with Firefox and Finder

1. Unzip the Mac download. In `about:addons`, select **Themes → System theme — auto**. [Save your settings](docs/setup.md#before-installing).
2. In `about:profiles`, click **Show in Finder** beside the active profile’s **Root Directory**.
3. Quit Firefox (**⌘Q**). Copy `chrome` and `user.js` beside `prefs.js`. If either exists, [merge safely](docs/setup.md#install).
4. Reopen Firefox and press **⌘T**.

[Troubleshooting](docs/setup.md#troubleshooting) · [Update or remove](docs/setup.md#update-or-remove)
