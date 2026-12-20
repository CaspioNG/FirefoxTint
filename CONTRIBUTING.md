# Contributing to Firefox Tint

Start with an issue for bugs or larger ideas. Include your Firefox version, OS,
and steps to reproduce. Use cropped screenshots and never share a Firefox
profile, browsing data or account details.

- Keep changes focused. macOS is the actively maintained version; Windows 11 is
  a separate preview and should stay unchanged unless a change is agreed first.
- Run `bash tests/check-theme.sh` from the repository. It checks the styles and
  preferences without opening Firefox.
- For visual changes, use an isolated Firefox profile. Note which Firefox
  version, light/dark modes, and interactions you actually checked.
- Do not include local experiments, backups, or generated ZIP files in a pull
  request. The GitHub workflow checks the source and packaging; it never
  publishes a release.

See the [macOS setup guide](docs/setup.md) or the [Windows preview guide](docs/windows.md)
for platform-specific setup.
