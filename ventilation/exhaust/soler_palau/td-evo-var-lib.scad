/*
 * Soler & Palau TD EVO VAR inline mixed-flow duct fan - parametric model.
 *
 * Files:
 *   td-evo-125-var.scad - primary model, TD EVO-125 VAR (Ø125 mm spigots)
 *   td-evo-100-var.scad - optional smaller sibling, TD EVO-100 VAR (Ø100 mm spigots)
 *   td-evo-var-lib.scad - this shared parametric library, geometry, and the
 *                         color_part() helper required by datatools.scad_to_skp
 *
 * Units are millimetres.  Coordinates follow the official dimension drawings:
 *   X : duct axis, centred, total length A
 *   Y : across the unit; terminal/control box protrudes toward +Y
 *   Z : up; floor of the mounting cradle is Z = 0, fan axis is Z = H = 100
 *
 * Official dimensions (mm):
 *   Dimension                        125    100
 *   A overall length                 302    302
 *   B height                         191    181
 *   C width                          221    201
 *   D spigot OD                    122.5     97
 *   E spigot length                 28.5   28.5
 *   F terminal box projection        117    107
 *   G cradle foot span               132    133
 *   H fan axis height                100    100
 *   I cradle length                  172    168
 *   J mounting hole spacing across 104.5    100
 *   K mounting hole diameter         4.5    4.5
 *   L mounting hole spacing along     91     89
 *   M clip span                      209    189
 *
 * The wrappers td-evo-125-var.scad and td-evo-100-var.scad simply call
 * td_evo_var() with these official A-M values.
 *
 * Colours are spelled out as color_part("#rrggbb") calls at the geometry so
 * datatools/scad_to_skp.py discovers them and exports one coloured mesh per
 * finish: white shell/cradle/clips, blue-grey bands and levers, black rubber
 * and dark trim, medium grey motor/pivot accents, charcoal impeller and dark
 * grey label/arrow.
 *
 * Port snap crosses:
 *   At both port faces (X = -/+A/2) two perpendicular dummy thin cylinders
 *   named axis_in_y, axis_in_z, axis_out_y and axis_out_z span the bore and
 *   cross at the exact port centre (Y = 0, Z = H).  scad_to_skp.py collapses
 *   each into one COLLADA <lines> edge, so the two edges per port cross at a
 *   snappable intersection while all coloured solid parts import as meshes.
 *   The color_part() helper below shows them black in the OpenSCAD preview.
 *
 * Export the .dae files on demand and import them into SketchUp (the .dae
 * files are not stored in this repository):
 *   cd ventilation
 *   python3 -m datatools.scad_to_skp td-evo-125-var.scad -o td-evo-125-var.dae
 *   python3 -m datatools.scad_to_skp td-evo-100-var.scad -o td-evo-100-var.dae
 */

// ---------------------------------------------------------------------------
// color_part() helper for datatools.scad_to_skp.py
// ---------------------------------------------------------------------------
// The converter discovers color_part("<name>") literals and reruns this model
// with -D $export_part="<name>" to isolate one coloured mesh or axis guide.
// With the default "all" this behaves as a plain color() wrapper for preview.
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
// Small 2D / solids-of-revolution helpers
// ---------------------------------------------------------------------------

function sm(t) = t * t * (3 - 2 * t);

function rrect_pts(x0, x1, y0, y1, r = 2, n = 4) = concat(
    [for (i = [0:n]) let (a = i * 90 / n) [x1 - r + r * cos(a), y1 - r + r * sin(a)]],
    [for (i = [0:n]) let (a = 90 + i * 90 / n) [x0 + r + r * cos(a), y1 - r + r * sin(a)]],
    [for (i = [0:n]) let (a = 180 + i * 90 / n) [x0 + r + r * cos(a), y0 + r + r * sin(a)]],
    [for (i = [0:n]) let (a = 270 + i * 90 / n) [x1 - r + r * cos(a), y0 + r + r * sin(a)]]
);

