// ============================================================================
//  FAR S.p.A. FK 4000 112 - straight reducing adapter, 1" F x 1/2" F
//  Library
//
//  Product:  FAR art. 4000 112, "Riduzione diretta" (straight reduction),
//            chrome-plated CW617N brass, for modular manifolds and threaded
//            pipework.  Both ports are female (ВР-ВР):
//
//                Ø1 = G 1"    in the large hex body
//                Ø2 = G 1/2"  in the small cylindrical boss
//
//  Model: far-4000-112-perehodnik-vv-l24-f1-f12
//
//  Dimensions from the FAR dimensional sheet "ART. 4000"
//  (4000 DIM 200121):
//
//      Ø1 = G 1"       female thread, large end
//      Ø2 = G 1/2"     female thread, small end
//      A  = 24         overall length
//      B  = 38         hexagon across flats
//
//  The sheet does not dimension the small boss, the hex length or the thread
//  depths.  They are taken from the FAR drawing and the product photograph:
//
//      large hex body     15.5 mm long
//      small boss          8.5 mm long, Ø 26.6 mm
//      face chamfer        1.3 mm at each end of the hex
//      boss face chamfer   0.8 mm
//      boss base fillet    1.0 mm where the boss rises from the hex face
//
//  The 38 mm hex is deliberately larger than the G 1" thread (33.249 mm
//  crest): with a 38 mm across-corners hex the thread would break through the
//  flats, so B is the across-flats size, as usual for a hex fitting.
//
//  Threads are modelled as ISO 228-1 (BSPP, parallel) helical ridges with the
//  same dimensions used elsewhere in this collection:
//
//      G 1"    crest 33.249   root 30.291   pitch 2.309
//      G 1/2"  crest 20.955   root 18.631   pitch 1.814
//
//  Coordinate system:
//      origin  centre of the large G 1" face
//      +Z      through the fitting, along the common port axis
//      large G 1" port at Z = 0, pointing -Z
//      small boss face at Z = A = 24, G 1/2" port pointing +Z
//      the hex has flats normal to +/-X (as in the drawing's front view),
//      with corners on +/-Y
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

    //  Triangulated side quads: CGAL requires planar faces, and a twisted
    //  helix quad is generally not planar.
    faces = concat(
        [for (j = [0 : steps - 1])
            for (k = [0 : 3])
                let(a = j * 4 + k,
                    b = j * 4 + (k + 1) % 4,
                    c = (j + 1) * 4 + (k + 1) % 4,
                    d = (j + 1) * 4 + k)
                    each [[a, b, c], [a, c, d]]],
        [[3, 2, 1, 0],
         [steps * 4, steps * 4 + 1,
          steps * 4 + 2, steps * 4 + 3]]
    );

    polyhedron(points = pts, faces = faces, convexity = 8);
}

// ----------------------------------------------------------------------------
//  Internal BSPP thread groove, pointing along +Z from Z = 0.  This is only
//  the helical part; the straight bore at the minor diameter is cut
//  separately in the body, so that CGAL never has to union a twisted
//  polyhedron with a cylinder.
// ----------------------------------------------------------------------------
module far_female_thread_groove(l, d_major, d_minor, pitch) {
    r_root  = d_minor / 2;
    r_crest = d_major / 2;

    far_helical_groove(l + EPS, r_root - 0.25, r_crest + EPS,
                       pitch, width = pitch * 0.48);
}

// ----------------------------------------------------------------------------
//  Regular hexagon, flat-to-flat = af, centred on the axis.  Vertex at +X.
//  The part is rotated by HEX_ROT so the drawing's flats face +X / -X.
// ----------------------------------------------------------------------------
module fk4_hex2d(r) {
    circle(r = r, $fn = 6);
}

// ----------------------------------------------------------------------------
//  Hex prism with 45 deg chamfers on the outer edges of both end faces.
//
//      l       axial length
//      af      hexagon across flats
//      ch      face chamfer
//      phase   rotation about Z
// ----------------------------------------------------------------------------
module fk4_hex_body(l, af, ch, phase = 0) {
    r = af / (2 * cos(30));            // circumscribed hex radius

    // One convex hull of four thin hex sections gives a single watertight
    // solid with 45 deg chamfers on the outer edges of both end faces.
    rotate([0, 0, phase])
        hull() {
            linear_extrude(height = EPS, convexity = 8)
                fk4_hex2d(r - ch);
            translate([0, 0, ch])
                linear_extrude(height = EPS, convexity = 8)
                    fk4_hex2d(r);
            translate([0, 0, l - ch - EPS])
                linear_extrude(height = EPS, convexity = 8)
                    fk4_hex2d(r);
            translate([0, 0, l - EPS])
                linear_extrude(height = EPS, convexity = 8)
                    fk4_hex2d(r - ch);
        }
}

// ----------------------------------------------------------------------------
//  Points on a circular arc, in the radius/Z plane used by rotate_extrude().
// ----------------------------------------------------------------------------
function fk4_arc_pts(cr, cz, ra, a0, a1, n = 12) =
    [for (i = [0 : n])
        [cr + ra * cos(a0 + (a1 - a0) * i / n),
         cz + ra * sin(a0 + (a1 - a0) * i / n)]];

