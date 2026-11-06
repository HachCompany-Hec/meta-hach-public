#
# hach-browser-check.bbclass: Stops the build when HACH_BROWSER (conf/distro/hec.inc) is not a known kiosk browser.
#
# Hach Company 2026
#

# An unknown value would otherwise build an image with no browser and no kiosk service, as if it were "none".
HACH_BROWSER_VALUES = "chromium wpewebkit none"

addhandler hach_browser_check
hach_browser_check[eventmask] = "bb.event.ConfigParsed"
python hach_browser_check() {
    browser = e.data.getVar('HACH_BROWSER')
    valid = e.data.getVar('HACH_BROWSER_VALUES').split()
    if browser not in valid:
        bb.fatal('HACH_BROWSER = "%s" is not one of: %s' % (browser, ', '.join(valid)))
}
