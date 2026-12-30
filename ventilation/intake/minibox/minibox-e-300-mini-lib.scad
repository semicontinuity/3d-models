/*
 * Minibox.E-300 mini supply ventilation unit with electric PTC heater -
 * parametric OpenSCAD model.
 *
 * Files:
 *   minibox-e-300-mini.scad     - primary model / user toggles
 *   minibox-e-300-mini-lib.scad - this parametric library and color_part()
 *
 * Units are millimetres.  Coordinates follow the official assembly drawing:
 *   X : length axis, centred; +X = filter / outside-air inlet,
 *       -X = PTC heater / supply-air outlet
 *   Y : width; +Y = rear / hinge side, -Y = front side
 *   Z : up; mounting foot bottom is Z = 0
 *
 * All dimensions are taken from the official assembly drawing
 * (sborka, Minibox E-300 mini); marketing text rounds them.  Every
 * color_part() call receives a string literal so datatools.scad_to_skp
 * can discover the colour groups and the axis_* port cross guides.
 */
$export_part = "all";

function is_axis_guide(name) =
    name == "axis" ||
    (len(name) >= 5 &&
     str(name[0], name[1], name[2], name[3], name[4]) == "axis_");

module color_part(name) {
    if ($export_part == "all" || $export_part == name) {
        if ($preview) {
            if (is_axis_guide(name))
                color([0, 0, 0]) children();
            else
                color(name) children();
        } else {
            children();
        }
    }
}

GUIDE_RADIUS = 0.05;   // dummy cylinder radius for the exporter

// ---------------------------------------------------------------------------
// Deterministic pseudo-random helper for foil / wire dressing
// ---------------------------------------------------------------------------
function fract(x) = x - floor(x);
function rnd(i) = fract(sin(i * 12.9898 + 78.233) * 43758.5453);

// ---------------------------------------------------------------------------
// 2D / 3D base helpers
// ---------------------------------------------------------------------------
function rrect_pts(x0, x1, y0, y1, r = 2, n = 5) = concat(
    [for (i = [0:n]) let (a = i * 90 / n) [x1 - r + r * cos(a), y1 - r + r * sin(a)]],
    [for (i = [0:n]) let (a = 90 + i * 90 / n) [x0 + r + r * cos(a), y1 - r + r * sin(a)]],
    [for (i = [0:n]) let (a = 180 + i * 90 / n) [x0 + r + r * cos(a), y0 + r + r * sin(a)]],
    [for (i = [0:n]) let (a = 270 + i * 90 / n) [x1 - r + r * cos(a), y0 + r + r * sin(a)]]
);

// Profile [Y, Z] extruded along X, centred on x_center.
module extrude_x(p, x_center, width) {
    translate([x_center - width / 2, 0, 0])
        multmatrix([[0, 0, 1, 0], [1, 0, 0, 0], [0, 1, 0, 0], [0, 0, 0, 1]])
            linear_extrude(height = width, convexity = 6)
                polygon(points = p);
}

// Profile [X, Z] extruded along Y, centred on y_center.
module extrude_y(p, y_center, width) {
    translate([0, y_center + width / 2, 0])
        rotate([90, 0, 0])
            linear_extrude(height = width, convexity = 6)
                polygon(points = p);
}

module rbox_xy(x0, x1, y0, y1, z0, z1, r = 4) {
    translate([0, 0, z0])
        linear_extrude(height = z1 - z0, convexity = 6)
            polygon(points = rrect_pts(x0, x1, y0, y1, r));
}

// Rounded plate in the YZ plane, extruded along X around x_center.
module rbox_x(y0, y1, z0, z1, x_center, thick, r = 3) {
    extrude_x(rrect_pts(y0, y1, z0, z1, r), x_center, thick);
}

module block(x0, x1, y0, y1, z0, z1) {
    translate([x0, y0, z0]) cube([x1 - x0, y1 - y0, z1 - z0]);
}

module cyl_x(x0, x1, r, yc = 0, zc = 98.5) {
    translate([x0, yc, zc]) rotate([0, 90, 0])
        cylinder(h = x1 - x0, r = r, $fn = 72);
}

module cyl_y(xc, y0, y1, zc, r) {
    translate([xc, y0, zc]) rotate([-90, 0, 0])
        cylinder(h = y1 - y0, r = r, $fn = 48);
}

module cyl_z(xc, yc, z0, z1, r) {
    translate([xc, yc, z0]) cylinder(h = z1 - z0, r = r, $fn = 48);
}

module torus_x(xc, R, r, yc = 0, zc = 98.5) {
    translate([xc, yc, zc]) rotate([0, 90, 0])
        rotate_extrude($fn = 96, convexity = 8)
            translate([R, 0]) circle(r = r, $fn = 24);
}

module torus_z(xc, yc, zc, R, r) {
    translate([xc, yc, zc])
        rotate_extrude($fn = 72, convexity = 8)
            translate([R, 0]) circle(r = r, $fn = 20);
}

function norm3(v) = v / max(norm(v), 1e-9);

