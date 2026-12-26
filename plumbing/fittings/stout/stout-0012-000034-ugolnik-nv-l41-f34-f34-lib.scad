// ============================================================================
//  STOUT type SFT threaded brass fittings - female/male 90 deg elbow
//  Library
//
//  Product:  STOUT "Угольник равнопроходной с внутренней/наружной резьбой"
//            (equal elbow, female x male), type SFT, cast brass CW617N
//            (CuZn40Pb2), PN 16, medium water / glycol mixtures up to 30 %,
//            -30 ... +120 deg C, threads to ISO 228-1 (BSPP, parallel).
//
//  Article modelled here:  SFT-0012-000034, "Угольник НВ 3/4""
//            (nickel-plated variant of SFT-0011-000034).
//
//  Dimensions from the STOUT technical passport "Фитинги резьбовые латунные,
//  тип SFT", section 24 "УГОЛЬНИК РАВНОПРОХОДНОЙ С ВНУТРЕННЕЙ/НАРУЖНОЙ
//  РЕЗЬБОЙ" (ред. 5, 13.02.2023):
//
//      G   = G 3/4"     thread size, both ports
//      G1  = -          equal ports
//      L   = 41         axis to the male thread face
//      H   = 26         axis to the female socket face
//      d   = 20         waterway bore diameter
//      mass = 0.153 kg  (catalogue value; not used to drive the geometry)
//
//  The passport dimensions L, H, d and the thread size.  The remaining
//  dimensions are estimated from the product photograph.  The casting has a
//  full, round body whose diameter is only slightly larger than the thread:
//
//      female socket / body diameter        27.6
//      female collar (face rim) diameter   30.0
//      female threaded depth               10
//      knee                                spherical cast lump, radius 13.8
//      collar length at the female face    3.0
//      concave fillet at the collar base   1.0
//      thread entry / mouth chamfers       1.0
//      waterway through the bend           20 (passport d)
//
//  Shape of the cast body
//  ----------------------
//  In the photograph the knee reads as a round "ball" of cast metal sitting
//  on the corner, not as a mitered box and not as a large-radius pipe bend.
//  It is modelled literally as such:
//
//      * a straight cylindrical leg along +X, radius 13.8;
//      * a straight cylindrical leg along -Z, radius 13.8;
//      * a sphere of radius 13.8 at the corner.
//
//  A sphere of the leg radius is tangent to each leg cylinder, so the outside
//  of the knee is one continuous spherical surface with no seam, ridge or
//  facet.  This is the round knee seen in the reference photograph.
//
//  Male port
//  ---------
//  The male port has NO rim, collar or raised lip.  The cast body ends in a
//  plain flat shoulder at X = L - thread_l, and the thread rises straight off
//  that shoulder.  The body is only 0.6 mm larger in radius than the thread
//  crest, so the shoulder is a barely visible flat step, not a proud rim.
//
//  Female port
//  -----------
//  The female face carries the cast collar (rim) visible in the photograph:
//  a short cylindrical band with a concave fillet where it leaves the body and
//  a 45 deg chamfer on its face edge.  The threaded socket is a plain bore at
//  the ISO 228-1 major diameter, with a step down to the 20 mm waterway.
//
//  The male thread is modelled as a helical triangular ridge on a core at the
//  thread root diameter, with the crest at the ISO 228-1 major diameter, as in
//  the other SFT libraries.
//
//  Coordinate system:
//      origin  intersection of the two port axes (the "corner")
//      +X      male port axis, face at X = +L, i.e. the port points +X
//      -Z      female port axis, face at Z = -H, i.e. the port points -Z
//      +Y      across the bend, the fitting is symmetric about Y = 0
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
//  Cast body: two cylindrical legs joined by a spherical knee.
//
//  The photograph shows the knee as a full round cast lump - essentially a
//  sphere at the corner - rather than a mitered box or a large-radius tube
//  bend.  The body is therefore built exactly like that:
//
//      * a cylinder along +X, starting at the corner (x = 0);
//      * a cylinder along -Z, starting at the corner (z = 0);
//      * a sphere of the same radius R at the corner.
//
//  A sphere of radius R is tangent to a cylinder of radius R wherever its
//  centre lies on the cylinder axis, so the sphere joins each leg with no
//  crease: the outside of the knee is one smooth spherical surface.  This is
//  what gives the round "ball" look of the reference casting and rules out
//  any 45 deg miter seam.
//
//  The only internal edge is the natural 45 deg intersection of the two leg
//  cylinders inside the crotch; it is a cast-like notch, not on the knee.
// ----------------------------------------------------------------------------
module stout_swept_body(R, shoulder, h, sides = 96) {
    union() {
        // Horizontal leg, +X.
        rotate([0, 90, 0])
            cylinder(h = shoulder + EPS, r = R, $fn = sides);

