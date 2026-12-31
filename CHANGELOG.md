# Changes

| Date | Patch | Revision | Change |
|---|---|---|---|
| 2026-12-31 | keyboard-lower-split | 1.3 | an open keyboard stays open when the phone is turned, a closed one stays closed; before, it closed in GNOME Console. This app loses the text cursor at a turn: tap the terminal once before typing |
| 2026-12-31 | keyboard-lower-split | 1.2 | in landscape all 19 keys for the terminal are in sight instead of 12, and six word suggestions instead of three. A layout chosen by hand stays when the phone is turned |
| 2026-12-31 | firefox-landscape-tabs | 1.0 | first release: in landscape the tabs of Firefox are a list at the right, and the website gets 269 instead of 224 points of height; in portrait two tabs and a bit are in sight |
| 2026-12-31 | keyboard-lower-split | 1.1 | fixed: an empty bar stayed above the keys in landscape after a field for a PIN or phone number. The number pad is as high as the letters, and split in landscape. The background is no longer visible for a moment when word suggestions are switched off or the keyboard closes; it starts to close 0.1 seconds later |
| 2026-12-31 | phoc-rotation-fixes | 1.4 | an Android app that is chosen in the app switcher after a turn no longer lies on its side until it has drawn; the background is seen for that moment |
| 2026-12-31 | phosh-switcher-cards, phosh-home-bar-landscape | 1.5, 1.4 | cards of windows that need up to three times the usable height, such as the form for a new contact, fill their width in landscape. Fixed: a card that was swiped to but not tapped could lie on its side or upside down after a turn, since 1.4 and 1.3 |
| 2026-12-31 | patches.sh | 2.1 | new entry 10, Firefox tabs |
| 2026-12-31 | android-autostart-wait-for-keyboard, lean-wallpapers | | READMEs: neutral wording; the patches are unchanged |
| 2026-12-30 | README | | animation and pictures of the app switcher recorded again with phoc-rotation-fixes 1.3 and phosh-switcher-cards 1.4; the side "before" is unchanged |
| 2026-12-30 | patches.sh | 2.0 | nine entries instead of 15: patches that belong together are installed and removed as one, two are options below their entry. What is installed stays as it is, and the names of the folders still work. The menu shows `1 of 2` if one of two folders is missing. Fixed: `u` is shown whenever something can be updated; before, it was missing if there were only updates |
| 2026-12-30 | phosh-rotation-fixes | | no longer in the menu: phosh-switcher-cards contains it and replaces it with the next `a` or `u` |
| 2026-12-30 | ofono2mm-band-71 | | the menu says how the band is switched on after the installation |
| 2026-12-29 | weather-landscape | 1.0 | first release: GNOME Weather can be scrolled in landscape |
| 2026-12-29 | android-rotation | 1.2 | no longer locks the rotation of Android: apps see auto-rotate as on |
| 2026-12-29 | android-rotation | 1.1 | apps that only allow portrait fill the screen in landscape instead of a narrow strip |
| 2026-12-29 | phoc-rotation-fixes | 1.3 | over full-screen apps such as Android: the first swipe opens the app switcher, and the bars no longer stay over the app. Android apps no longer flash on one side of the screen when the phone turns |
| 2026-12-29 | phosh-switcher-cards, phosh-home-bar-landscape | 1.4, 1.3 | pictures in the app switcher fill the width of their card in landscape, also if the on-screen keyboard was open; Android apps that are left while the phone turns keep their earlier picture; no button to leave full screen for Android apps. The on-screen keyboard no longer opens behind Android apps. Home bar 1.3 also: less empty space and a lower search bar in the app switcher in landscape |
| 2026-12-29 | phosh-switcher-cards | 1.1 | fixed: the waiting circle of a card no longer turns behind the lock screen |
| 2026-12-29 | patches.sh | 1.2 | `reboot` is shown only if a restart is needed |
| 2026-12-29 | wifi-first-with-vpn | 1.0 | first release: Wi-Fi is used before mobile data while a VPN is on |
| 2026-12-29 | patches.sh | 1.1 | the menu is a table that fits a phone in portrait; checks again before `a` and `u`, so a refused patch can be tried again |
| 2026-12-29 | all scripts | | "v1.0" instead of "revision 1.0"; what they do is unchanged |
| 2026-12-29 | patches.sh | 1.0 | new: a menu for all patches; shows their state, installs or renews only what is needed, removes |
| 2026-12-29 | phosh-home-bar-landscape | 1.0 | first release, optional: higher home bar in landscape |
| 2026-12-29 | | | README: installation with the menu, unpacking installs nothing; which scripts have run on a phone |
| 2026-12-28 | keyboard-lower-split | 1.0 | first release: lower keyboard, split in landscape; pictures of all layouts |
| 2026-12-28 | phoc-rotation-fixes | 1.2 | correction: with the on-screen keyboard open, the screen could stay in the old direction until the next touch |
| 2026-12-26 | all except android-rotation and wifi-dhcp-broadcast | | READMEs in plain English; programs and scripts unchanged |
| 2026-12-26 | phoc-rotation-fixes, phosh-switcher-cards | | animation and pictures, before and after; correction: Android apps are stretched or on their side in the app switcher only with android-rotation, without it they stay narrow |
| 2026-12-26 | lean-wallpapers | 1.0 | first release: GNOME's wallpapers in the size of the screen |
| 2026-12-26 | phosh-switcher-cards | 1.0 | first release |
| 2026-12-26 | phosh-rotation-fixes | 1.1 | script only, same program: can be exchanged with phosh-switcher-cards without an undo |
| 2026-12-26 | phoc-rotation-fixes, phosh-rotation-fixes | | READMEs: results with phosh and phoc 0.59; correction: `panel-flash.patch` needs two names changed there |
| 2026-12-25 | all READMEs | | what was tested on a phone and what on a PC |
| 2026-12-25 | phoc-rotation-fixes | 1.1 | no black areas while the screen turns |
| 2026-12-25 | all scripts | | no empty folder left in `/var/lib/furios-patches` when an original file is missing |
| 2026-12-24 | android-rotation | 1.0 | first release |
| 2026-12-24 | andromeda-composer-watchdog | 1.0 | first release |
| 2026-12-24 | android-autostart-wait-for-keyboard | 1.0 | first release |
| 2026-12-24 | phoc-rotation-fixes | 1.0 | first release |
| 2026-12-24 | phosh-rotation-fixes | 1.0 | first release |
| 2026-12-24 | ofono2mm-signal-icon | 1.0 | first release |
| 2026-12-24 | ofono2mm-band-71 | 1.0 | first release |
| 2026-12-24 | signal-strength-scale | 1.0 | first release |
| 2026-12-24 | wifi-dhcp-broadcast | 1.0 | first release |
