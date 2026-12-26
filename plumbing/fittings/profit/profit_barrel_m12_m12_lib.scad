// ============================================================================
//  PROFITT threaded brass fittings - extension barrel, male/male
//  Library
//
//  Product:  PROFITT (Профитт) "Удлинительный бочонок НР/НР" - straight
//            extension barrel (nipple), male x male, nickel-plated brass,
//            threads to ISO 228-1 (BSPP, parallel).
//
//  Size modelled here:  1/2" x 40 mm
//  Model: profit_barrel_m12_m12
//
//  Dimensions
//  ----------
//  Overall length and thread length are fixed by the designation; the rest
//  are taken from the product drawing:
//
//      G         = G 1/2"   male thread, both ends
//      L         = 40       overall length
//      thread_l  = 16       threaded length at each end
//      band_l    = 8        plain central band (L - 2 * thread_l)
//      D         = 20.7     outside / thread crest diameter (drawing)
//      d         = 15       waterway bore
//      end_ch    = 1.5      outer mouth chamfer, 45 deg (both ends)
//      bore_ch   = 1.0      bore mouth chamfer, 45 deg
//
//  The drawing measures the outside at 20.7 mm.  The model uses the ISO 228-1
//  nominal major diameter 20.955 mm, 20.7 being the turned tolerance, so that
//  this thread mates with the other G 1/2" models in the collection.
//
//  Shape
//  -----
//  A plain barrel, with no hex.  The unthreaded central band runs at the
//  thread crest diameter, exactly like a nipple turned down from round bar,
//  so the silhouette is one straight cylinder and only the thread grooves
//  break it.  Each male thread is a helical triangular ridge on a core at the
//  thread root, crest at the ISO 228-1 major diameter, as in the STOUT and
//  CTM libraries.  Both mouth corners carry the 1.5 x 45 deg chamfer and the
//  bore is opened 1 x 45 deg.
//
//  Simplified / omitted: thread runout into the central band, the plating
//  thickness and any maker's markings.
//
//  Coordinate system:
//      origin  centre of the barrel, on the port axis
//      +Z      first male port, face at Z = +L / 2
//      -Z      second male port, face at Z = -L / 2
//
//  Units: mm.
// ============================================================================

$fn = 64;
EPS = 0.05;

// ----------------------------------------------------------------------------
//  ISO 228-1 (BSPP) nominal thread (major) diameters, mm
// ----------------------------------------------------------------------------
function profit_thread_d(size) =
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
function profit_thread_minor_d(size) =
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
function profit_thread_pitch(size) =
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
//  Core at the thread root, helical crest ridge at the ISO 228-1 pitch, and a
//  45 deg chamfer on the outer corner of the mouth.
// ----------------------------------------------------------------------------
module profit_male_stub(l, d_major, d_minor, pitch,
                        tip_ch = 1.5, ridge_w = 0.55) {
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

        // 45 deg mouth chamfer on the outer corner: cut only the corner ring,
        // not a solid cone, so the core of the stub stays connected.
        translate([0, 0, l])
            rotate_extrude(convexity = 4)
                polygon([[r_crest - tip_ch, 0],
                         [r_crest + EPS, 0],
                         [r_crest + EPS, -tip_ch]]);
    }
}

// ----------------------------------------------------------------------------
//  Straight extension barrel with a male thread on both ends.
//
//      l           overall length
//      thread_l    threaded length at each end
//      d_major     thread crest diameter
//      d_minor     thread root diameter
//      pitch       thread pitch
//      bore_d      straight waterway bore
//      end_ch      outer mouth chamfer
//      bore_ch     bore mouth chamfer
// ----------------------------------------------------------------------------
module profit_barrel_mm(l, thread_l, d_major, d_minor, pitch, bore_d,
                        end_ch = 1.5, bore_ch = 1.0, ridge_w = 0.55) {
    band_l  = l - 2 * thread_l;
    r_crest = d_major / 2;
    r_bore  = bore_d / 2;

    difference() {
        union() {
            // Central band at the crest diameter, extended slightly into the
            // thread roots so the union has a real overlap and reads as the
            // thread runout.
            cylinder(h = band_l + 0.4, r = r_crest, center = true);

            // Male threaded stubs.
            translate([0, 0, band_l / 2])
                profit_male_stub(thread_l, d_major, d_minor, pitch,
                                 end_ch, ridge_w);
            translate([0, 0, -band_l / 2]) rotate([180, 0, 0])
                profit_male_stub(thread_l, d_major, d_minor, pitch,
                                 end_ch, ridge_w);
        }

        // Straight waterway.
        cylinder(h = l + 2 * EPS, r = r_bore, center = true);

        // Bore mouth chamfers.
        translate([0, 0, l / 2 - bore_ch])
            cylinder(h = bore_ch + EPS, r1 = r_bore, r2 = r_bore + bore_ch);
        translate([0, 0, -l / 2 - EPS])
            cylinder(h = bore_ch + EPS, r1 = r_bore + bore_ch, r2 = r_bore);
    }
}

// ============================================================================
//  PROFITT "Удлинительный бочонок НР/НР 1/2" x 40 мм"
// ============================================================================

P_D       = profit_thread_d("1/2");        // 20.955  thread crest
P_DM      = profit_thread_minor_d("1/2");  // 18.631  thread root
P_P       = profit_thread_pitch("1/2");    // 1.814   pitch
P_L       = 40;                            // overall length
P_THREAD  = 16;                            // threaded length per end
P_BAND    = P_L - 2 * P_THREAD;            // 8       plain central band
P_BORE    = 15;                            // waterway bore
P_END_CH  = 1.5;                           // outer mouth chamfer
P_BORE_CH = 1.0;                           // bore mouth chamfer
P_MASS    = 0.037;                         // estimate from the geometry, kg
                                           // (brass 8.5 g/cm^3; not catalogue)

module profit_barrel_m12_m12() {
    profit_barrel_mm(P_L, P_THREAD, P_D, P_DM, P_P, P_BORE,
                     end_ch = P_END_CH, bore_ch = P_BORE_CH);
}
