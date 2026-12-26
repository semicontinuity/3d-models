// ============================================================================
//  CTM (СТМ) threaded brass fittings - reducing female/male 90 deg elbow
//  Library
//
//  Product:  CTM "Уголок переходной" (reducing elbow), female x male,
//            nickel-plated hot-forged brass CW617N, PN 16, medium water /
//            glycol mixtures, threads to ISO 228-1 (BSPP, parallel).
//
//  Designation modelled here:
//      CTM 1/2F-3/4M        (1/2" female x 3/4" male)
//      article CRL34M12      ("3/4" x 1/2", ш/г" - male x female)
//
//  The body carries the cast marking "1/2X3/4", female size first and male
//  size second, the same order as the 1/2F-3/4M designation.
//
//  Dimensions
//  ----------
//  Thread data are from ISO 228-1.  The CTM catalogue gives the overall length
//  as 48.5 mm; the remaining dimensions were measured from the product
//  photograph, using the thread crest as the scale reference:
//
//      male G 3/4" thread crest diameter       26.441
//      male G 3/4" thread root diameter        24.117
//      male G 3/4" thread pitch                 1.814
//      male threaded length                    14.0
//      L  = axis to male thread face           35.5  (L + collar radius =
//                                                     48.5 overall length)
//      female G 1/2" socket diameter           20.955
//      female threaded depth                   10.0
//      H  = axis to female socket face         30.0
//      body diameter                           24.0  (narrower than the
//                                                     thread crest, as in the
//                                                     photograph)
//      female leg diameter                     24.0  (plain cylinder)
//      female collar diameter                  26.0
//      collar length                            3.0
//      collar face chamfer                      0.6
//      concave fillet at the collar base        0.8
//      waterway through the bend               16.0
//      male counterbore at the port            18.5
//      mass (catalogue, nickel-plated)          0.093 kg
//
//  Shape of the body
//  -----------------
//  The photographs show a slim cast body whose cast surface sits *inside* the
//  male thread crest: the thread visibly overhangs the body at its shoulder.
//  The female leg is a plain cylinder, not a cone, and ends in a short,
//  distinctly cylindrical face collar that stands slightly proud of the leg.
//
//      * male leg: cylinder of radius 12.0 along +X;
//      * female leg: cylinder of radius 12.0 along -Z;
//      * knee: sphere of radius 12.0 at the corner, tangent to both legs, so
//        the outside reads as one cast surface.
//
//  The male port has a plain flat shoulder; the thread rises straight from it.
//  Only the female face has a collar, as in the reference photographs.
//
//  The male thread is modelled as a helical ridge on a core at the thread root
//  diameter, with a flat crest, 55 deg flanks and a 45 deg mouth chamfer.  A
//  short conical shoulder runout carries the last crest into the casting.  The
//  female thread is represented by a plain cylindrical socket at the major
//  diameter, with a step down to the waterway; this follows the convention of
//  the other female fitting libraries in this collection.
//
//  Simplified / omitted: the female thread helix, casting texture, the raised
//  "1/2X3/4" marking and the nickel plating thickness.
//
//  Coordinate system:
//      origin  intersection of the two port axes (the "corner")
//      +X      male G 3/4" port axis, face at X = +35.5, port points +X
//      -Z      female G 1/2" port axis, face at Z = -30, port points -Z
//      +Y      across the bend, the fitting is symmetric about Y = 0
//
//  Units: mm.
// ============================================================================

$fn = 64;
EPS = 0.05;

// ----------------------------------------------------------------------------
//  ISO 228-1 (BSPP) nominal thread diameters, mm
// ----------------------------------------------------------------------------
function ctm_thread_d(size) =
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
function ctm_thread_minor_d(size) =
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
function ctm_thread_pitch(size) =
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
//  One male threaded stub along +Z from Z = 0 (shoulder) to Z = l (face).
//  The core runs at the thread root diameter; the crest ridge has a flat crest
//  and 55 deg flanks (ISO 228-1 form) and spirals at the nominal pitch.  A
//  45 deg mouth chamfer cuts the first turn down to the root.
// ----------------------------------------------------------------------------
module ctm_male_stub(l, d_major, d_minor, pitch,
                     tip_ch = 1.0, crest_flat = 0.30) {
    r_root  = d_minor / 2;
    r_crest = d_major / 2;
    turns   = l / pitch;
    depth   = r_crest - r_root;
    half_w  = crest_flat / 2 + depth * tan(27.5);   // 55 deg included angle

    difference() {
        union() {
            // core at the thread root
            cylinder(h = l, r = r_root);

            // helical crest ridge, flat crest, 55 deg flanks
            linear_extrude(height = l,
                           twist = 360 * turns,
                           slices = max(48, ceil(turns * 48)),
                           convexity = 8)
                polygon([[r_root - 0.2, -half_w],
                         [r_crest, -crest_flat / 2],
                         [r_crest,  crest_flat / 2],
                         [r_root - 0.2,  half_w]]);
        }

        // 45 deg mouth chamfer, cut outside a cone at the face
        translate([0, 0, l])
            rotate_extrude(convexity = 4)
                polygon([[r_crest - tip_ch, 0],
                         [r_crest + EPS, 0],
                         [r_crest + EPS, -tip_ch]]);
    }
}

