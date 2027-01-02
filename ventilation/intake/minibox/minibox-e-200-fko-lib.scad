/*
 * Minibox.E-200-FKO supply ventilation unit with electric PTC heater -
 * parametric OpenSCAD model.
 *
 * Files:
 *   minibox-e-200-fko.scad     - primary model / user toggles
 *   minibox-e-200-fko-lib.scad - this parametric library and color_part()
 *
 * Units are millimetres.  Coordinates follow the official assembly drawing:
 *   X : length axis, centred; +X = filter / outside-air inlet,
 *       -X = air valve / supply-air outlet
 *   Y : width; +Y = rear / hinge side, -Y = front / rating-plate side
 *   Z : up; mounting foot bottom is Z = 0
 *
 * All dimensions are taken from the official assembly drawing / passport
 * for the Minibox.E-200-FKO; marketing text rounds them.  Every color_part()
 * call receives a string literal so datatools.scad_to_skp can discover the
 * colour groups and the axis_* port cross guides.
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
PORT_Z = 98.5;          // port centre height above ground (drawing shows 98)
BODY_L = 905.0;         // casing length
BODY_W = 309.0;         // casing / lid width (lid flush with casing)
LID_W = 309.0;          // lid width (no overhang)
BODY_BOTTOM_Z = 4.0;    // casing underside above ground (foot thickness)
BODY_TOP_Z = 173.4;     // casing top / lid seam
LID_TOP_Z = 200.0;      // lid top (lid thickness 26.60)
SPIGOT_END_X = 508.0;   // spigot end face, +-X (overall 1016.00)
FOOT_END_X = 512.5;     // mounting foot end, +-X (overall 1025.00)
MOUNT_HOLE_X = 472.5;   // round mounting hole centres (+-; span 945.00)
BRACKET_Y = 114.5;      // bracket vertical plate / foot Y centre (+-)
LATCH_Y = 127.5;        // latch Y centre (+-, span 255.00)
R_BORE = 59.4;          // port bore radius (guides span 2*R_BORE)

CAV_X = 420.0;          // liner inner half-length
CAV_Y = 134.0;          // liner inner half-width
CAV_FLOOR_Z = 32.0;     // liner floor top

HINGE_Y = 158.5;        // rear hinge axis Y (outside rear casing face)
HINGE_Z = 174.5;        // rear hinge axis Z (just above lid seam)
HINGE_POS = [-250.0, 250.0];

// ---------------------------------------------------------------------------
// Body shell (galvanised steel), dark liner, foam gasket
// ---------------------------------------------------------------------------
module body_shell() {
    color_part("#aeb4b8")
        difference() {
            rbox_xy(-BODY_L / 2, BODY_L / 2, -BODY_W / 2, BODY_W / 2,
                    BODY_BOTTOM_Z, BODY_TOP_Z + 0.1, 16);
            // cavity
            rbox_xy(-CAV_X - 3.0, CAV_X + 3.0, -CAV_Y - 3.0, CAV_Y + 3.0,
                    28.0, BODY_TOP_Z + 2, 8);
            // port openings through both end walls
            cyl_x(-BODY_L / 2 - 4, BODY_L / 2 + 4, 60.25, 0, PORT_Z);
            // underside recess between the end supports
            rbox_xy(-433.0, 433.0, -145.0, 145.0,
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
            rbox_xy(-444.0, 444.0, -146.5, 146.5,
                    BODY_TOP_Z - 0.1, BODY_TOP_Z + 4.5, 12);
            translate([0, 0, BODY_TOP_Z - 1])
                linear_extrude(height = 7.0)
                    polygon(points = rrect_pts(-426.0, 426.0,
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
            color_part("#9aa0a5")
                block(BODY_L / 2 - 0.2, BODY_L / 2 + 2.8,
                      -20.6, 20.6, 0.0, 89.5);
            // foot plate with round hole and outward U-slot, outer lip 10 high
            color_part("#8f959a")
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
    for (hx = HINGE_POS) {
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
    // outer galvanised steel cap: 3.3 mm side walls, 6 mm top
    color_part("#c5c9c8")
        difference() {
            rbox_xy(-BODY_L / 2, BODY_L / 2, -LID_W / 2, LID_W / 2,
                    BODY_TOP_Z, LID_TOP_Z, 16);
            rbox_xy(-449.2, 449.2, -151.2, 151.2,
                    BODY_TOP_Z - 0.5, LID_TOP_Z - 6.0, 13.5);
        }
    // black inner liner walls
    color_part("#1b1f24")
        difference() {
            rbox_xy(-448.6, 448.6, -150.6, 150.6,
                    BODY_TOP_Z + 0.01, LID_TOP_Z - 6.0, 14);
            rbox_xy(-446.8, 446.8, -148.8, 148.8,
                    BODY_TOP_Z - 0.5, LID_TOP_Z - 5.9, 12);
        }
    // black ceiling frame around the foil opening
    color_part("#17191c")
        difference() {
            rbox_xy(-448.8, 448.8, -150.8, 150.8, 190.7, 194.0, 13);
            rbox_xy(-433.0, 433.0, -138.0, 138.0, 190.3, 194.2, 6);
        }
}

module lid_foil() {
    // crinkled aluminium foil sheet visible through the ceiling opening
    color_part("#cfd3d6")
        block(-435.0, 435.0, -140.0, 140.0, 190.35, 191.0);
}

// Separate color groups for the foil ridges (literal names only).
module lid_foil_ridges() {
    for (i = [0:190]) {
        px = -430 + rnd(i * 3 + 1) * 860;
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
// (shifted +28 mm in X from the shorter E-300 lid)
// ---------------------------------------------------------------------------
module lid_labels() {
    // white rounded badge
    color_part("#f4f4ef")
        rbox_xy(150, 386, 78, 136, LID_TOP_Z, LID_TOP_Z + 0.22, 6.5);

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
        translate([59.04, -8.99, LID_TOP_Z + 0.21])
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
        translate([225.0, 106.0, LID_TOP_Z + 0.21])
            linear_extrude(height = 0.10, convexity = 4)
                scale([1.0, 0.92])
                    decal_text("minibox", size = 27.93,
                               font = "Liberation Sans:style=Bold",
                               halign = "left", valign = "baseline");

    // small Cyrillic tagline under the wordmark
    color_part("#3b3f45")
        translate([227.8, 97.6, LID_TOP_Z + 0.21])
            linear_extrude(height = 0.10, convexity = 4)
                decal_text("Компактные вентиляционные установки. Легко.",
                           size = 4.29, font = "Liberation Sans:style=Bold",
                           halign = "left", valign = "baseline");

    // yellow rounded pointy-top hexagon sticker
    hex_c = [378, 10];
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
    for (hx = HINGE_POS) {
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
// pleated G4 panel, carbon cassette and HEPA H11 panel
// (X 366..414, 306..354 and 234..292; Z 34..164, Y +-116)
// ---------------------------------------------------------------------------
module filter_assembly() {
    // floor support rails and cross-bars under the filter stack
    color_part("#2b3034") {
        block(230.0, 418.0, -132.0, -122.0, 32.0, 39.0);
        block(230.0, 418.0,  122.0,  132.0, 32.0, 39.0);
        for (fx = [298.0, 360.0, 416.0])
            block(fx - 2.0, fx + 2.0, -132.0, 132.0, 32.0, 36.0);
    }

    // ---- G4 pleated panel (X 366..414) -----------------------------------
    color_part("#b9bab3")
        for (i = [0:31]) {
            y0 = -112 + i * 224 / 32;
            y1 = -112 + (i + 1) * 224 / 32;
            x0 = (i % 2 == 0) ? 411.0 : 369.0;
            x1 = (i % 2 == 0) ? 369.0 : 411.0;
            translate([0, 0, 38.0])
                linear_extrude(height = 122.0, convexity = 6)
                    hull() {
                        translate([x0, y0]) circle(r = 1.4, $fn = 10);
                        translate([x1, y1]) circle(r = 1.4, $fn = 10);
                    }
        }
    // dark downstream backing mesh
    color_part("#34383c")
        block(365.5, 368.0, -114.0, 114.0, 36.0, 162.0);
    // silver-grey perimeter frame
    color_part("#9da3a7") {
        block(364.5, 415.5, -116.0, 116.0, 162.0, 164.5);
        block(364.5, 415.5, -116.0, 116.0, 34.0, 37.5);
        block(364.5, 415.5, 112.0, 116.0, 37.5, 162.0);
        block(364.5, 415.5, -116.0, -112.0, 37.5, 162.0);
    }
    // white top label, arrow and bold G4 marking
    color_part("#f2f2ed")
        block(381.0, 399.0, -98.0, 98.0, 164.5, 164.9);
    color_part("#1b1e21")
        translate([0, 0, 164.9])
            linear_extrude(height = 0.12, convexity = 16) {
                translate([390.0, 34.0])
                    polygon(points = [[-8.5, 0], [4.5, 4.5], [4.5, 1.6],
                                      [8.5, 1.6], [8.5, -1.6], [4.5, -1.6],
                                      [4.5, -4.5]]);
                translate([390.0, -55.0])
                    rotate([0, 0, 90])
                        decal_text("G4", size = 9.5,
                                   font = "Liberation Sans:style=Bold",
                                   halign = "center", valign = "center");
                translate([390.0, 4.0])
                    rotate([0, 0, 90])
                        decal_text("ФИЛЬТР G4", size = 4.2,
                                   font = "Liberation Sans:style=Bold",
                                   halign = "center", valign = "center");
            }
    // two white pull loops near the front (-Y) edge
    color_part("#f2f2ed")
        for (dx = [-5.0, 5.0])
            wire_path([
                [390.0 + dx, -112, 158],
                [390.0 + dx, -122, 158],
                [390.0 + dx, -126, 150],
                [390.0 + dx, -122, 142],
                [390.0 + dx, -112, 142]
            ], 1.8);

    // ---- Carbon cassette (X 306..354) ------------------------------------
    color_part("#b7bcc0")
        rbox_x(-114.0, 114.0, 34.0, 164.0, 330.0, 48.0, 7);
    // light gas-filter media face inset in the silver border
    color_part("#dedbd2")
        rbox_x(-106.0, 106.0, 42.0, 156.0, 330.0, 48.8, 4);
    // white top label strip
    color_part("#f2f2ed")
        block(318.0, 342.0, -100.0, 86.0, 164.0, 164.55);
    // printed barcode, direction arrow and product captions
    color_part("#1b1e21") {
        translate([0, 0, 164.55])
            linear_extrude(height = 0.12, convexity = 16) {
                for (i = [0:14])
                    translate([321.0, -92.0 + i * 3.3])
                        square([18.0, 1.3]);
                translate([330.0, 32.0])
                    polygon(points = [[-11, 0], [7, 5], [7, 1.8],
                                      [12, 1.8], [12, -1.8], [7, -1.8],
                                      [7, -5]]);
                translate([330.0, 68.0])
                    rotate([0, 0, 90])
                        decal_text("CARBON", size = 5.6,
                                   font = "Liberation Sans:style=Bold",
                                   halign = "center", valign = "center");
            }
        translate([330.0, 99.0, 164.0])
            rotate([0, 0, 90])
                linear_extrude(height = 0.12, convexity = 4)
                    decal_text("E-200-FKO", size = 4.0,
                               font = "Liberation Sans:style=Bold",
                               halign = "center", valign = "center");
    }
    // white pull loops near the front (-Y) edge
    color_part("#f2f2ed")
        for (dx = [-5.0, 5.0])
            wire_path([
                [330.0 + dx, -112, 158],
                [330.0 + dx, -122, 158],
                [330.0 + dx, -126, 150],
                [330.0 + dx, -122, 142],
                [330.0 + dx, -112, 142]
            ], 2.0);

    // ---- HEPA H11 filter (X 234..292) ------------------------------------
    color_part("#17191c")
        rbox_x(-114.0, 114.0, 34.0, 164.0, 263.0, 58.0, 5);
    color_part("#ecebe4")
        rbox_x(-106.0, 106.0, 42.0, 156.0, 263.0, 58.8, 3);
    // white pleated top face inset inside the black perimeter frame
    color_part("#ecebe4")
        block(241.0, 285.0, -102.0, 102.0, 164.0, 164.28);
    color_part("#c9c8be")
        for (i = [0:20])
            block(242.0, 284.0, -100.0 + i * 9.8,
                  -98.0 + i * 9.8, 164.28, 164.38);
    // purple/blue HEPA identity label
    color_part("#6f4a9e")
        block(248.0, 278.0, -84.0, -42.0, 164.28, 164.75);
    color_part("#f2f2ee")
        translate([263.0, -63.0, 164.75])
            rotate([0, 0, 90])
                linear_extrude(height = 0.12, convexity = 4)
                    decal_text("HEPA H11", size = 5.2,
                               font = "Liberation Sans:style=Bold",
                               halign = "center", valign = "center");
    // white pull tabs near the front (-Y) edge
    color_part("#f2f2ed")
        for (dx = [-7.0, 7.0])
            wire_path([
                [263.0 + dx, -112, 158],
                [263.0 + dx, -122, 158],
                [263.0 + dx, -128, 150],
                [263.0 + dx, -122, 142],
                [263.0 + dx, -112, 142]
            ], 2.0);
}

// ---------------------------------------------------------------------------
// Centrifugal blower: scroll housing, large top plate, silver inlet ring,
// impeller and black transition to the silencer.  Duct axis Y = 0, Z = 95.
// ---------------------------------------------------------------------------
BLOWER_X = 70.0;
BLOWER_Y = 0.0;
DUCT_Z = 95.0;
DUCT_R = 58.0;

module blower_assembly() {
    // scroll housing (main round body + offset volute lobe), hollow inside
    color_part("#25292e") {
        difference() {
            union() {
                cyl_z(BLOWER_X, BLOWER_Y, 35.0, 139.0, 104.0);
                cyl_z(BLOWER_X - 26.0, BLOWER_Y, 35.0, 139.0, 90.0);
            }
            union() {
                cyl_z(BLOWER_X, BLOWER_Y, 37.0, 140.0, 98.0);
                cyl_z(BLOWER_X - 26.0, BLOWER_Y, 37.0, 140.0, 84.0);
            }
        }
        // bottom plinth ring
        difference() {
            cyl_z(BLOWER_X - 8.0, BLOWER_Y, 34.0, 38.0, 112.0);
            cyl_z(BLOWER_X - 8.0, BLOWER_Y, 33.0, 39.0, 72.0);
        }
    }
    // large black top plate with circular inlet bore
    color_part("#31363b") {
        difference() {
            union() {
                cyl_z(BLOWER_X, BLOWER_Y, 139.0, 145.0, 118.0);
                cyl_z(BLOWER_X - 26.0, BLOWER_Y, 139.0, 145.0, 104.0);
            }
            cyl_z(BLOWER_X, BLOWER_Y, 138.0, 146.0, 62.0);
        }
    }
    // raised black lip around the inlet bore
    color_part("#111315")
        torus_z(BLOWER_X, BLOWER_Y, 145.7, 64.5, 3.0);
    // brushed silver annular inlet ring on the top plate
    color_part("#b7bcc0")
        difference() {
            cyl_z(BLOWER_X, BLOWER_Y, 144.8, 147.2, 80.0);
            cyl_z(BLOWER_X, BLOWER_Y, 144.0, 148.0, 62.5);
        }
    color_part("#d9dcdd")
        torus_z(BLOWER_X, BLOWER_Y, 147.4, 79.7, 1.2);
    // four screws fixing the silver inlet ring
    color_part("#d9dcdd")
        for (a = [45, 135, 225, 315])
            cyl_z(BLOWER_X + 71.0 * cos(a), BLOWER_Y + 71.0 * sin(a),
                  147.1, 148.0, 2.2);
    // four top-plate screws toward the outer edge
    color_part("#b7bcc0")
        for (a = [45, 135, 225, 315])
            cyl_z(BLOWER_X + 101.0 * cos(a), BLOWER_Y + 101.0 * sin(a),
                  144.4, 146.0, 3.2);
    // impeller: hub, top recess, 20 silver blades
    color_part("#1a1c1f") {
        cyl_z(BLOWER_X, BLOWER_Y, 70.0, 137.5, 24.0);
        difference() {
            cyl_z(BLOWER_X, BLOWER_Y, 132.0, 138.0, 28.0);
            cyl_z(BLOWER_X, BLOWER_Y, 131.0, 139.0, 18.0);
        }
    }
    color_part("#c9ced2")
        for (k = [0:19])
            translate([BLOWER_X, BLOWER_Y, 0])
                rotate([0, 0, k * 360 / 20])
                    block(28.0, 57.0, -1.25, 1.25, 73.0, 136.0);
    // silver hub cap
    color_part("#d6dadd") {
        cyl_z(BLOWER_X, BLOWER_Y, 137.0, 139.5, 10.5);
        torus_z(BLOWER_X, BLOWER_Y, 139.4, 16.0, 1.0);
    }

    // black transition from the scroll to the silencer
    color_part("#22262a")
        hull() {
            cyl_x(-88.0, -80.0, DUCT_R, BLOWER_Y, DUCT_Z);
            rbox_x(-74.0, 74.0, DUCT_Z - DUCT_R,
                   DUCT_Z + DUCT_R, -38.0, 64.0, 18);
        }
    // clamp ring at the silencer connection
    color_part("#8e9599")
        torus_x(-80.0, DUCT_R + 1.0, 2.2, BLOWER_Y, DUCT_Z);
}

// ---------------------------------------------------------------------------
// Electric PTC heater module on the front side of the silencer,
// with fin pack and dark terminal box (X ~ -184..-104)
// ---------------------------------------------------------------------------
module heater_assembly() {
    // silver fin plates stacked along X
    color_part("#b9bec2")
        for (i = [0:15]) {
            x = -184.0 + i * 5.0;
            block(x, x + 1.4, -122.0, -70.0, 84.0, 126.0);
        }
    // fin retaining rods along X
    color_part("#8f959a")
        for (ry = [-116.0, -76.0], rz = [90.0, 120.0])
            cyl_x(-185.0, -102.0, 1.8, ry, rz);
    // dark terminal box mounted at the front-bottom of the fin pack
    color_part("#22262a")
        rbox_xy(-174.0, -118.0, -132.0, -102.0, 64.0, 92.0, 4);
    color_part("#2d3237")
        rbox_xy(-170.0, -122.0, -129.0, -105.0, 91.8, 92.3, 3);
    // small rating label and screws on the terminal box
    color_part("#d9dcdd")
        for (sx = [-168.0, -124.0], sy = [-127.0, -107.0])
            cyl_z(sx, sy, 92.3, 93.0, 1.8);
    color_part("#e4e5e1")
        block(-160.0, -132.0, -130.0, -123.5, 92.3, 92.6);
    color_part("#1b1e21")
        translate([-146.0, -126.75, 92.6])
            linear_extrude(height = 0.10, convexity = 4)
                decal_text("PTC 2.4 kW", size = 3.0,
                           font = "Liberation Sans:style=Bold",
                           halign = "center", valign = "center");
    // short supply leads from the heater terminal toward the front bundle
    color_part("#2f64b3") {
        wire_path([
            [-166, -128, 88], [-172, -130, 94], [-176, -131, 96]
        ], 1.8);
        wire_path([
            [-126, -128, 88], [-120, -130, 94], [-116, -131, 96]
        ], 1.8);
    }
}

// ---------------------------------------------------------------------------
// Differential pressure switch: light grey cube, blue dial, two tubes
// located in the filter-blower gap (X 190..232, Y 14..62)
// ---------------------------------------------------------------------------
module pressure_switch() {
    // cube body
    color_part("#b8c3c6")
        rbox_xy(190.0, 232.0, 14.0, 62.0, 102.0, 140.0, 5);
    // darker base plinth
    color_part("#7f8a8e")
        rbox_xy(194.0, 228.0, 18.0, 58.0, 99.0, 103.0, 3);
    // clear cover plate on top
    color_part("#cfd9db")
        rbox_xy(192.0, 230.0, 16.0, 60.0, 139.8, 141.4, 4);
    // blue dial on top with white index mark
    color_part("#2a5fae")
        cyl_z(212.0, 38.0, 141.4, 145.2, 15.5);
    color_part("#1d4787")
        torus_z(212.0, 38.0, 145.1, 14.0, 0.6);
    color_part("#eef0ed")
        block(212.0, 212.0 + 12.0, 36.8, 39.2, 145.0, 145.4);
    // two white nozzles on the front (-Y) face
    color_part("#e9eae6")
        for (nx = [202.0, 222.0]) {
            cyl_y(nx, 3.0, 15.0, 120.0, 4.5);
            cyl_y(nx, 9.0, 13.0, 120.0, 6.0);
        }
    // two flexible tubes toward the blower / filter pressure taps
    color_part("#2f3437") {
        wire_path([
            [202, 3, 120], [198, -10, 112], [191, -20, 105],
            [182, -28, 101]
        ], 2.2);
        wire_path([
            [222, 3, 120], [224, -12, 111], [218, -24, 102],
            [206, -34, 98]
        ], 2.2);
    }
}

// ---------------------------------------------------------------------------
// Electronics in the filter-blower gap (X 190..232):
// silver heatsink + green controller terminal at rear, grey DIN terminal block
// and white/red Navigator controller box at front.
// ---------------------------------------------------------------------------
module gap_electronics() {
    // ---- silver heatsink and green terminal at the rear (+Y) --------------
    color_part("#bfc4c7")
        rbox_xy(190.0, 232.0, 80.0, 130.0, 108.0, 118.0, 4);
    color_part("#c9ced2")
        for (i = [0:11]) {
            fy = 82.0 + i * 4.0;
            block(192.0, 230.0, fy, fy + 1.8, 118.0, 142.0);
        }
    // green terminal body sitting on the heatsink
    color_part("#178b7a")
        rbox_xy(195.0, 229.0, 86.0, 116.0, 140.0, 157.0, 3);
    color_part("#0e5c52")
        for (tx = [201.0, 223.0], ty = [91.0, 111.0])
            cyl_z(tx, ty, 156.8, 157.4, 2.0);
    // dark label and white marking on top of the green terminal
    color_part("#1f3a36")
        block(201.0, 223.0, 96.0, 106.0, 157.0, 157.35);
    color_part("#f2f2ee")
        translate([212.0, 101.0, 157.35])
            linear_extrude(height = 0.10, convexity = 4)
                decal_text("GTC", size = 4.2,
                           font = "Liberation Sans:style=Bold",
                           halign = "center", valign = "center");

    // ---- Navigator controller box at the front-bottom (-Y) ----------------
    color_part("#f1f1ec")
        rbox_xy(190.0, 230.0, -126.0, -82.0, 34.0, 66.0, 3);
    color_part("#c9262d") {
        rbox_xy(190.0, 198.0, -126.0, -82.0, 34.0, 66.0, 2);
        rbox_xy(222.0, 230.0, -126.0, -82.0, 34.0, 66.0, 2);
    }
    color_part("#f1f1ec")
        block(198.0, 222.0, -123.0, -85.0, 65.8, 66.25);
    color_part("#26345c")
        translate([210.0, -109.0, 66.25])
            linear_extrude(height = 0.12, convexity = 4)
                decal_text("Navigator", size = 5.1,
                           font = "Liberation Sans:style=Bold",
                           halign = "center", valign = "center");
    color_part("#3b3f45")
        translate([210.0, -98.0, 66.25])
            linear_extrude(height = 0.10, convexity = 4)
                decal_text("EC FAN CONTROLLER", size = 2.1,
                           font = "Liberation Sans",
                           halign = "center", valign = "center");
    color_part("#2a5fae")
        block(201.0, 219.0, -91.0, -88.0, 66.25, 66.40);

    // ---- grey DIN terminal block ------------------------------------------
    color_part("#b7bcc0")
        block(194.0, 232.0, -80.0, -36.0, 34.0, 38.0);
    for (i = [0:5]) {
        x0 = 196.0 + i * 5.8;
        color_part("#8e9598")
            block(x0, x0 + 4.8, -78.0, -44.0, 38.0, 54.0);
        color_part("#d5d6d1")
            block(x0 + 0.8, x0 + 4.0, -77.4, -69.0, 44.0, 52.0);
        if (i % 2 == 0)
            color_part("#2f64b3")
                block(x0 + 0.9, x0 + 3.9, -67.0, -49.0, 54.0, 57.0);
        else
            color_part("#2f9e57")
                block(x0 + 0.9, x0 + 3.9, -67.0, -49.0, 54.0, 57.0);
        color_part("#3b4044")
            cyl_y(x0 + 2.4, -79.5, -77.5, 47.0, 1.5);
    }
}

// ---------------------------------------------------------------------------
// Wiring bundle from the gap electronics along the front wall/corner
// toward the automation enclosure on the left
// ---------------------------------------------------------------------------
module gap_wiring() {
    color_part("#17181a")
        wire_path([
            [188, -128, 98], [165, -130.5, 98], [145, -131.4, 98],
            [100, -131.4, 98], [50, -131.4, 98], [0, -131.4, 98],
            [-50, -131.4, 98], [-100, -131.4, 98], [-150, -131.4, 98],
            [-176, -131.4, 98], [-188, -122, 96], [-196, -114, 86]
        ], 2.4);
    color_part("#8f959a")
        wire_path([
            [190, -126, 94], [166, -129.5, 95.5], [146, -131.0, 95.5],
            [100, -131.0, 95.5], [50, -131.0, 95.5], [0, -131.0, 95.5],
            [-50, -131.0, 95.5], [-100, -131.0, 95.5], [-150, -131.0, 95.5],
            [-176, -131.0, 95.0], [-186, -118, 92], [-194, -110, 84]
        ], 1.8);
    color_part("#2f64b3") {
        wire_path([
            [194, -128, 66], [188, -129, 82], [188, -129, 96]
        ], 1.8);
        wire_path([
            [196, 86, 140], [192, 70, 137], [190, 58, 132],
            [190, 48, 126]
        ], 1.8);
        wire_path([
            [218, 86, 140], [216, 72, 136], [214, 62, 133],
            [216, 55, 130]
        ], 1.8);
    }
    color_part("#2f9e57")
        wire_path([
            [190, -70, 55], [186, -82, 72], [187, -100, 88],
            [188, -116, 95]
        ], 1.8);
}

// ---------------------------------------------------------------------------
// Stainless cylindrical silencer / duct section between blower and cone
// (X -240..-82, axis Y = 0, Z = 95, OD 116)
// ---------------------------------------------------------------------------
module silencer_duct() {
    // stainless tube, OD 116, wall 3 mm
    color_part("#d0d4d6")
        difference() {
            cyl_x(-240.0, -82.0, DUCT_R, BLOWER_Y, DUCT_Z);
            cyl_x(-241.0, -81.0, DUCT_R - 3.0, BLOWER_Y, DUCT_Z);
        }
    // longitudinal weld seam along the top of the tube
    color_part("#b0b5b8")
        block(-236.0, -86.0, -1.0, 1.0,
              DUCT_Z + DUCT_R - 0.6, DUCT_Z + DUCT_R + 0.6);
    // bright clamp rings
    color_part("#e1e4e5") {
        torus_x(-231.0, DUCT_R + 0.7, 1.8, BLOWER_Y, DUCT_Z);
        torus_x(-92.0, DUCT_R + 0.7, 1.8, BLOWER_Y, DUCT_Z);
    }
    // black rubber coupling bands at both ends
    color_part("#15171a") {
        difference() {
            cyl_x(-240.0, -233.5, DUCT_R + 2.0, BLOWER_Y, DUCT_Z);
            cyl_x(-241.0, -232.5, DUCT_R - 3.0, BLOWER_Y, DUCT_Z);
        }
        difference() {
            cyl_x(-88.5, -82.0, DUCT_R + 2.0, BLOWER_Y, DUCT_Z);
            cyl_x(-89.5, -81.0, DUCT_R - 3.0, BLOWER_Y, DUCT_Z);
        }
    }
}

// ---------------------------------------------------------------------------
// Galvanised cone transition (X -350..-242), black air-valve housing near
// the -X wall and its actuator/lever mounted on the cone around X = -325
// ---------------------------------------------------------------------------
module air_valve_assembly() {
    // galvanised expanding cone from the silencer to the valve housing
    color_part("#c4c9cc")
        hull() {
            cyl_x(-242.0, -236.0, DUCT_R, BLOWER_Y, DUCT_Z);
            rbox_x(-102.0, 102.0, 38.0, 154.0, -356.0, 12.0, 14);
        }
    // cone longitudinal seam and collar band
    color_part("#9fa5a9") {
        block(-350.0, -244.0, -0.8, 0.8, 152.6, 153.8);
        torus_x(-242.5, DUCT_R + 0.7, 1.8, BLOWER_Y, DUCT_Z);
    }
    // black valve housing near the -X wall
    color_part("#1d2023")
        rbox_xy(-416.0, -362.0, -108.0, 108.0, 34.0, 162.0, 10);
    // dark louver face panel
    color_part("#0e1012")
        block(-362.2, -361.3, -96.0, 96.0, 42.0, 154.0);
    // horizontal louver slats
    color_part("#2d3237")
        for (i = [0:9]) {
            z = 46.0 + i * 10.8;
            block(-361.4, -359.2, -92.0, 92.0, z, z + 3.4);
        }
    // silver corner bolts on the housing face
    color_part("#b7bcc0")
        for (by = [-102.0, 102.0], bz = [42.0, 154.0])
            cyl_x(-361.5, -357.8, 3.2, by, bz);

    // valve actuator / lever mounted on top of the cone around X = -325
    color_part("#b7bcc0")
        rbox_xy(-337.0, -313.0, -26.0, 22.0, 152.0, 156.2, 4);
    color_part("#1a1c1f")
        rbox_xy(-335.0, -315.0, -20.0, 12.0, 155.5, 168.0, 4);
    color_part("#b7bcc0")
        block(-331.0, -319.0, 2.0, 12.0, 165.5, 170.5);
    color_part("#7f858a")
        cyl_x(-331.0, -319.0, 2.8, 7.0, 169.0);
    // black operating lever loop
    color_part("#15171a")
        wire_path([
            [-325.0, 4.0, 168.0],
            [-325.0, -16.0, 168.0],
            [-325.0, -38.0, 165.0],
            [-325.0, -46.0, 158.0],
            [-325.0, -40.0, 152.0],
            [-325.0, -18.0, 152.0],
            [-325.0, 4.0, 155.0]
        ], 2.4);
    // actuator cable loop and lead down to the automation enclosure
    color_part("#17181a") {
        wire_path([
            [-325.0, 8.0, 166.0], [-316.0, 20.0, 168.0],
            [-302.0, 32.0, 166.0], [-314.0, 18.0, 164.0]
        ], 2.0);
        wire_path([
            [-325.0, -14.0, 160.0], [-326.0, -34.0, 158.0],
            [-326.0, -52.0, 150.0], [-324.0, -68.0, 132.0],
            [-318.0, -86.0, 110.0], [-310.0, -104.0, 90.0],
            [-300.0, -114.0, 84.0]
        ], 2.2);
    }
}

// ---------------------------------------------------------------------------
// Long black automation enclosure along the front side (X -350..-190)
// ---------------------------------------------------------------------------
module automation_enclosure() {
    color_part("#1b1e21")
        rbox_xy(-350.0, -190.0, -131.0, -99.0, 36.0, 84.0, 5);
    // raised lid panel and seam
    color_part("#24292d")
        rbox_xy(-345.0, -195.0, -128.0, -102.0, 83.8, 84.4, 4);
    // stainless cover screws
    color_part("#9aa0a5")
        for (sx = [-339.0, -270.0, -201.0], sy = [-124.0, -106.0])
            cyl_z(sx, sy, 84.4, 85.1, 1.8);
    // small rating sticker at the left end
    color_part("#d9dcdd")
        block(-336.0, -312.0, -124.5, -119.5, 84.4, 84.65);
    color_part("#1b1e21")
        translate([-324.0, -122.0, 84.65])
            linear_extrude(height = 0.10, convexity = 4)
                decal_text("AUTOMATION", size = 2.8,
                           font = "Liberation Sans:style=Bold",
                           halign = "center", valign = "center");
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
        extrude_y(rrect_pts(-423, -338, 78, 168, 4), -BODY_W / 2 - 0.8, 1.6);

    // four rivets fixing the plate
    color_part("#aeb3b7")
        for (rx = [-416.0, -345.0], rz = [84.5, 161.5])
            cyl_y(rx, -BODY_W / 2 - 2.9, -BODY_W / 2 - 1.55, rz, 1.9);

    // dark printed text and warning-triangle border on the plate, all in
    // one extrusion so OpenSCAD does not have to union 18 text solids
    color_part("#1b1e21")
        extrude_y_children(-BODY_W / 2 - 1.68, 0.12, convexity = 16) {
            front_text_shape("minibox", -380.5, 160.0, 9.5, "center",
                             "Liberation Sans:style=Bold");
            front_text_shape("ПРИТОЧНАЯ УСТАНОВКА", -380.5, 151.0, 4.0,
                             "center", "Liberation Sans");
            polygon(points = [[-418, 147.4], [-343, 147.4],
                              [-343, 146.8], [-418, 146.8]]);
            front_text_shape("Minibox E-200-FKO", -380.5, 141.8, 7.4,
                             "center", "Liberation Sans:style=Bold");
            rows = [
                ["Напряжение", "220 В ~ 50 Гц"],
                ["Мощность нагрева", "2.4 кВт"],
                ["Расход воздуха", "200 м³/ч"],
                ["Степень защиты", "IP55"],
                ["Фильтр", "G4 + HEPA H11"],
                ["Масса", "30 кг"]
            ];
            for (i = [0:len(rows) - 1]) {
                zr = 133.6 - i * 5.5;
                front_text_shape(rows[i][0], -418, zr, 3.05, "left",
                                 "Liberation Sans");
                front_text_shape(rows[i][1], -343, zr, 3.05, "right",
                                 "Liberation Sans:style=Bold");
            }
            front_text_shape("СДЕЛАНО В РОССИИ", -372, 90.5, 3.0, "center",
                             "Liberation Sans");
            front_text_shape("ТУ 4861-001-00000000-2024", -372, 85.5, 2.3,
                             "center", "Liberation Sans");
            polygon(points = [[-414, 88], [-399.5, 88],
                              [-406.75, 102]]);
        }

    // yellow warning triangle with the exclamation mark cut out; the dark
    // triangle extrusion above shows through to form the mark
    color_part("#f2c21a")
        extrude_y_children(-BODY_W / 2 - 1.74, 0.10)
            difference() {
                polygon(points = [[-411.6, 89.6], [-401.9, 89.6],
                                  [-406.75, 99.7]]);
                polygon(points = [[-407.3, 98], [-406.2, 98],
                                  [-406.45, 92.6], [-407.05, 92.6]]);
                polygon(points = [[-407.55, 91.8], [-406.6, 91.8],
                                  [-406.6, 90.8], [-407.55, 90.8]]);
            }

    // black cable glands on the casing exterior
    color_part("#17181a") {
        // front wall near the filter end
        cyl_y(334.0, -BODY_W / 2 - 8.5, -BODY_W / 2 + 0.5, 66.0, 8.0);
        cyl_y(334.0, -BODY_W / 2 - 4.0, -BODY_W / 2 + 0.5, 66.0, 10.5);
        // rear wall near the air-valve end
        cyl_y(-328.0, BODY_W / 2 - 0.5, BODY_W / 2 + 8.5, 58.0, 8.0);
        cyl_y(-328.0, BODY_W / 2 - 0.5, BODY_W / 2 + 4.0, 58.0, 10.5);
    }
}

// ---------------------------------------------------------------------------
// Optional remote wall control panel and its white cable (off by default)
// ---------------------------------------------------------------------------
REMOTE_X = -228.0;
REMOTE_Y = -284.0;
REMOTE_Z0 = 28.0;

module remote_cable() {
    // black cable gland on the front casing wall near -X
    color_part("#17181a") {
        cyl_y(-286.0, -BODY_W / 2 - 9.0, -BODY_W / 2 + 1.0, 92.0, 8.5);
        cyl_y(-286.0, -BODY_W / 2 - 4.0, -BODY_W / 2 + 0.5, 92.0, 11.0);
    }
    // white cable from gland down to the floor coil
    color_part("#e8e8e4")
        wire_path([
            [-286, -163, 92], [-286, -172, 80], [-281, -185, 56],
            [-274, -195, 27], [-264, -198, 7], [-250, -198, 4.2]
        ], 4.0);
    // cable coil lying on the ground in front-left
    color_part("#e8e8e4") {
        torus_z(-250.0, -198.0, 4.2, 27.0, 4.0);
        torus_z(-246.0, -202.0, 4.6, 30.0, 4.0);
        torus_z(-253.0, -195.0, 5.0, 33.0, 4.0);
        // short lead from the coil toward the remote panel
        wire_path([
            [-233, -198, 4.2], [-231, -220, 4.8], [-229, -250, 10],
            [-228, -270, 20], [REMOTE_X, REMOTE_Y + 2, REMOTE_Z0 - 1]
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
module minibox_e_200_fko(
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
        gap_electronics();
        gap_wiring();
        silencer_duct();
        air_valve_assembly();
        automation_enclosure();
    }

    lid_assembly(lid_open, lid_open_angle, show_labels);
    exterior_details();

    if (show_cable) remote_cable();
    if (show_remote) remote_panel();
    if (show_port_crosses) port_cross_guides();
}

