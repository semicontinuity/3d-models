/*
 * Minibox 125/900 inline duct silencer - Шумоглушитель Minibox 125/900.
 *
 * Source: https://miniboxvent.ru/catalog/shumoglushitel-minibox-125-900/
 * SKU: SHU-125/900
 *
 * Units: mm.  Coordinates:
 *   X = duct axis (centred); -X = inlet, +X = outlet
 *   Y = case width (centred); +Y = rear face, -Y = front / label face
 *   Z = up; case bottom at Z = 0, duct axis at Z = 150
 *
 * Official dimensions (from the product designation, mm):
 *   nominal duct / spigot diameter      125
 *   case body length                    900   (overall incl. spigots ~1000)
 *
 * Estimated dimensions (not published; scaled from official photos, mm):
 *   case width                          260
 *   case height                         300
 *   spigot projection each end           50
 *   spigot bore                         118
 *   rubber gasket band OD               131
 *   end-frame inset                      11
 *   case sheet thickness                  2   (nominal)
 *
 * Only the 125/900 size designation is official; the case section and
 * spigot lengths are image-estimated.  See minibox-silencer-lib.scad for
 * full documentation of geometry, colours and parameters.
 *
 * Port snap crosses are dummy line guides at X = -/+500 (axis_in_y,
 * axis_in_z, axis_out_y, axis_out_z), spanning the bore and crossing at
 * Y = 0, Z = 150.  Export a .dae only when needed (not committed):
 *   python3 -m datatools.scad_to_skp minibox-silencer-125-900.scad -o minibox-silencer-125-900.dae
 */

include <minibox-silencer-lib.scad>

$fn = 96;

minibox_silencer(
    body_l = 900,
    body_w = 260,
    body_h = 300,
    duct_d = 125,
    spigot_id = 118,
    spigot_l = 50,
    gasket_od = 131,
    wall = 2.0,
    corner_r = 6.0,
    frame_inset = 11.0,
    show_labels = true,
    show_rivets = true,
    show_port_crosses = true,
    show_cutaway = false       // true exposes mineral-wool fill + bore sleeve
);
