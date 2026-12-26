// ============================================================================
//  Generic stainless steel tube 3/4" with male threads on both ends
//  Library
//
//  Product:  generic straight tube, 3/4" nominal steel pipe size, with an
//            external G 3/4" thread on each end.  Material: stainless steel
//            A2/A4 (AISI 304/316), e.g. EN 10217-7 or GOST 9941 tube.
//
//  Models: tube-l110-m34-m34, tube-l150-m34-m34, tube-l250-m34-m34,
//          tube-l300-m34-m34
//
//  Dimensions:
//      L        = 110, 150, 250, 300    overall length variants
//      thread_l = 16      external thread length at each end (face to shoulder)
//      OD       = 26.8    unthreaded tube outside diameter (3/4" steel pipe)
//      d        = 20      waterway bore (tube inside diameter)
//      wall     = 3.4     unthreaded wall
//      G        = 3/4"    ISO 228-1 (BSPP, parallel) right-hand male thread,
//                          both ends
//
//  The 3/4" outside diameter and the 20 mm bore come from the steel pipe
//  table and the tube sketch in this collection (tubes.png,
//  tubes_12_34.png): a 3/4" steel tube is 26.8 mm outside and 20 mm inside.
//
//  The thread is ISO 228-1 G 3/4", right-hand: crest 26.441 mm, root
//  24.117 mm, pitch 1.814 mm.  Turning the thread leaves the body slightly
//  proud of the thread crest (26.8 > 26.441), as shown in the sketch.  The
//  thread length is measured from the end face to that shoulder.
//
//  The thread is modelled as a core cylinder at the thread root plus a
//  helical ribbon whose Whitworth section in the radial plane has a rounded
//  crest reaching the ISO 228-1 major diameter.  A 45 deg mouth chamfer trims
//  the outer corner; it is deepened just enough to clear the thread root so
//  the end face rim is one clean closed loop for SketchUp import.
//  Simplified / omitted:
//    - the ISO 228-1 tolerance bands,
//    - thread runout at the shoulder and the rolled thread texture.
//
//  Coordinate system:
//      origin  centre of the tube on its axis
//      +Z      first male port, face at Z = +L / 2
//      -Z      second male port, face at Z = -L / 2
//
//  Units: mm.
// ============================================================================

$fn = 64;
TUBE_EPS = 0.05;

// ----------------------------------------------------------------------------
//  ISO 228-1 (BSPP) nominal thread diameters, mm
// ----------------------------------------------------------------------------
function tube_thread_d(size) =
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
function tube_thread_minor_d(size) =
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
function tube_thread_pitch(size) =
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
//  base sunk below the thread root so it embeds in the core solid.  Order is
//  counter-clockwise in (r, z): inner-left base, root-left, rounded crest
//  arc, root-right, inner-right base.
// ----------------------------------------------------------------------------
function tube_whitworth_profile(r_crest, r_root, pitch, embed = 0.3,
                                arc_n = 8) =
    let (depth  = r_crest - r_root,
         r_arc  = min(0.137329 * pitch, 0.35 * depth),
         ang    = 27.5,                         // flank half-angle
         theta  = 90 - ang,                     // arc half-sweep to tangent
         r_c    = r_crest - r_arc,
         z_tan  = r_arc * sin(theta),
         r_tan  = r_c + r_arc * cos(theta),
         z_root = z_tan + (r_tan - r_root) * tan(ang))
    concat(
        [[r_root - embed, -z_root],
         [r_root, -z_root]],
        [for (i = [0 : arc_n])
             let (phi = -theta + 2 * theta * i / arc_n)
             [r_c + r_arc * cos(phi), r_arc * sin(phi)]],
        [[r_root, z_root],
         [r_root - embed, z_root]]
    );

