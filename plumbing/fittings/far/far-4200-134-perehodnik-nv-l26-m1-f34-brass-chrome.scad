// ============================================================================
//  FAR FK 4200 134 - terminal adapter 1" male x 3/4" female with O-ring
//  Model: far-4200-134-perehodnik-nv-l26-m1-f34-brass-chrome
//
//  Chrome-plated brass terminal reduction for FAR modular manifolds:
//  G 1" male thread with a face O-ring under the flange, and a G 3/4"
//  female thread in the chamfered hex head.
//
//  Geometry, dimensions and sources are documented in
//  far-4200-134-perehodnik-nv-l26-m1-f34-lib.scad.
//
//  FAR dimensional sheet 4200 DIM 250722, row 4200 134:
//      Ø1 = G 3/4"  female, top
//      Ø2 = G 1"    male, bottom
//      A  = 26      overall height
//      B  = 40      flange diameter
//      C  = 13      top face to flange underside
//
//  The origin is the centre of the bottom male thread face:
//      male G 1" face at Z = 0, pointing -Z
//      top face at Z = 26, female G 3/4" port pointing +Z
// ============================================================================

// color_part() lives in the shared helper two levels up.  With the default
// $export_part = "all" this is a plain color() wrapper for the preview; the
// exporter in datatools/scad_to_skp.py overrides $export_part to emit one
// coloured mesh per part name.
include <../../color_export.scad>
include <far-4200-134-perehodnik-nv-l26-m1-f34-lib.scad>

far_fk_4200_134();

echo(str("far-4200-134-perehodnik-nv-l26-m1-f34-brass-chrome ",
         "(FAR FK 4200 134): adapter G 1\" male x G 3/4\" female, A = ", F_A,
         " mm, flange D", F_B, " mm, hex ", F_HEX_AF, " mm AF, thread G1 x ",
         F_MALE_L, " mm"));
