// landscape-tabs.js: vertical tabs while a phone is in landscape, horizontal tabs in portrait.
// Autoconfig file of Firefox. It runs the autoconfig file of mobile-config-firefox first, if there is one, and changes nothing in it.
// No timer: Firefox calls it when the shape of the window changes.

try {
    const folder = Services.dirsvc.get("GreD", Components.interfaces.nsIFile);
    const file = name => {
        const f = folder.clone();
        f.append(name);
        return f;
    };
    // Newer versions of Firefox load scripts from chrome: addresses only, not from file:
    Components.manager
        .QueryInterface(Components.interfaces.nsIComponentRegistrar)
        .autoRegister(file("landscape-tabs.manifest"));
    if (file("mobile-config-autoconfig.js").exists()) {
        Services.scriptloader.loadSubScript("chrome://landscape-tabs/content/mobile-config-autoconfig.js", {});
    }
} catch (e) {
    Components.utils.reportError("landscape-tabs, mobile-config-firefox: " + e);
}

try {
    const LANDSCAPE = "(orientation: landscape) and (max-height: 500px)";
    // Written to the defaults, not to the profile: gone without a trace when this file is gone
    const defaults = Services.prefs.getDefaultBranch("");
    defaults.setBoolPref("sidebar.position_start", false);
    defaults.setBoolPref("sidebar.animation.enabled", false);
    defaults.setBoolPref("sidebar.revamp.round-content-area", false);
    defaults.setBoolPref("sidebar.verticalTabs.dragToPinPromo.dismissed", true);
    Services.prefs.clearUserPref("sidebar.verticalTabs");

    const styles = Components.classes["@mozilla.org/content/style-sheet-service;1"].getService(
        Components.interfaces.nsIStyleSheetService
    );
    styles.loadAndRegisterSheet(
        Services.io.newURI("chrome://landscape-tabs/content/landscape-tabs.css"),
        styles.USER_SHEET
    );

    const setup = window => {
        const { document } = window;
        if (document.documentElement.getAttribute("windowtype") != "navigator:browser" || !window.toolbar.visible) {
            return;
        }
        const landscape = window.matchMedia(LANDSCAPE);
        const turn = () => defaults.setBoolPref("sidebar.verticalTabs", landscape.matches);
        landscape.addEventListener("change", turn);
        // Two windows of different shape: the one in front decides
        window.addEventListener("activate", turn);
        turn();
    };
    Services.obs.addObserver(setup, "browser-delayed-startup-finished");
} catch (e) {
    Components.utils.reportError("landscape-tabs: " + e);
}
