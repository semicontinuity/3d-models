/*
 * Minibox.E-200-FKO supply ventilation unit with electric PTC heater.
 *
 * Source: https://miniboxvent.ru/catalog/ventilyaczionnaya-ustanovka-s-elektricheskim-nagrevom-minibox-e-200-fko/
 *
 * Units: mm.  Coordinates follow the official assembly drawing:
 *   X = length axis (centred); +X = filter / outside-air inlet,
 *       -X = air valve / supply-air outlet
 *   Y = width (centred); +Y = rear / hinge side, -Y = front / rating-plate side
 *   Z = up; mounting foot bottoms at Z = 0
 *
 * Official dimensions read from the assembly drawing / passport (mm):
 *   casing length                 905.00
 *   casing / lid width            309.00   (lid flush with casing sides)
 *   casing bottom above ground      4.00   (mounting foot thickness)
 *   casing top / lid seam         173.40   (shell height 169.40)
 *   lid top / overall height      200.00   (casing height 196.00)
 *   spigot OD                     125.00   (nominal, 59.4 bore)
 *   spigot projection each end     55.50   (spigot overall 1016.00)
 *   foot projection each end       60.00   (overall across feet 1025.00)
 *   mounting hole centres          945.00   (20 mm beyond casing ends)
 *   port centre height              98.50
 *   bracket centre spacing         229.00   (Y = +-114.50)
 *   latch centre spacing           255.00   (Y = +-127.50)
 *   bracket foot width              41.20   (U-slot 10 wide, outer lip 10 high)
 *
 * Note: the product web page / passport round the casing size to
 * 905 x 309 x 196.  This model uses the official assembly drawing
 * dimensions above for the casing and adds the 4 mm mounting feet, giving
 * 200 mm overall height above the floor (casing height 196 mm).
 *
 * Interior layout (seen with lid_open = true) follows the official photos:
 * +X supply filters (pleated G4 panel, silver-framed carbon cassette and
 * HEPA H11 panel), centrifugal blower with large black top plate and silver
 * inlet ring, filter/blower gap electronics (heatsink with green terminal,
 * blue-dial pressure switch, grey DIN terminal block and white/red Navigator
 * controller box), silver PTC heater fin pack with dark terminal box,
 * stainless silencer duct, galvanised cone transition into a black air-valve
 * housing with actuator, long black automation enclosure along the front,
 * wiring along the front corner, and a crinkled aluminium foil ceiling
 * under the lid.
 *
 * Port snap crosses are dummy line guides at X = +/-(508.0 - 0.05)
 * (axis_in_y, axis_in_z at +X; axis_out_y, axis_out_z at -X), crossing at
 * Y = 0, Z = 98.5 and spanning the 118.8 mm bore.  Export for SketchUp with:
 *   python3 -m datatools.scad_to_skp minibox-e-200-fko.scad -o minibox-e-200-fko.dae
 * Only this .scad source is kept in the repository; no .dae is committed.
 */

include <minibox-e-200-fko-lib.scad>

$fn = 96;

minibox_e_200_fko(
    lid_open = false,          // true rotates the lid about the rear hinges
    lid_open_angle = 105,      // opening angle in degrees (when lid_open)
    show_labels = true,        // lid wordmark, hexagon sticker, filter labels
    show_internals = true,     // all interior equipment (below the lid)
    show_filter = true,        // G4 + carbon + HEPA H11 filters
    show_fan = true,           // centrifugal blower + transition duct
    show_heater = true,        // PTC fin pack + terminal box
    show_remote = false,       // optional wall control panel in front
    show_cable = false,        // optional remote cable + coil + gland
    show_port_crosses = true   // axis_in_* / axis_out_* export guides
);
