// Nozzle LED to logo LED soldering jig for the Voron Downdraft toolhead
//
// Holds the nozzle LEDs and the logo LED at a set distance while you solder the wires
// between them. Re-model of the Downdraft LED_Strip, LEDx1 and LEDx2 logo jigs, with a
// choice of logo LED (Neopixel or Rainbow Barf) and an adjustable wire length.
//
// Print as exported, flat on the bed, no supports, 0.2 mm layers.
// Single file, no libraries: works in OpenSCAD's Customizer and online configurators.
//
// SPDX-License-Identifier: GPL-3.0-only
// Based on https://github.com/VoronDesign/voron-downdraft (GPL-3.0) and the Rainbow Barf
// PCB from https://github.com/tanaes/whopping_Voron_mods (GPL-3.0)

/* [LEDs] */

// What the nozzle end holds
nozzle = "strip"; // [strip:Two LEDs of 144/m strip, x1:One Neopixel, x2:Two Neopixels]

// What the logo end holds
logo = "barf"; // [neopixel:Neopixel, barf:Rainbow Barf]

/* [Wire length] */

// Off: same LED positions as the original Downdraft jigs. On: use the wire length below
custom_wire_length = false;

// Gap between the facing edges of the nozzle LED board and the logo LED board (mm)
wire_length = 65; // [25:0.5:150]

/* [Neopixel fit] */

// Diameter of the round seats for Neopixel boards (mm)
neopixel_seat = 10; // [9.6:0.1:10.6]

/* [Rainbow Barf fit] */

// Gap between the PCB edge and the seat wall, per side (mm)
pcb_clearance = 0.2; // [0:0.05:0.5]

// Diameter of the pin that keys the PCB's 2.5 mm notch (mm)
key_diameter = 2.1; // [1.5:0.05:2.4]

// Height of the key above the seat; below the PCB's top so wires pass over it (mm)
key_height = 1.0; // [0.4:0.2:1.4]

// Length of the key's web along the channel wall, from the key's centre (mm)
key_web = 2.6; // [1:0.1:5]

// Depth of the recess under the PCB's LEDs, which are 0.84 mm tall (mm)
led_relief = 1.2; // [1:0.2:2]

// Gap around the group of LEDs (mm)
led_clearance = 0.3; // [0.1:0.05:0.6]

/* [Hidden] */

part = "jig";         // jig, assembly, pcb or interference; the last three are for checks
$fn = 96;
eps = 0.01;
barf = logo == "barf";

// Original jigs, measured from the STLs
cy = 7;
bed_chamfer = 0.4;
floor_z = 3;          // wire channel and logo PCB seat
strip_z = 2.3;        // strip seat, Neopixel capacitor recess
channel_w = 7.4;
strip_w = 12.2;
led_hole = 5.4;
strip_led_x = [8.1, 15.1];
neo_relief = 8.3;     // recess for the capacitors either side of the LED
neo_x = nozzle == "x1" ? [11.6] : [6.1, 17.1];
led_x = nozzle == "strip" ? strip_led_x : neo_x;
original_logo_x = 88.5;
end_margin = 11.5;    // logo centre to the open end

// Facing edges of the two boards, for the wire length
neo_board_r = 5;
strip_pitch = 1000/144;
nozzle_edge = led_x[len(led_x) - 1] + (nozzle == "strip" ? strip_pitch/2 : neo_board_r);
logo_half = barf ? 6.697 : neo_board_r;

assert(!custom_wire_length || wire_length >= 25, "wire_length must be at least 25 mm");
logo_x = custom_wire_length ? nozzle_edge + wire_length + logo_half : original_logo_x;
size = [logo_x + end_margin, 14, 4.5];
echo(str("Wire length ", logo_x - logo_half - nozzle_edge, " mm, jig length ", size.x, " mm"));

// Rainbow Barf PCB from the v4 gerbers, viewed LEDs up, relative to the
// hexagon's centre at KiCad (152.125, 99.344), Y up
pcb_c = [152.125, -99.344];
hex_pts = [[-6.697, 0], [-3.349, -5.8], [3.349, -5.8], [6.697, 0], [3.349, 5.8], [-3.349, 5.8]];
notch_c = [5.023, 2.900];
leds = [[149.690, -95.570], [148.230, -98.090], [154.300, -95.580], [152.850, -98.090],
        [151.400, -100.600], [149.950, -103.110], [156.020, -100.600], [154.570, -103.110]];
led_size = [2.53, 2.0];      // pads are wider than the 2.2 mm body
passives = [[[150.830, -98.010], [0.6, 1.8]],   // C1
            [[151.995, -95.100], [0.7, 1.4]]];  // R1
tab_w = 3.8;                 // relief for the panel tab stub on the 5V edge
eject_d = 2.4;               // push-out hole, under bare PCB
eject = [-3.55, -1.35];

// LEDs-down placement: mirrored in Y, so DOUT faces the strip
module place_pcb() translate([logo_x, cy]) mirror([0, 1]) children();

module base() {
    hull() {
        translate([bed_chamfer, bed_chamfer, 0])
            cube([size.x - 2*bed_chamfer, size.y - 2*bed_chamfer, eps]);
        translate([0, 0, bed_chamfer]) cube([size.x, size.y, size.z - bed_chamfer]);
    }
}

