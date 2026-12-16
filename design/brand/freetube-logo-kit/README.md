# FreeTube logo kit: Open Tube

**Idea:** one tube bent into a play triangle that stays open.

## Contents

| Folder | Contents |
|---|---|
| `svg/` | Masters: symbol, small-size symbol, wordmark, horizontal lockup, stacked lockup |
| `svg/one-colour/` | Black, white and violet versions of each master |
| `png/` | Transparent PNG exports |
| `app-icon/AppIcon.appiconset/` | iOS, iPadOS and macOS icon set with dark and tinted variants |
| `app-icon/layers/` | Foreground and background layers for Icon Composer, and tvOS layer sources |
| `app-icon/tvos/` | tvOS back and front layers at 400x240, 800x480 and 1280x768 |
| `web/` | `favicon.ico`, favicon PNG files, `apple-touch-icon.png`, 192 and 512 icons |
| `presentation/` | Presentation board (HTML) and its specification |
| `licences/` | SIL Open Font License for Nunito |
| `GUIDELINES.md` | One-page usage guide |

## Construction

- Canvas 256 x 256. Centre line: (60,128) to (60,208) to (198.56,128) to (60,48).
- Stroke width 36 with round ends and round outer corners. The angles are 30 degrees and 90 degrees.
- The small-size symbol has a stroke width of 44 and a larger opening. Use it at 32 px and below. The app icon uses it.
- All shapes are filled outlines. The files contain no live text, no strokes and no raster images.
- The wordmark is Nunito ExtraBold (weight 800), converted to outlines with kerning.

## Checks done

- YouTube Branding Guidelines: no YouTube logo, no red, no rounded rectangle with a play triangle.
- Apple Human Interface Guidelines, app icons (change log 2026-10-28): square unmasked layers, no text, no custom effects, sRGB.
- White on violet `#6D3BEB` has a contrast ratio of 6.1:1.
- `svg_audit.py` score: 99 of 100 for the two symbols.

## Open items

- No trademark search was done. FreeTube is the name of an existing open-source desktop client.
- The icon set is not installed in the Xcode project.
- There is no Icon Composer `.icon` file. Import `app-icon/layers/foreground-1024.svg` and set the background gradient `#8459F7` to `#4B1FC2`.
- The tvOS layers are not installed in the tvOS image stacks. The top shelf images are not in this kit.
- CMYK and Pantone values are estimates. Get a print proof before a print run.
- No person looked at the presentation board in a browser.