// ----------------------------------------------------------------------------
//  Small cylindrical boss with a concave fillet where it rises from the hex
//  face and a chamfer on its outer end, as on the FAR drawing.
//      z0      base Z (slightly inside the hex face)
//      l       length to the boss face
//      d       outside diameter
//      ch      end chamfer
//      rf      base fillet radius
// ----------------------------------------------------------------------------
module fk4_boss(z0, l, d, ch, rf = 1.0) {
    r = d / 2;

    translate([0, 0, z0])
        rotate_extrude(convexity = 8)
            polygon(concat(
                [[0, 0]],
                fk4_arc_pts(r + rf, rf, rf, -90, -180, 10),
                [[r, l - ch]],
                [[r - ch, l]],
                [[0, l]]
            ));
}

// ----------------------------------------------------------------------------
//  Product dimensions, mm
// ----------------------------------------------------------------------------
F_A          = 24;                       // overall length
F_B          = 38;                       // hex across flats
F_HEX_ROT    = 30;                       // flat normal to +X / -X

F_BODY_L     = 15.5;                     // large hex body length
F_BOSS_L     = F_A - F_BODY_L;           // 8.5  small boss length
F_BOSS_D     = 26.6;                     // small boss outside diameter
F_FACE_CH    = 1.3;                      // hex face edge chamfer
F_BOSS_CH    = 0.8;                      // boss end chamfer
F_BOSS_RF    = 1.0;                      // boss-to-hex base fillet

F_BORE_D     = 18.6;                     // through bore between the threads

F_G1_D       = far_thread_d("1");        // 33.249
F_G1_DM      = far_thread_minor_d("1");  // 30.291
F_G1_P       = far_thread_pitch("1");    // 2.309
F_G1_L       = 13.0;                     // G 1" thread depth
F_G1_MOUTH   = 1.2;                      // G 1" mouth chamfer

F_G12_D      = far_thread_d("1/2");        // 20.955
F_G12_DM     = far_thread_minor_d("1/2");  // 18.631
F_G12_P      = far_thread_pitch("1/2");    // 1.814
F_G12_L      = 8.0;                        // G 1/2" thread depth
F_G12_MOUTH  = 0.8;                        // G 1/2" mouth chamfer

// ----------------------------------------------------------------------------
//  Chrome-plated brass body.  Both ends are female; the threads are cut from
//  opposite faces into a common through bore.
// ----------------------------------------------------------------------------
module far_fk_4000_112_body() {
    difference() {
        union() {
            fk4_hex_body(F_BODY_L, F_B, F_FACE_CH, F_HEX_ROT);

            // The boss is buried a little in the hex body so the union has a
            // real overlap instead of a coincident face.
            fk4_boss(F_BODY_L - 0.2, F_BOSS_L + 0.2,
                     F_BOSS_D, F_BOSS_CH, F_BOSS_RF);
        }

        // ---- through bore --------------------------------------------------
        translate([0, 0, -EPS])
            cylinder(h = F_A + 2 * EPS, r = F_BORE_D / 2);

        // ---- G 1" female thread, from the large face -----------------------
        cylinder(h = F_G1_L + EPS, r = F_G1_DM / 2);
        far_female_thread_groove(F_G1_L, F_G1_D, F_G1_DM, F_G1_P);

        // countersink at the G 1" mouth
        translate([0, 0, -EPS])
            cylinder(h = F_G1_MOUTH + EPS,
                     r1 = F_G1_D / 2 + F_G1_MOUTH,
                     r2 = F_G1_D / 2);

        // Relief at the inner end of the G 1" thread.  The short cylindrical
        // cut breaks out the last half turn cleanly; the cone then leads into
        // the smaller through bore.
        translate([0, 0, F_G1_L - 0.6])
            cylinder(h = 0.6 + EPS, r = F_G1_D / 2 + 0.4);
        translate([0, 0, F_G1_L])
            cylinder(h = 1.0 + EPS,
                     r1 = F_G1_D / 2 + 0.4,
                     r2 = F_BORE_D / 2);

        // ---- G 1/2" female thread, from the boss face ----------------------
        translate([0, 0, F_A - F_G12_L])
            cylinder(h = F_G12_L + EPS, r = F_G12_DM / 2);
        translate([0, 0, F_A - F_G12_L])
            far_female_thread_groove(F_G12_L, F_G12_D, F_G12_DM, F_G12_P);

        // countersink at the G 1/2" mouth
        translate([0, 0, F_A - F_G12_MOUTH])
            cylinder(h = F_G12_MOUTH + EPS,
                     r1 = F_G12_D / 2,
                     r2 = F_G12_D / 2 + F_G12_MOUTH);

        // Relief at the inner end of the G 1/2" thread, mirroring the G 1"
        // relief above.
        translate([0, 0, F_A - F_G12_L - 0.6])
            cylinder(h = 1.2 + EPS, r = F_G12_D / 2 + 0.4);
        translate([0, 0, F_A - F_G12_L - 1.6])
            cylinder(h = 1.0 + EPS,
                     r1 = F_BORE_D / 2,
                     r2 = F_G12_D / 2 + 0.4);
    }
}

// ----------------------------------------------------------------------------
//  Complete product, in the chrome finish used by the exporter.
// ----------------------------------------------------------------------------
module far_fk_4000_112() {
    color_part("#c3c7cc") far_fk_4000_112_body();
}
