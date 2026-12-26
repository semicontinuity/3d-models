// ============================================================================
//  DMZ threaded brass fittings - reducing female/male 90 deg elbow
//  Library
//
//  Product:  DMZ "Уголок сантехнический 1/2"x3/4"" (sanitary elbow), bare cast
//            brass reducing elbow, 90 deg, female x male:
//                G 1/2" female socket   (vertical leg, -Z)
//                G 3/4" male thread     (horizontal leg, +X)
//
//  Source:   manufacturer "dmz", Russian retail listing
//            "Уголок сантехнический 1/2"x3/4"" and the supplied product
//            photograph.  No DMZ catalogue drawing or dimensional sheet was
//            found for this item.
//
//  Dimensions
//  ----------
//  Thread data are from ISO 228-1 (BSPP, parallel).  Every other dimension was
//  estimated from the product photograph, using the G 3/4" thread crest
//  (26.441 mm) and pitch (1.814 mm) as the scale reference:
//
//      male G 3/4" thread crest diameter       26.441
//      male G 3/4" thread root diameter        24.117
//      male G 3/4" thread pitch                 1.814
//      male threaded length                    15.5  (about 8.5 pitches)
//      L  = axis to male thread face           34.0
//      male thread shoulder, X                 18.5  (L - 15.5)
//      male thread face chamfer                 1.1
//      female G 1/2" socket diameter           20.955
//      female G 1/2" thread root diameter      18.631
//      female G 1/2" thread pitch               1.814
//      female threaded depth                   10.5
//      H  = axis to female socket face         23.0
//      female mouth opening diameter           21.8  (tapered to root)
//      cast body diameter                      24.0
//      socket barrel diameter                  25.2
//      barrel-to-leg step                       0.6  rounded, Z = -10.5 ... -11.1
//      face rim diameter                       27.0
//      face rim length                         2.6
//      rim face chamfer                         0.6
//      rim underside bevel + blend             0.4 + 0.35
//      waterway through the bend               15.5
//      male counterbore at the port            18.6  (from X = 4.0)
//      male waterway-to-counterbore cone       2.0 ... 4.0
//      male bore mouth chamfer                  0.8
//      female socket-to-waterway step cone     2.0  (Z = -12.5 ... -10.5)
//
//  Shape of the body
//  -----------------
//  The photograph shows a slim cast elbow whose knee and lower legs have the
//  same cylindrical diameter, a slightly wider vertical socket barrel, and a
//  short proud rim around the female face.  The male thread crests overhang
//  the cast leg at the shoulder.
//
//      * horizontal male leg: cylinder radius 12.0 along +X to X = 18.5;
//      * vertical female leg: cylinder radius 12.0 along -Z to the barrel;
//      * knee: sphere radius 12.0 at the origin, tangent to both legs;
//      * socket barrel: radius 12.6, joined to the lower leg by a 0.6 rounded
//        shoulder between Z = -10.5 and Z = -11.1;
//      * face rim: radius 13.5, length 2.6, chamfered 0.6 at the face and
//        relieved by a 0.4 underside bevel and 0.35 blend into the barrel.
//
//  Threads
//  -------
//  Both threads are modelled as real helical solids with explicit swept
//  polyhedral ribbons.  The section follows the Whitworth 55 deg form: 27.5 deg
//  flanks and a rounded outer crest of radius 0.137329 * pitch.  The male
//  thread is a ridge on a core at the root diameter; the female thread is a
//  helical groove cut from a bore at the root diameter.  A 0.1 mm conical
//  runout relief joins the inner end of the female groove to the step cone.
//
//  Simplified / omitted: the raised cast size markings ("1/2"", "3/4"") are
//  intentionally omitted, as are casting texture and exact casting draft.  The
//  part is bare cast brass; no plating is modelled.
//
//  Coordinate system:
//      origin  intersection of the two port axes (the "corner")
//      +X      male G 3/4" port axis, face at X = +34.0, port points +X
//      -Z      female G 1/2" port axis, face at Z = -23.0, port points -Z
//      +Y      across the bend, the fitting is symmetric about Y = 0
//
//  Units: mm.
// ============================================================================

$fn = 96;
EPS = 0.05;
DMZ_SIDES = 96;
DMZ_BIG = 1000;

