// ============================================================================
//  VALTEC VTr.198.C.0520 - extension (удлинитель) G 3/4" female x male
//  Library
//
//  Product:  VALTEC VTr.198.C.0520, "Удлинитель VALTEC 3/4 вн.х20мм (хром)",
//            chrome-plated CW617N brass extension piece, female x male,
//            G 3/4" both ports, threads to ISO 228-1 / GOST 6357
//            (BSPP, parallel), compatible with external taper per GOST 6211.
//
//  Model: valtec-vtr-198-c-0520-udlinitel-vn-l32-m34-f34
//
//  Dimensions from the VALTEC dimensional drawing VTr.198.C
//  (VTr.198.C.pdf) and the manufacturer's STEP model VTr.198.C.0520.stp:
//
//      L  overall length        32
//      l  body length           20       (to the male thread shoulder)
//      S  internal hex flats    17       (AF17 key socket through the bore)
//      hex across corners       19.63
//      body OD                  32       (R16, 0.5 x 45 deg end chamfers)
//      male thread length       12       (Z = 20 ... 32)
//      male mouth chamfer       1.5 x 45 deg (face OD 23.441)
//      female mouth countersink 1.5 x 45 deg (face opening Ø27.118)
//      female thread depth      13       (Z = 0 ... 13)
//      relief bore              R13.3    (Z = 13 ... 17)
//
//  Shape
//  -----
//  Body (Z = 0 ... 20): a plain Ø32 cylinder with 0.5 mm x 45 deg chamfers
//  at both ends (radius 15.5 at the female face Z = 0 and at the shoulder
//  Z = 20).  The female G 3/4" port at Z = 0 has a 1.5 mm x 45 deg mouth
//  countersink down to the thread root, the threaded bore to Z = 13, and a
//  R13.3 relief bore from Z = 13 to Z = 17.
//
//  Internal socket: from Z = 17 a 60 deg (semi-angle) cone narrows the
//  R13.3 relief to R8.75 at Z = 19.626944.  The central through socket is
//  the union of a R8.75 round bore and a regular AF17 hexagon (flats normal
//  to +/-X, corners on +/-Y), so the hex corners reach R9.815 while the
//  round bore leaves concave R8.75 scallops along the flats.  At the male
//  end a second 60 deg cone widens R8.75 at Z = 31.278312 to R10 at the
//  face Z = 32, giving the moulded/machined key socket visible in the
//  product photograph.
//
//  Male G 3/4" thread (Z = 20 ... 32): 12 mm external thread ending in a
//  1.5 mm x 45 deg mouth chamfer; the face annulus runs from R10 (socket
//  mouth) to R11.7205 (chamfered thread OD).
//
//  Threads
//  -------
//  Both threads are right-hand ISO 228-1 (BSPP, parallel) G 3/4" at pitch
//  1.814 mm: crest 26.441 / root 24.117.  Each is a swept helical ribbon
//  with the Whitworth 55 deg form and a rounded crest (radius 0.137329 *
//  pitch): a ridge on a root-diameter core for the male thread, and a
//  helical groove cut from a root-diameter bore for the female thread.
//  The helical quads and the end-cap fans are triangulated so every face
//  is planar for CGAL.
//
//  The core (male) and base bore (female) are enlarged by 0.02 mm over the
//  nominal ISO root radius (V_ROOT_CLEAR), as in the other VALTEC models.
//  With the exact root radius the ribbon's root edges are tangent to the
//  core/bore cylinder along a helix, which makes the CGAL union/difference
//  degenerate; the 0.02 mm root clearance lets the flanks cross the
//  core/bore transversely.  The thread crests stay at their nominal
//  diameters and the effective thread depth is 0.02 mm less than nominal
//  (within plating tolerance).
//
//  Simplified / omitted: thread runout at the male shoulder, tolerance
//  bands, the stamped "VALTEC" mark on the body, casting and turning
//  texture, and chrome plating thickness.
//
//  Coordinate system:
//      origin  centre of the female G 3/4" face
//      +Z      along the port axis toward the male G 3/4" thread face
//      female G 3/4" face at Z = 0, pointing -Z (in port)
//      male G 3/4" face at Z = L = 32, pointing +Z (out port)
//      internal hex flats normal to +/-X, corners on +/-Y (as in drawing)
//
//  SketchUp snap guides:
//    Each port mouth (in = female face Z = 0, out = male face Z = 32)
//    carries a cross made of two perpendicular 18 mm line edges in the XY
//    plane, crossing at the port centre and lying inside the port opening.
//    In OpenSCAD they are dummy thin cylinders named axis_in_x, axis_in_y,
//    axis_out_x and axis_out_y; scad_to_skp.py exports each as one COLLADA
//    <lines> edge, so the two edges are snappable at their intersection.
//    color_export.scad shows them black in the OpenSCAD preview.
//
//  Units: mm.  Requires: include <../../color_export.scad>
// ============================================================================