// ----------------------------------------------------------------------------
//  Helical thread ribbon along +Z.  The helix extends one profile half-width
//  past each nominal end so it can be trimmed flush with planar cuts.  The
//  twisted side quads are triangulated, since a twisted helix quad is not
//  planar.
// ----------------------------------------------------------------------------
module tube_helical_ribbon(l, d_major, d_minor, pitch,
                           embed = 0.3, arc_n = 8,
                           steps_per_turn = 64, phase = 0) {
    r_root  = d_minor / 2;
    r_crest = d_major / 2;
    depth   = r_crest - r_root;
    r_arc   = min(0.137329 * pitch, 0.35 * depth);
    theta   = 90 - 27.5;
    z_root  = r_arc * sin(theta) +
              (r_crest - r_arc + r_arc * cos(theta) - r_root) * tan(27.5);

    prof  = tube_whitworth_profile(r_crest, r_root, pitch, embed, arc_n);
    nprof = len(prof);
    span  = l + 2 * z_root;
    turns = span / pitch;
    steps = max(8, ceil(turns * steps_per_turn));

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
                each [[a0, c0, b0], [a0, d0, c0]]
    ];
    // Triangulate the end caps too: a polygonal cap on the radial plane can
    // trip OpenSCAD's non-planar face tolerance even though it is flat.
    first_cap = [for (k = [1 : nprof - 2]) [0, k, k + 1]];
    last_base = steps * nprof;
    last_cap  = [for (k = [1 : nprof - 2])
        [last_base + nprof - 1, last_base + nprof - 1 - k,
         last_base + nprof - 2 - k]];

    polyhedron(points = pts,
               faces = concat(side_faces, first_cap, last_cap),
               convexity = 12);
}

// ----------------------------------------------------------------------------
//  One male threaded stub along +Z from Z = 0 (shoulder) to Z = l (face).
//  The core runs at the thread root diameter, the crest ribbon spirals at the
//  ISO 228-1 pitch, the ends are trimmed flush, and the mouth is chamfered.
//  ridge_w is kept as an unused parameter for compatibility with the old
//  twisted-fin signature.
// ----------------------------------------------------------------------------
module tube_male_stub(l, d_major, d_minor, pitch,
                      tip_ch = 1.0, ridge_w = 0.55) {
    r_root  = d_minor / 2;
    r_crest = d_major / 2;
    over    = 0.2;
    big     = 1000;

    // The chamfer cone must reach past the root polygon at the face.  If it
    // only cuts the thread crests, the shallow thread grooves and the core
    // facets meet the face rim in sub-tolerance slivers that SketchUp merges
    // away, leaving the top/bottom edge loop open.
    r_core_min = r_root * cos(180 / 64);
    ch_out     = max(tip_ch, r_crest - r_core_min + 0.05);

    difference() {
        union() {
            // core at the thread root, extended for a clean trim
            translate([0, 0, -over])
                cylinder(h = l + 2 * over, r = r_root, $fn = 64);

            tube_helical_ribbon(l, d_major, d_minor, pitch);
        }

        // trim the extended ribbon flush with the shoulder and the face
        translate([-big, -big, -big])
            cube([2 * big, 2 * big, big]);
        translate([-big, -big, l])
            cube([2 * big, 2 * big, big]);

        // 45 deg mouth chamfer, cut outside a cone at the face
        translate([0, 0, l])
            rotate_extrude(convexity = 8)
                polygon([[r_crest - ch_out, 0],
                         [r_crest, -ch_out],
                         [r_crest + 1.0, -ch_out],
                         [r_crest + 1.0, over],
                         [r_crest - ch_out, over]]);
    }
}

