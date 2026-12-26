// ============================================================================
//  FAR S.p.A. FK 4200 134 - terminal adapter with O-ring seal
//  Library
//
//  Product:  FAR art. 4200 134, "Riduzione terminale con tenuta O'RING"
//            (terminal blanking/adapter reduction with O-ring seal), for
//            modular manifolds.
//
//            Chrome-plated CW617N brass.  One end is a G 1" male thread that
//            screws into the manifold outlet, sealed by a face O-ring under
//            the flange; the other end is a G 3/4" female thread.  The
//            fitting is tightened with the hex on the G 3/4" side.
//
//  Model: far-4200-134-perehodnik-nv-l26-m1-f34
//
//  The geometry follows the FAR dimensional sheet for art. 4200
//  (4200 DIM 250722), row 4200 134:
//
//      Ø1 = G 3/4"     female thread, top
//      Ø2 = G 1"       male thread, bottom
//      A  = 26         overall height
//      B  = 40         flange diameter
//      C  = 13         top face to flange underside (female thread depth)
//
//  The sheet does not dimension the hex or the O-ring.  The hex is taken as
//  30 mm across flats, the usual hex for a G 3/4" threaded component; this
//  matches the photograph, where the hex corners (Ø 34.6 mm) sit just inside
//  the 40 mm flange.  The O-ring is a nominal 32 x 2.6 mm ring in a groove
//  under the flange; its outside diameter is just proud of the flange neck,
//  as in the photograph.  The flange thickness is taken as 4 mm, which puts
//  the hex at 9 mm high and the male thread at 9 mm long.
//
//  Threads are modelled as ISO 228-1 (BSPP, parallel) helical ridges with
//  the dimensions used elsewhere in this collection:
//
//      G 1"    crest 33.249   root 30.291   pitch 2.309
//      G 3/4"  crest 26.441   root 24.117   pitch 1.814
//
//  Coordinate system:
//      origin  centre of the bottom male thread face
//      +Z      up through the fitting, along the common port axis
//      top face at Z = A = 26
//      the hex is rotated so one corner lies on +Y
//
//  Units: mm.
// ============================================================================

$fn = 96;
EPS = 0.05;

// ----------------------------------------------------------------------------
//  ISO 228-1 (BSPP) nominal thread diameters, mm
// ----------------------------------------------------------------------------
function far_thread_d(size) =
    size == "1/8"   ?  9.728 :
    size == "1/4"   ? 13.157 :
    size == "3/8"   ? 16.662 :
    size == "1/2"   ? 20.955 :
    size == "3/4"   ? 26.441 :
    size == "1"     ? 33.249 :
    size == "1 1/4" ? 41.910 :
    size == "1 1/2" ? 47.803 :
    size == "2"     ? 59.614 : 0;

// ----------------------------------------------------------------------------
//  ISO 228-1 (BSPP) thread root (minor) diameters, mm
// ----------------------------------------------------------------------------
function far_thread_minor_d(size) =
    size == "1/8"   ?  8.566 :
    size == "1/4"   ? 11.445 :
    size == "3/8"   ? 14.950 :
    size == "1/2"   ? 18.631 :
    size == "3/4"   ? 24.117 :
    size == "1"     ? 30.291 :
    size == "1 1/4" ? 38.952 :
    size == "1 1/2" ? 44.845 :
    size == "2"     ? 56.656 : 0;

// ----------------------------------------------------------------------------
//  ISO 228-1 (BSPP) pitch, mm
// ----------------------------------------------------------------------------
function far_thread_pitch(size) =
    size == "1/8"   ? 0.907 :
    size == "1/4"   ? 1.337 :
    size == "3/8"   ? 1.337 :
    size == "1/2"   ? 1.814 :
    size == "3/4"   ? 1.814 :
    size == "1"     ? 2.309 :
    size == "1 1/4" ? 2.309 :
    size == "1 1/2" ? 2.309 :
    size == "2"     ? 2.309 : 0;

// ----------------------------------------------------------------------------
//  Points on a circular arc, in the radius/Z plane used by rotate_extrude().
// ----------------------------------------------------------------------------
function far_arc_pts(cx, cz, r, a0, a1, n = 12) =
    [for (i = [0 : n])
        [cx + r * cos(a0 + (a1 - a0) * i / n),
         cz + r * sin(a0 + (a1 - a0) * i / n)]];