$fn = 96;
V_EPS = 0.05;
V_SIDES = 96;
V_BIG = 1000;
V_ROOT_CLEAR = 0.02;   // core/bore enlargement over the nominal root radius

// ----------------------------------------------------------------------------
//  ISO 228-1 (BSPP) nominal thread (major) diameters, mm
// ----------------------------------------------------------------------------
function valtec_thread_d(size) =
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
function valtec_thread_minor_d(size) =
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
function valtec_thread_pitch(size) =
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
//  Whitworth thread section in the (r, z) plane.  The profile is closed by a
//  base sunk below the thread root so it can be embedded in a core or in the
//  already-cut bore.  Order is counter-clockwise in (r, z):
//  inner-left base, root-left, rounded outer arc, root-right, inner-right base.
// ----------------------------------------------------------------------------
function valtec_whitworth_profile(r_crest, r_root, pitch, embed = 0.3, arc_n = 6) =
    let (depth = r_crest - r_root,
         r_arc = min(0.137329 * pitch, 0.35 * depth),
         ang   = 27.5,
         z_tan = r_arc * sin(ang),
         r_tan = r_crest - r_arc + r_arc * cos(ang),
         z_root = z_tan + (r_tan - r_root) * tan(ang))
    concat(
        [[r_root - embed, -z_root],
         [r_root, -z_root]],
        [for (i = [0 : arc_n])
             let (phi = -ang + 2 * ang * i / arc_n)
             [r_crest - r_arc + r_arc * cos(phi), r_arc * sin(phi)]],
        [[r_root, z_root],
         [r_root - embed, z_root]]
    );

// ----------------------------------------------------------------------------
//  Helical Whitworth ribbon along +Z.  The helix centreline runs from
//  z = -z_root to z = l + z_root; together with the section's own +/-z_root
//  offsets it covers [0, l] completely at both ends.  Side quads are
//  triangulated because twisted quads are not planar; the end caps are planar.
// ----------------------------------------------------------------------------
module valtec_helical_ribbon(l, d_major, d_minor, pitch,
                             embed = 0.3, arc_n = 6,
                             steps_per_turn = 72, phase = 0) {
    r_root  = d_minor / 2;
    r_crest = d_major / 2;
    depth   = r_crest - r_root;
    r_arc   = min(0.137329 * pitch, 0.35 * depth);
    ang     = 27.5;
    z_tan   = r_arc * sin(ang);
    r_tan   = r_crest - r_arc + r_arc * cos(ang);
    z_root  = z_tan + (r_tan - r_root) * tan(ang);

    prof    = valtec_whitworth_profile(r_crest, r_root, pitch, embed, arc_n);
    nprof   = len(prof);
    span    = l + 2 * z_root;
    turns   = span / pitch;
    steps   = max(8, ceil(turns * steps_per_turn));

    pts = [for (j = [0 : steps])
        let (zc = -z_root + span * j / steps,
             a  = 360 * turns * j / steps + phase)
        for (q = prof)
            [q[0] * cos(a), q[0] * sin(a), zc + q[1]]
    ];

    side_faces = [for (j = [0 : steps - 1])
        for (k = [0 : nprof - 1])
            let (a0 = j * nprof + k,
                 b0 = j * nprof + (k + 1) % nprof,
                 c0 = (j + 1) * nprof + (k + 1) % nprof,
                 d0 = (j + 1) * nprof + k)
                each [[a0, b0, c0], [a0, c0, d0]]
    ];
    // OpenSCAD polyhedron faces are wound clockwise when seen from outside.
    // Triangulate the two cap polygons as fans; every face is then planar.
    start_cap = [for (i = [0 : nprof - 3])
        [nprof - 1, nprof - 2 - i, nprof - 3 - i]];
    end_cap   = [for (i = [0 : nprof - 3])
        let (base = steps * nprof)
        [base, base + 1 + i, base + 2 + i]];

    polyhedron(points = pts,
               faces = concat(side_faces, start_cap, end_cap),
               convexity = 12);
}

