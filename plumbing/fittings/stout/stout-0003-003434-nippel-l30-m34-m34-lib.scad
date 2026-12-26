// ============================================================================
//  STOUT type SFT threaded brass fittings - straight hex nipple, male/male
//  Library
//
//  Product:  STOUT "Ниппель НН" (hex nipple, male x male), type SFT,
//            cast brass CW617N (CuZn40Pb2), PN 16, medium water / glycol
//            mixtures up to 30 %, -30 ... +120 deg C, threads to ISO 228-1
//            (BSPP, parallel).
//
//  Article modelled here:  SFT-0003-003434, "Ниппель НН 3/4""
//            (bare brass; the nickel-plated twin is SFT-0004-003434).
//  Model: stout-0003-003434-nippel-l30-m34-m34
//
//  Dimensions from the STOUT technical passport "Фитинги резьбовые латунные,
//  тип SFT", section 1 "НИППЕЛЬ С НАРУЖНОЙ РЕЗЬБОЙ"
//  (ред. 5, 13.02.2023):
//
//      G    = G 3/4"    thread size, both ends
//      G1   = -         equal ports
//      L    = 30        overall length
//      d    = 20        waterway bore diameter
//      SW   = 27        hex across flats
//      mass = 0.051 kg  (catalogue value; not used to drive the geometry)
//
//  The passport does not dimension the hex length or the thread length.
//  Measured on the product photograph, the hex band occupies only about a
//  quarter of the overall length.  The hex is taken as 8 mm long, leaving
//  (L - 8) / 2 = 11 mm at each end.  The nut is a plain sharp-edged hexagonal
//  prism: the photograph shows no chamfer on the hex faces, only a short
//  unthreaded cylindrical land about 1 mm long between the hex face and the
//  start of the thread.  That leaves 10 mm of thread on each end.  The thread
//  is a helical triangular ridge on a core at the thread root, crest at the
//  ISO 228-1 major diameter, as in the STOUT elbow libraries.
//
//  Coordinate system:
//      origin  centre of the nipple, on the common port axis
//      +Z      first male port, face at Z = +L / 2
//      -Z      second male port, face at Z = -L / 2
//      the hex is oriented with flats normal to X and Y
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
//  Plain hex nut body, built along +Z from -l/2 to +l/2.
//
//      l       axial length of the hex
//      sw      hex across flats
// ----------------------------------------------------------------------------
module stout_hex_nut(l, sw) {
    r_hex = sw / (2 * cos(30));            // circumscribed hex radius
    cylinder(h = l, r = r_hex, $fn = 6, center = true);
}

// ----------------------------------------------------------------------------
//  Straight hex nipple with a male thread on both ends.
//
//  Each end of the nut carries a short unthreaded cylindrical land before the
//  thread starts, as on the real fitting; the hex itself has square,
//  unchamfered faces.
//
//      l           overall length
//      thread_l    threaded length at each end
//      land_l      unthreaded land between hex face and thread
//      sw          hex across flats
//      d_major     thread crest diameter
//      d_minor     thread root diameter
//      pitch       thread pitch
//      bore_d      straight waterway bore
//      tip_ch      mouth chamfer
// ----------------------------------------------------------------------------
module stout_hex_nipple_mm(l, thread_l, land_l, sw,
                           d_major, d_minor, pitch, bore_d,
                           tip_ch = 1.0, ridge_w = 0.55) {
    hex_l  = l - 2 * (thread_l + land_l);
    r_land = d_major / 2;
    r_bore = bore_d / 2;
    overlap = 0.25;

    difference() {
        union() {
            // Plain hex nut.
            stout_hex_nut(hex_l, sw);

            // Unthreaded lands at both hex faces.
            translate([0, 0, hex_l / 2 - overlap])
                cylinder(h = land_l + overlap, r = r_land);
            translate([0, 0, -hex_l / 2 - land_l])
                cylinder(h = land_l + overlap, r = r_land);

            // Male threaded stubs, started slightly inside the lands so the
            // union has a real overlap instead of a coincident face.
            translate([0, 0, hex_l / 2 + land_l - overlap])
                stout_male_stub(thread_l + overlap, d_major, d_minor, pitch,
                                tip_ch, ridge_w);
            translate([0, 0, -hex_l / 2 - land_l + overlap]) rotate([180, 0, 0])
                stout_male_stub(thread_l + overlap, d_major, d_minor, pitch,
                                tip_ch, ridge_w);
        }

        // Straight waterway.
        cylinder(h = l + EPS, r = r_bore, center = true);

        // Bore mouth chamfers.
        translate([0, 0, l / 2 - tip_ch])
            cylinder(h = tip_ch + EPS, r1 = r_bore, r2 = r_bore + tip_ch);
        translate([0, 0, -l / 2])
            cylinder(h = tip_ch + EPS, r1 = r_bore + tip_ch, r2 = r_bore);
    }
}

// ============================================================================
//  STOUT SFT-0003-003434 - Ниппель НН 3/4" (латунь без покрытия)
// ============================================================================

N_D      = stout_thread_d("3/4");         // 26.441  thread crest
N_DM     = stout_thread_minor_d("3/4");   // 24.117  thread root
N_P      = stout_thread_pitch("3/4");     // 1.814   pitch
N_L      = 30;                            // overall length
N_SW     = 27;                            // hex across flats
N_HEX_L  = 8;                             // hex length (from photograph)
N_LAND   = 1.0;                           // unthreaded land at each hex face
N_THREAD = (N_L - N_HEX_L) / 2 - N_LAND;  // 10      threaded length per end
N_BORE   = 20;                            // waterway bore (passport d)
N_TIP_CH = 1.0;                           // mouth chamfer
N_MASS   = 0.051;                         // catalogue mass, kg

module stout_nipple_m34_m34() {
    stout_hex_nipple_mm(N_L, N_THREAD, N_LAND, N_SW,
                        N_D, N_DM, N_P, N_BORE,
                        tip_ch = N_TIP_CH);
}

// ----------------------------------------------------------------------------
//  Standalone preview.  Opening this library directly shows the part; the
//  model file that includes it sets STOUT_NIPPLE_LIB_PREVIEW = false first so
//  the part is not drawn twice.
// ----------------------------------------------------------------------------
if (is_undef(STOUT_NIPPLE_LIB_PREVIEW) || STOUT_NIPPLE_LIB_PREVIEW)
    stout_nipple_m34_m34();