// ----------------------------------------------------------------------------
//  Round-edged flange, solid from the axis out to r_out.
//
//      z0, z1   bottom and top faces
//      r_out    outside radius
//      r_top    radius of the rounded top outer edge
//      r_bot    radius of the rounded bottom outer edge
// ----------------------------------------------------------------------------
module far_flange(z0, z1, r_out, r_top, r_bot) {
    rotate_extrude(convexity = 8)
        polygon(concat(
            [[0, z0]],
            far_arc_pts(r_out - r_bot, z0 + r_bot, r_bot,
                        -90, 0, 12),
            [[r_out, z1 - r_top]],
            far_arc_pts(r_out - r_top, z1 - r_top, r_top,
                        0, 90, 12),
            [[0, z1]]
        ));
}

// ----------------------------------------------------------------------------
//  One external BSPP threaded stub along +Z.
//
//  The core runs at the thread root diameter and a helical triangular ridge
//  spirals out to the crest.  The tip is chamfered at Z = l.
// ----------------------------------------------------------------------------
module far_male_stub(l, d_major, d_minor, pitch,
                     tip_ch = 1.0, ridge_w = 0.58) {
    r_root  = d_minor / 2;
    r_crest = d_major / 2;
    turns   = l / pitch;

    union() {
        cylinder(h = l, r = r_root);

        linear_extrude(height = l,
                       twist = 360 * turns,
                       slices = max(32, ceil(turns * 28)),
                       convexity = 8)
            polygon([[r_root - 0.25, -ridge_w],
                     [r_crest, 0],
                     [r_root - 0.25, ridge_w]]);
    }

    // 45 deg mouth chamfer on the crest
    translate([0, 0, l])
        rotate_extrude(convexity = 4)
            polygon([[r_crest - tip_ch, -tip_ch],
                     [r_crest + EPS, -tip_ch],
                     [r_crest + EPS, 0]]);
}

// ----------------------------------------------------------------------------
//  Helical thread groove as a closed trapezoidal ribbon swept along +Z.
//  The section lies in a radial plane and is wide enough in Z to read as a
//  real thread crest, unlike a thin twisted fin.
// ----------------------------------------------------------------------------
module far_helical_groove(l, r_in, r_out, pitch, width,
                          phase = 0, steps_per_turn = 72) {
    turns = l / pitch;
    steps = max(8, ceil(turns * steps_per_turn));
    w2    = width / 2;

    pts = [for (j = [0 : steps])
        let(z = l * j / steps,
            a = 360 * turns * j / steps + phase)
        for (q = [[r_in, z - w2],
                  [r_out, z - w2 * 0.55],
                  [r_out, z + w2 * 0.55],
                  [r_in, z + w2]])
            [q[0] * cos(a), q[0] * sin(a), q[1]]
    ];

    faces = concat(
        [for (j = [0 : steps - 1])
            for (k = [0 : 3])
                let(a = j * 4 + k,
                    b = j * 4 + (k + 1) % 4,
                    c = (j + 1) * 4 + (k + 1) % 4,
                    d = (j + 1) * 4 + k)
                    [a, b, c, d]],
        [[0, 1, 2, 3],
         [steps * 4 + 3, steps * 4 + 2,
          steps * 4 + 1, steps * 4]]
    );

    polyhedron(points = pts, faces = faces, convexity = 8);
}

// ----------------------------------------------------------------------------
//  Internal BSPP thread, cut into a bore, pointing along +Z from Z = 0.
//  The bore is at the minor diameter; the helical groove opens it out to the
//  crest (major) diameter.
// ----------------------------------------------------------------------------
module far_female_thread_cut(l, d_major, d_minor, pitch) {
    r_root  = d_minor / 2;
    r_crest = d_major / 2;

    union() {
        cylinder(h = l + EPS, r = r_root);

        translate([0, 0, 0])
            far_helical_groove(l + EPS, r_root - 0.25, r_crest + EPS,
                               pitch, width = pitch * 0.48);
    }
}

// ----------------------------------------------------------------------------
//  Product dimensions, mm
// ----------------------------------------------------------------------------
F_A          = 26;                      // overall height
F_B          = 40;                      // flange outside diameter
F_C          = 13;                      // top face to flange underside
F_FLANGE_T   = 4.0;                     // flange thickness (estimated)
F_HEX_AF     = 30;                      // hex across flats (estimated)
F_HEX_ROT    = 30;                      // corner on +Y
F_HEX_H      = F_C - F_FLANGE_T;        // 9      hex height above flange
F_FLANGE_Z0  = F_A - F_C;               // 13     flange underside
F_FLANGE_Z1  = F_FLANGE_Z0 + F_FLANGE_T;// 17     flange top
F_MALE_L     = 9.0;                     // male thread length (estimated)
F_NECK_OD    = 35.4;                    // smooth neck under the flange
F_NECK_Z0    = F_MALE_L;                // 9
F_BORE_D     = 20;                      // through bore below the female thread

