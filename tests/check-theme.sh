#!/bin/bash
# Check the distribution and exercise the launcher without opening a browser.
set -eu
cd "$(dirname "$0")/.."

expected=$(cat <<'PREFS'
user_pref("toolkit.legacyUserProfileCustomizations.stylesheets", true);
user_pref("browser.theme.native-theme", true);
user_pref("widget.macos.titlebar-blend-mode.behind-window", true);
user_pref("browser.tabs.allow_transparent_browser", true);
PREFS
)
[[ "$(grep -vE '^[[:space:]]*(//|$)' user.js)" == "$expected" ]] || {
    echo "Unexpected preference in user.js" >&2
    exit 1
}
# Only allow the reviewed scrollbar rules outside the Home theme.
scrollbars=$(awk '
  /@-moz-document/ {
    if (depth || ++rules > 2) exit 1
    if (rules == 1 && $0 != "@-moz-document url(\"about:newtab\"), url(\"about:home\") {") exit 1
  }
  !depth && !/@-moz-document/ && !/^\/\*.*\*\/$/ && NF { exit 1 }
  rules == 2 && NF && !/^ *\/\*.*\*\/$/ { print }
  {
    for (i = 1; i <= length; i++) {
      c = substr($0, i, 1)
      if (c == "{") depth++
      if (c == "}" && --depth == 0 && substr($0, i+1) ~ /[^[:space:]]/) exit 1
    }
  }
  END { if (depth || rules != 2) exit 1 }
' chrome/userContent.css)
expected_scrollbars='@-moz-document url-prefix("https:"), url-prefix("http:"), url-prefix("file:"), url("about:newtab"), url("about:home") {
  @media (-moz-platform: macos) and (display-mode: browser) and (pointer: fine)
         and (prefers-reduced-transparency: no-preference)
         and (forced-colors: none) and (prefers-contrast: no-preference) {
    html:root {
      scrollbar-width: thin;
      scrollbar-color: light-dark(#00000099, #ffffff80) light-dark(#ffffff40, #00000033);
    }
    html:root > body {
      scrollbar-color: auto;
    }
  }
}'
[[ "$scrollbars" == "$expected_scrollbars" ]] || {
    echo "Review website scrollbar scope, contrast and accessibility guards" >&2
    exit 1
}
grep -Fq ':root:not(.darkWallpaper, .lightWallpaper) body.activity-stream' chrome/userContent.css
# Home only hides search when at least one real shortcut exists. The hidden
# logo can move to the sidebar when users enable three or more rows.
grep -Fq '.nova-enabled:has(.top-sites-list .top-site-button)' chrome/userContent.css
grep -Fq ':not(:has(> aside > :not(.logo-and-wordmark-wrapper)))' chrome/userContent.css
grep -Fq 'grid-template-columns: repeat(auto-fill, var(--col-width))' chrome/userContent.css
grep -Fq 'outline: var(--focus-outline)' chrome/userContent.css
grep -Fq '.top-sites-list:not(.dnd-active) .top-site-button:hover .tile' chrome/userContent.css
grep -Fq 'translate: 0 -2px' chrome/userContent.css
grep -Fq 'row-gap: 12px' chrome/userContent.css
grep -Fq '[privatebrowsingmode]' chrome/userChrome.css
grep -Fq '[contentanalysisactive]' chrome/userChrome.css
grep -Fq '@-moz-document url("chrome://browser/content/browser.xhtml")' chrome/userChrome.css
# Keep the Home stylesheet out of full screen and standalone display modes.
grep -Fq '(display-mode: browser)' chrome/userContent.css
# Keep both the native and transparent Home colors available.
grep -Fq 'light-dark(#eeeff1, #212121)' chrome/userContent.css
grep -Fq 'rgb(33 33 33 / 55%)' chrome/userContent.css
grep -Fq 'rgb(66 66 66 / 40%)' chrome/userContent.css
grep -Fq -- '--fx-glass: light-dark(#ffffff0d, rgb(12 12 12 / 15%))' chrome/userChrome.css
grep -Fq -- '--fx-surface: light-dark(#ffffff5c, rgb(98 98 98 / 40%))' chrome/userChrome.css
grep -Fq -- '--urlbar-background-color: var(--fx-surface)' chrome/userChrome.css
grep -Fq 'background-color: var(--fx-tab-strip)' chrome/userChrome.css
grep -Fq 'background-color: var(--fx-selected-tab) !important' chrome/userChrome.css
if grep -Eq '@import|https?://|^ *opacity:' chrome/userChrome.css chrome/userContent.css; then
    echo "Review CSS scope and external resources" >&2
    exit 1
fi

# The optional Windows backdrop can clear only Home. Keep ordinary pages
# backed and require both the native backdrop and transparency opt-in.
for sheet in chrome/userChrome.css chrome/userContent.css; do
    grep -Fq '((-moz-platform: windows) or' "$sheet"
    grep -A1 -F '(-moz-platform: windows) and -moz-pref("browser.tabs.allow_transparent_browser") and' "$sheet" |
        grep -Fq '(-moz-windows-mica) and (prefers-reduced-transparency: no-preference)'
done
[[ $(grep -c -- '--fx-windows-opacity: 72%;' chrome/userChrome.css) == 1 ]]
[[ $(grep -c -- 'var(--fx-windows-opacity)' chrome/userChrome.css) == 2 ]]
grep -Fq '(-moz-platform: windows) and (width >= 800px)' chrome/userChrome.css
grep -Fq '(-moz-platform: windows) and (width < 800px)' chrome/userChrome.css
grep -Fq ':has(> #toolbar-menubar:not([inactive], [collapsed]))' chrome/userChrome.css
grep -Fq 'anchor-name: --fx-caption;' chrome/userChrome.css
grep -Fq 'anchor(--fx-caption start, 138px)' chrome/userChrome.css
grep -Fq 'inset-inline-end: calc(8px + var(--fx-end-controls, 0px))' chrome/userChrome.css
awk '
  /padding-inline: 6px !important;/ && !vertical { base = NR }
  /&\[tabs-hidden\] > #nav-bar {/ { vertical = NR }
  vertical && /padding-inline-end: 0 !important/ && NR < vertical + 3 { flush = 1 }
  vertical && /margin-inline-start: 16px !important/ && NR < vertical + 5 { gap = 1 }
  END { if (!base || vertical <= base || !flush || !gap) exit 1 }
' chrome/userChrome.css
grep -Fq 'abs(var(--fx-window-controls, 0px))' chrome/userChrome.css
grep -Fq '(-moz-windows-mica) and (prefers-reduced-transparency: no-preference)' chrome/userChrome.css
grep -Fq 'toolkit.legacyUserProfileCustomizations.stylesheets' docs/windows.md

# Catch motion rules that escape the accessibility media query.
for stylesheet in chrome/userChrome.css chrome/userContent.css; do
    grep -Fq '(prefers-reduced-transparency: no-preference)' "$stylesheet"
    grep -Fq '(forced-colors: none)' "$stylesheet"
    grep -Fq '(prefers-contrast: no-preference)' "$stylesheet"
    awk '
      /@media .*prefers-reduced-motion: no-preference/ { motion = depth + 1 }
      /^[[:space:]]*(transition|animation|scale|translate):/ && !motion {
          print FILENAME, NR, "unguarded motion"
          exit 1
      }
      {
          depth += gsub(/{/, "{") - gsub(/}/, "}")
          if (depth < motion) motion = 0
      }
      END { if (depth) exit 1 }
    ' "$stylesheet"
done
grep -Fq '#PersonalToolbar[initialized]:has(> #personal-toolbar-empty:not([hidden]))' chrome/userChrome.css
grep -Fq '#star-button-box:not(:has(#star-button[starred]))' chrome/userChrome.css
grep -Fq '@keyframes fx-tint-loading {' chrome/userChrome.css

# Check known toolbar regressions. Assumes at most one opening brace per line.
# The live preview still needs resize and repeated-click checks.
awk '
  function isBrowserWindow(selector) {
    return selector ~ /#main-window\[customtitlebar\]:not\(/ &&
        selector ~ /\[inFullscreen\]/ && selector ~ /\[inDOMFullscreen\]/ &&
        selector ~ /\[macOSNativeFullscreen\]/ && selector ~ /\[fullscreenNavToolboxHidden\]/ &&
        selector ~ /\[taskbartab\]/ && selector ~ /\[mini-window\]/ && selector ~ /\[popup-window\]/ &&
        selector ~ /\[web-extension-popup-window\]/ && selector ~ /\[chromeless-window\]/ &&
        selector ~ /\[chromehidden~="toolbar"\]/ && selector ~ /\[aiwindow-immersive-view\]/
  }
  function isLocalHome(selector) {
    return (selector ~ /#identity-box\.localResource\[pageproxystate="invalid"\]/ &&
        selector ~ /\.tabbrowser-tab\[selected\]\[visuallyselected\]\[image="chrome:\/\/branding\/content\/icon32.png"\]/ &&
        selector ~ /#tabbrowser-tabpanels:not\(\[splitview\], \[pendingpaint\]\)/)
  }
  function isSettledHome(selector) {
    return isLocalHome(selector) && selector ~ /icon32.png"\]:not\(\[busy\]\)/
  }
  function isActivePane(selector) {
    return selector ~ /\.deck-selected/ && selector ~ /browser\[primary="true"\]\[transparent="true"\]/ &&
        selector ~ /#tabbrowser-tabpanels:not\(\[splitview\], \[pendingpaint\]\)/
  }
  function report(message) { print FILENAME, NR, message; failed = 1 }
  {
    selector = selector " " $0
    if (/{/) {
      sub(/[[:space:]]*{.*/, "", selector)
      scope[depth + 1] = scope[depth] " " selector
      rule[++depth] = selector
    }
    if (/[{};]/) selector = ""
  }
  /^[[:space:]]*[-a-z]+:/ && !isBrowserWindow(scope[depth]) {
    report("Keep all theme declarations inside the normal browser window guard")
  }
  scope[depth] ~ /\.urlbar-background/ && /^[[:space:]]*(inset-block|background-image|box-shadow):/ {
    if (scope[depth] !~ /:not\([^)]*\[popover-open\]/ || scope[depth] !~ /:not\([^)]*\[remotecontrol\]/)
      report("Keep native address bar suggestions and remote control warnings visible")
  }
  /--fx-background: light-dark\(#f2f2f4, #202022\)/ && scope[depth] !~ /:has\(|allow_transparent_browser/ {
    solidBar = scope[depth]
  }
  /--fx-site-edge: var\(--fx-background\)/ {
    site = scope[depth]
    if (!index(site, ":not([lwtheme])") || !index(site, "#identity-box.verifiedDomain") ||
        !index(site, "#tabbrowser-tabpanels:not([splitview], [pendingpaint])") ||
        !index(site, ".tabbrowser-tab[selected][visuallyselected]"))
      report("Only tint the selected secure tab in a settled, unsplit window")
    if (index(site, "[label$=\" - Watch Live on KICK\" i]") &&
        index(site, "[label$=\" - KICK Streaming\" i]")) kick = 1
    if (index(site, "[label$=\" - Twitch\"]")) twitch = 1
    if (index(site, "[label$=\" - Gmail\"]")) gmail = 1
    if (index(site, "[label$=\" / X\"]")) xSite = 1
    if (index(site, "[label=\"GitHub\"]") && index(site, "[label$=\" - GitHub\"]")) github = 1
  }
  /--fx-background: #fff;/ && index(scope[depth], "[label$=\" · GitHub · GitHub\"]") {
    githubHome = 1
  }
  /--fx-background: #e8edf5;/ && scope[depth] ~ /-moz-platform: macos/ {
    gmailMac = index(scope[depth], "[label=\"Gmail\"], [label$=\" - Gmail\"]")
  }
  /--fx-background:/ && rule[depth] ~ /\[label="Gmail"\]\)$/ && rule[depth-1] !~ /-moz-platform: windows/ {
    report("Keep the macOS Gmail landing page and inbox colors identical")
  }
  /--fx-background: #0e1113;/ && scope[depth] ~ /label="Reddit"/ {
    reddit = scope[depth] ~ /prefers-color-scheme: dark/ && rule[depth] ~ /\[image\$=/
  }
  /\[label\*=" : r\// { report("A generic thread title can appear outside Reddit") }
  /--fx-background: #000;/ && index(scope[depth], "[label$=\" · GitHub\"]:not([label$=\" · GitHub · GitHub\"])") {
    githubPages = 1
  }
  /\[label\^="(Gmail|GitHub) - "\]/ && !/\[label\$=" · GitHub"\]/ {
    report("A title starting with a brand can belong to another site")
  }
  /\[label\$=" on KICK"/ {
    report("Avoid matching ordinary article titles ending in on Kick")
  }
  /--tab-text-color-selected: var\(--fx-ink\)/ && scope[depth] ~ / - Watch Live on KICK/ {
    kickInk = (scope[depth] ~ /prefers-color-scheme: light/ && rule[depth] ~ /#navigator-toolbox/)
  }
  /--fx-background: #0f0f0f/ {
    youtube = scope[depth]
    titles = youtube
    if (youtube !~ /prefers-color-scheme: dark/ || youtube !~ /#identity-box\.verifiedDomain/ ||
        youtube !~ /#tabbrowser-tabpanels:not\(\[splitview\], \[pendingpaint\]\)/ ||
        youtube !~ /\.tabbrowser-tab\[selected\]\[visuallyselected\]:is\(/ ||
        !index(youtube, "[label=\"YouTube\"]") || !index(youtube, "[label$=\" - YouTube\"]") ||
        !index(youtube, "[label^=\"(\"][label$=\") YouTube\"]") ||
        gsub(/\[label/, "", titles) != 4)
      report("Limit YouTube colors to selected dark tabs with matching titles")
  }
  youtube && scope[depth] == youtube {
    if (/--fx-surface: #222;/) ytControls = 1
    if (/--fx-tab-strip: #1c1c1c;/) ytStrip = 1
    if (/--fx-selected-tab: #383838;/) ytTab = 1
  }
  youtube && index(scope[depth], youtube) && rule[depth] ~ /#navigator-toolbox/ &&
      /border-bottom-color: var\(--fx-background\) !important/ { ytBorder = 1 }
  /--chrome-content-separator-color: var\(--fx-background\)/ {
    if (rule[depth] !~ /\.deck-selected:not\(\.split-view-panel\)/)
      report("Only match the selected pane separator")
    if (youtube && index(scope[depth], youtube)) matchedEdge = 1
    else if (index(scope[depth], "&[theme-effective-id=")) adaptiveEdge = 1
    else report("Unexpected separator override")
  }
  /--fx-tab-strip: #303033/ { solidStrip = scope[depth] }
  /--fx-selected-tab: #434346/ { solidTab = scope[depth] }
  /--fx-background: var\(--fx-glass\)/ {
    glassBar = scope[depth]
    if (glassBar ~ /allow_transparent_browser/)
      report("Home toolbar glass must work with native page rendering")
  }
  scope[depth] ~ /#navigator-toolbox/ && /background-color: var\(--fx-background\) !important/ {
    toolbar = 1
  }
  /--fx-toolbar-shadow: 0 / && scope[depth] == solidBar { shadowDefined = 1 }
  /--fx-toolbar-shadow: none;/ {
    if (youtube && scope[depth] == youtube) youtubeFlat = 1
    if (index(scope[depth], "&[theme-effective-id=")) adaptiveFlat = 1
  }
  rule[depth] ~ /#navigator-toolbox:not\(\.fullscreen-floating-toolbox\)$/ {
    if (/box-shadow: var\(--fx-toolbar-shadow\)/) toolbarShadow = 1
    if (/--browser-area-z-index-toolbox: calc\(var\(--browser-area-z-index-tabbox\) \+ 1\)/) abovePage = 1
    if (/padding-block-end: 2px;/) loadingSpace = 1
  }
  scope[depth] ~ /#navigator-toolbox/ && /transition: background-color 180ms ease-out/ {
    toolbarFade = 1
  }
  /\.browserContainer|& #browser[, ]/ && scope[depth] !~ /browser\.tabs\.allow_transparent_browser/ {
    report("Content backing must stay inside the transparency preference guard")
  }
  /background-color: #757474/ {
    if (scope[depth] !~ /#tabbrowser-tabpanels \.browserContainer:has/ ||
        scope[depth] !~ /browser\[type="content"\]\[transparent="true"\]/)
      report("Scope the unpainted-page fallback to transparent tab content")
    opaque = 1
  }
  rule[depth] ~ /& #browser$/ && /background-color: transparent/ {
    if (!isSettledHome(scope[depth])) report("Only settled Home may clear the outer backing")
    clearHome = 1
  }
  scope[depth] ~ /& #browser/ && scope[depth] !~ /\.browserContainer/ {
    if (/background-color: light-dark\(#eeeff1, #202022\)/) solidBase = 1
    if (/transition: background-color 180ms ease-out/) fade = 1
  }
  scope[depth] ~ /\.browserContainer/ && /transition:/ {
    if (!isActivePane(scope[depth]) || scope[depth] !~ /\[busy\]:not\(\[image\]\)/ ||
        scope[depth] !~ /\[pageproxystate="valid"\]:not\(\.localResource\)/ ||
        !/transition: background-color 0s 50ms !important/)
      report("Keep the brief hold on the active web pane")
    if (scope[depth] !~ /#back-button:hover:not\(:active, \[disabled\], \[open\]\)/)
      report("Missing brief hold on Back release")
    hold = 1
  }
  scope[depth] ~ /\.browserContainer/ && /background-color: light-dark/ {
    loading = scope[depth]
    if (!isActivePane(loading) ||
        loading !~ /\[selected\]\[visuallyselected\]\[busy\]\[image="chrome:\/\/branding\/content\/icon32.png"\]\),/ ||
        loading !~ /#identity-box\.localResource\[pageproxystate="invalid"\]/ ||
        loading !~ /#urlbar:not\(\[focused\], \[usertyping\]\) #urlbar-input:placeholder-shown/ || !/#202022/)
      report("Missing shortcut or Back protection")
    if (loading !~ /#identity-box\[pageproxystate="valid"\]:not\(\.localResource\)/ ||
        loading !~ /#back-button:active:hover:not\(\[disabled\], \[open\]\)/ ||
        loading !~ /#stop-button:not\(\[disabled\]\)\):has\(\.tabbrowser-tab\[selected\]\[visuallyselected\]:not\(\[busy\]\)/)
      report("Missing early Back protection for web navigation")
  }
  scope[depth] ~ /\.browserContainer/ && /background-color: transparent/ {
    home = scope[depth]
    if (!isLocalHome(home) || isSettledHome(home) || !isActivePane(home))
      report("Keep website, inactive and split panes opaque")
  }
  /mask: url\("data:image\/svg/ {
    if (scope[depth] !~ /#nav-bar-customization-target > #ipprotection-button:not/ ||
        rule[depth] !~ /\.ipprotection-icon-stack > \.toolbarbutton-icon$/)
      report("Keep the shield mask off the VPN status layers and overflow menu")
    shield = 1
  }
  rule[depth] ~ /#TabsToolbar$/ && /^[[:space:]]*height: 0 !important;/ &&
      rule[depth-1] ~ /:has\(\.tabbrowser-tab\[selected\]\)/ {
    guard = rule[depth-1]
    if (guard ~ /\[(soundplaying|muted|activemedia-blocked|pictureinpicture)\]/)
      report("Media activity must not reveal a single tab")
    if (guard ~ /:not\(\[selected\]\)/ && guard ~ /\[pinned\]/ && guard ~ /\[sharing\]/ &&
        guard ~ /\[tab-note\]/ && guard ~ /tab-group/ && guard ~ /tab-split-view-wrapper/)
      singleTab = 1
  }
  /--fx-selected-tab: rgb\(104 104 104/ { raisedHome = isSettledHome(scope[depth]) }
  /--fx-tab-rim: inset 0 0 0 1px/ { raisedEdge = 1 }
  /anchor-name: --fx-tabs-end;/ {
    tabEnd = scope[depth] ~ /#tabbrowser-tabs\[orient="horizontal"\].*:not\(\[overflow\], \[movingtab\]\).*#tabbrowser-arrowscrollbox-periphery/
  }
  /inset-inline-end: anchor\(--fx-tabs-end start, 0px\);/ {
    paintedStrip = scope[depth] ~ /#tabbrowser-tabs\[orient="horizontal"\].*::before/
  }
  /transition: background-color 130ms ease-out, box-shadow/ {
    switchFade = scope[depth] ~ /horizontal.*:not\(\[movingtab\]\).*tab-background:not\(\[multiselected\]\)/
  }
  /--fx-toolbar-height: 44px/ { compact = 1 }
  /min-height: var\(--fx-toolbar-height\)/ && rule[depth] ~ /#nav-bar$/ { compactBar = 1 }
  /inset-block-start: calc\(\(var\(--fx-toolbar-height\) - 36px\) \/ 2\)/ && rule[depth] ~ /#new-tab-button$/ { alignedPlus = 1 }
  /--urlbar-background-overhang-open:/ {
    fitsWindow = /var\(--fx-toolbar-height\).*var\(--urlbar-height\).*!important/ && scope[depth] ~ /browser.nova.enabled/
  }
  /--panel-border-radius:/ {
    if (rule[depth] ~ /& #tab-preview-panel$/) preview = 1
    else if (rule[depth] ~ /:is\(#appMenu-popup, #unified-extensions-panel, #downloadsPanel, #widget-overflow\)$/) panels = 1
    else report("Unexpected popup style")
  }
  scope[depth] ~ /#tab-preview-panel/ && /display:|visibility:|pointer-events:/ {
    report("Let Firefox control thumbnail visibility and note interaction")
  }
  /text-align: center/ && rule[depth] ~ /#urlbar-input:dir/ {
    address = rule[depth] ~ /pageproxystate="valid".*domaindir="ltr".*:dir\(ltr\):not\(.*focused.*usertyping.*open.*popover-open.*searchmode.*textoverflow.*verifiedDomain.*certUserOverridden/
  }
  /animation: fx-tint-loading/ {
    activity = scope[depth] ~ /:has\(\.tabbrowser-tab\[selected\]\[visuallyselected\]\[busy\]\).*#navigator-toolbox.*::after/
  }
  /pointer-events: none/ && rule[depth] ~ /#navigator-toolbox.*::after/ { passive = 1 }
  /box-shadow: var\(--fx-field-rim\) !important/ { restingRim = 1 }
  /box-shadow: var\(--fx-field-rim\), .*AccentColor/ {
    focus = scope[depth] ~ /#urlbar:not.*popover-open.*remotecontrol.*focused.*suppress-focus-border/
  }
  /box-shadow: inset/ && scope[depth] ~ /horizontal.*pinned.*tab-background:not.*selected.*multiselected/ { pinned = 1 }
  /flex-basis: max\(0px, -1 \* var\(--fx-offset\)/ { leading = 1 }
  /flex-basis: max\(0px, var\(--fx-offset\)/ { trailing = 1 }
  /--fx-offset: calc/ && scope[depth] ~ /#nav-bar/ { balance = 1 }
  /--fx-window-controls: 80px;/ && rule[depth] ~ /#nav-bar$/ { titlebarWidth = 1 }
  /--tab-background-color-hover: var\(--fx-hover,/ { adaptiveHover = 1 }
  /var\(--fx-vpn-offset, 0px\)/ && /var\(--fx-extension-start, 0px\) - var\(--fx-extension-end, 0px\)/ { extraButtons = 1 }
  /--tab-max-width:[[:space:]]*none/ { report("Keep tab max-width animatable") }
  scope[depth] ~ /\.tabbrowser-tab([^[:alnum:]_-]|$)/ && /^[[:space:]]*max-width:/ {
    guard = "&:not([overflow], [using-closing-tabs-spacer])"
    survivor = ".tabbrowser-tab[fadein]:not([pinned], [closing])[style*=\"max-width:\"][style*=\"px !important\"]"
    target = rule[depth]
    sub(/^.*\*\//, "", target)
    gsub(/[[:space:]]+/, " ", target)
    if (rule[depth-1] ~ /#tabbrowser-tabs\[orient="horizontal"\]$/ &&
        target == " " guard " " survivor &&
        /^[[:space:]]*max-width: var\(--tab-max-width\) !important;$/)
      rebalance = 1
    else report("Keep tab max-width animatable so Firefox can finish closing tabs")
  }
  scope[depth] ~ /:has\(\.tabbrowser-tab/ && rule[depth] ~ /#new-tab-button$/ && /(display|position|inset[^:]*):/ {
    report("Keep New Tab placement independent of the number of tabs")
  }
  rule[depth] ~ /#new-tab-button$/ && /position:[[:space:]]*absolute/ { fixedPlus = 1 }
  scope[depth] ~ /\[downloadsbuttonshown\]/ && /--fx-download-offset:/ { downloads = 1 }
  /var\(--fx-download-offset[,)]/ { balanced = 1 }
  rule[depth] ~ /#urlbar-container/ && /(margin-inline[^:]*|max-width|flex|flex-basis):/ {
    for (i = 1; i < depth; i++)
      if (rule[i] ~ /@media .*width/ && rule[i] !~ /sidebar\.verticalTabs/)
        report("Avoid a separate width breakpoint for address bar positioning")
  }
  /}/ { depth-- }
  END {
    if (!kick || !twitch || !gmail || !xSite || !github) report("Missing site title preset")
    if (!gmailMac || !reddit) report("Check the shared Gmail palette and Reddit icon match")
    if (!githubHome || !githubPages) report("GitHub homepage and public pages need distinct headers")
    if (!kickInk) report("Keep selected tab text legible on dark headers in light mode")
    if (!youtube || !matchedEdge || !ytBorder) report("Missing dark YouTube toolbar or separator match")
    if (!ytControls || !ytStrip || !ytTab) report("Missing dark YouTube control or tab colors")
    if (!adaptiveEdge) report("Missing adaptive separator")
    if (!opaque) report("Missing fallback for unpainted pages in normal windows")
    if (!home || !clearHome) report("Missing Home backing rule")
    if (!loading || !solidBase || !fade || !hold || !toolbarFade) report("Missing Home navigation fade")
    if (!toolbar || !solidBar) report("Search results and websites need an opaque toolbar by default")
    if (!shadowDefined || !toolbarShadow || !abovePage || !loadingSpace) report("Check toolbar shadow placement and loading space")
    if (!youtubeFlat || !adaptiveFlat) report("Keep matched website edges free of the toolbar shadow")
    if (solidBar != solidStrip || solidBar != solidTab) report("Missing opaque tab colors on websites")
    if (!isSettledHome(glassBar)) report("Only Home and New Tab should use the glass toolbar")
    if (!shield) report("Missing compact VPN shield")
    if (!raisedHome || !raisedEdge || !switchFade) report("Missing active-tab contrast or transition")
    if (!tabEnd || !paintedStrip) report("Stop the strip at the last tab during mouse-close width locks")
    if (!singleTab) report("Preserve single-tab hiding and its status exceptions")
    if (!rebalance) report("Let remaining tabs expand without waiting for mouse movement")
    if (!compact || !compactBar || !alignedPlus || !fitsWindow) report("Check compact toolbar and suggestion placement")
    if (!panels || !restingRim || !focus || !pinned) report("Check menu scope, address focus and pinned tab styling")
    if (!preview || !address || !activity || !passive) report("Check hover card, idle address and active loading line")
    if (!balance || !leading || !trailing || !extraButtons) report("Missing two-sided address bar alignment")
    if (!titlebarWidth) report("Check measured macOS titlebar width and trailing margin")
    if (!adaptiveHover) report("Keep adaptive tab hover colors legible")
    if (!fixedPlus) report("Missing stable toolbar position for New Tab")
    if (!downloads || !balanced) report("Missing Downloads spacing adjustment")
    exit failed
  }
' chrome/userChrome.css


echo "Passed static Firefox Tint checks."
