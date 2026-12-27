/*
 * Soler & Palau TD EVO-100 VAR - inline mixed-flow duct fan.
 *
 * Units: mm.  Coordinates follow the official dimension drawing:
 *   X = duct axis (centred, length A = 302)
 *   Y = across the unit (+Y is the terminal/control box side)
 *   Z = up (cradle floor at Z = 0, fan axis at Z = H = 100)
 *
 * Official dimensions (mm):
 *   A 302, B 181, C 201, D 97, E 28.5, F 107, G 133,
 *   H 100, I 168, J 100, K 4.5, L 89, M 189
 *
 * Optional smaller sibling of td-evo-125-var.scad.  Port snap crosses are
 * dummy line guides at X = -/+A/2 (axis_in_y, axis_in_z, axis_out_y,
 * axis_out_z).  Export to SketchUp with:
 *   python3 -m datatools.scad_to_skp td-evo-100-var.scad -o td-evo-100-var.dae
 */

include <td-evo-var-lib.scad>

$fn = 96;

td_evo_var(
    A = 302, B = 181, C = 201, D = 97, E = 28.5, F = 107,
    G = 133, H = 100, I = 168, J = 100, K = 4.5, L = 89, M = 189,
    label = "TD EVO-100",
    R_box = 49,
    show_label = true,
    show_arrow = true,
    show_impeller = true,
    show_knob = true,
    show_port_crosses = true
);
