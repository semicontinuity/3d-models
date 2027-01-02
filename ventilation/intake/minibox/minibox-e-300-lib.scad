/*
 * Minibox.E-300 (full size) supply ventilation unit with electric PTC
 * heater - parametric OpenSCAD model.
 *
 * Files:
 *   minibox-e-300.scad     - primary model / user toggles
 *   minibox-e-300-lib.scad - this parametric library and color_part()
 *
 * Units are millimetres.  Coordinates follow the official assembly drawing:
 *   X : length axis, centred; +X = filter / outside-air inlet,
 *       -X = air valve / supply-air outlet
 *   Y : width; +Y = rear / hinge side, -Y = front side
 *   Z : up; mounting foot bottom is Z = 0
 *
 * All dimensions are taken from the official assembly drawing / passport
 * for the full-size Minibox.E-300; marketing text rounds them.  Every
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

// Extrude one or more 2D [X, Z] shapes together along Y as a single solid.
module extrude_y_children(y_center, width, convexity = 6) {
    translate([0, y_center + width / 2, 0])
        rotate([90, 0, 0])
            linear_extrude(height = width, convexity = convexity)
                children();
}

// Printed decals use low tessellation: OpenSCAD's text() glyph meshes bottom
// out at $fn 1..15, while high $fn makes CGAL unions of many labels very slow.
module decal_text(txt, size, font = "Liberation Sans",
                  halign = "center", valign = "center") {
    $fn = 12;
    text(txt, size = size, font = font, halign = halign, valign = valign);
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
BODY_L = 849.0;         // casing length
BODY_W = 309.0;         // casing / lid width (lid flush with casing)
LID_W = 309.0;          // lid width (no overhang)
BODY_BOTTOM_Z = 4.0;    // casing underside above ground (foot thickness)
BODY_TOP_Z = 173.4;     // casing top / lid seam
LID_TOP_Z = 200.0;      // lid top (lid thickness 26.60)
SPIGOT_END_X = 480.0;   // spigot end face, +-X (overall 960.00)
FOOT_END_X = 484.5;     // mounting foot end, +-X (overall 969.00)
MOUNT_HOLE_X = 444.5;   // round mounting hole centres (+-; span 889.00)
BRACKET_Y = 114.5;      // bracket vertical plate / foot Y centre (+-)
LATCH_Y = 127.5;        // latch Y centre (+-, span 255.00)
R_BORE = 59.4;          // port bore radius (guides span 2*R_BORE)

CAV_X = 392.0;          // liner inner half-length
CAV_Y = 134.0;          // liner inner half-width
CAV_FLOOR_Z = 32.0;     // liner floor top

HINGE_Y = 158.5;        // rear hinge axis Y (outside rear casing face)
HINGE_Z = 174.5;        // rear hinge axis Z (just above lid seam)

// ---------------------------------------------------------------------------
// Body shell, dark liner, foam gasket
// ---------------------------------------------------------------------------
module body_shell() {
    color_part("#3f4650")
        difference() {
            rbox_xy(-BODY_L / 2, BODY_L / 2, -BODY_W / 2, BODY_W / 2,
                    BODY_BOTTOM_Z, BODY_TOP_Z + 0.1, 16);
            // cavity
            rbox_xy(-CAV_X - 3.0, CAV_X + 3.0, -CAV_Y - 3.0, CAV_Y + 3.0,
                    28.0, BODY_TOP_Z + 2, 8);
            // port openings through both end walls
            cyl_x(-BODY_L / 2 - 4, BODY_L / 2 + 4, 60.25, 0, PORT_Z);
            // underside recess between the end supports
            rbox_xy(-405.0, 405.0, -145.0, 145.0,
                    BODY_BOTTOM_Z - 1, BODY_BOTTOM_Z + 6.0, 10);
        }
}

module body_liner() {
    color_part("#1b1f24")
        difference() {
            rbox_xy(-CAV_X - 2.8, CAV_X + 2.8, -CAV_Y - 2.8, CAV_Y + 2.8,
                    28.0, BODY_TOP_Z - 0.05, 9);
            rbox_xy(-CAV_X, CAV_X, -CAV_Y, CAV_Y,
                    CAV_FLOOR_Z, BODY_TOP_Z + 2, 6);
            cyl_x(-CAV_X - 4, CAV_X + 4, 60.25, 0, PORT_Z);
        }
}

module body_gasket() {
    color_part("#1b1d20")
        difference() {
            rbox_xy(-416.0, 416.0, -146.5, 146.5,
                    BODY_TOP_Z - 0.1, BODY_TOP_Z + 4.5, 12);
            translate([0, 0, BODY_TOP_Z - 1])
                linear_extrude(height = 7.0)
                    polygon(points = rrect_pts(-399.0, 399.0,
                                               -129.5, 129.5, 9));
        }
}

// ---------------------------------------------------------------------------
// Spigots (mirrored about X = 0).  Built for +X, then mirrored.
// ---------------------------------------------------------------------------
module spigot_plus_x() {
    // inner flange ring inside the casing wall
    color_part("#b7bcc0")
        difference() {
            cyl_x(CAV_X - 3.0, CAV_X + 3.5, 68.0, 0, PORT_Z);
            cyl_x(CAV_X - 3.5, CAV_X + 4.0, R_BORE, 0, PORT_Z);
        }
    // 4 flange screws on the interior face
    color_part("#d6dadd")
        for (a = [45, 135, 225, 315]) {
            py = 63.8 * cos(a);
            pz = PORT_Z + 63.8 * sin(a);
            cyl_x(CAV_X - 3.7, CAV_X - 2.7, 2.4, py, pz);
        }
    // stainless root collar, ~18.5 mm projection
    color_part("#cfd3d6")
        difference() {
            cyl_x(BODY_L / 2 - 1.0, BODY_L / 2 + 18.5, 66.5, 0, PORT_Z);
            cyl_x(BODY_L / 2 - 1.5, BODY_L / 2 + 19.0, R_BORE, 0, PORT_Z);
        }
    // raised root clamp band
    color_part("#b7bcc0")
        difference() {
            cyl_x(BODY_L / 2 + 1.5, BODY_L / 2 + 6.0, 68.5, 0, PORT_Z);
            cyl_x(BODY_L / 2 + 1.0, BODY_L / 2 + 6.5, 66.0, 0, PORT_Z);
        }
    // black rubber sealing O-ring around the duct root
    color_part("#18191b")
        torus_x(BODY_L / 2 + 20.0, 63.0, 2.4, 0, PORT_Z);
    // stainless spigot duct, OD 125, wall ~3.1 mm (bore 59.4)
    color_part("#d9dcdd")
        difference() {
            cyl_x(BODY_L / 2 + 18.0, SPIGOT_END_X, 62.5, 0, PORT_Z);
            cyl_x(BODY_L / 2 + 17.5, SPIGOT_END_X + 1.0, R_BORE, 0, PORT_Z);
        }
    // spiral lock seam on the duct
    color_part("#aeb4b8")
        wire_path([for (i = [0:36])
                       let (a = i * 12.5)
                       [BODY_L / 2 + 22.5 + i * 30.0 / 36,
                        63.0 * cos(a),
                        PORT_Z + 63.0 * sin(a)]], 0.75);
    // rolled outer mouth lip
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
    for (sy = [-1, 1])
        translate([0, sy * BRACKET_Y, 0]) {
            // vertical plate against the end wall, 41.2 wide, to Z 89.5
            color_part("#454c57")
                block(BODY_L / 2 - 0.2, BODY_L / 2 + 2.8,
                      -20.6, 20.6, 0.0, 89.5);
            // foot plate with round hole and outward U-slot, outer lip 10 high
            color_part("#414852")
                difference() {
                    union() {
                        translate([BODY_L / 2 - 0.2, -20.6, 0])
                            cube([FOOT_END_X - (BODY_L / 2 - 0.2), 41.2, 4.0]);
                        // upturned outer lip
                        translate([FOOT_END_X - 3.2, -20.6, 4.0])
                            cube([3.2, 41.2, 6.0]);
                    }
                    // round mounting hole, dia 10 at 20 mm beyond casing end
                    cyl_z(MOUNT_HOLE_X, 0, -1, 12, 5.0);
                    // centred U-slot, 10 wide, semicircle centre 16.5 mm
                    // inboard of the outer edge (deep tip 21.5 mm inboard)
                    hull() {
                        cyl_z(FOOT_END_X - 16.5, 0, -1, 12, 5.0);
                        cyl_z(FOOT_END_X + 2.0, 0, -1, 12, 5.0);
                    }
                }
            // two hex bolts with washers on the vertical plate
            color_part("#b7bcc0")
                for (bz = [51.0, 74.0]) {
                    cyl_x(BODY_L / 2 + 2.6, BODY_L / 2 + 3.7, 8.2, 0, bz);
                    translate([BODY_L / 2 + 3.7, 0, bz])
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
// Over-centre latches: body side and lid catches (built for +X end)
// Latch centres sit at Y = +-127.5, outboard of the bracket feet.
// ---------------------------------------------------------------------------
module body_latch_plus_x() {
    for (sy = [-1, 1])
        translate([0, sy * LATCH_Y, 0]) {
            // stainless base plate on the end wall
            color_part("#b7bcc0")
                rbox_x(-12.5, 12.5, 130.0, 166.0, BODY_L / 2 + 1.4, 2.8, 3);
            // pivot lugs + pin
            color_part("#aeb3b7")
                for (ly = [-7.0, 7.0]) {
                    block(BODY_L / 2 + 2.4, BODY_L / 2 + 6.4,
                          ly - 1.5, ly + 1.5, 150.0, 161.5);
                    cyl_y(BODY_L / 2 + 5.2, ly - 1.5, ly + 1.5, 156.0, 3.8);
                }
            color_part("#7f858a")
                cyl_y(BODY_L / 2 + 5.0, -9.5, 9.5, 156.0, 2.6);
            // hook roller below the pivot
            color_part("#9aa0a5")
                cyl_y(BODY_L / 2 + 7.0, -6.5, 6.5, 146.0, 4.0);
            // operating lever: stainless arm with black rubber grip,
            // tilted 37 deg outward (projection ~40 mm, lower tip Z ~112)
            translate([BODY_L / 2 + 4.2, 0, 156.0])
                rotate([0, -37, 0]) {
                    color_part("#c6cbce")
                        block(-1.6, 1.6, -5.5, 5.5, -55.0, 6.0);
                    color_part("#1d1f22")
                        block(-2.8, 2.8, -6.5, 6.5, -55.0, -33.0);
                }
            // spring / threaded rod link between bail and lever
            color_part("#7e858a")
                wire_path([
                    [BODY_L / 2 + 9.4, 0, 150.0],
                    [BODY_L / 2 + 16.0, 0, 140.5]
                ], 0.9);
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
    for (hx = [-232, 232]) {
        // leaf plate against rear casing wall
        color_part("#b7bcc0")
            block(hx - 16, hx + 16, BODY_W / 2 - 0.1, BODY_W / 2 + 2.6,
                  148.0, 172.8);
        // barrel knuckle
        color_part("#a9aeb2")
            cyl_x(hx - 14, hx + 14, 4.6, HINGE_Y, HINGE_Z);
        // screws
        color_part("#d9dcdd")
            for (sz = [154.0, 166.0])
                cyl_y(hx, BODY_W / 2 + 2.4, BODY_W / 2 + 3.5, sz, 2.8);
    }
}

// ---------------------------------------------------------------------------
// Lid (closed-position coordinates; the whole lid group rotates about the
// rear hinge when lid_open is true)
// ---------------------------------------------------------------------------
module lid_shell() {
    // outer slate cap: 3.3 mm side walls, 6 mm top
    color_part("#3f4650")
        difference() {
            rbox_xy(-BODY_L / 2, BODY_L / 2, -LID_W / 2, LID_W / 2,
                    BODY_TOP_Z, LID_TOP_Z, 16);
            rbox_xy(-421.2, 421.2, -151.2, 151.2,
                    BODY_TOP_Z - 0.5, LID_TOP_Z - 6.0, 13.5);
        }
    // black inner liner walls
    color_part("#1b1f24")
        difference() {
            rbox_xy(-420.6, 420.6, -150.6, 150.6,
                    BODY_TOP_Z + 0.01, LID_TOP_Z - 6.0, 14);
            rbox_xy(-418.8, 418.8, -148.8, 148.8,
                    BODY_TOP_Z - 0.5, LID_TOP_Z - 5.9, 12);
        }
    // black ceiling frame around the foil opening
    color_part("#17191c")
        difference() {
            rbox_xy(-420.8, 420.8, -150.8, 150.8, 190.7, 194.0, 13);
            rbox_xy(-405.0, 405.0, -138.0, 138.0, 190.3, 194.2, 6);
        }
}

module lid_foil() {
    // crinkled aluminium foil sheet visible through the ceiling opening
    color_part("#cfd3d6")
        block(-407.0, 407.0, -140.0, 140.0, 190.35, 191.0);
}

// Separate color groups for the foil ridges (literal names only).
module lid_foil_ridges() {
    for (i = [0:190]) {
        px = -400 + rnd(i * 3 + 1) * 800;
        py = -133 + rnd(i * 3 + 2) * 266;
        ang = rnd(i * 3 + 3) * 180 - 90;
        ln = 18 + rnd(i * 7 + 5) * 46;
        wd = 2.0 + rnd(i * 5 + 2) * 2.0;
        if (i % 3 == 0)
            color_part("#cfd3d6")
                translate([px, py, 188.9]) rotate([0, 0, ang])
                    cube([ln, wd, 1.45]);
        else if (i % 3 == 1)
            color_part("#dfe3e5")
                translate([px, py, 188.9]) rotate([0, 0, ang])
                    cube([ln, wd, 1.45]);
        else
            color_part("#b2b7bb")
                translate([px, py, 188.9]) rotate([0, 0, ang])
                    cube([ln, wd, 1.45]);
    }
}

// ---------------------------------------------------------------------------
// Lid top branding: white minibox badge and yellow hex sticker
// ---------------------------------------------------------------------------
module lid_labels() {
    // white rounded badge
    color_part("#f4f4ef")
        rbox_xy(122, 358, 78, 136, LID_TOP_Z, LID_TOP_Z + 0.22, 6.5);

    // halftone dot mark: 7 staggered columns, 37 dots total, scaled from
    // the mini model to the full-size badge (left end of the badge).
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
        translate([31.04, -8.99, LID_TOP_Z + 0.21])
            scale([1.229, 1.074, 1.0])
                for (ci = [0 : len(dot_cols) - 1])
                    for (di = [0 : len(dot_cols[ci][1]) - 1]) {
                        n = len(dot_cols[ci][1]);
                        xi = dot_cols[ci][0];
                        yi = 108.2 + (n - 1) / 2 * 6.3 - di * 6.3;
                        translate([xi, yi, 0])
                            cylinder(h = 0.09, r = dot_cols[ci][1][di], $fn = 24);
                    }

    // wordmark scaled 1.229x to the full-size badge
    color_part("#2f3338")
        translate([197.0, 106.0, LID_TOP_Z + 0.21])
            linear_extrude(height = 0.10, convexity = 4)
                scale([1.0, 0.92])
                    decal_text("minibox", size = 27.93,
                               font = "Liberation Sans:style=Bold",
                               halign = "left", valign = "baseline");

    // small Cyrillic tagline under the wordmark
    color_part("#3b3f45")
        translate([199.8, 97.6, LID_TOP_Z + 0.21])
            linear_extrude(height = 0.10, convexity = 4)
                decal_text("Компактные вентиляционные установки. Легко.",
                           size = 4.29, font = "Liberation Sans:style=Bold",
                           halign = "left", valign = "baseline");

    // yellow rounded pointy-top hexagon sticker
    hex_c = [350, 10];
    color_part("#d6db3a")
        translate([hex_c[0], hex_c[1], LID_TOP_Z])
            linear_extrude(height = 0.22, convexity = 4)
                offset(r = 3.8)
                    polygon(points = [[0, 32.05], [-30.15, 16.025],
                                      [-30.15, -16.025], [0, -32.05],
                                      [30.15, -16.025], [30.15, 16.025]]);

    // white ring
    color_part("#f4f4ef")
        translate([hex_c[0], hex_c[1], LID_TOP_Z + 0.21])
            difference() {
                cylinder(h = 0.08, r = 23.3, $fn = 48);
                translate([0, 0, -0.1]) cylinder(h = 0.3, r = 18.6, $fn = 48);
            }

    // white play triangle pointing +X
    color_part("#f4f4ef")
        translate([hex_c[0], hex_c[1], LID_TOP_Z + 0.21])
            linear_extrude(height = 0.08, convexity = 4)
                polygon(points = [[-8.2, -11.7], [13.7, 0], [-8.2, 11.7]]);
}

// ---------------------------------------------------------------------------
// Hinge leaves and latch catches belonging to the lid
// ---------------------------------------------------------------------------
module lid_hinges() {
    for (hx = [-232, 232]) {
        color_part("#b7bcc0")
            block(hx - 16, hx + 16, LID_W / 2 - 0.35, LID_W / 2 + 2.3,
                  175.0, 197.0);
        color_part("#a9aeb2")
            for (dx = [-1, 1]) {
                xa = hx + dx * 14.5;
                xb = hx + dx * 23.0;
                cyl_x(min(xa, xb), max(xa, xb), 4.6, HINGE_Y, HINGE_Z);
            }
        color_part("#d9dcdd")
            for (dx = [-8, 8], sz = [180.5, 190.0])
                cyl_y(hx + dx, LID_W / 2 + 2.2, LID_W / 2 + 3.0,
                      sz, 2.6);
    }
}

module lid_catch_plus_x() {
    for (sy = [-1, 1])
        translate([0, sy * LATCH_Y, 0]) {
            // stainless catch plate on the lid end face
            color_part("#b7bcc0")
                rbox_x(-12.5, 12.5, 171.0, 189.0,
                       BODY_L / 2 + 1.4, 2.8, 3);
            // two round-headed rivets
            color_part("#d9dcdd")
                for (dy = [-7.0, 7.0]) {
                    cyl_x(BODY_L / 2 + 2.7, BODY_L / 2 + 4.1,
                          2.2, dy, 182.0);
                    translate([BODY_L / 2 + 4.1, dy, 182.0])
                        sphere(r = 2.4, $fn = 24);
                }
            // wire bail loop hanging from the catch plate
            color_part("#c6cbce")
                wire_path([
                    [BODY_L / 2 + 2.2, -7.0, 183.0],
                    [BODY_L / 2 + 7.0, -8.5, 177.0],
                    [BODY_L / 2 + 9.8, -8.5, 151.0],
                    [BODY_L / 2 + 9.8,  8.5, 151.0],
                    [BODY_L / 2 + 7.0,  8.5, 177.0],
                    [BODY_L / 2 + 2.2,  7.0, 183.0]
                ], 1.6);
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
// Supply filters near the +X (outside-air) end:
// pleated G4 panel + two vertical cardboard-framed filter cartridges
// ---------------------------------------------------------------------------
module filter_assembly() {
    // G4 pleated media: accordion ribbon in XY, extruded in Z
    color_part("#cfd1cc")
        for (i = [0:33]) {
            y0 = -113 + i * 226 / 34;
            y1 = -113 + (i + 1) * 226 / 34;
            x0 = (i % 2 == 0) ? 257.0 : 229.0;
            x1 = (i % 2 == 0) ? 229.0 : 257.0;
            translate([0, 0, 36.0])
                linear_extrude(height = 126.0, convexity = 6)
                    hull() {
                        translate([x0, y0]) circle(r = 1.4, $fn = 10);
                        translate([x1, y1]) circle(r = 1.4, $fn = 10);
                    }
        }
    // dark backing frame / mesh behind the pleats
    color_part("#34383c")
        block(225.5, 228.5, -116.0, 116.0, 34.0, 164.0);
    // cardboard perimeter frame of the pleated panel
    color_part("#c2ac84") {
        block(226.0, 261.0, -118.0, 118.0, 32.0, 36.0);
        block(226.0, 261.0, -118.0, 118.0, 162.0, 165.5);
        block(226.0, 261.0, 114.0, 118.0, 36.0, 162.0);
        block(226.0, 261.0, -118.0, -114.0, 36.0, 162.0);
    }
    // white pull loops on the front (-Y) edge of the pleated panel
    color_part("#f2f2ed")
        for (dx = [-5.0, 5.0])
            wire_path([
                [243.5 + dx, -112, 155],
                [243.5 + dx, -121, 155],
                [243.5 + dx, -125, 148],
                [243.5 + dx, -121, 141],
                [243.5 + dx, -112, 141]
            ], 1.8);

    // two vertical cardboard-framed filter cartridges (X 268..312, 320..364)
    for (xc = [290.0, 342.0]) {
        color_part("#c2ac84")
            rbox_x(-113.0, 113.0, 36.0, 162.0, xc, 44.0, 8);
        // white/grey filter media face inset inside the cardboard border
        color_part("#e5e3da")
            rbox_x(-106.0, 106.0, 43.0, 155.0, xc, 44.8, 4);
        // printed top label: white base, purple "minibox" band, blue blocks
        color_part("#f1f1ec")
            block(xc - 15, xc + 15, -108, 108, 162.0, 162.55);
        color_part("#7a459c")
            block(xc - 14, xc + 14, -105, -48, 162.55, 162.85);
        color_part("#ffffff")
            translate([xc, -76.5, 162.85])
                rotate([0, 0, 90])
                    linear_extrude(height = 0.10, convexity = 4)
                        decal_text("minibox", size = 5.2,
                                   font = "Liberation Sans:style=Bold",
                                   halign = "center", valign = "center");
        color_part("#2c5eb3") {
            block(xc - 13, xc + 13, 22, 52, 162.55, 162.85);
            block(xc - 13, xc + 13, 58, 88, 162.55, 162.85);
        }
        color_part("#3b3f45")
            translate([xc, 55.0, 162.85])
                rotate([0, 0, 90])
                    linear_extrude(height = 0.10, convexity = 4)
                        decal_text("Minibox E-300", size = 4.0,
                                   font = "Liberation Sans:style=Bold",
                                   halign = "center", valign = "center");
        color_part("#3b3f45")
            translate([xc, -22.0, 162.55])
                rotate([0, 0, 90])
                    linear_extrude(height = 0.10, convexity = 4)
                        decal_text("G4  FILTER", size = 4.2,
                                   font = "Liberation Sans:style=Bold",
                                   halign = "center", valign = "center");
        // white pull loops near the front (-Y) edge
        color_part("#f2f2ed")
            for (dx = [-5.0, 5.0])
                wire_path([
                    [xc + dx, -112, 155],
                    [xc + dx, -122, 155],
                    [xc + dx, -126, 147],
                    [xc + dx, -122, 139],
                    [xc + dx, -112, 139]
                ], 2.0);
    }
}

// ---------------------------------------------------------------------------
// Centrifugal blower: scroll housing, top plate, impeller, transition duct
// ---------------------------------------------------------------------------
BLOWER_X = 64.0;
BLOWER_Y = 0.0;

module blower_assembly() {
    // scroll housing (main round body + offset volute lobe), hollow inside
    color_part("#25292e") {
        difference() {
            union() {
                cyl_z(BLOWER_X, BLOWER_Y, 35.0, 139.0, 96.0);
                cyl_z(BLOWER_X - 28.0, BLOWER_Y, 35.0, 139.0, 82.0);
            }
            union() {
                cyl_z(BLOWER_X, BLOWER_Y, 37.0, 140.0, 90.0);
                cyl_z(BLOWER_X - 28.0, BLOWER_Y, 37.0, 140.0, 76.0);
            }
        }
        // bottom plinth ring
        difference() {
            cyl_z(BLOWER_X - 8.0, BLOWER_Y, 34.0, 38.0, 104.0);
            cyl_z(BLOWER_X - 8.0, BLOWER_Y, 33.0, 39.0, 68.0);
        }
    }
    // top plate with circular inlet bore
    color_part("#31363b") {
        difference() {
            union() {
                cyl_z(BLOWER_X, BLOWER_Y, 139.0, 145.0, 98.0);
                cyl_z(BLOWER_X - 28.0, BLOWER_Y, 139.0, 145.0, 84.0);
            }
            cyl_z(BLOWER_X, BLOWER_Y, 138.0, 146.0, 64.0);
        }
    }
    // raised black lip around the inlet bore
    color_part("#111315")
        torus_z(BLOWER_X, BLOWER_Y, 145.7, 66.5, 3.0);
    // four top-plate screws
    color_part("#b7bcc0")
        for (a = [45, 135, 225, 315])
            cyl_z(BLOWER_X + 84.0 * cos(a), BLOWER_Y + 84.0 * sin(a),
                  144.4, 146.0, 3.2);
    // impeller: hub, top recess, 22 silver blades
    color_part("#1a1c1f") {
        cyl_z(BLOWER_X, BLOWER_Y, 70.0, 137.5, 30.0);
        difference() {
            cyl_z(BLOWER_X, BLOWER_Y, 132.0, 138.0, 34.0);
            cyl_z(BLOWER_X, BLOWER_Y, 131.0, 139.0, 20.0);
        }
    }
    color_part("#c9ced2")
        for (k = [0:21])
            translate([BLOWER_X, BLOWER_Y, 0])
                rotate([0, 0, k * 360 / 22])
                    block(32.0, 62.0, -1.2, 1.2, 73.0, 134.0);
    color_part("#d6dadd")
        cyl_z(BLOWER_X, BLOWER_Y, 137.0, 139.5, 7.0);

    // black transition from the scroll to the silencer (+X end of silencer)
    color_part("#22262a")
        hull() {
            cyl_x(-91.0, -86.5, 54.5, -28.0, 86.0);
            rbox_x(-85.0, 29.0, 40.0, 132.0, -46.0, 5.0, 16);
        }
    // clamp ring at the silencer connection
    color_part("#8e9599")
        torus_x(-88.5, 55.2, 2.2, -28.0, 86.0);
}

// ---------------------------------------------------------------------------
// Electric PTC heater module with teal ELHART terminal box and blue wires
// ---------------------------------------------------------------------------
module heater_assembly() {
    // silver fin plates stacked along X (plates parallel to the YZ plane)
    color_part("#b9bec2")
        for (i = [0:17]) {
            x = 126.0 + i * 6.2;
            block(x, x + 1.3, -102.0, -18.0, 36.0, 84.0);
        }
    // fin retaining rods along X
    color_part("#8f959a")
        for (ry = [-96.0, -24.0], rz = [43.0, 77.0])
            cyl_x(123.5, 238.0, 1.8, ry, rz);
    // teal ELHART terminal box on top near the front (-Y) side
    color_part("#178b99")
        rbox_xy(160.0, 205.0, -78.0, -48.0, 78.0, 94.0, 3);
    // dark top label
    color_part("#232a2d")
        block(164.0, 201.0, -74.0, -52.0, 94.0, 94.4);
    // ELHART wordmark and subtext
    color_part("#f2f2ee") {
        translate([182.5, -60.0, 94.4])
            linear_extrude(height = 0.12, convexity = 4)
                decal_text("ELHART", size = 6.2,
                           font = "Liberation Sans:style=Bold",
                           halign = "center", valign = "center");
        translate([182.5, -68.0, 94.4])
            linear_extrude(height = 0.12, convexity = 4)
                decal_text("PTC HEATER 300", size = 2.2,
                           font = "Liberation Sans:style=Bold",
                           halign = "center", valign = "center");
    }
    // four label screws
    color_part("#c7ccd0")
        for (sx = [166.0, 199.0], sy = [-70.0, -56.0])
            cyl_z(sx, sy, 94.4, 95.0, 1.5);
    // grey connector blocks on the front side of the box
    color_part("#3b4044")
        for (cx = [165.0, 175.0, 185.0, 195.0])
            block(cx, cx + 6.0, -49.5, -45.0, 80.0, 89.0);
    // blue supply wires from heater terminals up and back to the terminal strip
    color_part("#2f64b3") {
        wire_path([
            [170, -52, 94], [172, -42, 110], [180, -10, 132],
            [182, 40, 151], [175, 95, 158], [120, 112, 160],
            [40, 112, 160], [-40, 108, 158], [-120, 92, 151],
            [-190, 78, 141], [-215, 74, 141]
        ], 2.0);
        wire_path([
            [195, -52, 94], [197, -44, 110], [199, -8, 130],
            [192, 38, 151], [184, 92, 158], [130, 108, 160],
            [50, 108, 160], [-30, 104, 158], [-110, 90, 151],
            [-182, 82, 141], [-208, 82, 141]
        ], 2.0);
    }
}

// ---------------------------------------------------------------------------
// Differential pressure switch: light grey cube, blue dial, two tubes
// ---------------------------------------------------------------------------
module pressure_switch() {
    // cube body
    color_part("#b8c3c6")
        rbox_xy(162.0, 214.0, 28.0, 80.0, 102.0, 146.0, 5);
    // darker base plinth
    color_part("#7f8a8e")
        rbox_xy(166.0, 210.0, 32.0, 76.0, 99.0, 103.0, 3);
    // clear cover plate on top
    color_part("#cfd9db")
        rbox_xy(164.0, 212.0, 30.0, 78.0, 145.8, 147.4, 4);
    // blue dial on top with white index mark
    color_part("#2a5fae")
        cyl_z(188.0, 54.0, 147.4, 151.2, 18.0);
    color_part("#eef0ed")
        block(188.0, 199.0, 52.8, 55.2, 151.0, 151.5);
    // two white nozzles on the front (-Y) face
    color_part("#e9eae6")
        for (nx = [176.0, 198.0]) {
            cyl_y(nx, 17.0, 29.0, 118.0, 4.5);
            cyl_y(nx, 23.0, 27.0, 118.0, 6.0);
        }
    // two flexible tubes toward the heater / fan pressure taps
    color_part("#2f3437") {
        wire_path([
            [176, 17, 118], [176, 4, 112], [172, -8, 102],
            [160, -22, 96], [148, -34, 96], [138, -44, 98]
        ], 2.2);
        wire_path([
            [198, 17, 118], [198, 2, 112], [196, -12, 104],
            [190, -28, 98], [178, -44, 96], [166, -56, 98]
        ], 2.2);
    }
}

// ---------------------------------------------------------------------------
// Stainless cylindrical silencer / duct section between blower and air valve
// ---------------------------------------------------------------------------
module silencer_duct() {
    // stainless tube, OD 108, wall ~2.7 mm, axis X at Y = -28, Z = 86
    color_part("#d0d4d6")
        difference() {
            cyl_x(-232.5, -87.5, 54.5, -28.0, 86.0);
            cyl_x(-233.5, -86.5, 51.8, -28.0, 86.0);
        }
    // longitudinal weld seam along the top of the tube
    color_part("#b0b5b8")
        block(-229.0, -91.0, -29.0, -27.0, 139.8, 140.9);
    // bright clamp rings
    color_part("#e1e4e5") {
        torus_x(-221.0, 55.2, 1.8, -28.0, 86.0);
        torus_x(-98.5, 55.2, 1.8, -28.0, 86.0);
    }
    // black rubber coupling bands at both ends
    color_part("#15171a") {
        difference() {
            cyl_x(-231.5, -225.0, 56.5, -28.0, 86.0);
            cyl_x(-232.5, -224.0, 51.8, -28.0, 86.0);
        }
        difference() {
            cyl_x(-95.5, -89.0, 56.5, -28.0, 86.0);
            cyl_x(-96.5, -88.0, 51.8, -28.0, 86.0);
        }
    }
}

// ---------------------------------------------------------------------------
// Black air-valve housing, cone transition and actuator lever near X = -300
// ---------------------------------------------------------------------------
module air_valve_assembly() {
    // black cone transition from the valve housing to the silencer
    color_part("#1f2326")
        hull() {
            cyl_x(-235.0, -231.0, 54.5, -28.0, 86.0);
            rbox_x(-88.0, 36.0, 38.0, 148.0, -346.0, 8.0, 12);
        }
    // valve housing near the -X wall
    color_part("#1d2023")
        rbox_xy(-389.0, -346.0, -96.0, 96.0, 34.0, 150.0, 10);
    // dark louver face panel
    color_part("#0e1012")
        block(-346.2, -345.3, -88.0, 88.0, 42.0, 144.0);
    // horizontal louver slats
    color_part("#2d3237")
        for (i = [0:8]) {
            z = 48.0 + i * 10.8;
            block(-345.4, -343.2, -84.0, 84.0, z, z + 3.4);
        }
    // silver corner bolts on the valve face
    color_part("#b7bcc0")
        for (by = [-90.0, 90.0], bz = [42.0, 142.0])
            cyl_x(-346.5, -342.8, 3.2, by, bz);

    // valve actuator / lever mounted on top of the cone around X = -300
    color_part("#b7bcc0")
        rbox_xy(-312.0, -288.0, -26.0, 22.0, 141.0, 145.2, 4);
    color_part("#1a1c1f")
        rbox_xy(-310.0, -290.0, -20.0, 12.0, 144.5, 157.0, 4);
    color_part("#b7bcc0")
        block(-306.0, -294.0, 2.0, 12.0, 154.5, 161.0);
    color_part("#7f858a")
        cyl_x(-306.0, -294.0, 2.8, 6.0, 158.0);
    // black operating lever loop
    color_part("#15171a")
        wire_path([
            [-300.0, 4.0, 158.0],
            [-300.0, -16.0, 158.0],
            [-300.0, -38.0, 155.0],
            [-300.0, -46.0, 150.0],
            [-300.0, -40.0, 145.0],
            [-300.0, -18.0, 145.0],
            [-300.0, 4.0, 148.0]
        ], 2.4);
    // actuator cable up to the terminal strip
    color_part("#17181a")
        wire_path([
            [-300.0, 8.0, 158.0],
            [-288.0, 20.0, 161.0],
            [-272.0, 42.0, 160.0],
            [-256.0, 62.0, 150.0],
            [-244.0, 70.0, 142.0]
        ], 2.0);
}

// ---------------------------------------------------------------------------
// Rear-wall electronics: control boxes, controller, terminal strip, wiring
// ---------------------------------------------------------------------------
module back_electronics() {
    // large black control / actuator box upper-rear left
    color_part("#1b1e21")
        rbox_xy(-325.0, -190.0, 104.0, 133.5, 135.0, 168.0, 8);
    color_part("#2a2e32")
        rbox_xy(-318.0, -197.0, 109.0, 129.0, 167.8, 168.2, 4);
    color_part("#9aa0a5")
        for (sx = [-315.0, -200.0], sy = [112.0, 126.0])
            cyl_z(sx, sy, 167.8, 168.8, 1.8);

    // silver rectangular EC controller box
    color_part("#bfc4c7")
        rbox_xy(-180.0, -94.0, 35.0, 95.0, 132.0, 154.0, 5);
    color_part("#8e9498")
        for (sx = [-174.0, -100.0], sy = [41.0, 89.0])
            cyl_z(sx, sy, 153.8, 154.6, 1.8);
    color_part("#2b3034")
        block(-160.0, -114.0, 48.0, 82.0, 154.0, 154.35);
    color_part("#f2f2ee")
        translate([-137.0, 65.0, 154.35])
            linear_extrude(height = 0.12, convexity = 4)
                decal_text("EC CONTROLLER", size = 3.0,
                           font = "Liberation Sans:style=Bold",
                           halign = "center", valign = "center");

    // small terminal strip with green / blue wire entries
    color_part("#d5d6d1")
        rbox_xy(-258.0, -202.0, 56.0, 92.0, 126.0, 134.5, 3);
    color_part("#c9cbc5")
        for (i = [0:8]) {
            tx = -254.0 + i * 5.8;
            block(tx, tx + 4.4, 62.0, 86.0, 134.5, 140.5);
        }
    color_part("#2f9e57")
        for (i = [0, 3, 6]) {
            tx = -254.0 + i * 5.8;
            block(tx + 0.6, tx + 3.8, 66.0, 82.0, 140.5, 141.5);
        }
    color_part("#2f64b3")
        for (i = [1, 4, 7]) {
            tx = -254.0 + i * 5.8;
            block(tx + 0.6, tx + 3.8, 66.0, 82.0, 140.5, 141.5);
        }
    // green jumpers from terminal strip to the control boxes
    color_part("#2f9e57") {
        wire_path([
            [-246, 74, 141], [-248, 88, 150],
            [-244, 100, 155], [-235, 110, 156]
        ], 1.8);
        wire_path([
            [-227, 74, 141], [-230, 90, 152],
            [-226, 105, 158], [-218, 114, 160]
        ], 1.8);
        wire_path([
            [-208, 74, 141], [-206, 92, 152],
            [-200, 108, 156], [-196, 118, 158]
        ], 1.8);
    }
    // blue jumpers from terminal strip toward control / controller boxes
    color_part("#2f64b3") {
        wire_path([
            [-240, 84, 141], [-238, 96, 148],
            [-228, 108, 152], [-216, 114, 154]
        ], 1.8);
        wire_path([
            [-221, 84, 141], [-218, 98, 148],
            [-206, 110, 152], [-198, 116, 154]
        ], 1.8);
    }
    // grey ribbon from EC controller to the big control box
    color_part("#8f959a")
        wire_path([
            [-150, 78, 154], [-164, 92, 156],
            [-180, 102, 154], [-205, 108, 152]
        ], 2.4);
    // black cable bundles along the rear toward blower / valve
    color_part("#17181a") {
        wire_path([
            [-200, 112, 150], [-160, 105, 152], [-110, 100, 154],
            [-50, 96, 156], [10, 96, 156], [60, 100, 154]
        ], 2.4);
        wire_path([
            [-190, 116, 145], [-145, 108, 148], [-90, 103, 150],
            [-30, 100, 152], [20, 102, 152], [65, 104, 150]
        ], 2.0);
        wire_path([
            [-318, 118, 156], [-280, 110, 158], [-245, 104, 156]
        ], 2.0);
        wire_path([
            [-320, 112, 148], [-292, 98, 146], [-268, 84, 142]
        ], 1.8);
    }
}

// ---------------------------------------------------------------------------
// Exterior rating plate, warning label and cable glands
// ---------------------------------------------------------------------------
// 2D text shape in the front-wall XZ plane.  All rating-plate print is
// built from these shapes and extruded once so CGAL sees a single solid.
module front_text_shape(txt, x, z, size, halign = "center",
                        font = "Liberation Sans") {
    translate([x, z])
        decal_text(txt, size = size, halign = halign, valign = "center",
                   font = font);
}

module exterior_details() {
    // stainless rating plate on the front wall near the air-valve end
    color_part("#c9cdd0")
        extrude_y(rrect_pts(-395, -310, 78, 168, 4), -BODY_W / 2 - 0.8, 1.6);

    // four rivets fixing the plate
    color_part("#aeb3b7")
        for (rx = [-388.0, -317.0], rz = [84.5, 161.5])
            cyl_y(rx, -BODY_W / 2 - 2.9, -BODY_W / 2 - 1.55, rz, 1.9);

    // dark printed text and warning-triangle border on the plate, all in
    // one extrusion so OpenSCAD does not have to union 18 text solids
    color_part("#1b1e21")
        extrude_y_children(-BODY_W / 2 - 1.68, 0.12, convexity = 16) {
            front_text_shape("minibox", -352.5, 160.0, 9.5, "center",
                             "Liberation Sans:style=Bold");
            front_text_shape("ПРИТОЧНАЯ УСТАНОВКА", -352.5, 151.0, 4.0,
                             "center", "Liberation Sans");
            polygon(points = [[-390, 147.4], [-315, 147.4],
                              [-315, 146.8], [-390, 146.8]]);
            front_text_shape("Minibox E-300", -352.5, 141.8, 7.4,
                             "center", "Liberation Sans:style=Bold");
            rows = [
                ["Напряжение", "220 В ~ 50 Гц"],
                ["Мощность нагрева", "2.4 кВт"],
                ["Расход воздуха", "300 м³/ч"],
                ["Степень защиты", "IP55"],
                ["Фильтр", "G4"],
                ["Масса", "22 кг"]
            ];
            for (i = [0:len(rows) - 1]) {
                zr = 133.6 - i * 5.5;
                front_text_shape(rows[i][0], -390, zr, 3.05, "left",
                                 "Liberation Sans");
                front_text_shape(rows[i][1], -315, zr, 3.05, "right",
                                 "Liberation Sans:style=Bold");
            }
            front_text_shape("СДЕЛАНО В РОССИИ", -344, 90.5, 3.0, "center",
                             "Liberation Sans");
            front_text_shape("ТУ 4861-001-00000000-2024", -344, 85.5, 2.3,
                             "center", "Liberation Sans");
            polygon(points = [[-386, 88], [-371.5, 88],
                              [-378.75, 102]]);
        }

    // yellow warning triangle with the exclamation mark cut out; the dark
    // triangle extrusion above shows through to form the mark
    color_part("#f2c21a")
        extrude_y_children(-BODY_W / 2 - 1.74, 0.10)
            difference() {
                polygon(points = [[-383.6, 89.6], [-373.9, 89.6],
                                  [-378.75, 99.7]]);
                polygon(points = [[-379.3, 98], [-378.2, 98],
                                  [-378.45, 92.6], [-379.05, 92.6]]);
                polygon(points = [[-379.55, 91.8], [-378.6, 91.8],
                                  [-378.6, 90.8], [-379.55, 90.8]]);
            }

    // black cable glands on the casing exterior
    color_part("#17181a") {
        // front wall near the filter end
        cyl_y(306.0, -BODY_W / 2 - 8.5, -BODY_W / 2 + 0.5, 66.0, 8.0);
        cyl_y(306.0, -BODY_W / 2 - 4.0, -BODY_W / 2 + 0.5, 66.0, 10.5);
        // rear wall near the air-valve end
        cyl_y(-300.0, BODY_W / 2 - 0.5, BODY_W / 2 + 8.5, 58.0, 8.0);
        cyl_y(-300.0, BODY_W / 2 - 0.5, BODY_W / 2 + 4.0, 58.0, 10.5);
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
module port_cross_arm(x, rot, span, H = PORT_Z) {
    translate([x, 0, H])
        rotate(rot)
            translate([0, 0, -span / 2])
                cylinder(h = span, r = GUIDE_RADIUS, $fn = 16);
}

module port_cross_guides() {
    x_guide = SPIGOT_END_X - GUIDE_RADIUS;
    span = 2 * R_BORE;
    color_part("axis_in_y")
        port_cross_arm(x_guide, [90, 0, 0], span);
    color_part("axis_in_z")
        port_cross_arm(x_guide, [0, 0, 0], span);
    color_part("axis_out_y")
        port_cross_arm(-x_guide, [90, 0, 0], span);
    color_part("axis_out_z")
        port_cross_arm(-x_guide, [0, 0, 0], span);
}

// ---------------------------------------------------------------------------
// Primary model
// ---------------------------------------------------------------------------
module minibox_e_300(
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
        if (show_filter) filter_assembly();
        if (show_fan) blower_assembly();
        if (show_heater) heater_assembly();
        pressure_switch();
        silencer_duct();
        air_valve_assembly();
        back_electronics();
    }

    lid_assembly(lid_open, lid_open_angle, show_labels);
    exterior_details();

    if (show_cable) remote_cable();
    if (show_remote) remote_panel();
    if (show_port_crosses) port_cross_guides();
}
