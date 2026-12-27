/*
 * Soler & Palau TD EVO-125 VAR - inline mixed-flow duct fan.
 *
 * Units: mm.  Coordinates follow the official dimension drawing:
 *   X = duct axis (centred, length A = 302)
 *   Y = across the unit (+Y is the terminal/control box side)
 *   Z = up (cradle floor at Z = 0, fan axis at Z = H = 100)
 *
 * Official dimensions (mm):
 *   A 302, B 191, C 221, D 122.5, E 28.5, F 117, G 132,
 *   H 100, I 172, J 104.5, K 4.5, L 91, M 209
 *
 * Port snap crosses are dummy line guides at X = -/+A/2 (axis_in_y,
 * axis_in_z, axis_out_y, axis_out_z).  Export to SketchUp with:
 *   python3 -m datatools.scad_to_skp td-evo-125-var.scad -o td-evo-125-var.dae
 */

include <td-evo-var-lib.scad>

$fn = 96;

td_evo_var(
    A = 302, B = 191, C = 221, D = 122.5, E = 28.5, F = 117,
    G = 132, H = 100, I = 172, J = 104.5, K = 4.5, L = 91, M = 209,
    label = "TD EVO-125",
    R_box = 54,
    show_label = true,
    show_arrow = true,
    show_impeller = true,
    show_knob = true,
    show_port_crosses = true
);
