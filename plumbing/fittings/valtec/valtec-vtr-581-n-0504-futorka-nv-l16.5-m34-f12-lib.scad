// ============================================================================
//  VALTEC VTr.581.N.0504 - threaded reducing bushing (футорка) N-V
//  Library
//
//  Product:  VALTEC VTr.581.N.0504, "Фитинг резьбовой – футорка",
//            3/4" x 1/2", male x female (наружная/внутренняя),
//            nickel-plated CW617N brass, threads to ISO 228-1 / GOST 6357
//            (BSPP, parallel), compatible with external taper per GOST 6211.
//
//  Model: valtec-vtr-581-n-0504-futorka-nv-l16.5-m34-f12
//
//  Dimensions from the VALTEC dimensional drawing VTr.581.N
//  (VTr.581.N.pdf) and the manufacturer's STEP model VTr.581.N.0504.stp:
//
//      G1 (female, hex face)    G 1/2"   internal through thread
//      G2 (male, barrel)        G 3/4"   external thread
//      A  overall length        16.5
//      S  hex across flats      27
//      across corners           30.5     (rounded corners, arc R 15.25)
//      hex head length          5.0      (from the STEP model)
//      face ring diameter       27       (hex flats' inscribed circle)
//      corner bevel length      1.0104   (60 deg cone from the face ring)
//      male thread length       11.5     (from Z = 5.0 to Z = 16.5)
//      male mouth chamfer       1.4 x 45 deg (face OD 23.641)
//      female mouth countersinks 1.5 x 45 deg nominal at both faces
//      catalogue mass           0.026 kg (26 g, passport table)
//
//  The passport table VTr-1025 lists A = 15 mm, while both the dimensional
//  drawing VTr.581.N and the STEP model give 16.5 mm; the model follows the
//  drawing and STEP.  Retail listings quote 30 x 30 x 17 mm (transport /
//  package size), not the fitting envelope: the part itself is 30.5 mm
//  across corners and 16.5 mm long.
//
//  Shape
//  -----
//  Hex head (Z = 0 ... 5.0): the female face at Z = 0 is a circular ring of
//  diameter 27 mm.  The six corners flare at 60 deg from that ring (over
//  1.0104 mm) to the full hexagon, 27 mm across flats and 30.5 mm across
//  corners.  The corners are trimmed to a circular arc of radius 15.25 mm,
//  leaving 27 mm flats.  The flats and the corner arcs then run straight to
//  the shoulder at Z = 5.0.
//
//  Male barrel (Z = 5.0 ... 16.5): G 3/4" external thread on a core at the
//  ISO 228-1 minor diameter, ending in a 1.4 mm x 45 deg mouth chamfer.
//
//  Female bore: G 1/2" internal thread cut straight through the fitting,
//  with a 1.5 mm x 45 deg countersink at each face; the face openings
//  (radius 10.8155 mm) are slightly larger than the G 1/2" thread crest
//  (radius 10.4775 mm) and clear the thread at both mouths, as in the STEP
//  model.
//
//  Threads
//  -------
//  Both threads are right-hand ISO 228-1 (BSPP, parallel) threads at pitch
//  1.814 mm: G 3/4" crest 26.441 / root 24.117; G 1/2" crest 20.955 / root
//  18.631.  Each is a swept helical ribbon with the Whitworth 55 deg form
//  and a rounded crest (radius 0.137329 * pitch): a ridge on a root-diameter
//  core for the male thread, and a helical groove cut from a root-diameter
//  bore for the female thread.  The helical quads and the two end-cap fans
//  are triangulated so every face is planar for CGAL.
//
//  The core (male) and the base bore (female) are enlarged by 0.02 mm over
//  the nominal ISO root radius (V_ROOT_CLEAR).  With the exact root radius
//  the ribbon's root edges are tangent to the core/bore cylinder along a
//  helix, which makes the CGAL union/difference degenerate; the 0.02 mm
//  root clearance lets the flanks cross the core/bore transversely.  The
//  thread crests stay at their nominal diameters and the effective thread
//  depth is 0.02 mm less than nominal (within plating tolerance).
//
//  Simplified / omitted: thread runout at the shoulder, tolerance bands,
//  the stamped "VALTEC" mark on the hex flats, casting and turning texture,
//  and nickel plating thickness.
//
//  Coordinate system:
//      origin  centre of the female G 1/2" face
//      +Z      along the port axis toward the male G 3/4" thread face
//      female G 1/2" face at Z = 0
//      male G 3/4" face at Z = A = 16.5
//      hex flats normal to +/-X, corners on +/-Y (as in the drawing)
//
//  Units: mm.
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
//  VALTEC VTr.581.N.0504 - футорка 3/4" x 1/2" наружная/внутренняя
//  Model: valtec-vtr-581-n-0504-futorka-nv-l16.5-m34-f12
// ============================================================================