// ----------------------------------------------------------------------------
//  Male threaded stub, built along +Z from z = 0 (shoulder) to z = l (face).
//  Core at the root diameter plus a helical ridge, trimmed flush at both ends,
//  then given a 45 deg mouth chamfer.  The chamfer cutter removes the core
//  corner as well as the thread crest, so the face outside diameter is
//  d_major - 2 * tip_ch.
// ----------------------------------------------------------------------------
module valtec_male_threaded_stub(l, d_major, d_minor, pitch, tip_ch = 1.4,
                                 arc_n = 6, steps_per_turn = 72, phase = 0) {
    r_root  = d_minor / 2;
    r_core  = r_root + V_ROOT_CLEAR;
    r_crest = d_major / 2;
    over    = 0.2;

    difference() {
        union() {
            // Core, extended past both ends so the trim cuts it cleanly.
            translate([0, 0, -over])
                cylinder(h = l + 2 * over, r = r_core, $fn = V_SIDES);
            valtec_helical_ribbon(l, d_major, d_minor, pitch,
                                  arc_n = arc_n,
                                  steps_per_turn = steps_per_turn,
                                  phase = phase);
        }

        // Trim the extended ribbon and core flush with shoulder and face.
        translate([-V_BIG, -V_BIG, -V_BIG])
            cube([2 * V_BIG, 2 * V_BIG, V_BIG]);
        translate([-V_BIG, -V_BIG, l])
            cube([2 * V_BIG, 2 * V_BIG, V_BIG]);

        // 45 deg mouth chamfer: remaining outer radius at the face is
        // r_crest - tip_ch, growing back to the full crest at z = l - tip_ch.
        translate([0, 0, l])
            rotate_extrude(convexity = 8)
                polygon([
                    [r_crest - tip_ch, 0],
                    [r_crest, -tip_ch],
                    [r_crest + 1.0, -tip_ch],
                    [r_crest + 1.0, over],
                    [r_crest - tip_ch, over]
                ]);
    }
}

// ============================================================================
//  VALTEC VTr.198.C.0520 - удлинитель G 3/4" вн. x нар.
//  Model: valtec-vtr-198-c-0520-udlinitel-vn-l32-m34-f34
// ============================================================================

// Overall envelope
V_A          = 32.0;                       // overall length, female face 0
V_BODY_L     = 20.0;                       // cylindrical body length
V_BODY_R     = 16.0;                       // body radius (OD 32)
V_BODY_CH    = 0.5;                        // end chamfer, 45 deg
V_BODY_FACE_R = V_BODY_R - V_BODY_CH;      // 15.5 face radius at both ends