// Round wire / cable along a polyline [p0, p1, ...].
module wire_path(pts, r = 1.0) {
    for (i = [0:len(pts) - 2]) {
        a = pts[i];
        b = pts[i + 1];
        d = b - a;
        L = norm(d);
        u = norm3(d);
        aux = abs(u[2]) < 0.9 ? [0, 0, 1] : [1, 0, 0];
        u1 = norm3(cross(u, aux));
        u2 = cross(u, u1);
        translate(a)
            multmatrix([[u1[0], u2[0], u[0], 0],
                        [u1[1], u2[1], u[1], 0],
                        [u1[2], u2[2], u[2], 0],
                        [0, 0, 0, 1]])
                cylinder(h = L, r = r, $fn = 12);
    }
    for (p = pts)
        translate(p) sphere(r = r, $fn = 12);
}

// ---------------------------------------------------------------------------
// Principal dimensions (mm), read from the official assembly drawing
// ---------------------------------------------------------------------------
PORT_Z = 98.5;          // port centre height above ground
BODY_L = 630.0;         // casing length
BODY_W = 308.6;         // casing width
LID_W = 315.1;          // lid width (overhangs casing slightly)
BODY_BOTTOM_Z = 4.92;   // casing underside above ground
BODY_TOP_Z = 170.92;    // casing top / lid seam
LID_TOP_Z = 206.52;     // lid top (lid thickness 35.60)
SPIGOT_END_X = 368.9;   // spigot end face, +-X (overall 737.80)
FOOT_END_X = 374.0;     // mounting foot end, +-X (overall 748.00)
LATCH_Y = 114.4;        // latch / bracket Y centre (+-)
R_BORE = 59.4;          // port bore radius (guides span 2*R_BORE)

CAV_X = 292.3;          // liner inner half-length
CAV_Y = 131.8;          // liner inner half-width
CAV_FLOOR_Z = 32.42;    // liner floor top

// ---------------------------------------------------------------------------
// Body shell, dark liner, foam gasket
// ---------------------------------------------------------------------------
module body_shell() {
    color_part("#3f4650")
        difference() {
            rbox_xy(-BODY_L / 2, BODY_L / 2, -BODY_W / 2, BODY_W / 2,
                    BODY_BOTTOM_Z, BODY_TOP_Z + 0.1, 16);
            // cavity
            rbox_xy(-295.0, 295.0, -134.5, 134.5, 26.0, BODY_TOP_Z + 2, 8);
            // port openings through both end walls
            cyl_x(-BODY_L / 2 - 4, BODY_L / 2 + 4, 60.25, 0, PORT_Z);
            // underside recess between the brackets (slim shell)
            rbox_xy(-286, 286, -140, 140, BODY_BOTTOM_Z - 1, BODY_BOTTOM_Z + 6, 10);
        }
}

module body_liner() {
    color_part("#1b1f24")
        difference() {
            rbox_xy(-294.8, 294.8, -134.3, 134.3, 29.92, BODY_TOP_Z - 0.05, 9);
            rbox_xy(-CAV_X, CAV_X, -CAV_Y, CAV_Y, CAV_FLOOR_Z, BODY_TOP_Z + 2, 6);
            cyl_x(-296, 296, 60.25, 0, PORT_Z);
        }
}

module body_gasket() {
    color_part("#1b1d20")
        difference() {
            rbox_xy(-307.0, 307.0, -148.3, 148.3, BODY_TOP_Z - 0.1, 177.3, 12);
            translate([0, 0, BODY_TOP_Z - 1])
                linear_extrude(height = 8.5)
                    polygon(points = rrect_pts(-290.0, 290.0, -131.3, 131.3, 9));
        }
}

// ---------------------------------------------------------------------------
// Spigots (mirrored about X = 0).  Built for +X, then mirrored.
// ---------------------------------------------------------------------------
module spigot_plus_x() {
    // inner flange ring inside the casing wall
    color_part("#b7bcc0")
        difference() {
            cyl_x(291.2, 296.0, 68.0, 0, PORT_Z);
            cyl_x(290.5, 296.5, R_BORE, 0, PORT_Z);
        }
    // 4 flange screws
    color_part("#d6dadd")
        for (a = [45, 135, 225, 315]) {
            px = 291.2;
            py = 64.6 * cos(a);
            pz = PORT_Z + 64.6 * sin(a);
            cyl_x(px - 1.6, px + 0.2, 2.3, py, pz);
        }
    // stainless root collar (open bore so the port is not blocked)
    color_part("#cfd3d6")
        difference() {
            cyl_x(BODY_L / 2 - 1.0, 328.5, 68.0, 0, PORT_Z);
            cyl_x(BODY_L / 2 - 1.5, 329.0, R_BORE, 0, PORT_Z);
        }
    // black rubber sealing ring
    color_part("#18191b")
        difference() {
            cyl_x(326.0, 335.5, 69.2, 0, PORT_Z);
            cyl_x(325.5, 336.0, 64.0, 0, PORT_Z);
        }
    // stainless spigot tube, OD 125
    color_part("#d9dcdd")
        difference() {
            cyl_x(333.0, SPIGOT_END_X, 62.5, 0, PORT_Z);
            cyl_x(332.5, SPIGOT_END_X + 1, 59.4, 0, PORT_Z);
        }
    // rolled outer lip
    color_part("#e4e6e7")
        torus_x(SPIGOT_END_X - 1.2, 61.0, 1.6, 0, PORT_Z);
}

module spigots() {
    spigot_plus_x();
    mirror([1, 0, 0]) spigot_plus_x();
}

