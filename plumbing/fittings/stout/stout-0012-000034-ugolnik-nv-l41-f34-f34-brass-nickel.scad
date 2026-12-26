// ============================================================================
//  STOUT SFT-0012-000034 - Угольник НВ 3/4" (никелированный, равный)
//  Model: stout-0012-000034-ugolnik-nv-l41-f34-f34-brass-nickel
//
//  Female x male (ВР-НР) 90 deg elbow, equal G 3/4", nickel-plated cast brass
//  CW617N, PN 16, threads to ISO 228-1 (BSPP, parallel).
//
//  Geometry and documentation are in stout-0012-000034-ugolnik-nv-l41-f34-f34-lib.scad.
//
//  Passport dimensions (ред. 5, 13.02.2023, section 24):
//      L = 41  axis to the male thread face
//      H = 26  axis to the female socket face
//      d = 20  waterway bore
//      G = 3/4" both ports
//
//  The origin is the intersection of the two port axes:
//      male G 3/4" port points +X, thread face at X = +41
//      female G 3/4" port points -Z, socket face at Z = -26
//
//  The cast knee is a round spherical cast lump at the corner, as in the
//  reference photograph - no mitered or rectangular knee, no 45 deg seam.  The
//  male port has a plain flat shoulder and NO rim, collar or lip: the thread
//  runs straight off the body.  Only the female face carries a collar.
// ============================================================================

// color_part() lives in the shared helper two levels up.  With the default
// $export_part = "all" this is a plain color() wrapper for the preview; the
// exporter in datatools/scad_to_skp.py overrides $export_part to emit one
// coloured mesh per part name.
include <../../color_export.scad>
include <stout-0012-000034-ugolnik-nv-l41-f34-f34-lib.scad>

// Nickel-plated cast brass finish.
color_part("#c5c9c8") stout_elbow_m34_f34();

echo(str("stout-0012-000034-ugolnik-nv-l41-f34-f34-brass-nickel (STOUT SFT-0012-000034): ",
         "elbow G 3/4\" female x male, L = ", F_L,
         " mm, H = ", F_H, " mm, body D ", F_OD, " mm, rim D ", F_RIM,
         " mm, mass ", F_MASS, " kg"));
