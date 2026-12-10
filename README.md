# Tesla P4 Blower Fan Duct

**A compact clip-on 180° U duct for the NVIDIA Tesla P4, written in parametric OpenSCAD**

<p align="center">
  <img src="images/render_overview.png" alt="Render of the duct: U bend, clip arms and fan plate" width="720">
</p>

The NVIDIA Tesla P4 is a passively cooled datacenter card. It expects strong airflow from server chassis fans. In a desktop or homelab case it overheats quickly.

This 3D-printed duct puts a small blower fan at the rear of the card and pushes air straight through the passive heatsink. The duct makes a **180° U-turn in the vertical plane**: the fan outlet and the card's rear opening sit side by side in the same plane, one above the other. The fan therefore folds back **over the card** instead of sticking out behind it. That saves length in tight cases and homelab servers.

## Features

- **Snap-on mount, no screws or glue.** Two flexible clip arms grip the card's shroud near its tail. Each arm has a hook over the card and a stop underneath it.
- **Clear of the PCB.** The clips use only the first 23 mm of the shroud from the card's tail, so they stay away from the PCB and the connector. A small groove in each clip upright takes the edge of the PCB, which is slightly wider than the shroud.
- **Sleeve fit on the fan.** The fan-side opening slides over the blower's outlet.
- **Flat outer sides.** The part prints lying on its side with no fiddly orientation.
- **Fully parametric.** Every fit and clearance is a variable at the top of the `.scad` file.

## Photos

The printed duct (PETG) mounted on a Tesla P4 with a blower fan.

<p align="center">
  <img src="images/photo_mounted_top.jpg" alt="Duct and blower fan mounted on a Tesla P4, top view" width="720">
</p>

| Side view: the U bend and the fan plate | Underside: the two clip hooks on the card |
|---|---|
| ![Duct on the card, side view](images/photo_mounted_side.jpg) | ![Clip hooks seen from the underside of the card](images/photo_clips_underside.jpg) |

## Renders

| Overview: clip arms and fan plate | Fan side |
|---|---|
| ![Overview render](images/render_overview.png) | ![Fan side render](images/render_fan_side.png) |

| Cutaway: internal air passage | Side profile |
|---|---|
| ![Cutaway render showing the internal passage](images/render_cutaway.png) | ![Side profile of the U bend](images/render_profile.png) |

The side profile shows the layout. The fan sits on the long flat plate and its outlet goes into the lower opening. The air turns 180° through the bend and leaves through the upper opening into the card's heatsink. The clip arms rise from the plate and wrap around the card body.

## Files

| File | Description |
|---|---|
| [`tesla_p4_blower_180_duct.scad`](tesla_p4_blower_180_duct.scad) | Parametric OpenSCAD source |
| [`tesla_p4_blower_180_duct.stl`](tesla_p4_blower_180_duct.stl) | Ready-to-print mesh with the default parameters |
| [`tesla_p4_blower_180_duct.3mf`](tesla_p4_blower_180_duct.3mf) | Slicer project (oriented on its side, PETG) |

## Fit and measurements

| Part | Dimension |
|---|---|
| Tesla P4 shroud, outer section | 54 × 18 mm |
| Blower outlet, inside | 42.34 × 12.10 mm |
| Blower outlet wall | 1.5 mm |
| Fan opening of the duct, inside | 45.34 × 15.10 mm (slides over the outlet) |

To use a different blower, change `fan_inner_width`, `fan_inner_height` and `fan_wall`.

## Useful parameters

| Parameter | Default | What it does |
|---|---|---|
| `wall` | 2.0 | Duct wall thickness |
| `bend_radius` | 15 | Centreline radius of the U bend. The two openings are `2 × bend_radius` apart |
| `blower_lower_wall_extension` | 50 | Length of the flat plate the fan rests on |
| `clip_clearance` | 0.3 | Gap between the hook and the top of the card |
| `clip_wrap_extra` | 1.5 | How far the hook and the bottom stop reach further over and under the card |
| `pcb_groove_z` / `pcb_groove_depth` | 20 / 0.8 | Height and depth of the groove that takes the PCB edge |
| `p4_clip_zone` | 23 | Free shroud length from the tail; the clips are centred inside it |
| `flat_sides_collar` | true | Set to `false` if the wider collar hits the fan housing |
| `show_cutaway` | false | Preview only: removes the top half to show the internal passage |

## Printing

- **Material: PETG.** The clips need to flex. PLA is too brittle for them.
- **Orientation:** on its side, with one of the flat ±Y faces on the bed.
- **Supports:** from the build plate only, for the upper arm of the U.
- The overhangs on the hooks, stops and fillets are 45°, so they print without supports.

## Building from source

Open the `.scad` file in [OpenSCAD](https://openscad.org/) and press **F6** to render, then export an STL. From the command line:

```sh
openscad -o tesla_p4_blower_180_duct.stl tesla_p4_blower_180_duct.scad
```

You can override any parameter with `-D`, for example:

```sh
openscad -o duct_loose.stl -D clip_clearance=0.5 tesla_p4_blower_180_duct.scad
```

## Status

The duct has been printed in PETG and test-fitted on a real Tesla P4 (see the photos). Cards and fans can differ slightly, so check the clearances in the parameters before printing.

## License

[CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/). See [LICENSE](LICENSE).