// 2D profile given as [Y, Z], extruded along X, centred on x_center.
module extrude_x(p, x_center, width) {
    translate([x_center - width / 2, 0, 0])
        multmatrix([[0, 0, 1, 0], [1, 0, 0, 0], [0, 1, 0, 0], [0, 0, 0, 1]])
            linear_extrude(height = width, convexity = 6)
                polygon(points = p);
}

// Profile points are [radius, axial_x]; revolved about the X axis (at Y=0, Z=0).
module revolve_x(profile) {
    rotate([0, 90, 0])
        rotate_extrude($fn = 96, convexity = 8)
            polygon(points = profile);
}

// Full or partial annulus around the X axis, placed at X=xc and raised to Z=H.
// Angles are measured from +Y toward +Z: 0=+Y, 90=+Z, 180=-Y, 270=-Z.
module arc_band_x(xc, r_in, r_out, width, start = 0, sweep = 180, bevel = 0.8, H = 100) {
    w2 = width / 2;
    prof = bevel > 0
        ? [[r_in, -w2], [r_out - bevel, -w2], [r_out, -w2 + bevel],
           [r_out, w2 - bevel], [r_out - bevel, w2], [r_in, w2]]
        : [[r_in, -w2], [r_out, -w2], [r_out, w2], [r_in, w2]];
    translate([xc, 0, H])
        rotate([start + 90, 0, 0])
            rotate([0, 90, 0])
                rotate_extrude(angle = sweep, $fn = 96, convexity = 8)
                    polygon(points = prof);
}

module cyl_x(x0, x1, r1, r2 = undef, zc = 100) {
    r2v = r2 == undef ? r1 : r2;
    translate([x0, 0, zc]) rotate([0, 90, 0])
        cylinder(h = x1 - x0, r1 = r1, r2 = r2v, $fn = 96);
}

module cyl_y(xc, zc, y0, y1, r1, r2 = undef) {
    r2v = r2 == undef ? r1 : r2;
    translate([xc, y0, zc]) rotate([-90, 0, 0])
        cylinder(h = y1 - y0, r1 = r1, r2 = r2v, $fn = 72);
}

module torus_x(xc, R, r, H = 100) {
    translate([xc, 0, H]) rotate([0, 90, 0])
        rotate_extrude($fn = 96, convexity = 8)
            translate([R, 0]) circle(r = r, $fn = 28);
}

// ---------------------------------------------------------------------------
// Impeller blade (2D curved vane, twisted while extruded along its local Z)
// ---------------------------------------------------------------------------

function blade_edge(r0, r1, sweep, sign, n = 9) = [
    for (i = [0:n])
        let (t = i / n,
             r = r0 + (r1 - r0) * t,
             uc = sweep * pow(t, 1.55),
             th = (2.9 - 1.15 * t) / 2)
        [uc + sign * th, r]
];

function blade_profile(r0, r1, sweep) = concat(
    blade_edge(r0, r1, sweep, 1),
    [for (i = [9:-1:0])
        let (t = i / 9,
             r = r0 + (r1 - r0) * t,
             uc = sweep * pow(t, 1.55),
             th = (2.9 - 1.15 * t) / 2)
        [uc - th, r]]
);

module impeller(R_bore, H = 100, x_imp = 96, n_blades = 8) {
    Rh = R_bore * 0.205;          // hub radius (11.8 for 125)
    Rt = R_bore - 2.1;            // blade tip radius
    Lb = 16.0;
    sweep = R_bore * 0.29;