// ---------------------------------------------------------------------------
// Mounting brackets / feet, latches base plates, hardware (built for +X end)
// ---------------------------------------------------------------------------
module bracket_plus_x() {
    // one bracket per Y side
    for (sy = [-1, 1])
        translate([0, sy * LATCH_Y, 0]) {
            // vertical plate against the end wall
            color_part("#454c57")
                block(BODY_L / 2 - 0.2, BODY_L / 2 + 2.6,
                      -17, 17, 4.0, 89.5);
            // foot plate with round hole and slot, outer lip turned up
            color_part("#414852")
                difference() {
                    union() {
                        translate([BODY_L / 2 - 0.2, -19, 0])
                            cube([59.2, 38, 4.92]);
                        // upturned outer lip
                        translate([FOOT_END_X - 3.2, -19, 3.5])
                            cube([3.2, 38, 10.0]);
                    }
                    // round hole
                    cyl_z(332.0, 0, -1, 6, 5.0);
                    // slot 348..366, width 7.5
                    hull() {
                        cyl_z(351.75, 0, -1, 6, 3.75);
                        cyl_z(362.25, 0, -1, 6, 3.75);
                    }
                }
            // two hex bolts with washers on the vertical plate
            color_part("#b7bcc0")
                for (bz = [47.5, 69.8]) {
                    cyl_x(BODY_L / 2 + 2.4, BODY_L / 2 + 3.4, 8.2, 0, bz);
                    translate([BODY_L / 2 + 3.4, 0, bz])
                        rotate([0, 90, 0])
                            cylinder(h = 5.0, r = 5.4, $fn = 6);
                }
        }
}

module brackets() {
    bracket_plus_x();
    mirror([1, 0, 0]) bracket_plus_x();
}

// ---------------------------------------------------------------------------
// Body side of the two over-centre latches (built for +X end)
// ---------------------------------------------------------------------------
HINGE_Y = 158.0;
HINGE_Z = 175.5;

module body_latch_plus_x() {
    for (sy = [-1, 1])
        translate([0, sy * LATCH_Y, 0]) {
            // stainless base plate on the end wall
            color_part("#b7bcc0")
                rbox_x(-11, 11, 120.0, 164.0, BODY_L / 2 + 1.25, 2.7, 3);
            // pivot lugs + pin
            color_part("#aeb3b7")
                for (ly = [-6.5, 6.5]) {
                    block(BODY_L / 2 + 2.4, BODY_L / 2 + 5.8,
                          ly - 1.5, ly + 1.5, 151.0, 160.5);
                    cyl_y(BODY_L / 2 + 5.0, ly - 1.5, ly + 1.5, 156.5, 3.8);
                }
            color_part("#7f858a")
                cyl_y(BODY_L / 2 + 4.6, -8.5, 8.5, 156.5, 2.4);
            // lever: stainless arm with black grip, tilted 16 deg outwards
            translate([BODY_L / 2 + 4.0, 0, 156.5])
                rotate([0, -16, 0]) {
                    color_part("#c6cbce")
                        block(-1.6, 1.6, -5.5, 5.5, -25.0, 5.0);
                    color_part("#1d1f22")
                        block(-2.1, 2.1, -6.0, 6.0, -41.0, -23.0);
                }
        }
}

module body_latches() {
    body_latch_plus_x();
    mirror([1, 0, 0]) body_latch_plus_x();
}

// ---------------------------------------------------------------------------
// Static hinge halves on the rear body wall (+Y side)
// ---------------------------------------------------------------------------
module hinge_static() {
    for (hx = [-200, 200]) {
        // leaf plate against rear casing wall
        color_part("#b7bcc0")
            block(hx - 16, hx + 16, BODY_W / 2 - 0.1, BODY_W / 2 + 2.6,
                  147.0, 171.0);
        // barrel knuckle
        color_part("#a9aeb2")
            cyl_x(hx - 14, hx + 14, 4.6, HINGE_Y, HINGE_Z);
        // screws
        color_part("#d9dcdd")
            for (sz = [153.0, 165.0])
                cyl_y(hx, BODY_W / 2 + 2.5, BODY_W / 2 + 3.6, sz, 3.0);
    }
}

// ---------------------------------------------------------------------------
// Lid (closed-position coordinates; the whole lid group rotates about the
// rear hinge when lid_open is true)
// ---------------------------------------------------------------------------
module lid_shell() {
    // outer slate cap: 3 mm side walls, 6 mm top
    color_part("#3f4650")
        difference() {
            rbox_xy(-BODY_L / 2, BODY_L / 2, -LID_W / 2, LID_W / 2,
                    BODY_TOP_Z, LID_TOP_Z, 16);
            rbox_xy(-312.0, 312.0, -154.55, 154.55,
                    BODY_TOP_Z - 0.5, LID_TOP_Z - 6.0, 13.5);
        }
    // black inner liner walls
    color_part("#1b1f24")
        difference() {
            rbox_xy(-311.3, 311.3, -153.85, 153.85,
                    BODY_TOP_Z + 0.01, LID_TOP_Z - 6.0, 14);
            rbox_xy(-309.5, 309.5, -152.05, 152.05,
                    BODY_TOP_Z - 0.5, LID_TOP_Z - 5.9, 12);
        }
    // black ceiling frame around the foil opening
    color_part("#17191c")
        difference() {
            rbox_xy(-311.6, 311.6, -154.15, 154.15, 197.2, 200.52, 13);
            rbox_xy(-296.0, 296.0, -138.5, 138.5, 196.8, 200.6, 6);
        }
}

