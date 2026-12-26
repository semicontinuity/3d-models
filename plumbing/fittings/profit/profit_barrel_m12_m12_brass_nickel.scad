// ============================================================================
//  PROFITT "Удлинительный бочонок НР/НР 1/2" x 40 мм"
//
//  Nickel-plated brass straight extension barrel (nipple), male x male,
//  G 1/2" both ends, threads to ISO 228-1 (BSPP, parallel).
//
//  Geometry and documentation are in profit_barrel_m12_m12_lib.scad.
//
//  The origin is the centre of the barrel on the port axis:
//      first G 1/2" port points +Z, face at Z = +20
//      second G 1/2" port points -Z, face at Z = -20
// ============================================================================

// color_part() lives in the shared helper two levels up.  With the default
// $export_part = "all" this is a plain color() wrapper for the preview; the
// exporter in datatools/scad_to_skp.py overrides $export_part to emit one
// coloured mesh per part name.
include <../../color_export.scad>
include <profit_barrel_m12_m12_lib.scad>

// Nickel-plated brass finish.
color_part("#c5c9c8") profit_barrel_m12_m12();

echo(str("profit_barrel_m12_m12_brass_nickel (PROFITT barrel 1/2\" x 40): ",
         "extension barrel G 1/2\" male x G 1/2\" male, L = ", P_L,
         " mm, thread ", P_THREAD, " mm, band ", P_BAND,
         " mm, OD ", P_D, " mm, bore ", P_BORE,
         " mm, mass ~", P_MASS, " kg"));
