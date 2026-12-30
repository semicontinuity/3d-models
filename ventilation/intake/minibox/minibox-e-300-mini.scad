/*
 * Minibox.E-300 mini - supply ventilation unit with electric PTC heater.
 *
 * Source: https://miniboxvent.ru/catalog/ventilyaczionnaya-ustanovka-s-elektricheskim-nagrevom-minibox-e-300-mini/
 *
 * Units: mm.  Coordinates follow the official assembly drawing:
 *   X = length axis (centred); +X = filter / outside-air inlet,
 *       -X = PTC heater / supply-air outlet
 *   Y = width (centred); +Y = rear / hinge side, -Y = front / control side
 *   Z = up; mounting foot bottoms at Z = 0
 *
 * Official dimensions read from the assembly drawing (mm):
 *   casing length                 630.00
 *   casing width                  308.60
 *   lid width                     315.10
 *   casing bottom above ground      4.92
 *   casing top / lid seam         170.92   (shell height 166.00)
 *   overall height                206.52   (lid thickness 35.60)
 *   casing + lid height           201.60
 *   spigot OD                     125.00   (nominal)
 *   spigot projection each end     53.90   (spigot overall 737.80)
 *   foot projection each end       59.00   (overall across feet 748.00)
 *   port centre height             98.50
 *   latch / bracket Y centres     228.80 apart (+-114.40)
 *   additional hardware spans       718, 668 (bracket/latch reference)
 *
 * Note: the product web page rounds the size to 660 x 315 x 200 /
 * 195 x 310 x 660.  This model uses the assembly drawing dimensions above,
 * which are the authoritative values for the physical unit.
 *
 * Interior layout (seen with lid_open = true) follows the official photos:
 * +X pleated supply filter, black louver bank, centrifugal blower, ELHART
 * PTC heater and teal control box, angled -X plate cassettes, rear-wall
 * control boxes and wiring, and a crinkled aluminium foil liner under the lid.
 *
 * Port snap crosses are dummy line guides at X = +/-(368.9 - 0.05)
 * (axis_in_y, axis_in_z at +X; axis_out_y, axis_out_z at -X), crossing at
 * Y = 0, Z = 98.5 and spanning the 118.8 mm bore.  Export for SketchUp with:
 *   python3 -m datatools.scad_to_skp minibox-e-300-mini.scad -o minibox-e-300-mini.dae
 * Only this .scad source is kept in the repository; no .dae is committed.
 */

include <minibox-e-300-mini-lib.scad>

$fn = 96;

minibox_e_300_mini(
    lid_open = false,          // true rotates the lid about the rear hinges
    lid_open_angle = 105,      // opening angle in degrees (when lid_open)
    show_labels = true,        // lid wordmark, hexagon sticker, filter labels
    show_internals = true,     // all interior equipment (below the lid)
    show_filter = true,        // pleated filter + louver bank
    show_fan = true,           // centrifugal blower
    show_heater = true,        // PTC fin block + ELHART control box
    show_remote = false,       // optional wall control panel in front
    show_cable = false,        // optional remote cable + coil + gland
    show_port_crosses = true   // axis_in_* / axis_out_* export guides
);