module lid_foil() {
    // crinkled aluminium foil sheet visible through the ceiling opening
    color_part("#cfd3d6")
        block(-296.0, 296.0, -138.5, 138.5, 196.85, 197.5);
}

// Separate color groups for the foil ridges (literal names only).
module lid_foil_ridges() {
    for (i = [0:143]) {
        px = -288 + rnd(i * 3 + 1) * 576;
        py = -131 + rnd(i * 3 + 2) * 262;
        ang = rnd(i * 3 + 3) * 180 - 90;
        ln = 16 + rnd(i * 7 + 5) * 38;
        wd = 1.8 + rnd(i * 5 + 2) * 1.8;
        if (i % 3 == 0)
            color_part("#cfd3d6")
                translate([px, py, 195.4]) rotate([0, 0, ang])
                    cube([ln, wd, 1.45]);
        else if (i % 3 == 1)
            color_part("#dfe3e5")
                translate([px, py, 195.4]) rotate([0, 0, ang])
                    cube([ln, wd, 1.45]);
        else
            color_part("#b2b7bb")
                translate([px, py, 195.4]) rotate([0, 0, ang])
                    cube([ln, wd, 1.45]);
    }
}

// ---------------------------------------------------------------------------
// Lid top branding: white minibox badge and yellow hex sticker
// ---------------------------------------------------------------------------
module lid_labels() {
    // white rounded badge
    color_part("#f4f4ef")
        rbox_xy(74, 266, 81, 135, 206.50, 206.72, 5.5);

    // halftone dot mark: 7 staggered columns, 37 dots total.
    // Column x, vertical radius list (top to bottom); the dot radii taper
    // toward the upper right like the printed badge artwork.
    dot_cols = [
        [85.45,  [1.88, 1.80, 1.66, 1.64]],
        [91.35,  [1.42, 1.77, 1.77, 1.77, 1.74]],
        [97.25,  [0.97, 1.42, 1.80, 1.74, 1.83, 1.77]],
        [103.15, [0.62, 1.07, 1.45, 1.85, 1.74, 1.80, 1.83]],
        [109.05, [0.69, 1.11, 1.45, 1.42, 1.42, 1.48]],
        [114.95, [0.69, 0.97, 1.07, 0.97, 0.97]],
        [120.85, [0.54, 0.62, 0.62, 0.62]]
    ];
    color_part("#4d5368")
        for (ci = [0 : len(dot_cols) - 1])
            for (di = [0 : len(dot_cols[ci][1]) - 1]) {
                n = len(dot_cols[ci][1]);
                xi = dot_cols[ci][0];
                yi = 108.2 + (n - 1) / 2 * 6.3 - di * 6.3;
                translate([xi, yi, 206.71])
                    cylinder(h = 0.08, r = dot_cols[ci][1][di], $fn = 24);
            }

    // wordmark (fit to the badge artwork: 116.3 x 21.3 mm glyph box)
    color_part("#2f3338")
        translate([135.0, 105.2, 206.71])
            linear_extrude(height = 0.10, convexity = 4)
                scale([1, 0.92])
                    text("minibox", size = 22.73,
                         font = "Liberation Sans:style=Bold",
                         halign = "left", valign = "baseline");

    // small Cyrillic tagline under the wordmark
    color_part("#3b3f45")
        translate([137.3, 98.4, 206.71])
            linear_extrude(height = 0.10, convexity = 4)
                text("Компактные вентиляционные установки. Легко.",
                     size = 3.49, font = "Liberation Sans:style=Bold",
                     halign = "left", valign = "baseline");

    // yellow rounded pointy-top hexagon sticker
    hex_c = [230, 11.3];
    color_part("#d6db3a")
        translate([hex_c[0], hex_c[1], 206.50])
            linear_extrude(height = 0.22, convexity = 4)
                offset(r = 3.5)
                    polygon(points = [[0, 32.05], [-30.15, 16.025],
                                      [-30.15, -16.025], [0, -32.05],
                                      [30.15, -16.025], [30.15, 16.025]]);

    // white ring
    color_part("#f4f4ef")
        translate([hex_c[0], hex_c[1], 206.71])
            difference() {
                cylinder(h = 0.08, r = 23.3, $fn = 48);
                translate([0, 0, -0.1]) cylinder(h = 0.3, r = 18.6, $fn = 48);
            }

    // white play triangle pointing +X
    color_part("#f4f4ef")
        translate([hex_c[0], hex_c[1], 206.71])
            linear_extrude(height = 0.08, convexity = 4)
                polygon(points = [[-8.2, -11.7], [13.7, 0], [-8.2, 11.7]]);
}

// ---------------------------------------------------------------------------
// Hinge leaves and latch catches belonging to the lid
// ---------------------------------------------------------------------------
module lid_hinges() {
    for (hx = [-200, 200]) {
        color_part("#b7bcc0")
            block(hx - 16, hx + 16, LID_W / 2 - 0.35, LID_W / 2 + 2.3,
                  173.8, 196.0);
        color_part("#a9aeb2")
            for (dx = [-1, 1])
                cyl_x(min(hx + dx * 14.5, hx + dx * 23.0),
                      max(hx + dx * 14.5, hx + dx * 23.0),
                      4.6, HINGE_Y, HINGE_Z);
        color_part("#d9dcdd")
            for (dx = [-8, 8], sz = [182.5, 191.5])
                cyl_y(hx + dx, LID_W / 2 + 2.2, LID_W / 2 + 3.0,
                      sz, 2.6);
    }
}