// Rectangle of half-width w0 up to x1, tapering at 45 degrees to half-width w1
module tapered(x0, x1, w0, w1) {
    t = w0 - w1;
    translate([0, cy]) polygon([[x0, -w0], [x1, -w0], [x1 + t, -w1], [x1 + t, w1], [x1, w0], [x0, w0]]);
}

module upper_channel() {
    if (nozzle == "strip") tapered(-1, 23.3, strip_w/2, channel_w/2);
    else for (x = neo_x) translate([x, cy]) circle(d = neopixel_seat);
    x0 = nozzle == "strip" ? 23.3 : -1;
    translate([x0, cy - channel_w/2]) square([size.x + 2, channel_w]);
}

module strip_seat() {
    translate([strip_led_x[0] - led_hole/2, cy - strip_w/2]) square([led_hole, strip_w]);
    tapered(strip_led_x[1] - led_hole/2, 23.3, strip_w/2, led_hole/2);
}

module neo_seat(xs) for (x = xs) translate([x, cy]) square([led_hole, neo_relief], center = true);

// Neopixels shine through the bed side, which also lets you push them out
hole_x = barf ? led_x : concat(led_x, [logo_x]);
module led_holes() for (x = hole_x) translate([x, cy]) square(led_hole, center = true);

module seat() offset(delta = pcb_clearance) polygon(hex_pts);

module component_boxes() offset(delta = led_clearance) {
    for (p = leds) translate(p - pcb_c) square(led_size, center = true);
    for (p = passives) translate(p[0] - pcb_c) square(p[1], center = true);
}

module eject_hole() translate(eject) circle(d = eject_d);

module key() translate(notch_c) circle(d = key_diameter);

// Key plus a web that ties it to the channel wall, outside the PCB's edge
module key_and_web() {
    key();
    difference() {
        hull() {
            key();
            translate([notch_c.x, channel_w/2]) square([key_web, 0.5]);
        }
        seat();
    }
}

// One open recess around all the components; the PCB rests on the rim outside it.
// Kept 0.1 mm inside the seat wall so the two edges never nearly coincide.
module relief() difference() {
    intersection() {
        offset(delta = -0.1) seat();
        hull() component_boxes();
    }
    key();
}

module logo_seat() {
    seat();
    translate([-tab_w/2, 0]) square([tab_w, 10]);
}

// Plan of everything removed at height z
module void_at(z) {
    led_holes();
    if (barf) place_pcb() eject_hole();
    if (barf && z > floor_z - led_relief) place_pcb() relief();
    if (z > strip_z) {
        if (nozzle == "strip") strip_seat(); else neo_seat(neo_x);
        if (!barf) neo_seat([logo_x]);
    }
    if (z > floor_z) difference() {
        union() {
            upper_channel();
            if (barf) place_pcb() logo_seat();
            else translate([logo_x, cy]) circle(d = neopixel_seat);
        }
        if (barf && z < floor_z + key_height) place_pcb() key_and_web();
    }
}

// PCB stand-ins for pictures and interference checks
module pcb_outline() difference() {
    polygon(hex_pts);
    translate(notch_c) circle(d = 2.5);
}
module barf_pcb() place_pcb() {
    color("#222") translate([0, 0, floor_z]) linear_extrude(1.6, convexity = 4) pcb_outline();
    color("white") translate([0, 0, floor_z - 0.84]) linear_extrude(0.84)
        for (p = leds) translate(p - pcb_c) square(led_size, center = true);
    color("gold") for (x = [149.305, 153.475], y = [-97.37, -99.37, -101.37])
        translate([x - pcb_c.x, y - pcb_c.y, floor_z + 1.6]) linear_extrude(0.05) square([2.58, 1], center = true);
}

module neopixel_pcb(x) translate([x, cy]) {
    color("#222") translate([0, 0, floor_z]) cylinder(d = 9.8, h = 1.2);
    color("white") translate([-2.5, -2.5, floor_z - 1.6]) cube([5, 5, 1.6]);
}
module pcb() {
    if (barf) barf_pcb(); else neopixel_pcb(logo_x);
    if (nozzle != "strip") for (x = neo_x) neopixel_pcb(x);
}

module jig() difference() {
    base();
    // One cut per height band, so no two cuts share a wall. Heights are whole
    // tenths of a mm until the final scale, so the bands meet exactly.
    z = [for (h = [-1, barf ? floor_z - led_relief : 1, strip_z, floor_z, floor_z + key_height, size.z + 1])
        round(10*h)];
    scale([1, 1, 0.1]) union() for (i = [0 : len(z) - 2]) translate([0, 0, z[i]])
        linear_extrude(z[i + 1] - z[i], convexity = 8) void_at((z[i] + z[i + 1])/20);
    // Bed-side chamfers on the through holes, as cones that carry on into the hole
    for (x = hole_x) translate([x, cy, 0]) hole_chamfer(led_hole*sqrt(2), 4, 45);
    if (barf) place_pcb() translate(eject) hole_chamfer(eject_d, $fn, 0);
}

module hole_chamfer(d, sides, turn) {
    c = sides == 4 ? bed_chamfer*sqrt(2) : bed_chamfer;
    rotate(turn) translate([0, 0, -bed_chamfer])
        cylinder(d1 = d + 4*c, d2 = d - 2*c, h = 3*bed_chamfer, $fn = sides);
}

if (part == "jig") jig();
if (part == "assembly") { color("orange") jig(); pcb(); }
if (part == "pcb") pcb();
if (part == "interference") intersection() { jig(); translate([0, 0, 0.01]) pcb(); }
