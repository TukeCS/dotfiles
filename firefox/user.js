// ---- Desktop theme for the Firefox UI only (websites untouched, except for the colour of selected text) ----
user_pref("toolkit.legacyUserProfileCustomizations.stylesheets", true); // load chrome/*.css
user_pref("extensions.activeThemeID", "default-theme@mozilla.org");
user_pref("browser.theme.toolbar-theme", 0);                 // dark toolbars/menus
user_pref("widget.gtk.rounded-bottom-corners.enabled", false);
user_pref("browser.tabs.inTitlebar", 0);                     // no CSD buttons under Hyprland
// Selected text: a blue that stands out on light and on dark pages. The grey of the GTK theme did not.
user_pref("ui.highlight", "#3d6fb4");
user_pref("ui.highlighttext", "#ffffff");
