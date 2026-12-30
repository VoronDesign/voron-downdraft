# Downdraft Toolhead

These parts (jigs) are provided to help with soldering wires to the Logo and Nozzle LED's keeping the wires to an appropriate length.

Print them flat, without supports. Place the LED's face down in the jig.

| Nozzle LED's | Neopixel logo | BARF logo |
|---|---|---|
| Two LED strip (144 LED's per metre) | LED_Strip_Logo_Jig.stl | LED_Strip_BARF_Jig.stl |
| Single Neopixel | LEDx1_Logo_Jig.stl | LEDx1_BARF_Jig.stl |
| Two Neopixels | LEDx2_Logo_Jig.stl | LEDx2_BARF_Jig.stl |

### Using the BARF jigs

- The notch in the BARF PCB fits over the pin in the jig. This puts its DOUT pads towards the nozzle LED's.

- Wire DOUT on the BARF to DIN on the nearest nozzle LED.

- With the nozzle LED's on your left, the 5V row of the BARF is nearest to you. Turn Neopixels so that their 5V pad is on the same side.

- If the pads of your LED strip are on the same side as its LED's, they will be face down. Use the jig to cut the wires to length, then solder the strip end outside the jig.

- Push the PCB out through the hole underneath.

### LED_Jig.scad

This file makes any of the jigs above with a different wire length or fit. The supplied STL's use its default lengths, so it is only needed if you want to change something.

1. Open the file in [OpenSCAD](https://openscad.org) and show the Customizer panel, or upload it to an online OpenSCAD configurator. No libraries are needed.

2. Choose the LED's and change any of the settings below.

3. Render (F6), then export the STL (F7).

| Setting | Default | Description |
|---|---|---|
| `nozzle` | strip | Nozzle LED's: `strip`, `x1` (single Neopixel) or `x2` (two Neopixels) |
| `logo` | barf | Logo LED: `neopixel` or `barf` |
| `custom_wire_length` | off | Off keeps the LED positions of the supplied STL's. Turn on to use `wire_length` |
| `wire_length` | 65 | Gap in mm between the facing edges of the nozzle and logo LED boards, 25 to 150 |
| `neopixel_seat` | 10 | Diameter in mm of the round Neopixel seats. Increase if a Neopixel is tight |
| `pcb_clearance` | 0.2 | Gap in mm around the BARF PCB. Increase if the PCB is tight |

The remaining BARF settings adjust the pin and the recess under the LED's, and should not normally need changing.

Cut the wires slightly longer than `wire_length` so that they overlap the pads. For comparison, the gaps in the supplied STL's are:

| Nozzle LED's | Neopixel logo | BARF logo |
|---|---|---|
| Two LED strip | 64.9 mm | 63.2 mm |
| Single Neopixel | 66.9 mm | 65.2 mm |
| Two Neopixels | 61.4 mm | 59.7 mm |

From the command line, for example a two Neopixel BARF jig with an 80 mm gap:

```sh
openscad -D 'nozzle="x2"' -D 'logo="barf"' -D custom_wire_length=true -D wire_length=80 -o jig.stl LED_Jig.scad
```