module lid_catch_plus_x() {
    for (sy = [-1, 1])
        translate([0, sy * LATCH_Y, 0]) {
            color_part("#b7bcc0")
                rbox_x(-12, 12, 171.0, 185.0, BODY_L / 2 + 1.25, 2.7, 3);
            color_part("#202225")
                for (dy = [-6, 6])
                    cyl_x(BODY_L / 2 + 1.0, BODY_L / 2 + 2.75, 2.1,
                          dy, 178.5);
            color_part("#c6cbce")
                wire_path([
                    [BODY_L / 2 + 0.8, -6.0, 180.0],
                    [BODY_L / 2 + 8.5, -6.0, 177.0],
                    [BODY_L / 2 + 9.0, -6.0, 150.0],
                    [BODY_L / 2 + 9.0,  6.0, 150.0],
                    [BODY_L / 2 + 8.5,  6.0, 177.0],
                    [BODY_L / 2 + 0.8,  6.0, 180.0]
                ], 1.4);
        }
}

module lid_catches() {
    lid_catch_plus_x();
    mirror([1, 0, 0]) lid_catch_plus_x();
}

module about_hinge(angle) {
    translate([0, HINGE_Y, HINGE_Z])
        rotate([-angle, 0, 0])
            translate([0, -HINGE_Y, -HINGE_Z])
                children();
}

module lid_assembly(lid_open = false, lid_angle = 105, show_labels = true) {
    about_hinge(lid_open ? lid_angle : 0) {
        lid_shell();
        lid_foil();
        lid_foil_ridges();
        lid_hinges();
        lid_catches();
        if (show_labels) lid_labels();
    }
}

// ---------------------------------------------------------------------------
// Supply filter cartridge near the +X (outside-air) end
// ---------------------------------------------------------------------------
module filter_assembly() {
    // pleated media: accordion ribbon in XY, extruded in Z
    color_part("#cfd1cc") {
        for (i = [0:23]) {
            y0 = -115 + i * 230 / 24;
            y1 = -115 + (i + 1) * 230 / 24;
            x0 = (i % 2 == 0) ? 274.0 : 244.0;
            x1 = (i % 2 == 0) ? 244.0 : 274.0;
            translate([0, 0, 40.0])
                linear_extrude(height = 119.0, convexity = 6)
                    hull() {
                        translate([x0, y0]) circle(r = 1.3, $fn = 10);
                        translate([x1, y1]) circle(r = 1.3, $fn = 10);
                    }
        }
    }
    // dark backing behind the pleats
    color_part("#34383c")
        block(237.0, 240.5, -117.0, 117.0, 39.0, 160.0);
    // cardboard frame
    color_part("#c2ac84") {
        block(238.0, 279.0, -121.0, 121.0, 34.0, 39.0);
        block(238.0, 279.0, -121.0, 121.0, 160.0, 165.0);
        for (sy = [-1, 1])
            block(238.0, 279.0, sy > 0 ? 117.0 : -121.0, sy > 0 ? 121.0 : -117.0, 39.0, 160.0);
    }
    // coloured top label strips
    color_part("#7a459c")
        block(246.0, 272.0, -72.0, -20.0, 165.0, 165.6);
    color_part("#2c5eb3")
        block(246.0, 272.0, -10.0, 42.0, 165.0, 165.6);
    color_part("#f0efe9")
        block(246.0, 272.0, 52.0, 94.0, 165.0, 165.6);
    // text on the strips
    color_part("#ffffff")
        translate([259.0, -46.0, 165.6])
            rotate([0, 0, 90])
                linear_extrude(height = 0.12, convexity = 4)
                    text("MINIBOX E-300", size = 4.6,
                         font = "Liberation Sans:style=Bold",
                         halign = "center", valign = "center");
    color_part("#ffffff")
        translate([259.0, 16.0, 165.6])
            rotate([0, 0, 90])
                linear_extrude(height = 0.12, convexity = 4)
                    text("FILTER", size = 4.6,
                         font = "Liberation Sans:style=Bold",
                         halign = "center", valign = "center");
    color_part("#3b3f45")
        translate([259.0, 73.0, 165.6])
            rotate([0, 0, 90])
                linear_extrude(height = 0.12, convexity = 4)
                    text("E-300 mini", size = 4.2,
                         font = "Liberation Sans:style=Bold",
                         halign = "center", valign = "center");
    // white ribbon pull loops at front and back
    color_part("#f2f2ed") {
        wire_path([[256, 98, 165], [256, 100, 176], [256, 107, 183],
                   [256, 114, 176], [256, 116, 165]], 1.7);
        wire_path([[256, -116, 165], [256, -114, 176], [256, -107, 183],
                   [256, -100, 176], [256, -98, 165]], 1.7);
        for (sy = [-1, 1])
            block(251.0, 261.0, sy > 0 ? 94.0 : -100.0, sy > 0 ? 100.0 : -94.0, 165.0, 166.0);
    }
}