F_MALE_D     = far_thread_d("1");        // 33.249
F_MALE_DM    = far_thread_minor_d("1"); // 30.291
F_MALE_P     = far_thread_pitch("1");   // 2.309

F_FEM_D      = far_thread_d("3/4");        // 26.441
F_FEM_DM     = far_thread_minor_d("3/4"); // 24.117
F_FEM_P      = far_thread_pitch("3/4");   // 1.814

F_HEX_R      = F_HEX_AF / (2 * cos(30)); // 17.3205
F_TOP_CH     = 1.3;                      // hex top chamfer
F_TOP_AF     = F_HEX_AF - 2 * F_TOP_CH * tan(30);

F_GROOVE_Z   = 11.5;                     // O-ring groove centre
F_GROOVE_W   = 3.4;                      // groove width
F_GROOVE_R   = 16.3;                     // groove floor radius
F_ORING_R    = 17.35;                    // torus centreline radius
F_ORING_CS   = 1.3;                      // O-ring cross-section radius

module far_fk_4200_134_body() {
    difference() {
        union() {
            // ---- male thread, bottom -------------------------------------
            // Built downwards from the shoulder at Z = F_MALE_L; its face
            // lands exactly at Z = 0.
            translate([0, 0, F_MALE_L])
                rotate([180, 0, 0])
                    far_male_stub(F_MALE_L, F_MALE_D, F_MALE_DM,
                                  F_MALE_P, tip_ch = 1.0);

            // ---- neck with the O-ring groove -----------------------------
            translate([0, 0, F_NECK_Z0 - 0.2])
                cylinder(h = F_FLANGE_Z0 - F_NECK_Z0 + 0.2,
                         r = F_NECK_OD / 2);

            // ---- flange ---------------------------------------------------
            far_flange(F_FLANGE_Z0, F_FLANGE_Z1,
                       F_B / 2, r_top = 1.0, r_bot = 0.25);

            // ---- hex ------------------------------------------------------
            // A short straight skirt, then the chamfered top.  The skirt
            // slightly overlaps the flange so the union is watertight.
            rotate([0, 0, F_HEX_ROT]) {
                translate([0, 0, F_FLANGE_Z1 - 0.2])
                    cylinder(h = F_HEX_H - F_TOP_CH + 0.2,
                             r = F_HEX_R, $fn = 6);
                hull() {
                    translate([0, 0, F_A - F_TOP_CH])
                        cylinder(h = 0.02,
                                 r = F_HEX_R, $fn = 6);
                    translate([0, 0, F_A - 0.02])
                        cylinder(h = 0.02,
                                 r = F_TOP_AF / (2 * cos(30)), $fn = 6);
                }
            }
        }

        // ---- through bore below the female thread -------------------------
        translate([0, 0, -EPS])
            cylinder(h = F_FLANGE_Z0 + 0.3 + EPS, r = F_BORE_D / 2);

        // ---- bore mouth chamfer at the male face --------------------------
        translate([0, 0, -EPS])
            cylinder(h = 1.0 + EPS,
                     r1 = F_BORE_D / 2 + 1.0,
                     r2 = F_BORE_D / 2);

        // ---- female G 3/4" thread, from the top face down to the flange ---
        translate([0, 0, F_FLANGE_Z0])
            far_female_thread_cut(F_C, F_FEM_D, F_FEM_DM, F_FEM_P);

        // ---- countersink at the female mouth ------------------------------
        translate([0, 0, F_A - 1.0])
            cylinder(h = 1.0 + EPS,
                     r1 = F_FEM_D / 2,
                     r2 = F_FEM_D / 2 + 0.9);

        // ---- O-ring groove ------------------------------------------------
        translate([0, 0, F_GROOVE_Z - F_GROOVE_W / 2])
            rotate_extrude(convexity = 4)
                polygon([[F_GROOVE_R, 0],
                         [F_NECK_OD / 2 + EPS, 0],
                         [F_NECK_OD / 2 + EPS, F_GROOVE_W],
                         [F_GROOVE_R, F_GROOVE_W]]);
    }
}

// ----------------------------------------------------------------------------
//  Black rubber O-ring, in its groove under the flange.
// ----------------------------------------------------------------------------
module far_fk_4200_134_oring() {
    translate([0, 0, F_GROOVE_Z])
        rotate_extrude(convexity = 8, $fn = 96)
            translate([F_ORING_R, 0])
                circle(r = F_ORING_CS, $fn = 24);
}

// ----------------------------------------------------------------------------
//  Complete product, with the two material colours used by the exporter.
// ----------------------------------------------------------------------------
module far_fk_4200_134() {
    color_part("#c7cacc") far_fk_4200_134_body();
    color_part("#141416") far_fk_4200_134_oring();
}
