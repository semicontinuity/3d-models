// ============================================================================
//  STOUT type SFT threaded brass fittings - straight extension, male/male
//  Library
//
//  Product:  STOUT "Удлинитель с наружной резьбой" (extension piece,
//            male x male), type SFT, cast brass CW617N (CuZn40Pb2), PN 16,
//            medium water / glycol mixtures up to 30 %, -30 ... +120 deg C,
//            threads to ISO 228-1 (BSPP, parallel).
//
//  Article modelled here:  SFT-0062-003480, "Удлинитель НН 3/4" x 80"
//            (bare brass; the plated siblings in the passport table are
//            SFT-0061-003480 chrome and SFT-0063-003480 nickel).
//  Model: stout-0062-003480-udlinitel-nn-l80-m34-m34
//
//  Dimensions from the STOUT technical passport "Фитинги резьбовые латунные,
//  тип SFT", section 35 "УДЛИНИТЕЛЬ С НАРУЖНОЙ РЕЗЬБОЙ"
//  (ред. 6, 13.02.2025):
//
//      G    = G 3/4"    thread size, both ends
//      G1   = -         equal ports
//      L    = 80        overall length
//      d    = 19        waterway bore diameter
//      l    = -         thread length (not dimensioned in the passport)
//      H    = -         not applicable (straight)
//      SW   = -         no hex (plain cylindrical tube)
//      mass = 0.136 kg  (catalogue value; not used to drive the geometry)
//
//  The passport sketch shows a plain cylindrical tube with male threads at
//  both ends and no hex or wrench flats.  It dimensions only G, L and the
//  bore d.  The remaining dimensions are taken from the product photographs:
//
//      unthreaded tube OD    26.8   a 3/4" steel tube is 26.8 mm outside;
//                                  the photographs show the smooth barrel
//                                  about flush with, and slightly proud of,
//                                  the thread crest (26.8 > 26.441).
//      threaded length       15     at each end.  Measured on the photograph
//                                  against the 80 mm overall length, the
//                                  threaded sections occupy about 14-15 mm
//                                  per end, leaving a 50 mm smooth barrel.
//      mouth chamfer         1.0    45 deg on the thread crest and the bore.
//
//  Threads are ISO 228-1 G 3/4", right-hand: crest 26.441 mm, root 24.117 mm,
//  pitch 1.814 mm.  Each male end is modelled as a core cylinder at the thread
//  root plus a helical ribbon with a Whitworth section in the radial plane:
//  the rounded crest reaches the ISO 228-1 major diameter and the flanks are
//  at 27.5 deg.  The ribbon is trimmed flush at the shoulder and the face, and
//  the outer corner is cut by a 45 deg mouth chamfer.
//
//  Simplified / omitted:
//    - the ISO 228-1 tolerance bands,
//    - thread runout at the shoulder and the rolled/cut thread texture,
//    - the maker's marks and the short turning marks on the barrel.
//
//  Coordinate system:
//      origin  centre of the extension, on the common port axis
//      +Z      first G 3/4" male port, face at Z = +L / 2
//      -Z      second G 3/4" male port, face at Z = -L / 2
//
//  Units: mm.
// ============================================================================

$fn = 64;
EPS = 0.05;

