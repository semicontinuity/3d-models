// ============================================================================
//  STOUT SFT-0013-003412 - Угольник ВВ 3/4" x 1/2"
//  Model: stout-0013-003412-ugolnik-vv-l33.5-f34-f12-brass
//
//  Female x female (ВВ) reducing 90 deg elbow, G 3/4" x G 1/2", cast brass
//  CW617N (plain, not plated).
//
//  Geometry and documentation are in stout-0013-003412-ugolnik-vv-l33.5-f34-f12-lib.scad.
//
//  The origin is the intersection of the two port axes:
//      G 3/4" port points +X, face at X = +33.5
//      G 1/2" port points -Z, face at Z = -33
// ============================================================================

// color_part() lives in the shared helper two levels up.  With the default
// $export_part = "all" this is a plain color() wrapper for the preview; the
// exporter in datatools/scad_to_skp.py overrides $export_part to emit one
// coloured mesh per part name.
include <../../color_export.scad>
include <stout-0013-003412-ugolnik-vv-l33.5-f34-f12-lib.scad>

// Bare cast brass (CW617N).
color_part("#b89347") stout_elbow_f34_f12();

echo(str("stout-0013-003412-ugolnik-vv-l33.5-f34-f12-brass (STOUT SFT-0013-003412): ",
         "elbow G 3/4\" x G 1/2\" female, L = ", S_L1,
         " mm, H = ", S_L2, " mm, knee D ", S_KNEE_D,
         " mm, envelope ", S_L1 + S_RIM2 / 2, " x ", S_RIM1, " x ",
         S_L2 + S_RIM1 / 2,
         " mm, catalogue mass ", S_MASS, " kg"));