// ---------------------------------------------------------------------------
// Black louver / fin bank between filter and blower
// ---------------------------------------------------------------------------
module louver_bank() {
    // fins parallel to X-Z, stacked along Y
    color_part("#343a40")
        for (i = [0:37]) {
            y = -113.0 + i * 6.0;
            block(207.0, 233.0, y - 0.7, y + 0.7, 36.0, 142.0);
        }
    // perimeter frame rails (ends only, so the fin tops stay visible)
    color_part("#1d2024") {
        block(204.5, 235.0, -118.0, 116.0, 32.8, 36.2);
        for (rx = [204.5, 232.5])
            block(rx, rx + 2.5, -118.0, 116.0, 139.8, 143.2);
        for (sy = [-1, 1])
            block(204.5, 235.0, sy > 0 ? 116.0 : -119.0, sy > 0 ? 119.0 : -116.0, 36.0, 142.0);
    }
}

// ---------------------------------------------------------------------------
// Centrifugal blower: scroll housing, top plate, impeller
// ---------------------------------------------------------------------------
BLOWER_X = -48.0;
BLOWER_Y = 6.0;

module blower_assembly() {
    // scroll housing (main round body + offset volute lobe), hollow inside
    color_part("#25292e") {
        difference() {
            union() {
                cyl_z(BLOWER_X, BLOWER_Y, 34.0, 115.0, 84.0);
                cyl_z(BLOWER_X + 28.0, BLOWER_Y, 34.0, 115.0, 72.0);
            }
            union() {
                cyl_z(BLOWER_X, BLOWER_Y, 36.0, 116.0, 78.0);
                cyl_z(BLOWER_X + 28.0, BLOWER_Y, 36.0, 116.0, 66.0);
            }
        }
        // bottom plinth ring
        difference() {
            cyl_z(BLOWER_X + 12.0, BLOWER_Y, 33.0, 38.0, 96.0);
            cyl_z(BLOWER_X + 12.0, BLOWER_Y, 32.0, 39.0, 62.0);
        }
    }
    // top plate with circular bore
    color_part("#31363b") {
        difference() {
            union() {
                cyl_z(BLOWER_X, BLOWER_Y, 115.0, 121.0, 86.0);
                cyl_z(BLOWER_X + 28.0, BLOWER_Y, 115.0, 121.0, 74.0);
            }
            cyl_z(BLOWER_X, BLOWER_Y, 114.0, 122.0, 56.0);
        }
    }
    // raised black lip around the bore
    color_part("#111315")
        torus_z(BLOWER_X, BLOWER_Y, 121.6, 58.0, 2.6);
    // four top-plate screws
    color_part("#b7bcc0")
        for (a = [45, 135, 225, 315])
            cyl_z(BLOWER_X + 74.0 * cos(a), BLOWER_Y + 74.0 * sin(a),
                  120.7, 122.2, 3.0);
    // impeller: hub, top recess, 20 silver blades
    color_part("#1a1c1f") {
        cyl_z(BLOWER_X, BLOWER_Y, 64.0, 113.0, 25.0);
        difference() {
            cyl_z(BLOWER_X, BLOWER_Y, 108.0, 114.0, 25.0);
            cyl_z(BLOWER_X, BLOWER_Y, 111.0, 115.0, 15.0);
        }
    }
    color_part("#c9ced2")
        for (k = [0:19])
            translate([BLOWER_X, BLOWER_Y, 0])
                rotate([0, 0, k * 18])
                    block(24.0, 53.0, -0.95, 0.95, 66.0, 112.0);
    color_part("#d6dadd")
        cyl_z(BLOWER_X, BLOWER_Y, 112.5, 115.0, 5.5);
}

// ---------------------------------------------------------------------------
// Electric PTC heater module with teal ELHART control box
// ---------------------------------------------------------------------------
module heater_assembly() {
    // silver fin plates stacked along X
    color_part("#b9bec2")
        for (i = [0:14]) {
            x = 80.0 + i * 4.3;
            block(x, x + 0.9, 46.0, 110.0, 37.0, 84.0);
        }
    // fin retaining rods
    color_part("#8f959a")
        for (rz = [43.0, 78.0])
            cyl_x(79.0, 143.5, 1.6, 102.0, rz);
    // teal control box
    color_part("#178b99")
        block(88.0, 126.0, 40.0, 66.0, 78.0, 109.0);
    // dark top label
    color_part("#232a2d")
        block(90.0, 124.0, 42.0, 64.0, 109.0, 109.45);
    // ELHART wordmark and subtext
    color_part("#f2f2ee") {
        translate([107.0, 56.5, 109.45])
            linear_extrude(height = 0.12, convexity = 4)
                text("ELHART", size = 7.0,
                     font = "Liberation Sans:style=Bold",
                     halign = "center", valign = "center");
        translate([107.0, 48.0, 109.45])
            linear_extrude(height = 0.12, convexity = 4)
                text("PTC HEATER 300", size = 2.4,
                     font = "Liberation Sans:style=Bold",
                     halign = "center", valign = "center");
    }
    // four label screws
    color_part("#c7ccd0")
        for (sx = [92.5, 121.5], sy = [44.5, 61.5])
            cyl_z(sx, sy, 109.4, 110.0, 1.5);
    // connector blocks below the box
    color_part("#1a97a6")
        for (cx = [93.0, 103.0, 113.0])
            block(cx, cx + 6.5, 44.0, 54.0, 71.5, 78.0);
}

