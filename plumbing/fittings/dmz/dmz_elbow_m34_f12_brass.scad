// ============================================================================
//  DMZ "Уголок сантехнический 1/2"x3/4"" - reducing elbow
//  Model: dmz_elbow_m34_f12_brass
//
//  Reducing 90 deg elbow, G 3/4" male x G 1/2" female, bare cast brass.
//  Threads to ISO 228-1 (BSPP, parallel).  No DMZ catalogue drawing was found;
//  the non-thread dimensions are estimated from the product photograph.
//
//  Geometry and documentation are in dmz_elbow_m34_f12_lib.scad.
//
//  The origin is the intersection of the two port axes:
//      G 3/4" male port points +X, thread face at X = +34.0
//      G 1/2" female port points -Z, socket face at Z = -23.0
// ============================================================================

// color_part() lives in the shared helper two levels up.  With the default
// $export_part = "all" this is a plain color() wrapper for the preview; the
// exporter in datatools/scad_to_skp.py overrides $export_part to emit one
// coloured mesh per part name.
include <../../color_export.scad>
include <dmz_elbow_m34_f12_lib.scad>

// Bare cast brass.
color_part("#b89347") dmz_elbow_m34_f12();

echo(str("dmz_elbow_m34_f12_brass (DMZ sanitary elbow 1/2\" x 3/4\"): ",
         "reducing elbow G 3/4\" male x G 1/2\" female, L = ",
         DMZ_L, " mm, H = ", DMZ_H,
         " mm, body D ", 2 * DMZ_BODY_R,
         " mm, rim D ", 2 * DMZ_RIM_R,
         " mm, envelope ", DMZ_L + DMZ_RIM_R, " x ",
         2 * DMZ_RIM_R, " x ", DMZ_H + DMZ_D_MALE / 2,
         " mm (photo estimate)"));
