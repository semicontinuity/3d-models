// ============================================================================
//  STOUT SFT-0062-003480 - Удлинитель НН 3/4" x 80 (латунь без покрытия)
//  Model: stout-0062-003480-udlinitel-nn-l80-m34-m34-brass
//
//  Male x male (НН) straight extension tube, equal G 3/4" x G 3/4",
//  bare cast brass CW617N, PN 16, threads to ISO 228-1 (BSPP, parallel).
//
//  Geometry and documentation are in
//  stout-0062-003480-udlinitel-nn-l80-m34-m34-lib.scad.
//
//  Passport dimensions (ред. 6, 13.02.2025, section 35):
//      L  = 80        overall length
//      d  = 19        waterway bore
//      G  = 3/4"      male thread both ends
//      mass = 0.136 kg
//
//  The passport does not dimension the thread length or the outside diameter.
//  The photographs show a plain cylindrical tube: 26.8 mm unthreaded barrel
//  OD and about 15 mm of external thread at each end (see the library).
//
//  The origin is the centre of the extension on the common port axis:
//      first G 3/4" port points +Z, face at Z = +40
//      second G 3/4" port points -Z, face at Z = -40
// ============================================================================

// color_part() lives in the shared helper two levels up.  With the default
// $export_part = "all" this is a plain color() wrapper for the preview; the
// exporter in datatools/scad_to_skp.py overrides $export_part to emit one
// coloured mesh per part name.
include <../../color_export.scad>
STOUT_UDLINITEL_LIB_PREVIEW = false;  // the library is previewed by this file
include <stout-0062-003480-udlinitel-nn-l80-m34-m34-lib.scad>

// Bare cast brass finish (CW617N).
color_part("#b89347") stout_udlinitel_m34_m34();

echo(str("stout-0062-003480-udlinitel-nn-l80-m34-m34-brass ",
         "(STOUT SFT-0062-003480): extension G 3/4\" x G 3/4\" male, L = ",
         UD_L, " mm, thread ", UD_THREAD_L, " mm, OD ", UD_OD,
         ", bore ", UD_BORE, " mm, catalogue mass ", UD_MASS, " kg"));
