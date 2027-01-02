# PFP Printer font assets

The app bundles the normal and italic variable families used by the approved card typography. Files are fetched from the immutable Google Fonts repository revision below during the first M2 validation build, verified against their Git blob SHA-1, and then synchronized into this application branch by the existing workflow.

- Source repository: https://github.com/google/fonts
- Pinned revision: `d50d12f162efc7bde4ce60f64b03949c56c9f317`
- License: SIL Open Font License 1.1; the complete upstream license for each family is included beside its font files and in the APK assets.

## Roboto

- Flutter family: `Roboto`
- Files: `Roboto[wdth,wght].ttf`, `Roboto-Italic[wdth,wght].ttf`
- Axes: width 75–100; weight 100–900.
- License: `roboto/OFL.txt`

## Roboto Serif

- Flutter family: `Roboto Serif`
- Files: `RobotoSerif[GRAD,opsz,wdth,wght].ttf`, `RobotoSerif-Italic[GRAD,opsz,wdth,wght].ttf`
- Axes: grade -50–100; optical size 8–144; width 50–150; weight 100–900.
- License: `roboto_serif/OFL.txt`

The approved renderer must use these registered families and their variable axes. The old Noto labels in artwork JSON are legacy metadata and must not be used as the runtime font choice. A device-installed font is not an acceptable silent fallback.