// Female G 3/4" port, Z = 0
V_FEM_D        = valtec_thread_d("3/4");        // 26.441  thread crest
V_FEM_DM       = valtec_thread_minor_d("3/4");  // 24.117  thread root
V_FEM_P        = valtec_thread_pitch("3/4");    // 1.814   pitch
V_FEM_DEPTH    = 13.0;                          // threaded bore depth
V_FEM_MOUTH_CH = 1.5;                           // mouth countersink, 45 deg
V_RELIEF_R     = 13.3;                          // relief bore after thread
V_RELIEF_END_Z = 17.0;                          // end of relief bore

// Internal key socket and round through-bore
V_HEX_AF          = 17.0;                  // hex across flats
V_HEX_CR          = V_HEX_AF / (2 * cos(30)); // 9.81495 across corners
V_SOCKET_R        = 8.75;                  // round socket / scallop radius
V_SOCKET_MOUTH_R  = 10.0;                  // radius at male face mouth
V_CONE_SLOPE      = tan(60);               // 60 deg semi-angle cones
V_SOCKET_BOT_Z    = V_RELIEF_END_Z
                  + (V_RELIEF_R - V_SOCKET_R) / V_CONE_SLOPE; // 19.626944
V_SOCKET_TOP_Z    = V_A
                  - (V_SOCKET_MOUTH_R - V_SOCKET_R) / V_CONE_SLOPE; // 31.278312

// Male G 3/4" port, Z = 20 ... 32
V_MALE_D       = valtec_thread_d("3/4");        // 26.441  thread crest
V_MALE_DM      = valtec_thread_minor_d("3/4");  // 24.117  thread root
V_MALE_P       = valtec_thread_pitch("3/4");    // 1.814   pitch
V_MALE_L       = V_A - V_BODY_L;                // 12.0    threaded length
V_MALE_TIP_CH  = 1.5;                           // mouth chamfer, 45 deg
V_MALE_FACE_R  = V_MALE_D / 2 - V_MALE_TIP_CH;  // 11.7205 face OD radius

// Port snap cross guides (exported as COLLADA line edges by scad_to_skp.py)
GUIDE_RADIUS    = 0.05;            // dummy cylinder radius for the exporter
GUIDE_CROSS_LEN = 18.0;            // arm span inside both port openings

// ----------------------------------------------------------------------------
//  Outer body: Ø32 cylinder, Z = 0 ... 20, 0.5 x 45 deg chamfers both ends.
// ----------------------------------------------------------------------------
module valtec_vtr198_body_outer() {
    rotate_extrude(convexity = 8, $fn = V_SIDES)
        polygon([
            [0, 0],
            [V_BODY_FACE_R, 0],
            [V_BODY_R, V_BODY_CH],
            [V_BODY_R, V_BODY_L - V_BODY_CH],
            [V_BODY_FACE_R, V_BODY_L],
            [0, V_BODY_L]
        ]);
}

// ----------------------------------------------------------------------------
//  Complete VALTEC VTr.198.C.0520 extension, body solid with all cavities.
//  The chrome mesh is wrapped in color_part(); the axis cross guides are
//  separate named color_part() children so the exporter can emit each as a
//  single line edge.
// ----------------------------------------------------------------------------
module valtec_udlinitel_vn_m34_f34_body() {
    overlap    = 0.1;                      // bury the male stub in the body
    r_root     = V_FEM_DM / 2;
    r_bore     = r_root + V_ROOT_CLEAR;
    r_mouth    = r_root + V_FEM_MOUTH_CH;
    r_cs_depth = r_mouth - r_bore;         // 1.48, 45 deg cone to the bore