        // Vertical leg, -Z.
        translate([0, 0, -h])
            cylinder(h = h + EPS, r = R, $fn = sides);

        // Spherical knee at the corner.
        sphere(r = R, $fn = sides);
    }
}

// ----------------------------------------------------------------------------
//  Short cast collar, built along +Z from its base (Z = 0) to its face (Z = l):
//  a concave fillet from the body radius up to the rim, a cylindrical rim and
//  a face chamfer.  Used for the female face rim only; male ports have none.
// ----------------------------------------------------------------------------
module stout_collar(l, rim, body_r, rim_ch, fillet_r = 1.2, n = 8) {
    f = min(fillet_r, rim - body_r);
    profile = concat(
        [for (i = [0 : n])
             let (a = 180 - 90 * i / n)
             [body_r + f + f * cos(a), f * sin(a)]],
        [[rim, l - rim_ch]],
        [[rim - rim_ch, l]]
    );

    rotate_extrude(convexity = 4)
        polygon(concat([[0, 0]], profile, [[0, l]]));
}

// ----------------------------------------------------------------------------
//  One male threaded stub along +Z from Z = 0 (shoulder) to Z = l (face).
//  The core runs at the thread root diameter, the crest ridge spirals at the
//  ISO 228-1 pitch, and the mouth is chamfered.  Same geometry as the other
//  SFT libraries so the threads of the models match.
// ----------------------------------------------------------------------------
module stout_male_stub(l, d_major, d_minor, pitch,
                       tip_ch = 1.0, ridge_w = 0.55) {
    r_root  = d_minor / 2;
    r_crest = d_major / 2;
    turns   = l / pitch;

    difference() {
        union() {
            // core at the thread root
            cylinder(h = l, r = r_root);

            // helical crest ridge
            linear_extrude(height = l,
                           twist = 360 * turns,
                           slices = max(24, ceil(turns * 24)),
                           convexity = 8)
                polygon([[r_root - 0.2, -ridge_w],
                         [r_crest, 0],
                         [r_root - 0.2, ridge_w]]);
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
//  Female/male 90 deg elbow.
//
//      d, l, thread_l          male port: thread crest diameter, face distance
//                              from the origin, threaded length
//      h, od, rim, depth       female port: face distance, cast body OD,
//                              face collar OD, threaded depth
//
//      d_minor, pitch          male thread root diameter and pitch
//      rim_w, rim_ch           female collar length and face chamfer
//      fillet_r                concave fillet at the collar base
//      mouth_ch                female thread entry chamfer
//      tip_ch                  male mouth chamfer
//      step_l                  female thread bore to waterway step
//      passage_d               waterway diameter (passport d)
//      sides                   cross-section sampling of the body
// ----------------------------------------------------------------------------
module stout_elbow_fm(d, l, thread_l,
                      h, od, rim, depth,
                      d_minor, pitch,
                      rim_w = 4.0, rim_ch = 0.8,
                      fillet_r = 1.2, mouth_ch = 1.0, tip_ch = 1.0,
                      step_l = 2.0, runout = 2.0,
                      passage_d = 20, sides = 96) {

    body_r   = od / 2;                    // cast body radius at the legs
    shoulder = l - thread_l;              // male thread root / body shoulder
    pd       = passage_d > 0 ? passage_d : min(d, od);

    difference() {
        union() {
            // Cast body: cylindrical legs and a spherical cast knee.
            stout_swept_body(body_r, shoulder, h, sides = sides);

            // Male thread, rising straight off the flat body shoulder:
            // no collar, no lip, no rim.
            translate([shoulder, 0, 0]) rotate([0, 90, 0])
                stout_male_stub(thread_l, d, d_minor, pitch,
                                tip_ch, 0.55);

            // Female face collar (the only rim on the fitting), -Z.
            translate([0, 0, -(h - rim_w)]) rotate([180, 0, 0])
                stout_collar(rim_w, rim / 2, body_r, rim_ch, fillet_r);
        }

        // --- waterway -----------------------------------------------------
        // Horizontal bore through the male leg, from the corner to the face.
        translate([0, 0, 0]) rotate([0, 90, 0])
            cylinder(h = l + EPS, r = pd / 2, $fn = sides);

        // Vertical bore through the female leg: waterway, step up to the
        // thread bore, threaded bore and mouth chamfer.
        translate([0, 0, -(h - depth - step_l)])
            cylinder(h = h - depth - step_l + EPS, r = pd / 2, $fn = sides);
        translate([0, 0, -(h - depth)])
            cylinder(h = step_l + EPS, r1 = d / 2, r2 = pd / 2, $fn = sides);
        translate([0, 0, -h])
            cylinder(h = depth + EPS, d = d, $fn = sides);
        translate([0, 0, -h])
            cylinder(h = mouth_ch + EPS, r1 = d / 2 + mouth_ch,
                     r2 = d / 2, $fn = sides);
    }
}

// ============================================================================
//  STOUT SFT-0012-000034 - Угольник НВ 3/4" (никелированный, равный)
//  Model: stout-0012-000034-ugolnik-nv-l41-f34-f34
// ============================================================================

// G 3/4" male port, +X
F_D      = stout_thread_d("3/4");         // 26.441  thread crest
F_DM     = stout_thread_minor_d("3/4");   // 24.117  thread root
F_P      = stout_thread_pitch("3/4");     // 1.814   pitch
F_L      = 41;                            // axis to the male face
F_THREAD = 15;                            // male threaded length (L - H)
F_TIP_CH = 1.0;                           // male mouth chamfer

// G 3/4" female port, -Z
F_H      = 26;                            // axis to the female face
F_OD     = 27.6;                          // cast body OD
F_RIM    = 30.0;                          // collar OD at the female face
F_DEPTH  = 10;                            // female threaded depth

// Shared
F_RIM_W      = 3.0;                       // female collar length
F_RIM_CH     = 0.8;                       // collar face chamfer
F_FILLET_R   = 1.0;                       // concave fillet at the collar base
F_MOUTH_CH   = 1.0;                       // female thread entry chamfer
F_STEP_L     = 2.0;                       // thread bore to waterway step
F_PASS_D     = 20;                        // waterway bore (passport d)
F_MASS       = 0.153;                     // catalogue mass, kg

module stout_elbow_m34_f34() {
    stout_elbow_fm(F_D, F_L, F_THREAD,
                   F_H, F_OD, F_RIM, F_DEPTH,
                   F_DM, F_P,
                   rim_w = F_RIM_W, rim_ch = F_RIM_CH,
                   fillet_r = F_FILLET_R,
                   mouth_ch = F_MOUTH_CH, tip_ch = F_TIP_CH,
                   step_l = F_STEP_L,
                   passage_d = F_PASS_D);
}
