---
name: firefox-tint-release
description: Prepare or verify Firefox Tint macOS releases, handle separately approved publication, and check docs-only changes in this repo.
---

Keep the README layout and install instructions intact. Leave Windows files and the v1.1.0 Windows download pin unchanged. Work directly without subagents for routine releases.

**Docs only** — Review the diff, run `git diff --check`, and verify affected links, anchors and assets. Stop there. Skip packaging, tagging and release creation.

**Prepare locally**

1. Review the diff since the last release. Check the proposed version, download links and tested Firefox version. Run available project tests. Only for behavior changes, visually check the affected flows in Firefox Tint Preview, never the regular profile.
2. From the clean final release commit, run `./scripts/release-macos.sh prepare "Short user-facing changelog"` once. Run `./scripts/release-macos.sh check` to verify the existing ZIP without rebuilding.
3. Report the version, commit, ZIP path, SHA-256, changelog and test gaps. Stop for separate explicit publication approval.

**After approval** — Confirm the target is CaspioNG/FirefoxTint and the tag is free. Recheck the approved commit and SHA-256 with `check`. If either changed, stop for fresh preparation and approval. Follow repository protections. Publish only the approved FirefoxTint.zip and notes against that commit. Verify the public download checksum, release and README links.