// ----------------------------------------------------------------------------
//  ISO 228-1 (BSPP) nominal thread diameters, mm
// ----------------------------------------------------------------------------
function dmz_thread_d(size) =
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
function dmz_thread_minor_d(size) =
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
function dmz_thread_pitch(size) =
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
//  already-cut socket bore.  Order is counter-clockwise in (r, z):
//  inner-left base, root-left, rounded outer arc, root-right, inner-right base.
// ----------------------------------------------------------------------------
function dmz_whitworth_profile(r_crest, r_root, pitch, embed = 0.3, arc_n = 6) =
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
//  Helical Whitworth ribbon along +Z, extending beyond its nominal span at
//  both ends so that it can be trimmed to the exact thread length with planar
//  end faces.  The helix centreline runs from z = -z_root to z = l + z_root;
//  with the section's own +/-z_root offsets this covers [0, l] completely.
// ----------------------------------------------------------------------------
module dmz_helical_ribbon(l, d_major, d_minor, pitch,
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

    prof    = dmz_whitworth_profile(r_crest, r_root, pitch, embed, arc_n);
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

    // Side quads triangulated (twisted quads are not planar) and wound
    // outwards.  The radial end caps are planar.
    side_faces = [for (j = [0 : steps - 1])
        for (k = [0 : nprof - 1])
            let (a0 = j * nprof + k,
                 b0 = j * nprof + (k + 1) % nprof,
                 c0 = (j + 1) * nprof + (k + 1) % nprof,
                 d0 = (j + 1) * nprof + k)
                each [[a0, c0, b0], [a0, d0, c0]]
    ];
    start_cap = [for (k = [0 : nprof - 1]) k];
    end_cap   = [for (k = [0 : nprof - 1]) steps * nprof + (nprof - 1 - k)];

    polyhedron(points = pts,
               faces = concat(side_faces, [start_cap, end_cap]),
               convexity = 12);
}

