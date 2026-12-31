# PFP Printer — Mechanical Asset Mapping v1

Status: **visual mapping study**. The user-confirmed standby composition is measured; the illustrated working travel and timing are not locked as runtime values.

## Sources
- Official static background: `PFP_Printer_Static_Background_With_Paper.png` (1536×1536; not modified).
- Original dynamic assets: `01_crossbar.png`, `02_slider_left.png`, `03_slider_right.png`, `04_print_head.png` (all original PNGs retained unchanged).
- Standby placement source: `05_preview_on_approved_background.jpg` inside `PFP_Printer_Dynamic_Transparent_v4.zip`, confirmed by the user as the standby composition.

## Standby placement on the 1536×1536 background

| Asset | X | Y | Width | Height |
|---|---:|---:|---:|---:|
| Crossbar | 251 | 205 | 1058 | 38 |
| Left slider | 107 | 200 | 113 | 119 |
| Right slider | 1318 | 202 | 110 | 115 |
| Printhead | 670 | 200 | 195 | 127 |

These rectangles were recovered by masked image matching of the original RGBA PNG assets against the confirmed 1254×1254 v4 preview, then scaled to the official 1536×1536 coordinate space. This preserves the accepted standby pose rather than eyeballing new positions.

## Mechanical relationships
1. The top fixed roller belongs to the static background and stays still.
2. The second horizontal rod in `01_crossbar.png` is the moving crossbar.
3. The crossbar is mounted transversely across the printhead and connects to both sliders.
4. Crossbar and two sliders move together along the static side rails.
5. Printhead is centered along the crossbar in standby, then moves horizontally as a separate axis.
6. Lamp under the printhead is OFF in standby and ON only during active printing.
7. Layer order: static background → crossbar → left/right sliders → active-only lamp glow → printhead.

## Motion-study limits
`PFP_Mechanism_Motion_Study.gif` demonstrates the four assets working together: standby, assembly movement down the static rails, horizontal printhead sweeps with the lamp on, and return to standby. The lower travel endpoint, sweep margins, and playback timing in this GIF are illustrative only. They are **not** locked runtime constants and must be calibrated during application integration.

No original asset was redrawn or replaced. The static background and paper were not altered. This is not an APK integration or a runtime performance test.
