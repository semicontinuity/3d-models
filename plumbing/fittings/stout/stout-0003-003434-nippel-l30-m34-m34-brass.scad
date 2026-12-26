// ============================================================================
//  STOUT SFT-0003-003434 - Ниппель НН 3/4" (латунь без покрытия)
//  Model: stout-0003-003434-nippel-l30-m34-m34-brass
//
//  Male x male (НР-НР) straight hex nipple, equal G 3/4" x G 3/4",
//  bare cast brass CW617N, PN 16, threads to ISO 228-1 (BSPP, parallel).
//
//  Geometry and documentation are in
//  stout-0003-003434-nippel-l30-m34-m34-lib.scad.
//
//  Passport dimensions (ред. 5, 13.02.2023, section 1):
//      L  = 30        overall length
//      d  = 20        waterway bore
//      SW = 27        hex across flats
//      G  = 3/4"      male thread both ends
//
//  The origin is the centre of the nipple on the common port axis:
//      first G 3/4" port points +Z, face at Z = +15
//      second G 3/4" port points -Z, face at Z = -15
// ============================================================================

// color_part() lives in the shared helper two levels up.  With the default
// $export_part = "all" this is a plain color() wrapper for the preview; the
// exporter in datatools/scad_to_skp.py overrides $export_part to emit one
// coloured mesh per part name.
include <../../color_export.scad>
STOUT_NIPPLE_LIB_PREVIEW = false;  // the library is previewed by this file
include <stout-0003-003434-nippel-l30-m34-m34-lib.scad>

// Bare cast brass finish (CW617N).
color_part("#b89347") stout_nipple_m34_m34();

echo(str("stout-0003-003434-nippel-l30-m34-m34-brass (STOUT SFT-0003-003434): ",
         "hex nipple G 3/4\" x G 3/4\" male, L = ",
         N_L, " mm, thread ", N_THREAD, " mm, SW ", N_SW,
         ", bore ", N_BORE, " mm, mass ", N_MASS, " kg"));