// ---------------------------------------------------------------------------
// -X end modules: tall plate bank and two angled black filter/heat-exchanger
// cassettes (approximated from the open-lid reference photos)
// ---------------------------------------------------------------------------
module minus_x_modules() {
    // bank of four tall black plates near the -X end
    for (bx = [-282.0, -269.0, -256.0, -243.0])
        color_part("#202428")
            rbox_x(-62.0, 106.0, 34.0, 148.0, bx, 4.8, 12);
    color_part("#17191c") {
        block(-285.0, -241.0, -62.0, 106.0, 143.0, 147.5);
        block(-285.0, -241.0, -62.0, 106.0, 34.0, 38.5);
        for (sy = [-1, 1])
            block(-285.0, -241.0, sy > 0 ? 62.0 : -66.0,
                  sy > 0 ? 66.0 : -61.5, 37.0, 144.5);
    }

    // angled cassette A: centre (-212, 20), 22 deg, 22 x 146, z 35..152
    translate([-212.0, 20.0, 0])
        rotate([0, 0, 22]) {
            color_part("#24282c")
                rbox_xy(-11.0, 11.0, -73.0, 73.0, 35.0, 152.0, 10);
            // silver side pins
            color_part("#c2c7cb")
                for (py = [-46.0, 46.0])
                    cyl_x(-13.5, 13.5, 2.2, py, 116.0);
            // black top strap loop
            color_part("#16181a")
                wire_path([
                    [0, -24, 150.0], [0, -24, 161.0],
                    [0, 24, 161.0], [0, 24, 150.0]
                ], 2.2);
            // silver buckle on the strap
            color_part("#c2c7cb") {
                block(-4.5, 4.5, -5.5, 5.5, 158.5, 163.6);
                block(-2.0, 2.0, -3.0, 3.0, 163.5, 163.8);
            }
        }

    // angled cassette B: centre (-182, -8), 18 deg, 24 x 124, z 35..142
    translate([-182.0, -8.0, 0])
        rotate([0, 0, 18]) {
            color_part("#292d31")
                rbox_xy(-12.0, 12.0, -62.0, 62.0, 35.0, 142.0, 10);
            color_part("#c2c7cb")
                for (py = [-36.0, 36.0])
                    cyl_x(-14.5, 14.5, 2.2, py, 108.0);
        }
}

// ---------------------------------------------------------------------------
// Rear-wall electronics: control boxes, terminal strip, wiring
// ---------------------------------------------------------------------------
module back_electronics() {
    // large control box on the rear wall
    color_part("#1a1d20")
        rbox_xy(-220.0, -100.0, 112.0, 131.0, 122.0, 161.0, 6);
    color_part("#2a2e32")
        rbox_xy(-214.0, -106.0, 111.5, 120.0, 124.0, 159.0, 4);
    // smaller control box
    color_part("#202428")
        rbox_xy(-42.0, 72.0, 113.0, 131.0, 140.0, 166.0, 5);
    // box screws
    color_part("#9aa0a5") {
        for (sx = [-212, -108], sz = [127, 156])
            cyl_y(sx, 111.4, 112.2, sz, 2.0);
        for (sx = [-36, 66], sz = [145, 161])
            cyl_y(sx, 112.4, 113.2, sz, 2.0);
    }
    // terminal housing and white PCB
    color_part("#bfc3c0")
        rbox_xy(-126.0, -58.0, 94.0, 114.0, 118.0, 126.0, 2);
    color_part("#eceee9")
        block(-124.0, -60.0, 96.0, 111.0, 126.0, 129.0);
    // blue terminal blocks
    color_part("#2b63b5")
        for (i = [0:5]) {
            cx = -121.0 + i * 10.5;
            block(cx, cx + 7.5, 100.0, 113.0, 126.0, 134.0);
        }
    // terminal screws
    color_part("#d6dadd")
        for (i = [0:5]) {
            cx = -117.25 + i * 10.5;
            cyl_z(cx, 106.5, 133.8, 134.5, 1.6);
        }

    // yellow wire: terminal strip to small control box
    color_part("#d9be27")
        wire_path([
            [-118, 104, 133], [-118, 110, 138], [-98, 118, 142],
            [-72, 122, 146], [-42, 122, 147]
        ], 1.7);
    // blue wire: terminal strip to small control box
    color_part("#2f64b3")
        wire_path([
            [-87, 104, 133], [-82, 108, 138], [-64, 114, 145],
            [-42, 118, 149]
        ], 1.7);
    // brown wire: terminal strip to large control box
    color_part("#6d4b33")
        wire_path([
            [-70, 104, 133], [-76, 109, 138], [-89, 114, 142],
            [-100, 120, 142]
        ], 1.7);
    // white wire: terminal strip across to the heater connector
    color_part("#e4e5e2")
        wire_path([
            [-110, 98, 133], [-104, 92, 137], [-72, 102, 145],
            [-20, 108, 143], [36, 108, 136], [72, 98, 118],
            [77, 78, 96], [76, 56, 82], [76, 40, 75],
            [86, 39, 74], [94, 45, 74]
        ], 1.6);
    // grey ribbon cable loop
    color_part("#8f959a")
        wire_path([
            [-62, 108, 132], [-60, 100, 145], [-50, 96, 156],
            [-34, 100, 160], [-28, 113, 155]
        ], 2.5);
    // black cable bundles along the rear
    color_part("#17181a") {
        wire_path([
            [-102, 124, 150], [-80, 116, 152], [-55, 110, 154],
            [-42, 109, 155], [-10, 109, 155], [30, 109, 153],
            [72, 109, 150]
        ], 2.0);
        wire_path([
            [-100, 126, 155], [-78, 118, 158], [-54, 106, 158],
            [-8, 106, 160], [34, 105, 158], [70, 106, 154]
        ], 1.8);
        wire_path([
            [-216, 120, 152], [-200, 108, 150], [-160, 104, 148],
            [-116, 106, 145], [-100, 112, 145]
        ], 2.0);
    }
}

