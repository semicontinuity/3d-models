// ============================================================================
//  VALTEC VTr.581.N.0504 - футорка 3/4" x 1/2" наружная/внутренняя
//  Model: valtec-vtr-581-n-0504-futorka-nv-l16.5-m34-f12
//
//  Nickel-plated CW617N brass reducing bushing: external G 3/4" male thread
//  on the barrel and an internal G 1/2" female thread straight through the
//  hex head.  Threads to ISO 228-1 / GOST 6357 (BSPP, parallel).
//
//  Geometry, dimensions and sources are documented in
//  valtec-vtr-581-n-0504-futorka-nv-l16.5-m34-f12-lib.scad.
//
//  VALTEC dimensional drawing VTr.581.N and STEP model VTr.581.N.0504:
//      G 1/2"  female thread, hex face (Z = 0)
//      G 3/4"  male thread, barrel face (Z = 16.5)
//      A  = 16.5   overall length
//      S  = 27     hex across flats
//      across corners 30.5
//
//  The origin is the centre of the female G 1/2" face:
//      female G 1/2" face at Z = 0, pointing -Z
//      male G 3/4" face at Z = 16.5, pointing +Z
//      hex flats normal to +/-X, corners on +/-Y
// ============================================================================

// color_part() lives in the shared helper two levels up.  With the default
// $export_part = "all" this is a plain color() wrapper for the preview; the
// exporter in datatools/scad_to_skp.py overrides $export_part to emit one
// coloured mesh per part name.
include <../../color_export.scad>
include <valtec-vtr-581-n-0504-futorka-nv-l16.5-m34-f12-lib.scad>

// Nickel-plated brass finish.
color_part("#c5c9c8") valtec_futorka_nv_m34_f12();

echo(str("valtec-vtr-581-n-0504-futorka-nv-l16.5-m34-f12-brass-nickel ",
         "(VALTEC VTr.581.N.0504): bushing G 3/4\" male x G 1/2\" female, ",
         "L = ", V_A, " mm, hex ", V_AF, " mm AF / ", V_AC,
         " mm across corners, male thread ", V_MALE_L,
         " mm, mass ", V_MASS, " kg"));
