// ============================================================================
//  STOUT type SFT threaded brass fittings - male/male (НР-НР) 90 deg elbow
//  Library
//
//  Product:  STOUT "Угольник НР-НР" (elbow, male x male), type SFT,
//            cast brass CW617N (CuZn40Pb2), PN 16, threads to ISO 228-1
//            (BSPP, parallel), nickel-plated variants available.
//
//  Dimensions from the STOUT technical passport "Фитинги резьбовые латунные,
//  тип SFT", section "19. УГОЛЬНИК С НАРУЖНОЙ РЕЗЬБОЙ" (ред. 5, 13.02.2023):
//
//      G   = G 1/2"     thread size
//      L   = 22.5       axis of one port to the opposite face
//      H   = 22.5       axis of the other port to its face (equal here)
//      d   = 13         thread length on each port
//      mass = 0.044 kg
//
//  The passport only dimensions L, H, d and the thread size.  The remaining
//  dimensions are estimated from the product photographs: the cast body is
//  slightly narrower than the thread crest, the thread runs straight off a
//  plain shoulder on the body (a male port has no rim or collar), the outer
//  back of the bend is rounded and the inner crotch is a shallow notch.
//
//  The male thread is modelled as a helical triangular ridge on a core at the
//  thread root diameter, crest at the ISO 228-1 major diameter.  This is the
//  one exception to the "no helix" convention of the female library, because
//  on a male fitting the thread is the dominant visible feature.
//
//  Coordinate system:
//      origin  intersection of the two port axes (the "corner")
//      +X      first port axis, face at X = +L
//      -Z      second port axis, face at Z = -L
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
//  One male threaded stub along +Z from Z = 0 (shoulder) to Z = l (face).
//  The core runs at the thread root diameter, the crest ridge spirals at the
//  ISO 228-1 pitch, and the mouth is chamfered.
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
//  Equal-port elbow body with two male threaded ports.
//
//      d, l        thread crest diameter and face distance from the origin
//      thread_l    threaded length on each port
//      body_r      cast body radius, equal to the thread crest so the thread
//                  is flush with the body and the port has no rim or lip
//      passage_d   waterway diameter
//
//  The cast knee is the sweep of a ball of radius body_r along the L-shaped
//  port path: a sphere at the corner plus the two leg cylinders.  The sphere
//  is tangent to both legs, so the outer back is a smooth round and the wall
//  thickness stays body_r - passage_d/2 all the way through the bend.  Each
//  leg ends in a flat shoulder where the thread starts; there is no collar, so
//  a male port presents no rim.
// ----------------------------------------------------------------------------
module stout_elbow_mm(d, l, thread_l,
                      body_r = 9.3,
                      passage_d = 15.5,
                      pitch = 1.814, d_minor = 18.631,
                      tip_ch = 1.0, ridge_w = 0.55) {

    shoulder = l - thread_l;
    rk = body_r;

    difference() {
        union() {
            // Cast knee: ball at the corner, tangent to both legs.
            sphere(r = rk);

            // Straight body legs up to the thread shoulder.
            rotate([0, 90, 0]) cylinder(h = shoulder, r = rk);
            translate([0, 0, -shoulder]) cylinder(h = shoulder, r = rk);

            // Male threaded stubs, rising straight off the shoulders.
            rotate([0, 90, 0])
                translate([0, 0, shoulder])
                    stout_male_stub(thread_l, d, d_minor, pitch,
                                    tip_ch, ridge_w);
            translate([0, 0, -shoulder]) rotate([180, 0, 0])
                stout_male_stub(thread_l, d, d_minor, pitch,
                                tip_ch, ridge_w);
        }

        // --- waterway -----------------------------------------------------
        // Rounded inner corner matching the body knee.
        sphere(r = passage_d / 2);

        // Straight bores out through both faces.
        rotate([0, 90, 0]) cylinder(h = l + EPS, r = passage_d / 2);
        translate([0, 0, -l]) cylinder(h = l + EPS, r = passage_d / 2);
    }
}

// ============================================================================
//  STOUT SFT-0010-000012 - Угольник НН 1/2" x 1/2" (никелированный, равный)
//  Model: stout-0010-000012-ugolnik-nn-l22.5-f12-f12
// ============================================================================

// G 1/2" ports, +X and -Z (equal ports)
SP_D1     = stout_thread_d("1/2");        // 20.955  thread crest
SP_DM1    = stout_thread_minor_d("1/2");  // 18.631  thread root
SP_P1     = stout_thread_pitch("1/2");    // 1.814   pitch
SP_L      = 22.5;                         // axis to opposite face
SP_THREAD = 13;                           // threaded length per port

// Shared
SP_BODY_R   = SP_D1 / 2;   // cast body flush with the thread crest, so the
                           // thread reads as grooves cut into the body and
                           // there is no rim or overhanging lip at the port
SP_PASS_D   = 14.2;     // waterway through the knee
SP_TIP_CH   = 1.0;      // mouth chamfer
SP_MASS     = 0.044;    // catalogue mass, kg

module stout_elbow_m12_m12() {
    stout_elbow_mm(SP_D1, SP_L, SP_THREAD,
                   body_r = SP_BODY_R,
                   passage_d = SP_PASS_D,
                   pitch = SP_P1, d_minor = SP_DM1,
                   tip_ch = SP_TIP_CH);
}

// ----------------------------------------------------------------------------
//  Alias for compatibility with the existing library structure
// ----------------------------------------------------------------------------
module stout_elbow_m12_m12_alias() {
    stout_elbow_m12_m12();
}
