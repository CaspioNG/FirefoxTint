# Firefox Tint · Windows 11 preview

Tested in a simulated layout. Native Windows testing is still pending.

## Install

1. Extract the Windows ZIP. Only the `chrome` folder goes into your profile.
2. In `about:addons`, select **Themes → System theme — auto**. Use horizontal tabs and leave **Title Bar** unchecked in **Customize Toolbar**.
3. In `about:config`, note the old value of `toolkit.legacyUserProfileCustomizations.stylesheets` and set it to `true`.
4. In `about:profiles`, click **Open Folder** beside the active profile’s **Root Directory**. Exit Firefox from its menu.
5. Copy `chrome` beside `prefs.js`. If `chrome` already exists, back it up outside the profile and merge only `userChrome.css` and `userContent.css`. Reopen Firefox.

Press **Ctrl+T** to show the tab row and **Ctrl+W** to close the new tab. Narrow windows and a visible menu bar keep the row. Windows contrast themes keep Firefox’s own styling.

## Optional transparency

On Windows 11 22H2 or newer, turn on **Windows Settings → Accessibility → Visual effects → Transparency effects**. In `about:config`, note the original values first. Use only settings your Firefox already lists.

- Set `widget.windows.mica` to `true` for a wallpaper tint. For Acrylic blur, also set `widget.windows.mica.toplevel-backdrop` to `2` if supported.
- Open `Windows-opacity.html` from the extracted ZIP. Pick **0%** (clear tint) to **100%** (solid), then click **Save userChrome.css**. Exit Firefox and replace the theme’s `chrome/userChrome.css` with that file.
- To keep personal edits, change only `--fx-windows-opacity: 72%;` in your existing stylesheet instead. The slider adjusts the Home backdrop. Buttons and the address bar keep their own shading. Windows supplies the actual colors.
- Leave page transparency off for normal browsing. To extend the Home toolbar tint to the New Tab page, optionally set `browser.tabs.allow_transparent_browser` to `true`. This affects every tab and may affect sidebars. Turn it off if websites look different.

Restart Firefox to apply changes. Without a supported backdrop the theme stays solid.

## Remove

Exit Firefox. Remove only Tint’s files or edits, restore your backup, then reopen Firefox. Restore all changed preferences and your previous theme. Restart Firefox.