// ----------------------------------------------------------------------------
//  Straight tube with a male thread at both ends.
//
//      l           overall length
//      thread_l    threaded length at each end
//      od          unthreaded tube outside diameter
//      bore_d      straight waterway bore
//      d_major     thread crest diameter
//      d_minor     thread root diameter
//      pitch       thread pitch
//      tip_ch      bore mouth chamfer (the crest chamfer also deepens to
//                  clear the thread root at the face)
// ----------------------------------------------------------------------------
module threaded_tube_mm(l, thread_l, od, bore_d,
                        d_major, d_minor, pitch,
                        tip_ch = 1.0, ridge_w = 0.55) {
    assert(l > 0, "tube length must be positive");
    assert(thread_l > 0 && 2 * thread_l < l,
           "threads must fit on both ends of the tube");
    assert(od > bore_d, "tube outside diameter must exceed the bore");
    assert(d_major > d_minor, "thread major diameter must exceed the minor");
    assert(d_major <= od + TUBE_EPS,
           "thread crest cannot stand proud of the tube");

    body_l  = l - 2 * thread_l;
    r_body  = od / 2;
    r_bore  = bore_d / 2;
    overlap = 0.25;

    difference() {
        union() {
            // Unthreaded body between the two thread shoulders.
            cylinder(h = body_l, r = r_body, center = true);

            // Threaded stubs, started slightly inside the body so the union
            // has a real overlap instead of a coincident face.
            translate([0, 0, body_l / 2 - overlap])
                tube_male_stub(thread_l + overlap, d_major, d_minor, pitch,
                               tip_ch, ridge_w);
            translate([0, 0, -body_l / 2 + overlap]) rotate([180, 0, 0])
                tube_male_stub(thread_l + overlap, d_major, d_minor, pitch,
                               tip_ch, ridge_w);
        }

        // Straight waterway and both bore mouth chamfers cut by ONE revolved
        // solid.  Separate overlapping bore/cone cutters leave coincident
        // seams and sub-tolerance slivers on the end faces.  The short
        // cylindrical extension past each face keeps the face rim a single
        // clean 64-gon instead of intersecting the slanted cone facets.
        rotate_extrude(convexity = 8)
            polygon([[0, -l / 2 - TUBE_EPS],
                     [r_bore + tip_ch, -l / 2 - TUBE_EPS],
                     [r_bore + tip_ch, -l / 2],
                     [r_bore, -l / 2 + tip_ch],
                     [r_bore, l / 2 - tip_ch],
                     [r_bore + tip_ch, l / 2],
                     [r_bore + tip_ch, l / 2 + TUBE_EPS],
                     [0, l / 2 + TUBE_EPS]]);
    }
}

// ============================================================================
//  Generic 3/4" stainless tube - G 3/4" male x G 3/4" male
// ============================================================================

TUBE_SIZE     = "3/4";    // ISO 228-1 thread size, both ends
TUBE_L        = 250;      // overall length, default preview
TUBE_THREAD_L = 16;       // threaded length at each end
TUBE_OD       = 26.8;     // unthreaded outside diameter (3/4" steel tube)
TUBE_BORE     = 20;       // waterway bore
TUBE_TIP_CH   = 1.0;      // bore mouth chamfer (crest chamfer auto-deepens)

TUBE_D  = tube_thread_d(TUBE_SIZE);          // 26.441  thread crest
TUBE_DM = tube_thread_minor_d(TUBE_SIZE);    // 24.117  thread root
TUBE_P  = tube_thread_pitch(TUBE_SIZE);      // 1.814   pitch

module tube_m34_m34(len = TUBE_L) {
    threaded_tube_mm(len, TUBE_THREAD_L, TUBE_OD, TUBE_BORE,
                     TUBE_D, TUBE_DM, TUBE_P,
                     tip_ch = TUBE_TIP_CH);
}

// ----------------------------------------------------------------------------
//  Standalone preview.  Opening this library directly shows the 250 mm part;
//  the model files that include it set TUBE_LIB_PREVIEW = false first so the
//  part is not drawn twice.
// ----------------------------------------------------------------------------
if (is_undef(TUBE_LIB_PREVIEW) || TUBE_LIB_PREVIEW)
    tube_m34_m34();