// ----------------------------------------------------------------------------
//  ISO 228-1 (BSPP) nominal thread diameters, mm
// ----------------------------------------------------------------------------
function stout_thread_d(size) =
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
function stout_thread_minor_d(size) =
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
function stout_thread_pitch(size) =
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
function stout_whitworth_profile(r_crest, r_root, pitch, embed = 0.3,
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
module stout_helical_ribbon(l, d_major, d_minor, pitch,
                            embed = 0.3, arc_n = 8,
                            steps_per_turn = 64, phase = 0) {
    r_root  = d_minor / 2;
    r_crest = d_major / 2;
    depth   = r_crest - r_root;
    r_arc   = min(0.137329 * pitch, 0.35 * depth);
    theta   = 90 - 27.5;
    z_root  = r_arc * sin(theta) +
              (r_crest - r_arc + r_arc * cos(theta) - r_root) * tan(27.5);

    prof  = stout_whitworth_profile(r_crest, r_root, pitch, embed, arc_n);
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
module stout_male_stub(l, d_major, d_minor, pitch,
                       tip_ch = 1.0, ridge_w = 0.55) {
    r_root  = d_minor / 2;
    r_crest = d_major / 2;
    over    = 0.2;
    big     = 1000;

    difference() {
        union() {
            // core at the thread root, extended for a clean trim
            translate([0, 0, -over])
                cylinder(h = l + 2 * over, r = r_root, $fn = 64);

            stout_helical_ribbon(l, d_major, d_minor, pitch);
        }

        // trim the extended ribbon flush with the shoulder and the face
        translate([-big, -big, -big])
            cube([2 * big, 2 * big, big]);
        translate([-big, -big, l])
            cube([2 * big, 2 * big, big]);

        // 45 deg mouth chamfer, cut outside a cone at the face
        translate([0, 0, l])
            rotate_extrude(convexity = 8)
                polygon([[r_crest - tip_ch, 0],
                         [r_crest, -tip_ch],
                         [r_crest + 1.0, -tip_ch],
                         [r_crest + 1.0, over],
                         [r_crest - tip_ch, over]]);
    }
}

// ----------------------------------------------------------------------------
//  Straight extension tube with a male thread at both ends.
//
//      l           overall length
//      thread_l    threaded length at each end
//      od          unthreaded tube outside diameter
//      bore_d      straight waterway bore
//      d_major     thread crest diameter
//      d_minor     thread root diameter
//      pitch       thread pitch
//      tip_ch      mouth chamfer (both the crest and the bore)
// ----------------------------------------------------------------------------
module stout_threaded_tube_mm(l, thread_l, od, bore_d,
                              d_major, d_minor, pitch,
                              tip_ch = 1.0, ridge_w = 0.55) {
    assert(l > 0, "tube length must be positive");
    assert(thread_l > 0 && 2 * thread_l < l,
           "threads must fit on both ends of the tube");
    assert(od > bore_d, "tube outside diameter must exceed the bore");
    assert(d_major > d_minor, "thread major diameter must exceed the minor");
    assert(d_major <= od + EPS,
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
                stout_male_stub(thread_l + overlap, d_major, d_minor, pitch,
                                tip_ch, ridge_w);
            translate([0, 0, -body_l / 2 + overlap]) rotate([180, 0, 0])
                stout_male_stub(thread_l + overlap, d_major, d_minor, pitch,
                                tip_ch, ridge_w);
        }

        // Straight waterway.
        cylinder(h = l + 2 * EPS, r = r_bore, center = true);

        // Bore mouth chamfers.
        translate([0, 0, l / 2 - tip_ch])
            cylinder(h = tip_ch + EPS,
                     r1 = r_bore, r2 = r_bore + tip_ch);
        translate([0, 0, -l / 2])
            cylinder(h = tip_ch + EPS,
                     r1 = r_bore + tip_ch, r2 = r_bore);
    }
}

// ============================================================================
//  STOUT SFT-0062-003480 - Удлинитель НН 3/4" x 80 (латунь без покрытия)
//  Model: stout-0062-003480-udlinitel-nn-l80-m34-m34
// ============================================================================

UD_D        = stout_thread_d("3/4");        // 26.441  thread crest
UD_DM       = stout_thread_minor_d("3/4");  // 24.117  thread root
UD_P        = stout_thread_pitch("3/4");    // 1.814   pitch
UD_L        = 80;                           // overall length
UD_THREAD_L = 15;                           // threaded length per end (photo)
UD_OD       = 26.8;                         // unthreaded barrel OD
UD_BORE     = 19;                           // waterway bore (passport d)
UD_TIP_CH   = 1.0;                          // mouth chamfer
UD_MASS     = 0.136;                        // catalogue mass, kg

module stout_udlinitel_m34_m34() {
    stout_threaded_tube_mm(UD_L, UD_THREAD_L, UD_OD, UD_BORE,
                           UD_D, UD_DM, UD_P,
                           tip_ch = UD_TIP_CH);
}

// ----------------------------------------------------------------------------
//  Standalone preview.  Opening this library directly shows the part; the
//  model file that includes it sets STOUT_UDLINITEL_LIB_PREVIEW = false first
//  so the part is not drawn twice.
// ----------------------------------------------------------------------------
if (is_undef(STOUT_UDLINITEL_LIB_PREVIEW) || STOUT_UDLINITEL_LIB_PREVIEW)
    stout_udlinitel_m34_m34();
