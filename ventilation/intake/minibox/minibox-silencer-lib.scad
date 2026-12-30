/*
 * Minibox inline duct silencer - parametric OpenSCAD model, 125 mm variants.
 *
 * Files:
 *   minibox-silencer-lib.scad      - this shared parametric library
 *   minibox-silencer-125-600.scad  - primary model, 125/600
 *   minibox-silencer-125-900.scad  - sibling model, 125/900
 *
 * Source:
 *   https://miniboxvent.ru/catalog/shumoglushitel-minibox-125-600/
 *   https://miniboxvent.ru/catalog/shumoglushitel-minibox-125-900/
 *
 * Units are millimetres.  Coordinates:
 *   X : duct axis, centred; -X = inlet, +X = outlet
 *   Y : case width, centred (+Y = rear face)
 *   Z : up; case bottom at Z = 0, duct axis at Z = H / 2
 *
 * Dimensions, 125/600 and 125/900 (mm):
 *   variant designation                  125/600    125/900
 *   case body length (official)          600        900
 *   nominal duct / spigot diameter       125        125
 *   overall length incl. spigots         700       1000   (estimated)
 *
 * Dimensions common to both variants (mm):
 *   case width  W                         260       estimated from photos
 *   case height H                         300       estimated from photos
 *   end-panel folded frame inset           11       estimated from photos
 *   spigot projection each end             50       estimated from photos
 *   spigot bore diameter                  118       estimated from photos
 *   rubber gasket band OD                 131       estimated from photos
 *   case sheet thickness                    2       nominal
 *
 * Only the 125/600 and 125/900 size designations are published by Minibox.
 * The official store photos show the 600 and 900 bodies at a common scale
 * (body length ratio 1.50; front face width about 260 mm) and the end-face
 * close-up gives a 260 x 300 mm section.  The exact case section, spigot
 * projection, bore and gasket OD are not published; the values above are
 * image-estimated and are deliberately kept as parameters of
 * minibox_silencer().  Body lengths 600 and 900 are the case lengths,
 * excluding the spigots (overall length is about 700 / 1000 mm).
 *
 * Exterior details follow the official product photos: folded sheet-metal
 * case with rounded corners, recessed end panels inside folded perimeter
 * frames with rivets, transverse rows of rivets near each end of the long
 * faces, stepped metal spigots with a ribbed black rubber gasket band and
 * rolled metal lip, dark perforated inner bore sleeve, and the white
 * horizontal MINIBOX sticker near the -X (inlet) end of the front (-Y)
 * face, just below the top edge: dot rosette on the left, upright "minibox"
 * wordmark to its right and the small tagline
 * "Компактные вентиляционные установки Minibox" underneath.  Optional
 * show_cutaway opens the front-upper part of the case to expose the
 * mineral-wool acoustic fill and the central bore sleeve (off by default).
 *
 * All dimensions are exposed through minibox_silencer(); the two wrappers
 * differ only by body_l = 600 or 900 and their header documentation.
 * Every finish is written as a literal color_part("#rrggbb") call so
 * datatools/scad_to_skp.py discovers the colour groups.  Port snap crosses
 * are dummy line guides named axis_in_y, axis_in_z at -X and axis_out_y,
 * axis_out_z at +X, spanning the 118 mm bore and crossing at Y = 0,
 * Z = H / 2.
 *
 * Export the .dae files on demand (they are not kept in this repository):
 *   cd ventilation/generic
 *   python3 -m datatools.scad_to_skp minibox-silencer-125-600.scad -o minibox-silencer-125-600.dae
 *   python3 -m datatools.scad_to_skp minibox-silencer-125-900.scad -o minibox-silencer-125-900.dae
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
// Small 2D / solid helpers
// ---------------------------------------------------------------------------
function rrect_pts(x0, x1, y0, y1, r = 2, n = 5) = concat(
    [for (i = [0:n]) let (a = i * 90 / n) [x1 - r + r * cos(a), y1 - r + r * sin(a)]],
    [for (i = [0:n]) let (a = 90 + i * 90 / n) [x0 + r + r * cos(a), y1 - r + r * sin(a)]],
    [for (i = [0:n]) let (a = 180 + i * 90 / n) [x0 + r + r * cos(a), y0 + r + r * sin(a)]],
    [for (i = [0:n]) let (a = 270 + i * 90 / n) [x1 - r + r * cos(a), y0 + r + r * sin(a)]]
);

// 2D profile [Y, Z] extruded along X, centred on x_center.
module extrude_x(p, x_center, width) {
    translate([x_center - width / 2, 0, 0])
        multmatrix([[0, 0, 1, 0], [1, 0, 0, 0], [0, 1, 0, 0], [0, 0, 0, 1]])
            linear_extrude(height = width, convexity = 6)
                polygon(points = p);
}

// 2D profile [X, Z] extruded along Y, centred on y_center.
module extrude_y(p, y_center, width) {
    translate([0, y_center + width / 2, 0])
        rotate([90, 0, 0])
            linear_extrude(height = width, convexity = 6)
                polygon(points = p);
}

module cyl_x(x0, x1, r, yc = 0, zc = 0, fn = 96) {
    translate([x0, yc, zc]) rotate([0, 90, 0])
        cylinder(h = x1 - x0, r = r, $fn = fn);
}

// Profile points are [radius, local_x], revolved about the X axis at Y=0,Z=zc.
module revolve_x(profile, x0, yc = 0, zc = 0, fn = 96) {
    translate([x0, yc, zc]) rotate([0, 90, 0])
        rotate_extrude($fn = fn, convexity = 10)
            polygon(points = profile);
}

module rrect_ring_x(y0, y1, z0, z1, r_out, r_in, inset,
                    x_center, thick) {
    // Outer rounded rectangle minus a smaller concentric one; extruded in X.
    difference() {
        extrude_x(rrect_pts(y0, y1, z0, z1, r_out), x_center, thick);
        extrude_x(rrect_pts(y0 + inset, y1 - inset,
                            z0 + inset, z1 - inset, r_in),
                  x_center, thick + 2.0);
    }
}

// ---------------------------------------------------------------------------
// Sheet-metal case tube
// ---------------------------------------------------------------------------
module case_shell(L, W, H, wall, corner_r, cutaway = false) {
    color_part("#b9bdbc")
        difference() {
            difference() {
                extrude_x(rrect_pts(-W / 2, W / 2, 0, H, corner_r), 0, L);
                extrude_x(rrect_pts(-W / 2 + wall, W / 2 - wall,
                                    wall, H - wall, max(1.0, corner_r - wall)),
                          0, L + 2);
            }
            if (cutaway) cutout_volume(L, W, H);
        }
}

// ---------------------------------------------------------------------------
// Rivet details
// ---------------------------------------------------------------------------
// Rivet on a +X-facing face (used by the mirrored end assemblies).
module rivet_plus_x(x, y, z, r = 2.0) {
    color_part("#7c8182")
        translate([x, y, z]) rotate([0, 90, 0])
            cylinder(h = 0.28, r = r * 1.22, $fn = 20);
    color_part("#d2d4d3")
        translate([x + 0.28, y, z]) rotate([0, 90, 0])
            cylinder(h = 0.46, r = r, $fn = 20);
    color_part("#929798")
        translate([x + 0.74, y, z]) rotate([0, 90, 0])
            cylinder(h = 0.06, r = r * 0.34, $fn = 12);
}

// Rivet on a long side face; dir = -1 faces -Y, dir = +1 faces +Y.
module rivet_y(x, y, z, dir = -1, r = 2.0) {
    color_part("#7c8182")
        translate([x, y, z])
            rotate([dir < 0 ? 90 : -90, 0, 0])
                cylinder(h = 0.28, r = r * 1.22, $fn = 20);
    color_part("#d2d4d3")
        translate([x, y, z])
            rotate([dir < 0 ? 90 : -90, 0, 0])
                translate([0, 0, 0.28])
                    cylinder(h = 0.46, r = r, $fn = 20);
    color_part("#929798")
        translate([x, y, z])
            rotate([dir < 0 ? 90 : -90, 0, 0])
                translate([0, 0, 0.74])
                    cylinder(h = 0.06, r = r * 0.34, $fn = 12);
}

// Transverse rivet rows near both ends of the front (-Y) and rear (+Y) faces.
module long_face_rivets(L, W, H) {
    zs = [0.13 * H, 0.34 * H, 0.66 * H, 0.87 * H];
    for (sx = [-1, 1]) {
        x = sx * (L / 2 - 22.0);
        for (z = zs) {
            rivet_y(x, -W / 2, z, -1);
            rivet_y(x, W / 2, z, 1);
        }
    }
}

// ---------------------------------------------------------------------------
// End assemblies: folded frame, recessed panel and frame rivets
// ---------------------------------------------------------------------------
module end_assembly(side, L, W, H, axis_z, r_sp_in, corner_r,
                    frame_inset, show_rivets) {
    x_face = L / 2;

    if (side > 0) {
        // folded perimeter frame, flush with the end of the case tube
        color_part("#a9aeae")
            rrect_ring_x(-W / 2 + 0.5, W / 2 - 0.5,
                         0.5, H - 0.5,
                         max(1.0, corner_r - 0.5), 2.5,
                         frame_inset - 0.5,
                         x_face - 1.6, 3.2);

        // inset end panel behind the frame, with the bore opening
        color_part("#c4c8c7")
            difference() {
                extrude_x(rrect_pts(-W / 2 + frame_inset - 1.0,
                                    W / 2 - frame_inset + 1.0,
                                    frame_inset - 1.0,
                                    H - frame_inset + 1.0,
                                    3.0),
                          x_face - 3.3, 2.2);
                cyl_x(x_face - 5.0, x_face + 1.0,
                      r_sp_in + 0.25, 0, axis_z, 96);
            }

        // rivets on the folded frame
        if (show_rivets) {
            rframe = frame_inset / 2.0 + 0.25;
            for (sy = [-1, 1]) {
                rivet_plus_x(x_face, sy * (W * 0.28),
                             H - rframe, 1.9);
                rivet_plus_x(x_face, sy * (W * 0.28),
                             rframe, 1.9);
            }
            for (sz = [0.32, 0.68])
                for (sy = [-1, 1])
                    rivet_plus_x(x_face, sy * (W / 2 - rframe),
                                 H * sz, 1.9);
        }
    } else {
        mirror([1, 0, 0])
            end_assembly(1, L, W, H, axis_z, r_sp_in, corner_r,
                         frame_inset, show_rivets);
    }
}

// ---------------------------------------------------------------------------
// Spigots: metal socket collar, ribbed rubber gasket, rolled metal lip
// ---------------------------------------------------------------------------
module spigot_positive(L, proj, axis_z, D, sp_in_r, gasket_od) {
    R_D = D / 2;
    R_G = gasket_od / 2;
    x0 = L / 2;

    // socket collar against the end panel (0..7 mm)
    color_part("#a8adad") {
        p_out = [
            [R_D + 2.0, 0.0], [R_D + 2.0, 0.8],
            [R_D + 2.5, 1.4], [R_D + 2.5, 5.1],
            [R_D + 1.8, 6.0], [R_D + 0.9, 7.0]
        ];
        prof = concat(p_out,
                      [[sp_in_r, 7.0], [sp_in_r, 0.0]]);
        revolve_x(prof, x0, 0, axis_z, 96);
    }

    // black rubber gasket band (7..28 mm)
    color_part("#1b1d1f") {
        p_out = [
            [R_D + 0.9, 0.0], [R_D + 2.4, 1.2],
            [R_G, 3.8], [R_G, 6.8],
            [R_D + 2.1, 8.4], [R_D + 2.1, 9.9],
            [R_G, 11.5], [R_G, 16.3],
            [R_D + 2.4, 19.4], [R_D + 0.9, 21.0]
        ];
        prof = concat(p_out,
                      [[sp_in_r, 21.0], [sp_in_r, 0.0]]);
        revolve_x(prof, x0 + 7.0, 0, axis_z, 96);
    }

    // outer metal band with rolled lip (28..50 mm)
    color_part("#c7cbca") {
        p_out = [
            [R_D + 0.9, 0.0], [R_D + 1.4, 1.0],
            [R_D + 1.4, 18.2], [R_D + 1.8, 19.0],
            [R_D + 2.2, 19.7], [R_D + 2.2, 21.0],
            [R_D + 1.4, 21.6], [R_D + 0.9, 22.0]
        ];
        prof = concat(p_out,
                      [[sp_in_r, 22.0], [sp_in_r, 0.0]]);
        revolve_x(prof, x0 + proj - 22.0, 0, axis_z, 96);
    }

    // small fixing screw on top of the outer metal band (12 o'clock)
    color_part("#797e7f")
        translate([x0 + proj - 11.0, 0,
                   axis_z + R_D + 1.4 - 0.15])
            cylinder(h = 0.55, r = 1.75, $fn = 24);
}

module spigots(L, proj, axis_z, D, sp_in_r, gasket_od) {
    spigot_positive(L, proj, axis_z, D, sp_in_r, gasket_od);
    mirror([1, 0, 0])
        spigot_positive(L, proj, axis_z, D, sp_in_r, gasket_od);
}

// ---------------------------------------------------------------------------
// Central perforated bore sleeve
// ---------------------------------------------------------------------------
module bore_liner(L, W, H, proj, axis_z, bore_r, sp_in_r, cutaway = false) {
    x_end = L / 2 + proj - 0.9;

    color_part("#2c3032")
        difference() {
            difference() {
                cyl_x(-x_end, x_end, sp_in_r, 0, axis_z, 96);
                cyl_x(-x_end - 1.0, x_end + 1.0, bore_r, 0, axis_z, 96);
            }
            if (cutaway) cutout_volume(L, W, H);
        }

    // Dark perforation dots on the inner surface near each mouth.
    // They read as holes in the dark mesh sleeve without heavy booleans.
    color_part("#0e1011")
        for (side = [-1, 1], row = [0:18]) {
            // keep the 1.55 mm dot radius 0.05 mm inside the spigot face
            x_abs = L / 2 + proj - 1.6 - row * 5.5;
            if (x_abs >= L / 2 - 55.0) {
                x = side * x_abs;
                for (k = [0:31]) {
                    a = (k + (row % 2) * 0.5) * 360 / 32;
                    translate([x, 0, axis_z])
                        rotate([a - 90, 0, 0])
                            translate([0, 0, bore_r - 0.05])
                                cylinder(h = 0.22, r = 1.55, $fn = 8);
                }
            }
        }
}

// ---------------------------------------------------------------------------
// Optional acoustic fill (only shown when the cutaway is enabled)
// ---------------------------------------------------------------------------
module interior_absorber(L, W, H, wall, corner_r, axis_z, sp_in_r,
                         cutaway = true) {
    color_part("#8a8172")
        difference() {
            difference() {
                extrude_x(rrect_pts(-W / 2 + wall + 0.4,
                                    W / 2 - wall - 0.4,
                                    wall + 0.4, H - wall - 0.4,
                                    max(1.5, corner_r - wall)),
                          0, L - 9.0);
                cyl_x(-L / 2 - 2, L / 2 + 2,
                      sp_in_r + 0.15, 0, axis_z, 96);
            }
            if (cutaway) cutout_volume(L, W, H);
        }
}

// ---------------------------------------------------------------------------
// White MINIBOX sticker on the front (-Y) long face near -X / top
// ---------------------------------------------------------------------------
module front_text(txt, x, z, size, y_out, font, stretch = 1.0) {
    // Upright when viewed from -Y looking towards +Y (+X right, +Z up).
    translate([x, y_out, z])
        rotate([90, 0, 0])
            linear_extrude(height = 0.12, convexity = 4)
                scale([stretch, 1, 1])
                    text(txt, size = size, halign = "center",
                         valign = "center", font = font);
}

module label_details(L, W, H) {
    label_l = 190.0;
    label_w = 52.0;
    x0 = -L / 2 + 26.0;
    x1 = x0 + label_l;
    z1 = H - 14.0;
    z0 = z1 - label_w;
    y_face = -W / 2;
    y_print = y_face - 0.69;   // slight overlap with surface at y_face - 0.70

    // white rounded sticker
    color_part("#edede8")
        extrude_y(rrect_pts(x0, x1, z0, z1, 5.0, 6),
                  y_face - 0.35, 0.70);

    // dot-rosette logo at the -X (left) end of the sticker, hex lattice
    rosette_x = x0 + 41.0;
    rosette_z = z0 + label_w / 2.0;
    color_part("#1a1c1e")
        for (j = [-4:4]) {
            row_z = rosette_z + j * 4.15;
            for (i = [-5:5]) {
                row_x = rosette_x +
                        (i + (abs(j) % 2 == 1 ? 0.5 : 0.0)) * 4.8;
                dx = (row_x - rosette_x) / 18.5;
                dz = (row_z - rosette_z) / 18.5;
                rr = dx * dx + dz * dz;
                if (rr <= 1.0) {
                    dot_r = 1.88 - 0.85 * rr;
                    translate([row_x, y_print, row_z])
                        rotate([90, 0, 0])
                            cylinder(h = 0.12, r = dot_r, $fn = 18);
                }
            }
        }

    // large upright wordmark to the right of the rosette
    color_part("#1a1c1e")
        front_text("minibox", x0 + 128.0, z0 + 30.0, 17.0,
                   y_print, "Liberation Sans:style=Bold", 1.35);

    // small grey tagline below the wordmark
    color_part("#3a3c3c")
        front_text("Компактные вентиляционные установки Minibox",
                   x0 + 128.0, z0 + 14.5, 3.7,
                   y_print, "Liberation Sans");
}

// ---------------------------------------------------------------------------
// Cutaway cutter for the optional interior view
// ---------------------------------------------------------------------------
module cutout_volume(L, W, H) {
    // Opens the front-upper part of the +X half, clear of the -X sticker.
    x0 = -L / 2 + 235.0;
    x1 = L / 2 - 65.0;
    translate([x0, -W / 2 - 20.0, H * 0.38])
        cube([x1 - x0, W / 2 + 20.0 + 24.0, H * 0.62 + 20.0]);
}

// ---------------------------------------------------------------------------
// Port snap cross guides
// ---------------------------------------------------------------------------
module port_cross_arm(name, x, rot, span, axis_z) {
    color_part(name)
        translate([x, 0, axis_z])
            rotate(rot)
                translate([0, 0, -span / 2])
                    cylinder(h = span, r = GUIDE_RADIUS, $fn = 16);
}

module port_cross_guides(L, proj, bore_r, axis_z) {
    x_guide = L / 2 + proj - GUIDE_RADIUS;
    span = 2 * bore_r;
    port_cross_arm("axis_in_y", -x_guide, [90, 0, 0], span, axis_z);
    port_cross_arm("axis_in_z", -x_guide, [0, 0, 0], span, axis_z);
    port_cross_arm("axis_out_y", x_guide, [90, 0, 0], span, axis_z);
    port_cross_arm("axis_out_z", x_guide, [0, 0, 0], span, axis_z);
}

// ---------------------------------------------------------------------------
// Exterior / interior geometry without the port guides
// ---------------------------------------------------------------------------
module silencer_geometry(
    body_l, body_w, body_h, duct_d, spigot_id, spigot_l,
    gasket_od, wall, corner_r, frame_inset,
    show_labels, show_rivets, show_cutaway
) {
    axis_z = body_h / 2;
    bore_r = spigot_id / 2;
    sp_in_r = bore_r + 1.6;

    case_shell(body_l, body_w, body_h, wall, corner_r, show_cutaway);
    end_assembly(1, body_l, body_w, body_h, axis_z, sp_in_r,
                 corner_r, frame_inset, show_rivets);
    end_assembly(-1, body_l, body_w, body_h, axis_z, sp_in_r,
                 corner_r, frame_inset, show_rivets);
    spigots(body_l, spigot_l, axis_z, duct_d, sp_in_r, gasket_od);
    bore_liner(body_l, body_w, body_h, spigot_l, axis_z, bore_r, sp_in_r,
               show_cutaway);
    if (show_rivets) long_face_rivets(body_l, body_w, body_h);
    if (show_labels) label_details(body_l, body_w, body_h);
    if (show_cutaway)
        interior_absorber(body_l, body_w, body_h, wall, corner_r,
                          axis_z, sp_in_r, true);
}

// ---------------------------------------------------------------------------
// Primary model
// ---------------------------------------------------------------------------
module minibox_silencer(
    body_l = 600,
    body_w = 260,
    body_h = 300,
    duct_d = 125,
    spigot_id = 118,
    spigot_l = 50,
    gasket_od = 131,
    wall = 2.0,
    corner_r = 6.0,
    frame_inset = 11.0,
    show_labels = true,
    show_rivets = true,
    show_port_crosses = true,
    show_cutaway = false
) {
    axis_z = body_h / 2;
    bore_r = spigot_id / 2;

    silencer_geometry(body_l, body_w, body_h, duct_d, spigot_id,
                      spigot_l, gasket_od, wall, corner_r,
                      frame_inset, show_labels, show_rivets,
                      show_cutaway);

    if (show_port_crosses)
        port_cross_guides(body_l, spigot_l, bore_r, axis_z);
}