// ----------------------------------------------------------------------------
//  Cast body: two plain cylindrical legs and a spherical knee at the corner.
//
//      r_male          male leg / knee radius (kept below the thread crest)
//      r_female        female leg radius
//      shoulder_male   length of the male leg (corner to thread shoulder)
//      shoulder_female length of the female leg (corner to collar base)
//
//  Both legs are straight cylinders; the female leg is deliberately not
//  tapered.  The sphere is tangent to both cylinders, so the outer surface is
//  continuous without a seam.
// ----------------------------------------------------------------------------
module ctm_body(r_male, r_female, shoulder_male, shoulder_female,
                sides = 96) {
    union() {
        // Horizontal male leg, +X.
        rotate([0, 90, 0])
            cylinder(h = shoulder_male + EPS, r = r_male, $fn = sides);

        // Vertical female leg, -Z, plain cylinder.
        translate([0, 0, -shoulder_female])
            cylinder(h = shoulder_female + EPS, r = r_female, $fn = sides);

        // Spherical cast knee at the corner.
        sphere(r = r_male, $fn = sides);
    }
}

// ----------------------------------------------------------------------------
//  Short cast collar, built along +Z from its base (Z = 0) to its face (Z = l):
//  a concave fillet from the body radius up to the rim, a cylindrical rim and a
//  face chamfer.  Used for the female face only; male ports have no collar.
// ----------------------------------------------------------------------------
module ctm_collar(l, rim_d, body_r, rim_ch = 0.8, fillet_r = 1.0, n = 12) {
    rr = rim_d / 2;
    f  = min(fillet_r, rr - body_r);

    profile = concat(
        [for (i = [0 : n])
             let (a = 180 - 90 * i / n)
             [body_r + f + f * cos(a), f * sin(a)]],
        [[rr, l - rim_ch]],
        [[rr - rim_ch, l]]
    );

    rotate_extrude(convexity = 4)
        polygon(concat([[0, 0]], profile, [[0, l]]));
}

// ----------------------------------------------------------------------------
//  Reducing female/male 90 deg elbow.
//
//      d_male, d_minor_male, pitch_male, thread_l, l_male
//                              male port: thread crest / root / pitch, threaded
//                              length and face distance from the origin
//      d_female, depth_female, h_female
//                              female port: socket diameter, threaded depth and
//                              face distance from the origin
//
//      body_r_male             male leg / knee radius
//      body_r_female           female leg radius
//      collar_d, collar_l      female collar diameter and length
//      collar_ch               female collar face chamfer
//      collar_fillet           concave fillet at the collar base
//      passage_d               waterway through the bend
//      male_bore_d             counterbore in the male port
//      male_bore_start         X where the male counterbore begins
//      step_male               cone length from waterway to male counterbore
//      step_female             cone length from female socket to waterway
//      mouth_ch                female thread entry chamfer
//      tip_ch                  male thread mouth chamfer
//      male_bore_ch            internal chamfer at the male bore face
//      thread_runout           conical shoulder runout under the thread base
//      sides                   cross-section sampling of the body
// ----------------------------------------------------------------------------
module ctm_elbow_fm(d_male, d_minor_male, pitch_male, thread_l, l_male,
                    d_female, depth_female, h_female,
                    body_r_male = 12.0, body_r_female = 12.0,
                    collar_d = 26.0, collar_l = 3.0,
                    collar_ch = 0.6, collar_fillet = 0.8,
                    passage_d = 16.0, male_bore_d = 18.5,
                    male_bore_start = 4.0,
                    step_male = 2.0, step_female = 2.0,
                    mouth_ch = 1.0, tip_ch = 1.0, male_bore_ch = 0.8,
                    thread_runout = 1.2,
                    sides = 96) {

    shoulder_male   = l_male - thread_l;
    shoulder_female = h_female - collar_l;
    rp              = passage_d / 2;
    collar_overlap  = 0.5;      // bury the collar base in the casting

    difference() {
        union() {
            // Cast body.
            ctm_body(body_r_male, body_r_female,
                     shoulder_male, shoulder_female, sides = sides);

            // Conical shoulder runout at the base of the male thread.  It grows
            // from the narrow cast body almost to the crest diameter, so the
            // first crest emerges from a small cast boss instead of ending in
            // a bare helical fin at the shoulder.
            translate([shoulder_male - thread_runout, 0, 0])
                rotate([0, 90, 0])
                cylinder(h = thread_runout + EPS,
                         r1 = body_r_male, r2 = d_male / 2 - 0.6,
                         $fn = sides);

            // Male thread, rising from the shoulder.  The stub starts just
            // inside the runout boss (0.05 mm) so the union is solid, while the
            // first crest is not sliced into slivers by the boss surface.
            translate([shoulder_male - 0.05, 0, 0]) rotate([0, 90, 0])
                ctm_male_stub(thread_l + 0.05, d_male, d_minor_male,
                              pitch_male, tip_ch);

            // Female face collar, -Z.  The base is pushed 0.5 mm into the cast
            // female leg so the union has a solid overlap, not a coincident
            // face; the visible collar length is still collar_l.
            translate([0, 0, -(shoulder_female - collar_overlap)])
                rotate([180, 0, 0])
                ctm_collar(collar_l + collar_overlap, collar_d,
                           body_r_female, collar_ch, collar_fillet);
        }

        // --- waterway -----------------------------------------------------
        // Rounded inner corner.
        sphere(r = rp, $fn = sides);

        // Male port: counterbore from the face to the step.
        translate([male_bore_start, 0, 0]) rotate([0, 90, 0])
            cylinder(h = l_male - male_bore_start + EPS,
                     r = male_bore_d / 2, $fn = sides);

        // Conical step from the waterway up to the male counterbore.
        translate([male_bore_start - step_male, 0, 0])
            rotate([0, 90, 0])
            cylinder(h = step_male + EPS,
                     r1 = rp, r2 = male_bore_d / 2, $fn = sides);

        // Internal chamfer at the male mouth.
        translate([l_male - male_bore_ch, 0, 0]) rotate([0, 90, 0])
            cylinder(h = male_bore_ch + EPS,
                     r1 = male_bore_d / 2,
                     r2 = male_bore_d / 2 + male_bore_ch, $fn = sides);

        // Female port: waterway from the corner to the socket step.
        translate([0, 0, -(h_female - depth_female - step_female)])
            cylinder(h = h_female - depth_female - step_female + EPS,
                     r = rp, $fn = sides);

        // Conical step from the female socket down to the waterway.
        translate([0, 0, -(h_female - depth_female)])
            cylinder(h = step_female + EPS,
                     r1 = d_female / 2, r2 = rp, $fn = sides);

        // Threaded socket and mouth chamfer.
        translate([0, 0, -h_female])
            cylinder(h = depth_female + EPS, d = d_female, $fn = sides);
        translate([0, 0, -h_female])
            cylinder(h = mouth_ch + EPS,
                     r1 = d_female / 2 + mouth_ch,
                     r2 = d_female / 2, $fn = sides);
    }
}