// Overall envelope
V_A          = 16.5;                       // overall length, female face 0
V_AF         = 27.0;                       // hex across flats
V_AC         = 30.5;                       // hex across corners (arc R 15.25)
V_HEAD_L     = 5.0;                        // hex head length (from STEP)
V_FACE_BEVEL = (V_AC - V_AF) / 2 * tan(30); // 1.01036  corner flare length
V_MASS       = 0.026;                      // catalogue mass, kg (26 g)

// Male G 3/4" port, +Z barrel
V_MALE_D       = valtec_thread_d("3/4");        // 26.441  thread crest
V_MALE_DM      = valtec_thread_minor_d("3/4");  // 24.117  thread root
V_MALE_P       = valtec_thread_pitch("3/4");    // 1.814   pitch
V_MALE_L       = V_A - V_HEAD_L;                // 11.5    threaded length
V_MALE_TIP_CH  = 1.4;                           // mouth chamfer, 45 deg

// Female G 1/2" port, through bore from Z = 0 to Z = V_A
V_FEM_D        = valtec_thread_d("1/2");        // 20.955  thread crest
V_FEM_DM       = valtec_thread_minor_d("1/2");  // 18.631  thread root
V_FEM_P        = valtec_thread_pitch("1/2");    // 1.814   pitch
V_FEM_MOUTH_CH = 1.5;                           // mouth countersink, 45 deg

// ----------------------------------------------------------------------------
//  Hex head, built along +Z from the female face at Z = 0 to Z = V_HEAD_L.
//  The round-to-hex solid is the intersection of:
//    - a regular hex prism, AF = 27, corners on +/-Y;
//    - a body of revolution: radius 13.5 at Z = 0, flaring at 60 deg to
//      radius 15.25 at Z = V_FACE_BEVEL, then cylindrical to Z = V_HEAD_L.
//  Near Z = 0 the hex prism contains the circular section, so the face is a
//  circle of diameter 27.  Above the corner flare the revolution's radius
//  15.25 trims the hex corners to arcs and leaves 27 mm flats.
// ----------------------------------------------------------------------------
module valtec_hex_head() {
    r_flat   = V_AF / 2;
    r_corner = V_AC / 2;
    r_hex    = V_AF / (2 * cos(30));

    intersection() {
        rotate([0, 0, 30])
            cylinder(h = V_HEAD_L, r = r_hex, $fn = 6);

        rotate_extrude(convexity = 8, $fn = V_SIDES)
            polygon([
                [0, 0],
                [r_flat, 0],
                [r_corner, V_FACE_BEVEL],
                [r_corner, V_HEAD_L],
                [0, V_HEAD_L]
            ]);
    }
}

// ----------------------------------------------------------------------------
//  Complete VALTEC VTr.581.N.0504 bushing, G 3/4" male x G 1/2" female.
// ----------------------------------------------------------------------------
module valtec_futorka_nv_m34_f12() {
    overlap    = 0.1;                      // bury the stub in the hex head
    r_root     = V_FEM_DM / 2;
    r_bore     = r_root + V_ROOT_CLEAR;
    r_mouth    = r_root + V_FEM_MOUTH_CH;
    r_cs_depth = r_mouth - r_bore;         // 1.48, 45 deg cone to the bore

    difference() {
        union() {
            // Hex head, female face at Z = 0.
            valtec_hex_head();

            // Male G 3/4" threaded barrel.  Its nominal shoulder is at
            // Z = V_HEAD_L; the first 0.1 mm is buried in the head so the
            // union has a real overlap, and its face lands at Z = V_A.
            translate([0, 0, V_HEAD_L - overlap])
                valtec_male_threaded_stub(V_MALE_L + overlap,
                                          V_MALE_D, V_MALE_DM, V_MALE_P,
                                          tip_ch = V_MALE_TIP_CH);
        }

        // ---- G 1/2" female thread, straight through ------------------------
        translate([0, 0, -V_EPS])
            cylinder(h = V_A + 2 * V_EPS, r = r_bore, $fn = V_SIDES);

        valtec_helical_ribbon(V_A, V_FEM_D, V_FEM_DM, V_FEM_P);

        // ---- 45 deg mouth countersinks, one at each face -------------------
        // The cones overshoot the faces by V_EPS; their radii are widened by
        // V_EPS so the radius at Z = 0 and Z = V_A is exactly r_mouth.
        translate([0, 0, -V_EPS])
            cylinder(h = r_cs_depth + V_EPS,
                     r1 = r_mouth + V_EPS, r2 = r_bore, $fn = V_SIDES);
        translate([0, 0, V_A - r_cs_depth])
            cylinder(h = r_cs_depth + V_EPS,
                     r1 = r_bore, r2 = r_mouth + V_EPS, $fn = V_SIDES);
    }
}