    color_part("#333840") {
        // hub and rounded nose cone
        cyl_x(x_imp - 12, x_imp + 9, Rh, Rh, H);
        cyl_x(x_imp + 9, x_imp + 11, Rh, Rh * 0.93, H);
        cyl_x(x_imp + 11, x_imp + 20, Rh * 0.93, Rh * 0.52, H);
        // small contrasting spinner cap
        cyl_x(x_imp + 20, x_imp + 22.5, Rh * 0.52, Rh * 0.40, H);
        // back shroud ring
        cyl_x(x_imp - 10, x_imp - 7.5, Rh, Rh, H);
        // twisted blades
        for (k = [0:n_blades - 1]) {
            translate([x_imp - Lb / 2, 0, H])
                rotate([k * 360 / n_blades, 0, 0])
                    multmatrix([[0, 0, 1, 0], [1, 0, 0, 0], [0, 1, 0, 0], [0, 0, 0, 1]])
                        translate([0, 0, 0])
                            linear_extrude(height = Lb, twist = -26, slices = 10, convexity = 6)
                                polygon(points = blade_profile(Rh * 0.72, Rt, sweep));
        }
    }
}

module motor_and_struts(R_bore, R_shell, H = 100) {
    R_pod = R_bore * 0.55;
    R_in = R_shell - 4.2;

    color_part("#757a80") {
        // motor pod behind the impeller
        cyl_x(44, 82, R_pod * 0.78, R_pod, H);
        cyl_x(41, 44, R_pod * 0.55, R_pod * 0.78, H);
        // four radial support struts (two crossing plates)
        translate([51, -2.4, H - R_in + 0.5]) cube([11, 4.8, 2 * R_in - 1]);
        translate([51, -R_in + 0.5, H - 2.4]) cube([11, 2 * R_in - 1, 4.8]);
        // slim stator ring on the inner wall
        translate([49, 0, H]) rotate([0, 90, 0])
            difference() {
                cylinder(h = 15, r = R_in + 0.8, $fn = 96);
                translate([0, 0, -1]) cylinder(h = 17, r = R_in - 1.6, $fn = 96);
            }
    }
}

// ---------------------------------------------------------------------------
// Terminal / control box on the +Y side
// ---------------------------------------------------------------------------

module oval_slot_xz(r, sep, xc, zc, n = 24) {
    // horizontal slot (stadium) in the XZ plane; maps y(2D) directly to Z
    hull() {
        translate([xc - sep, zc]) circle(r = r, $fn = n);
        translate([xc + sep, zc]) circle(r = r, $fn = n);
    }
}

