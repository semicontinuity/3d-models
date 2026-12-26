// ============================================================================
//  STOUT SFT-0006-003434 - Муфта ВВ 3/4" (никелированная)
//  Model: stout-0006-003434-mufta-vv-l30-f34-f34-brass-nickel
//
//  Female x female (ВВ) straight coupling, equal G 3/4" x G 3/4",
//  nickel-plated cast brass CW617N, PN 16, threads to ISO 228-1
//  (BSPP, parallel).  Both ports carry internal (female) threads.
//
//  The bare-brass variant of the same body is SFT-0005-003434; it is not
//  modelled here.
//
//  Geometry and documentation are in
//  stout-0006-003434-mufta-vv-l30-f34-f34-lib.scad.
//
//  Passport dimensions (ред. 5, 13.02.2023, section 7):
//      A/L = 30   overall length
//      G   = 3/4" female thread both ports
//      mass = 0.078 kg
//
//  The outside diameter is not given in the passport; 32 mm is used, derived
//  from the photograph and the catalogue mass (see the library header).
//
//  The origin is the centre of the coupling on the through axis:
//      first G 3/4" port points +Z, face at Z = +15
//      second G 3/4" port points -Z, face at Z = -15
// ============================================================================

// color_part() lives in the shared helper two levels up.  With the default
// $export_part = "all" this is a plain color() wrapper for the preview; the
// exporter in datatools/scad_to_skp.py overrides $export_part to emit one
// coloured mesh per part name.
include <../../color_export.scad>
include <stout-0006-003434-mufta-vv-l30-f34-f34-lib.scad>

// Nickel-plated cast brass finish.
color_part("#c5c9c8") stout_mufta_f34_f34();

echo(str("stout-0006-003434-mufta-vv-l30-f34-f34-brass-nickel ",
         "(STOUT SFT-0006-003434): coupling G 3/4\" x G 3/4\" female, L = ",
         MUF_L, " mm, OD ", MUF_OD, " mm, thread ", MUF_D, " mm, mass ",
         MUF_MASS, " kg"));