// ============================================================================
//  CTM 1/2F-3/4M (CRL34M12) - reducing elbow 3/4" male x 1/2" female
//  Model: ctm_elbow_m34_f12
// ============================================================================

// Male G 3/4" port, +X
C_D_MALE     = ctm_thread_d("3/4");        // 26.441  thread crest
C_DM_MALE    = ctm_thread_minor_d("3/4");  // 24.117  thread root
C_P_MALE     = ctm_thread_pitch("3/4");    // 1.814   pitch
C_L_MALE     = 35.5;                       // axis to the male face
C_THREAD_L   = 14.0;                       // threaded length
C_TIP_CH     = 1.0;                        // male mouth chamfer

// Female G 1/2" port, -Z
C_D_FEMALE   = ctm_thread_d("1/2");        // 20.955  socket diameter
C_H_FEMALE   = 30.0;                       // axis to the female face
C_DEPTH_F    = 10.0;                       // threaded depth

// Cast body.  The body is narrower than the male thread crest so the thread
// overhangs the casting, as in the photograph.
C_BODY_R_M   = 12.0;                       // male leg / knee radius (OD 24)
C_BODY_R_F   = 12.0;                       // female leg radius (OD 24, plain)
C_COLLAR_D   = 26.0;                       // female collar diameter
C_COLLAR_L   = 3.0;                        // female collar length
C_COLLAR_CH  = 0.6;                        // collar face chamfer
C_COLLAR_F   = 0.8;                        // concave fillet at the collar base

// Waterway
C_PASS_D       = 16.0;                     // bore through the bend
C_MALE_BORE_D  = 18.5;                     // male port counterbore
C_BORE_START   = 4.0;                      // counterbore start, X
C_STEP_MALE    = 2.0;                      // waterway to counterbore step
C_STEP_FEMALE  = 2.0;                      // socket to waterway step
C_MOUTH_CH     = 1.0;                      // female thread entry chamfer
C_MALE_BORE_CH = 0.8;                      // male bore face chamfer

C_MASS = 0.093;                            // catalogue mass, kg

module ctm_elbow_m34_f12() {
    ctm_elbow_fm(C_D_MALE, C_DM_MALE, C_P_MALE, C_THREAD_L, C_L_MALE,
                 C_D_FEMALE, C_DEPTH_F, C_H_FEMALE,
                 body_r_male = C_BODY_R_M,
                 body_r_female = C_BODY_R_F,
                 collar_d = C_COLLAR_D, collar_l = C_COLLAR_L,
                 collar_ch = C_COLLAR_CH, collar_fillet = C_COLLAR_F,
                 passage_d = C_PASS_D,
                 male_bore_d = C_MALE_BORE_D,
                 male_bore_start = C_BORE_START,
                 step_male = C_STEP_MALE,
                 step_female = C_STEP_FEMALE,
                 mouth_ch = C_MOUTH_CH,
                 tip_ch = C_TIP_CH,
                 male_bore_ch = C_MALE_BORE_CH);
}
