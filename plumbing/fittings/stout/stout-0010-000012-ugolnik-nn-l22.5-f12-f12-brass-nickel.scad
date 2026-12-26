// ============================================================================
//  STOUT SFT-0010-000012 - Угольник НН 1/2" x 1/2" (никелированный, равный)
//  Model: stout-0010-000012-ugolnik-nn-l22.5-f12-f12-brass-nickel
//
//  Male x male (НР-НР) 90 deg elbow, equal G 1/2" x G 1/2", nickel-plated
//  cast brass CW617N, PN 16, threads to ISO 228-1 (BSPP, parallel).
//
//  Geometry and documentation are in stout-0010-000012-ugolnik-nn-l22.5-f12-f12-lib.scad.
//
//  Passport dimensions (ред. 5, 13.02.2023, section 19):
//      L = H = 22.5  axis to opposite face
//      d = 13        threaded length per port
//      G = 1/2"      male thread both ends
//
//  The origin is the intersection of the two port axes:
//      first G 1/2" port points +X, face at X = +22.5
//      second G 1/2" port points -Z, face at Z = -22.5
// ============================================================================

// color_part() lives in the shared helper two levels up.  With the default
// $export_part = "all" this is a plain color() wrapper for the preview; the
// exporter in datatools/scad_to_skp.py overrides $export_part to emit one
// coloured mesh per part name.
include <../../color_export.scad>
include <stout-0010-000012-ugolnik-nn-l22.5-f12-f12-lib.scad>

// Nickel-plated cast brass finish.
color_part("#c5c9c8") stout_elbow_m12_m12();

echo(str("stout-0010-000012-ugolnik-nn-l22.5-f12-f12-brass-nickel (STOUT SFT-0010-000012): ",
         "elbow G 1/2\" x G 1/2\" male, L = ", SP_L,
         " mm, thread ", SP_THREAD, " mm, mass ", SP_MASS, " kg"));
