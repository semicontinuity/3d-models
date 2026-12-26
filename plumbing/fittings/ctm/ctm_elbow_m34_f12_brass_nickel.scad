// ============================================================================
//  CTM 1/2F-3/4M (CRL34M12) - reducing elbow 3/4" male x 1/2" female
//
//  Nickel-plated hot-forged brass reducing elbow, 90 deg, PN 16, threads to
//  ISO 228-1 (BSPP, parallel).  The cast body is marked "1/2X3/4".
//
//  Geometry and documentation are in ctm_elbow_m34_f12_lib.scad.
//
//  The origin is the intersection of the two port axes:
//      male G 3/4" port points +X, thread face at X = +35.5
//      female G 1/2" port points -Z, socket face at Z = -30
// ============================================================================

// color_part() lives in the shared helper two levels up.  With the default
// $export_part = "all" this is a plain color() wrapper for the preview; the
// exporter in datatools/scad_to_skp.py overrides $export_part to emit one
// coloured mesh per part name.
include <../../color_export.scad>
include <ctm_elbow_m34_f12_lib.scad>

// Nickel-plated brass finish.
color_part("#c5c9c8") ctm_elbow_m34_f12();

echo(str("ctm_elbow_m34_f12_brass_nickel (CTM 1/2F-3/4M, CRL34M12): ",
         "elbow G 3/4\" male x G 1/2\" female, L = ",
         C_L_MALE, " mm, H = ", C_H_FEMALE,
         " mm, body D ", 2 * C_BODY_R_M,
         " mm, collar D ", C_COLLAR_D,
         " mm, envelope ", C_L_MALE + C_COLLAR_D / 2, " x ",
         C_D_MALE, " x ", C_H_FEMALE + C_D_MALE / 2,
         " mm, catalogue mass ", C_MASS, " kg"));