module box_assembly(F = 117, H = 100, R_box = 54, R_inner = 81.3,
                    show_knob = true) {
    R_lid = R_box + 2.0;
    lid_h = 11.5;
    y_lid0 = F - lid_h;
    pz = H - R_box * 0.60;
    rp = R_box * 0.160;
    psep = R_box * 0.095;
    face_y = F - 2.2;

    // Drum on the +Y side, clipped clear of the internal air channel so it
    // merges seamlessly into the outer body shell.
    color_part("#ededE8")
    difference() {
        union() {
            cyl_y(0, H, 40, y_lid0 + 1.5, R_box);
            // raised transition bead near the body
            cyl_y(0, H, 76, 81, R_box + 1.3, R_box + 0.2);
        }
        translate([-R_box - 6, 0, H]) rotate([0, 90, 0])
            cylinder(h = 2 * R_box + 12, r = R_inner, $fn = 128);
    }

    // lid outer body with recessed face and knob pocket cut out
    color_part("#ededE8")
    difference() {
        translate([0, y_lid0, H])
            rotate([-90, 0, 0])
                rotate_extrude($fn = 128, convexity = 10)
                    polygon(points = [
                        [0, 0],
                        [R_box - 0.2, 0],
                        [R_box, 1.0],
                        [R_lid, 3.2],
                        [R_lid, lid_h - 4.2],
                        [R_lid - 3.0, lid_h],
                        [R_box - 7.0, lid_h],
                        [R_box - 7.0, lid_h - 2.2],
                        [0, lid_h - 2.2]
                    ]);
        // pocket cavity (blind, floor at Y = F - 7.2)
        translate([0, F - 7.2, 0])
            multmatrix([[1, 0, 0, 0], [0, 0, 1, 0], [0, 1, 0, 0], [0, 0, 0, 1]])
                linear_extrude(height = 9.0, convexity = 10)
                    oval_slot_xz(rp, psep, 0, pz);
    }

    // pocket interior floor (dark) and rotary knob
    color_part("#121214")
        translate([0, F - 7.15, 0])
            multmatrix([[1, 0, 0, 0], [0, 0, 1, 0], [0, 1, 0, 0], [0, 0, 0, 1]])
                linear_extrude(height = 0.5, convexity = 10)
                    oval_slot_xz(rp - 0.25, psep, 0, pz);

    if (show_knob) {
        color_part("#1c1c1f") {
            cyl_y(0, pz, F - 6.9, F - 5.0, rp * 0.82);
            cyl_y(0, pz, F - 5.0, F - 3.3, rp * 0.57, rp * 0.50);
            cyl_y(0, pz, F - 3.3, F - 2.0, rp * 0.36, rp * 0.31);
            // pointer ridge along +Z on the knob face, kept below the lid rim
            translate([-0.8, F - 2.55, pz])
                cube([1.6, 0.9, 7.0], center = false);
        }
    }

    // raised white bezel around the pocket
    color_part("#ededE8")
    difference() {
        translate([0, face_y - 0.1, 0])
            multmatrix([[1, 0, 0, 0], [0, 0, 1, 0], [0, 1, 0, 0], [0, 0, 0, 1]])
                linear_extrude(height = 1.75, convexity = 10)
                    oval_slot_xz(rp + 2.9, psep, 0, pz);
        translate([0, face_y - 1.0, 0])
            multmatrix([[1, 0, 0, 0], [0, 0, 1, 0], [0, 1, 0, 0], [0, 0, 0, 1]])
                linear_extrude(height = 4.0, convexity = 10)
                    oval_slot_xz(rp + 0.15, psep, 0, pz);
    }

    // radial ribs on the recessed face, leaving the knob pocket clear
    color_part("#ededE8")
    for (i = [0:17]) {
        a = i * 20;
        if (!(a > 52 && a < 128)) {
            translate([0, face_y - 0.05, H])
                rotate([0, a, 0])
                    translate([R_box * 0.24, 0, -0.95])
                        cube([R_box - 8.6 - R_box * 0.24, 1.45, 1.9]);
        }
    }

    // central screw boss, screw head and cross slots
    color_part("#ededE8") {
        cyl_y(0, H, face_y - 0.1, F - 0.25, R_box * 0.135, R_box * 0.115);
    }
    if (show_knob) {
        color_part("#121214") {
            cyl_y(0, H, F - 0.26, F - 0.04, R_box * 0.072);
        }
        color_part("#757a80") {
            translate([0, F - 0.05, H])
                multmatrix([[1, 0, 0, 0], [0, 0, 1, 0], [0, 1, 0, 0], [0, 0, 0, 1]])
                    linear_extrude(height = 0.04) {
                        square([R_box * 0.10, 1.4], center = true);
                        square([1.4, R_box * 0.10], center = true);
                    }
        }
    }
}

// ---------------------------------------------------------------------------
// Quick-release clips are built inline in td_evo_var().
// ---------------------------------------------------------------------------

// ---------------------------------------------------------------------------
// Port snap cross guides
// ---------------------------------------------------------------------------
// A dummy thin cylinder is placed at each port face, Y = 0, Z = H.
// rot = [90, 0, 0] lays the arm along Y; rot = [0, 0, 0] keeps it along Z.
// Each arm spans the bore diameter (from edge to edge of the opening).  The
// tiny GUIDE_RADIUS inset in X keeps the dummy cylinder envelope within the
// overall length A; scad_to_skp.py collapses it to one line edge at X =
// +/-x_guide through the bbox centre, so both edges cross at (Y=0, Z=H).
module port_cross_line(name, x, rot, span, H = 100) {
    color_part(name)
        translate([x, 0, H])
            rotate(rot)
                translate([0, 0, -span / 2])
                    cylinder(h = span, r = GUIDE_RADIUS, $fn = 16);
}

