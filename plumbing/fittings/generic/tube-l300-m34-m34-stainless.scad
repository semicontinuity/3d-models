// ============================================================================
//  Generic stainless steel tube 3/4" - G 3/4" male x G 3/4" male, L = 300 mm
//  Model: tube-l300-m34-m34-stainless
//
//  Straight 3/4" stainless steel tube with a 16 mm long external G 3/4"
//  thread on both ends.
//
//  Geometry and documentation are in tube-m34-m34-lib.scad.
//
//  Dimensions:
//      L  = 300       overall length
//      G  = 3/4"      ISO 228-1 right-hand male thread, both ends, 16 mm long
//      OD = 26.8      unthreaded outside diameter (3/4" steel tube)
//      d  = 20        waterway bore
//
//  The origin is the centre of the tube on its axis:
//      first G 3/4" port points +Z, face at Z = +150
//      second G 3/4" port points -Z, face at Z = -150
// ============================================================================

// color_part() lives in the shared helper two levels up.  With the default
// $export_part = "all" this is a plain color() wrapper for the preview; the
// exporter in datatools/scad_to_skp.py overrides $export_part to emit one
// coloured mesh per part name.
include <../../color_export.scad>
TUBE_LIB_PREVIEW = false;  // the library is previewed by this file
include <tube-m34-m34-lib.scad>

TUBE_MODEL_L = 300;

// Brushed stainless steel A2/A4.
color_part("#b8babd") tube_m34_m34(len = TUBE_MODEL_L);

echo(str("tube-l300-m34-m34-stainless: tube 3/4\" with G 3/4\" male threads, ",
         "L = ", TUBE_MODEL_L, " mm, thread ", TUBE_THREAD_L,
         " mm each end, OD ", TUBE_OD, " mm, bore ", TUBE_BORE, " mm"));
