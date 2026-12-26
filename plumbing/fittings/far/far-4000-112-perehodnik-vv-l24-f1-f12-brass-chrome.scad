// ============================================================================
//  FAR FK 4000 112 - straight reducing adapter 1" F x 1/2" F
//  Model: far-4000-112-perehodnik-vv-l24-f1-f12-brass-chrome
//
//  Chrome-plated brass "riduzione diretta" for FAR modular manifolds and
//  threaded pipework.  A large hexagonal body carries a G 1" female port;
//  a short cylindrical boss on the back carries a G 1/2" female port.
//
//  Geometry, dimensions and sources are documented in
//  far-4000-112-perehodnik-vv-l24-f1-f12-lib.scad.
//
//  FAR dimensional sheet ART. 4000 (4000 DIM 200121), row 4000 112:
//      Ø1 = G 1"     female, large hex end
//      Ø2 = G 1/2"   female, small boss end
//      A  = 24       overall length
//      B  = 38       hexagon across flats
//
//  The origin is the centre of the large G 1" face:
//      large G 1" port at Z = 0, pointing -Z
//      small G 1/2" boss face at Z = 24, pointing +Z
//      hex flats normal to +/-X, corners on +/-Y
// ============================================================================

// color_part() lives in the shared helper two levels up.  With the default
// $export_part = "all" this is a plain color() wrapper for the preview; the
// exporter in datatools/scad_to_skp.py overrides $export_part to emit one
// coloured mesh per part name.
include <../../color_export.scad>
include <far-4000-112-perehodnik-vv-l24-f1-f12-lib.scad>

far_fk_4000_112();

echo(str("far-4000-112-perehodnik-vv-l24-f1-f12-brass-chrome ",
         "(FAR FK 4000 112): reducer G 1\" female x G 1/2\" female, A = ",
         F_A, " mm, hex ", F_B, " mm AF, boss Ø", F_BOSS_D,
         " x ", F_BOSS_L, " mm"));