    color_part("#c7cacc")
        difference() {
            union() {
                // Turned cylindrical body, chamfered at both faces.
                valtec_vtr198_body_outer();

                // Male G 3/4" threaded stub, face at Z = V_A.  The first
                // 0.1 mm is buried in the body so the union has real overlap.
                translate([0, 0, V_BODY_L - overlap])
                    valtec_male_threaded_stub(V_MALE_L + overlap,
                                              V_MALE_D, V_MALE_DM, V_MALE_P,
                                              tip_ch = V_MALE_TIP_CH);
            }

            // ---- Female G 3/4" thread, Z = 0 ... 13 ----------------------
            translate([0, 0, -V_EPS])
                cylinder(h = V_FEM_DEPTH + 0.2 + V_EPS,
                         r = r_bore, $fn = V_SIDES);
            valtec_helical_ribbon(V_FEM_DEPTH, V_FEM_D, V_FEM_DM, V_FEM_P);

            // 45 deg mouth countersink at the female face Z = 0.
            translate([0, 0, -V_EPS])
                cylinder(h = r_cs_depth + V_EPS,
                         r1 = r_mouth + V_EPS, r2 = r_bore,
                         $fn = V_SIDES);

            // ---- Relief bore R13.3, Z = 13 ... 17 ------------------------
            translate([0, 0, V_FEM_DEPTH])
                cylinder(h = V_RELIEF_END_Z - V_FEM_DEPTH,
                         r = V_RELIEF_R, $fn = V_SIDES);

            // ---- Internal key socket, Z = 17 ... 32 ----------------------
            // Lower 60 deg transition: R13.3 at Z = 17 to R8.75 at 19.6269.
            translate([0, 0, V_RELIEF_END_Z])
                cylinder(h = V_SOCKET_BOT_Z - V_RELIEF_END_Z,
                         r1 = V_RELIEF_R, r2 = V_SOCKET_R, $fn = V_SIDES);

            // R8.75 round socket through-bore.  Runs from the relief end to
            // the male face; inside the two transition cones it adds no cut
            // beyond what the cones already remove.
            translate([0, 0, V_RELIEF_END_Z])
                cylinder(h = V_A - V_RELIEF_END_Z,
                         r = V_SOCKET_R, $fn = V_SIDES);

            // AF17 hex prism, flats normal to +/-X and corners on +/-Y.
            // Extended 0.5 below and above the socket so it overlaps the
            // end transitions cleanly without changing the outer envelope.
            translate([0, 0, V_RELIEF_END_Z - 0.5])
                rotate([0, 0, 30])
                    cylinder(h = V_A - V_RELIEF_END_Z + 1.0,
                             r = V_HEX_CR, $fn = 6);

            // Upper 60 deg transition: R8.75 at Z = 31.2783 to R10 at Z = 32.
            // Overshoot 0.2 mm past the face so the mouth is open cleanly.
            translate([0, 0, V_SOCKET_TOP_Z])
                cylinder(h = (V_A - V_SOCKET_TOP_Z) + 0.2,
                         r1 = V_SOCKET_R,
                         r2 = V_SOCKET_MOUTH_R + V_CONE_SLOPE * 0.2,
                         $fn = V_SIDES);
        }
}

// ----------------------------------------------------------------------------
//  Port snap cross guides: in = female face Z = 0, out = male face Z = 32.
// ----------------------------------------------------------------------------
module port_cross_line(name, z, angle) {
    color_part(name)
        translate([0, 0, z])
            rotate([0, 0, angle])
                rotate([0, 90, 0])
                    translate([0, 0, -GUIDE_CROSS_LEN / 2])
                        cylinder(h = GUIDE_CROSS_LEN, r = GUIDE_RADIUS,
                                 $fn = 16);
}

module port_cross_guides() {
    port_cross_line("axis_in_x", 0, 0);
    port_cross_line("axis_in_y", 0, 90);
    port_cross_line("axis_out_x", V_A, 0);
    port_cross_line("axis_out_y", V_A, 90);
}

// ----------------------------------------------------------------------------
//  Assemblies
// ----------------------------------------------------------------------------
module valtec_udlinitel_vn_m34_f34() {
    valtec_udlinitel_vn_m34_f34_body();
    port_cross_guides();
}

module valtec_udlinitel_vn_m34_f34_guides() {
    port_cross_guides();
}
