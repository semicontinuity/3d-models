// ============================================================================
//  VALTEC VTr.198.C.0520 - удлинитель 3/4" вн. x 20 мм (хром)
//  Model: valtec-vtr-198-c-0520-udlinitel-vn-l32-m34-f34
//
//  Chrome-plated CW617N brass extension piece, G 3/4" female x G 3/4" male,
//  with an internal AF17 hex key socket through the bore.  Threads to
//  ISO 228-1 / GOST 6357 (BSPP, parallel).
//
//  Geometry, dimensions and sources are documented in
//  valtec-vtr-198-c-0520-udlinitel-vn-l32-m34-f34-lib.scad.
//
//  VALTEC dimensional drawing VTr.198.C and STEP model VTr.198.C.0520:
//      G 3/4"  female thread, body face (Z = 0)
//      G 3/4"  male thread, threaded end face (Z = 32)
//      L  = 32  overall length
//      l  = 20  body length
//      S  = 17  internal hex across flats
//      body OD = 32
//
//  The origin is the centre of the female G 3/4" face:
//      female G 3/4" face at Z = 0, pointing -Z
//      male G 3/4" face at Z = 32, pointing +Z
//      internal hex flats normal to +/-X, corners on +/-Y
//
//  Port snap crosses (axis_in_x, axis_in_y, axis_out_x, axis_out_y) are
//  exported as line edges at the female and male mouth planes.
// ============================================================================

// color_part() lives in the shared helper two levels up.  With the default
// $export_part = "all" this is a plain color() wrapper for the preview; the
// exporter in datatools/scad_to_skp.py overrides $export_part to emit one
// coloured mesh per part name.
include <../../color_export.scad>
include <valtec-vtr-198-c-0520-udlinitel-vn-l32-m34-f34-lib.scad>

valtec_udlinitel_vn_m34_f34();

echo(str("valtec-vtr-198-c-0520-udlinitel-vn-l32-m34-f34-chrome ",
         "(VALTEC VTr.198.C.0520): extension G 3/4\" female x G 3/4\" male, ",
         "L = ", V_A, " mm, body l = ", V_BODY_L,
         " mm, body OD = ", 2 * V_BODY_R,
         " mm, male thread ", V_MALE_L,
         " mm, internal hex ", V_HEX_AF, " mm AF"));
