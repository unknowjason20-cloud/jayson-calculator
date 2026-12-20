# Jayson Calculator (sample native iOS app)

SwiftUI calculator, built free on GitHub Actions (macOS runner), packaged as an
unsigned IPA, signed on-device with your own free Apple ID via SideStore/AltStore.

## Direct install (after SideStore/AltStore is set up)
Add this source in SideStore/AltStore:
`https://raw.githubusercontent.com/unknowjason20-cloud/jayson-calculator/main/source.json`

Or download the IPA from Releases and open it with SideStore/AltStore.

Free Apple ID signatures expire after 7 days — refresh in SideStore/AltStore.
3 sideloaded apps max per free Apple ID.

## Build
Push to `main` or run Actions → Build iOS IPA. Logic tests run first, then
XcodeGen generates the project and xcodebuild builds unsigned
(CODE_SIGNING_ALLOWED=NO). IPA is uploaded as artifact + GitHub Release v1.0.0.
