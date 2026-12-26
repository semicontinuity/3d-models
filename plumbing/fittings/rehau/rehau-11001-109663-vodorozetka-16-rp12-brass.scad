// ============================================================================
//  REHAU RAUTITAN MX 11001 109663 - water socket 16 x Rp 1/2
//  Model: rehau-11001-109663-vodorozetka-16-rp12-brass
//
//  Водорозетка РЕХАУ с внутр. резьбой 16-Rp 1/2 MX: cast-brass wall elbow for
//  RAUTITAN MX pipework, PEX 16 expansion spigot x Rp 1/2 female socket, with
//  a two-hole mounting flange.  Bare cast brass, not plated.
//
//  Geometry, dimensions and sources are documented in
//  rehau-11001-109663-vodorozetka-16-rp12-lib.scad.
//
//  Retail data:
//      envelope   58 x 54 x 41 mm
//      mass       0.116 kg
//
//  The origin is the intersection of the socket axis and the PEX spigot axis:
//      Rp 1/2 female socket points -Z, face at Z = -29
//      PEX 16 spigot points +X, tip at X = +42.9
//      mounting flange normal to Z, holes at Y = +/-20.9
// ============================================================================

// color_part() lives in the shared helper two levels up.  With the default
// $export_part = "all" this is a plain color() wrapper for the preview; the
// exporter in datatools/scad_to_skp.py overrides $export_part to emit one
// coloured mesh per part name.
include <../../color_export.scad>
include <rehau-11001-109663-vodorozetka-16-rp12-lib.scad>

// Bare cast brass.
color_part("#b89347") rehau_vodorozetka_16_rp12();

echo(str("rehau-11001-109663-vodorozetka-16-rp12-brass ",
         "(REHAU RAUTITAN MX 11001 109663): ",
         "wall elbow PEX 16 x Rp 1/2 female, envelope ",
         RW_ENVELOPE_L, " x ", RW_ENVELOPE_W,
         " x ", RW_ENVELOPE_H,
         " mm, catalogue mass ", RW_MASS, " kg"));
