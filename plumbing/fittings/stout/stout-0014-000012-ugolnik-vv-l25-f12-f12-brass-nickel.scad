// ============================================================================
//  STOUT SFT-0013(14)-000012 - Угольник ВВ 1/2" (никелированный, равный)
//  Model: stout-0014-000012-ugolnik-vv-l25-f12-f12-brass-nickel
//
//  Female x female (ВВ) equal 90 deg elbow, G 1/2" x G 1/2",
//  nickel-plated cast brass CW617N, PN 16, threads to ISO 228-1
//  (BSPP, parallel).  Both ports carry internal (female) threads.
//
//  The bare-brass variant of the same body is SFT-0013-000012, modelled by
//  stout-0013-000012-ugolnik-vv-l25-f12-f12-brass.scad.
//
//  Geometry and documentation are in stout-0013-000012-ugolnik-vv-l25-f12-f12-lib.scad.
//
//  Passport dimensions (ред. 5, 13.02.2023, section 22):
//      L = H = 25  axis to face, both ports
//      G = 1/2"    female thread both ports
//      mass = 0.072 kg
//
//  The origin is the intersection of the two port axes:
//      first G 1/2" port points +X, face at X = +25
//      second G 1/2" port points -Z, face at Z = -25
// ============================================================================

// color_part() lives in the shared helper two levels up.  With the default
// $export_part = "all" this is a plain color() wrapper for the preview; the
// exporter in datatools/scad_to_skp.py overrides $export_part to emit one
// coloured mesh per part name.
include <../../color_export.scad>
include <stout-0013-000012-ugolnik-vv-l25-f12-f12-lib.scad>

// Nickel-plated cast brass finish.
color_part("#c5c9c8") stout_elbow_f12_f12();

echo(str("stout-0014-000012-ugolnik-vv-l25-f12-f12-brass-nickel (STOUT SFT-0013(14)-000012): ",
         "elbow G 1/2\" x G 1/2\" female, L = ", FF_L,
         " mm, H = ", FF_L, " mm, body D ", FF_BODY_D,
         " mm, envelope ", FF_L + FF_RIM_D / 2, " x ", FF_RIM_D, " x ",
         FF_L + FF_RIM_D / 2,
         " mm, catalogue mass ", FF_MASS, " kg"));