// ----------------------------------------------------------------------------
//  Male threaded stub, built along +Z from z = 0 (shoulder) to z = l (face).
//  Core at the root diameter plus a helical ridge, trimmed flush at both ends,
//  then 45 deg chamfered at the face.
// ----------------------------------------------------------------------------
module dmz_male_threaded_stub(l, d_major, d_minor, pitch, tip_ch = 1.1,
                              arc_n = 6, steps_per_turn = 72, phase = 0) {
    r_root  = d_minor / 2;
    r_crest = d_major / 2;
    over    = 0.2;

    difference() {
        union() {
            // Core, extended past both ends so the trim cuts it cleanly.
            translate([0, 0, -over])
                cylinder(h = l + 2 * over, r = r_root, $fn = DMZ_SIDES);
            dmz_helical_ribbon(l, d_major, d_minor, pitch,
                               arc_n = arc_n,
                               steps_per_turn = steps_per_turn,
                               phase = phase);
        }

        // Trim the extended ribbon flush with the shoulder and the face.
        translate([-DMZ_BIG, -DMZ_BIG, -DMZ_BIG])
            cube([2 * DMZ_BIG, 2 * DMZ_BIG, DMZ_BIG]);
        translate([-DMZ_BIG, -DMZ_BIG, l])
            cube([2 * DMZ_BIG, 2 * DMZ_BIG, DMZ_BIG]);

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

// ----------------------------------------------------------------------------
//  Female helical thread groove cutter along +Z.  It overhangs the mouth
//  (negative z) so the groove is cut cleanly through the face, and is trimmed
//  at z = l where the step cone takes over.  The inner base is sunk 0.3 mm
//  inside the already-cut minor-diameter bore.
// ----------------------------------------------------------------------------
module dmz_female_thread_groove(l, d_major, d_minor, pitch,
                                arc_n = 6, steps_per_turn = 72, phase = 0) {
    difference() {
        dmz_helical_ribbon(l, d_major, d_minor, pitch,
                           arc_n = arc_n,
                           steps_per_turn = steps_per_turn,
                           phase = phase);
        translate([-DMZ_BIG, -DMZ_BIG, l])
            cube([2 * DMZ_BIG, 2 * DMZ_BIG, DMZ_BIG]);
    }
}

// ============================================================================
//  DMZ "Уголок сантехнический 1/2"x3/4"" - reducing elbow
//  Model: dmz_elbow_m34_f12
// ============================================================================

// Product envelope
DMZ_L          = 34.0;                     // axis to male thread face
DMZ_H          = 23.0;                     // axis to female socket face

// Male G 3/4" port, +X
DMZ_D_MALE     = dmz_thread_d("3/4");       // 26.441  thread crest
DMZ_DM_MALE    = dmz_thread_minor_d("3/4"); // 24.117  thread root
DMZ_P_MALE     = dmz_thread_pitch("3/4");   // 1.814   pitch
DMZ_THREAD_L_M = 15.5;                      // threaded length
DMZ_TIP_CH_M   = 1.1;                       // face chamfer
DMZ_SHOULDER_M = DMZ_L - DMZ_THREAD_L_M;    // 18.5    thread shoulder, X

// Female G 1/2" port, -Z
DMZ_D_FEMALE   = dmz_thread_d("1/2");        // 20.955  socket diameter
DMZ_DM_FEMALE  = dmz_thread_minor_d("1/2");  // 18.631  thread root
DMZ_P_FEMALE   = dmz_thread_pitch("1/2");    // 1.814   pitch
DMZ_THREAD_D_F = 10.5;                       // threaded depth
DMZ_F_STEP_L   = 2.0;                        // step cone length
DMZ_F_STEP_Z   = -DMZ_H + DMZ_THREAD_D_F;    // -12.5  thread end
DMZ_F_WATERWAY_Z = DMZ_F_STEP_Z + DMZ_F_STEP_L; // -10.5  cone ends
DMZ_F_RELIEF   = 0.1;                        // conical runout relief
DMZ_F_MOUTH_R  = 10.9;                       // mouth opening radius
DMZ_F_MOUTH_L  = DMZ_F_MOUTH_R - DMZ_DM_FEMALE / 2; // 1.5845  45 deg taper

// Cast body and female socket
DMZ_BODY_R         = 12.0;                 // body / knee / male leg radius
DMZ_SOCKET_R       = 12.6;                 // socket barrel radius
DMZ_BARREL_STEP_Z  = -10.5;                // lower leg meets the step
DMZ_BARREL_STEP_R  = 0.6;                  // rounded step radius
DMZ_RIM_R          = 13.5;                 // face rim radius
DMZ_RIM_L          = 2.6;                  // face rim length
DMZ_RIM_CH         = 0.6;                  // rim face chamfer
DMZ_RIM_BACK_BEVEL = 0.4;                  // rim underside bevel
DMZ_RIM_BACK_BLEND = 0.35;                 // blend from rim to barrel

// Waterways
DMZ_PASS_D        = 15.5;                  // waterway diameter
DMZ_PASS_R        = DMZ_PASS_D / 2;
DMZ_M_BORE_D      = 18.6;                  // male counterbore diameter
DMZ_M_BORE_R      = DMZ_M_BORE_D / 2;
DMZ_M_CONE_X0     = 2.0;                   // waterway-to-counterbore cone start
DMZ_M_CONE_X1     = 4.0;                   // counterbore start
DMZ_M_MOUTH_CH    = 0.8;                   // male bore face chamfer

// ----------------------------------------------------------------------------
//  Cast body: two legs, spherical knee, socket barrel and face rim.
// ----------------------------------------------------------------------------
module dmz_socket_barrel() {
    arc_cz = DMZ_BARREL_STEP_Z - DMZ_BARREL_STEP_R;
    step_arc = [for (i = [0 : 8])
        let (a = 90 * i / 8)
        [DMZ_BODY_R + DMZ_BARREL_STEP_R * cos(a),
         arc_cz + DMZ_BARREL_STEP_R * sin(a)]];

    profile = concat(
        [[0, -DMZ_H],
         [DMZ_RIM_R - DMZ_RIM_CH, -DMZ_H],
         [DMZ_RIM_R, -DMZ_H + DMZ_RIM_CH],
         [DMZ_RIM_R, -DMZ_H + DMZ_RIM_L],
         [DMZ_RIM_R - DMZ_RIM_BACK_BEVEL,
          -DMZ_H + DMZ_RIM_L + DMZ_RIM_BACK_BEVEL],
         [DMZ_SOCKET_R,
          -DMZ_H + DMZ_RIM_L + DMZ_RIM_BACK_BEVEL + DMZ_RIM_BACK_BLEND]],
        step_arc,
        [[0, DMZ_BARREL_STEP_Z]]
    );

    rotate_extrude(convexity = 8)
        polygon(profile);
}

module dmz_cast_body() {
    union() {
        // Horizontal male leg, +X.  It runs 0.15 mm into the threaded core
        // (same radius as the leg, smaller than the core) for a solid union.
        rotate([0, 90, 0])
            cylinder(h = DMZ_SHOULDER_M + 0.15, r = DMZ_BODY_R,
                     $fn = DMZ_SIDES);

        // Spherical cast knee at the corner.
        sphere(r = DMZ_BODY_R, $fn = DMZ_SIDES);

        // Vertical female leg, from the knee down into the socket barrel.
        translate([0, 0, DMZ_BARREL_STEP_Z - DMZ_BARREL_STEP_R])
            cylinder(h = -(DMZ_BARREL_STEP_Z - DMZ_BARREL_STEP_R),
                     r = DMZ_BODY_R, $fn = DMZ_SIDES);

        // Socket barrel, rounded step and face rim.
        dmz_socket_barrel();
    }
}

// ----------------------------------------------------------------------------
//  Male port cut: corner sphere, waterway, cone, counterbore and bore mouth
//  chamfer, all in one body of revolution along +X.
// ----------------------------------------------------------------------------
module dmz_male_bore_cut() {
    profile = [
        [0, 0],
        [DMZ_PASS_R, 0],
        [DMZ_PASS_R, DMZ_M_CONE_X0],
        [DMZ_M_BORE_R, DMZ_M_CONE_X1],
        [DMZ_M_BORE_R, DMZ_L - DMZ_M_MOUTH_CH],
        [DMZ_M_BORE_R + DMZ_M_MOUTH_CH, DMZ_L],
        [DMZ_M_BORE_R + DMZ_M_MOUTH_CH, DMZ_L + 0.5],
        [0, DMZ_L + 0.5]
    ];

    rotate([0, 90, 0])
        rotate_extrude(convexity = 8)
            polygon(profile);
}

// ----------------------------------------------------------------------------
//  Female port cut: corner sphere, waterway, step cone, minor-diameter bore
//  and tapered mouth opening in one body of revolution along Z.  The cone
//  begins DMZ_F_RELIEF before the nominal thread end so the helical groove
//  cutter ends inside the relief instead of on a coincident face.
// ----------------------------------------------------------------------------
module dmz_female_bore_cut() {
    r_minor  = DMZ_DM_FEMALE / 2;
    r_major  = DMZ_D_FEMALE / 2;
    slope    = (r_major - DMZ_PASS_R) / DMZ_F_STEP_L;
    cone_z0  = DMZ_F_STEP_Z - DMZ_F_RELIEF;
    cone_r0  = r_major + DMZ_F_RELIEF * slope;

    profile = [
        [0, -DMZ_H - 0.5],
        [DMZ_F_MOUTH_R + 0.5, -DMZ_H - 0.5],
        [DMZ_F_MOUTH_R, -DMZ_H],
        [r_minor, -DMZ_H + DMZ_F_MOUTH_L],
        [r_minor, cone_z0],
        [cone_r0, cone_z0],
        [DMZ_PASS_R, DMZ_F_WATERWAY_Z],
        [DMZ_PASS_R, 0],
        [0, 0]
    ];

    rotate_extrude(convexity = 8)
        polygon(profile);
}

// ----------------------------------------------------------------------------
//  Complete DMZ reducing elbow, G 3/4" male x G 1/2" female.
// ----------------------------------------------------------------------------
module dmz_elbow_m34_f12() {
    difference() {
        union() {
            dmz_cast_body();

            // Male thread stub, +X from the shoulder to the face.
            translate([DMZ_SHOULDER_M, 0, 0])
                rotate([0, 90, 0])
                    dmz_male_threaded_stub(DMZ_THREAD_L_M,
                                           DMZ_D_MALE, DMZ_DM_MALE,
                                           DMZ_P_MALE, DMZ_TIP_CH_M);
        }

        // Rounded waterway corner and male port bore.
        sphere(r = DMZ_PASS_R, $fn = DMZ_SIDES);
        dmz_male_bore_cut();

        // Female socket bore, step cone, waterway and mouth taper.
        dmz_female_bore_cut();

        // Female helical thread groove, from the face inward.
        translate([0, 0, -DMZ_H])
            dmz_female_thread_groove(DMZ_THREAD_D_F,
                                     DMZ_D_FEMALE, DMZ_DM_FEMALE,
                                     DMZ_P_FEMALE);
    }
}