module port_cross_guides(A = 302, R_bore = 57.65, H = 100) {
    x_guide = A / 2 - GUIDE_RADIUS;
    span = 2 * R_bore;
    port_cross_line("axis_in_y", -x_guide, [90, 0, 0], span, H);
    port_cross_line("axis_in_z", -x_guide, [0, 0, 0], span, H);
    port_cross_line("axis_out_y", x_guide, [90, 0, 0], span, H);
    port_cross_line("axis_out_z", x_guide, [0, 0, 0], span, H);
}

// ---------------------------------------------------------------------------
// Main model
// ---------------------------------------------------------------------------

module td_evo_var(
    A = 302, B = 191, C = 221, D = 122.5, E = 28.5, F = 117,
    G = 132, H = 100, I = 172, J = 104.5, K = 4.5, L = 91, M = 209,
    label = "TD EVO-125",
    R_box = 54,
    show_label = true,
    show_arrow = true,
    show_impeller = true,
    show_knob = true,
    show_port_crosses = true,
    $fn = 72
) {
    // ---- derived dimensions ----
    R_hoop = B - H;
    R_shell = R_hoop - 5.5;
    R_socket = D / 2;
    R_bore = R_socket - 3.6;
    R_inner = R_shell - 4.2;
    x_end = A / 2;
    x_sock_in = A / 2 - E;
    L_sh = 21.5;
    x_bcyl = x_sock_in - L_sh;
    x_ring = I / 2 - 10;
    w_band = 12.5;
    w_ring = 10.5;
    band_r_in = R_hoop - 4.9;
    ring_r_out = R_hoop - 3.0;
    ring_r_in = R_shell - 0.2;
    Ns = 12;

    // ---- white body shell (hollow, revolved around X then raised to axis H) ----
    body_profile = concat(
        [[R_socket - 1.5, -x_end], [R_socket, -x_end + 1.5], [R_socket, -x_sock_in]],
        [for (i = [1:Ns - 1]) let (t = i / Ns)
            [R_socket + (R_shell - R_socket) * sm(t), -x_sock_in + t * L_sh]],
        [[R_shell, -x_bcyl], [R_shell, x_bcyl]],
        [for (i = [1:Ns - 1]) let (t = i / Ns)
            [R_shell + (R_socket - R_shell) * sm(t), x_bcyl + t * L_sh]],
        [[R_socket, x_sock_in], [R_socket, x_end - 1.5], [R_socket - 1.5, x_end],
         [R_bore + 1.2, x_end], [R_bore, x_end - 1.2], [R_bore, x_sock_in]],
        [for (i = [1:Ns - 1]) let (t = i / Ns)
            [R_bore + (R_inner - R_bore) * sm(t), x_sock_in - t * L_sh]],
        [[R_inner, x_bcyl], [R_inner, -x_bcyl]],
        [for (i = [1:Ns - 1]) let (t = i / Ns)
            [R_inner + (R_bore - R_inner) * sm(t), -x_bcyl - t * L_sh]],
        [[R_bore, -x_sock_in], [R_bore, -x_end + 1.2], [R_bore + 1.2, -x_end]]
    );

    color_part("#ededE8")
    translate([0, 0, H]) revolve_x(body_profile);

    // ---- black rubber socket gaskets near each lip ----
    color_part("#121214") {
        torus_x(-(x_end - 7.0), R_socket + 1.2, 3.5, H);
        torus_x(+(x_end - 7.0), R_socket + 1.2, 3.5, H);
    }

    // ---- port snap cross guides (line edges in the SketchUp export) ----
    if (show_port_crosses)
        port_cross_guides(A, R_bore, H);

    // ---- internal motor pod + impeller ----
    if (show_impeller) {
        motor_and_struts(R_bore, R_shell, H);
        impeller(R_bore, H, x_bcyl - 5.0, 8);
    }

    // ---- blue-grey tension bands over the top half at each cradle ring ----
    color_part("#8ca1ad") {
        arc_band_x(-x_ring, band_r_in, R_hoop, w_band, 0, 180, 0.9, H);
        arc_band_x(+x_ring, band_r_in, R_hoop, w_band, 0, 180, 0.9, H);
    }

    // ---- white cradle: base tray, slanted end supports, lower cradle rings ----
    tray_p = [
        [-G / 2, 0], [G / 2, 0],
        [G / 2 + 8.5, 26], [G / 2 + 6.0, 32],
        [-G / 2 - 6.0, 32], [-G / 2 - 8.5, 26]
    ];
    leg_p = [
        [-G / 2, 0], [G / 2, 0],
        [G / 2 + 17.0, 64], [G / 2 + 12.5, 74],
        [-G / 2 - 12.5, 74], [-G / 2 - 17.0, 64]
    ];

    color_part("#ededE8")
    difference() {
        union() {
            // low full-length tray
            extrude_x(tray_p, 0, I);
            // taller slanted supports under both rings
            extrude_x(leg_p, -x_ring, 11.5);
            extrude_x(leg_p, +x_ring, 11.5);
            // lower half-ring around the body at each ring station
            arc_band_x(-x_ring, ring_r_in, ring_r_out, w_ring, 180, 180, 0.7, H);
            arc_band_x(+x_ring, ring_r_in, ring_r_out, w_ring, 180, 180, 0.7, H);
        }
        // saddle channel fitting the cylindrical body
        translate([-I / 2 - 12, 0, H]) rotate([0, 90, 0])
            cylinder(h = I + 24, r = R_shell + 0.3, $fn = 128);
        // two underside relief notches / channels
        notch_y = G * 0.246;
        notch_w = G * 0.123;
        notch_h = G * 0.082;
        for (s = [-1, 1])
            translate([-I / 2 - 1, s * notch_y - notch_w / 2, -1])
                cube([I + 2, notch_w, notch_h + 1]);
        // four vertical mounting holes, L x J pattern, diameter K
        for (sx = [-1, 1], sy = [-1, 1])
            translate([sx * L / 2, sy * J / 2, -1])
                cylinder(h = 55, d = K, $fn = 32);
    }

    // ---- four white quick-release clips + blue-grey latch levers ----
    for (px = [-x_ring, x_ring], sy = [-1, 1]) {
        y_out = M / 2;
        y_in = R_hoop - 4.0;
        y0 = sy > 0 ? y_in : -y_out;
        y1 = sy > 0 ? y_out : -y_in;
        w_clip = 15.5;
        z0 = H - 15.0;
        z1 = H + 15.0;

        // white rounded clamp block
        color_part("#ededE8")
        extrude_x(rrect_pts(y0, y1, z0, z1, 4.2, 5), px, w_clip);

        // rounded top shoulder on outer face
        color_part("#ededE8")
        extrude_x(rrect_pts(
            sy > 0 ? y_out - 10.5 : -y_out,
            sy > 0 ? y_out : -y_out + 10.5,
            z1 - 4.0, z1 + 3.5, 2.5, 4), px, 11.0);

        // pivot boss on the outboard X face (axis along X)
        x_face = px + (px > 0 ? 1 : -1) * w_clip / 2;
        y_boss = sy * (y_out - 6.8);
        xa = px > 0 ? x_face - 0.6 : x_face - 2.2;
        xb = px > 0 ? x_face + 2.2 : x_face + 0.6;
        color_part("#ededE8") {
            translate([xa, y_boss, H]) rotate([0, 90, 0])
                cylinder(h = xb - xa, r = 6.0, $fn = 48);
        }
        // grey latch pivot disc with dark centre pin
        color_part("#757a80") {
            translate([px > 0 ? x_face + 1.4 : x_face - 2.5, y_boss, H])
                rotate([0, 90, 0])
                    cylinder(h = 1.2, r = 5.0, $fn = 40);
        }
        color_part("#121214") {
            translate([px > 0 ? x_face + 1.55 : x_face - 2.75, y_boss, H])
                rotate([0, 90, 0])
                    cylinder(h = 1.2, r = 1.5, $fn = 24);
        }

        // blue-grey release lever hanging below the clamp
        lev_p = [
            [sy * (y_out - 11.5), H - 10.0],
            [sy * (y_out - 2.5), H - 10.0],
            [sy * (y_out - 2.5), H - 24.0],
            [sy * (y_out - 5.0), H - 30.5],
            [sy * (y_out - 10.0), H - 28.0],
            [sy * (y_out - 11.5), H - 20.0]
        ];
        color_part("#8ca1ad")
        extrude_x(lev_p, px, 10.0);

        // white catch lip wrapped around the grey lever below the clamp
        color_part("#ededE8")
        extrude_x(rrect_pts(
            sy > 0 ? y_out - 12.5 : -y_out + 2.0,
            sy > 0 ? y_out - 2.0 : -y_out + 12.5,
            H - 22.5, H - 16.5, 1.5, 3), px, 11.5);
    }

    // ---- terminal / control box on +Y ----
    box_assembly(F, H, R_box, R_inner, show_knob);

    // ---- air-flow chevron embossed on the +Y side of the drum ----
    if (show_arrow) {
        // Viewed from +Y the drawing shows the chevron left of the lid,
        // pointing toward the centre of the unit (-X).
        x_arr = ((x_ring - w_band / 2) + (R_box + 2.0)) / 2;
        ch = [
            [6.0, 11.0], [-5.5, 0.0], [6.0, -11.0],
            [6.0, -6.2], [-1.8, 0.0], [6.0, 6.2]
        ];
        pts = [for (p = ch) [x_arr + p[0], H + p[1]]];
        color_part("#454a4d")
        translate([0, R_shell - 1.2, 0])
            multmatrix([[1, 0, 0, 0], [0, 0, 1, 0], [0, 1, 0, 0], [0, 0, 0, 1]])
                linear_extrude(height = 1.9, convexity = 6)
                    polygon(points = pts);
    }

    // ---- printed model label on the -Y side of the drum ----
    if (show_label) {
        y_plane = -R_shell + 0.7;
        // main model name
        color_part("#454a4d")
        translate([8, y_plane, H])
            rotate([90, 0, 0])
                linear_extrude(height = 1.15, convexity = 8)
                    text(label, size = R_hoop * 0.094, font = "Liberation Sans:style=Bold",
                         halign = "center", valign = "center");
        // VAR suffix
        color_part("#454a4d")
        translate([8, y_plane, H - R_hoop * 0.105])
            rotate([90, 0, 0])
                linear_extrude(height = 1.15, convexity = 8)
                    text("VAR", size = R_hoop * 0.052, font = "Liberation Sans:style=Bold",
                         halign = "center", valign = "center");
        // simple S&P style square badge above the text
        color_part("#454a4d") {
            bw = R_hoop * 0.115;
            bz = H + R_hoop * 0.105;
            bx = 8;
            translate([bx, y_plane, bz])
                rotate([90, 0, 0])
                    linear_extrude(height = 1.15, convexity = 6)
                        difference() {
                            translate([-bw / 2, -bw / 2]) square([bw, bw], center = false);
                            translate([-bw / 2 + 1.0, -bw / 2 + 1.0]) square([bw - 2.0, bw - 2.0], center = false);
                        }
            translate([bx, y_plane, bz])
                rotate([90, 0, 0])
                    linear_extrude(height = 1.15, convexity = 6)
                        text("S&P", size = bw * 0.42, font = "Liberation Sans:style=Bold Italic",
                             halign = "center", valign = "center");
        }
    }
}