// ---------------------------------------------------------------------------
// Optional remote wall control panel and its white cable (off by default)
// ---------------------------------------------------------------------------
REMOTE_X = -200.0;
REMOTE_Y = -284.0;
REMOTE_Z0 = 28.0;

module remote_cable() {
    // black cable gland on the front casing wall near -X
    color_part("#17181a") {
        cyl_y(-258.0, -BODY_W / 2 - 9.0, -BODY_W / 2 + 1.0, 92.0, 8.5);
        cyl_y(-258.0, -BODY_W / 2 - 4.0, -BODY_W / 2 + 0.5, 92.0, 11.0);
    }
    // white cable from gland down to the floor coil
    color_part("#e8e8e4")
        wire_path([
            [-258, -163, 92], [-258, -172, 80], [-253, -185, 56],
            [-246, -195, 27], [-236, -198, 7], [-222, -198, 4.2]
        ], 4.0);
    // cable coil lying on the ground in front-left
    color_part("#e8e8e4") {
        torus_z(-222.0, -198.0, 4.2, 27.0, 4.0);
        torus_z(-218.0, -202.0, 4.6, 30.0, 4.0);
        torus_z(-225.0, -195.0, 5.0, 33.0, 4.0);
        // short lead from the coil toward the remote panel
        wire_path([
            [-205, -198, 4.2], [-203, -220, 4.8], [-201, -250, 10],
            [-200, -270, 20], [REMOTE_X, REMOTE_Y + 2, REMOTE_Z0 - 1]
        ], 4.0);
    }
}

module remote_panel() {
    // white rounded wall panel, 100 x 100 x 14, facing -Y
    color_part("#e9eae6")
        extrude_y(rrect_pts(REMOTE_X - 50, REMOTE_X + 50,
                            REMOTE_Z0, REMOTE_Z0 + 100, 12),
                  REMOTE_Y, 14.0);
    // dark display window
    color_part("#252a2f")
        extrude_y(rrect_pts(REMOTE_X - 36, REMOTE_X + 36,
                            REMOTE_Z0 + 42, REMOTE_Z0 + 86, 4),
                  REMOTE_Y - 7.3, 0.8);
    // round control knob under the screen
    color_part("#cfd3d6")
        cyl_y(REMOTE_X, REMOTE_Y - 7.2, REMOTE_Y - 4.5,
              REMOTE_Z0 + 23, 8.0);
    // small green status LED
    color_part("#57c26b")
        cyl_y(REMOTE_X + 26, REMOTE_Y - 7.1, REMOTE_Y - 6.6,
              REMOTE_Z0 + 89, 2.2);
}

// ---------------------------------------------------------------------------
// Port snap cross guides
// A dummy thin cylinder is placed at each port face, Y = 0, Z = PORT_Z.
// rot = [90, 0, 0] lays the arm along Y; rot = [0, 0, 0] keeps it along Z.
// Each arm spans the bore diameter.  The tiny GUIDE_RADIUS inset in X keeps
// the dummy cylinder envelope within the overall spigot length;
// scad_to_skp.py collapses it to one line edge.
// ---------------------------------------------------------------------------
module port_cross_line(name, x, rot, span, H = 98.5) {
    color_part(name)
        translate([x, 0, H])
            rotate(rot)
                translate([0, 0, -span / 2])
                    cylinder(h = span, r = GUIDE_RADIUS, $fn = 16);
}

module port_cross_guides() {
    x_guide = SPIGOT_END_X - GUIDE_RADIUS;
    span = 2 * R_BORE;
    port_cross_line("axis_in_y", x_guide, [90, 0, 0], span, PORT_Z);
    port_cross_line("axis_in_z", x_guide, [0, 0, 0], span, PORT_Z);
    port_cross_line("axis_out_y", -x_guide, [90, 0, 0], span, PORT_Z);
    port_cross_line("axis_out_z", -x_guide, [0, 0, 0], span, PORT_Z);
}

// ---------------------------------------------------------------------------
// Primary model
// ---------------------------------------------------------------------------
module minibox_e_300_mini(
    lid_open = false,
    lid_open_angle = 105,
    show_labels = true,
    show_internals = true,
    show_filter = true,
    show_fan = true,
    show_heater = true,
    show_remote = false,
    show_cable = false,
    show_port_crosses = true
) {
    body_shell();
    body_liner();
    body_gasket();
    spigots();
    brackets();
    body_latches();
    hinge_static();

    if (show_internals) {
        if (show_filter) {
            filter_assembly();
            louver_bank();
        }
        if (show_fan) blower_assembly();
        if (show_heater) heater_assembly();
        minus_x_modules();
        back_electronics();
    }

    lid_assembly(lid_open, lid_open_angle, show_labels);

    if (show_cable) remote_cable();
    if (show_remote) remote_panel();
    if (show_port_crosses) port_cross_guides();
}









