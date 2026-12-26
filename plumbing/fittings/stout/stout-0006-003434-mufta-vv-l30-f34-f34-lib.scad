// ============================================================================
//  STOUT type SFT threaded brass fittings - straight coupling, female/female
//  Library
//
//  Product:  STOUT "Муфта ВВ" (straight coupling, female x female), type SFT,
//            cast brass CW617N (CuZn40Pb2), PN 16, medium water / glycol
//            mixtures up to 30 %, -30 ... +120 °C, threads to ISO 228-1
//            (BSPP, parallel).
//
//  Article modelled here:  SFT-0006-003434, "Муфта ВВ 3/4" никелированная"
//            (0005 = bare brass, 0006 = nickel-plated; same body, two
//            finishes).  Both ports are female, i.e. the thread is cut inside
//            the through bore.
//  Model: stout-0006-003434-mufta-vv-l30-f34-f34
//
//  Dimensions from the STOUT technical passport "Фитинги резьбовые латунные,
//  тип SFT", section 7 "МУФТА" (ред. 5, 13.02.2023):
//
//      G    = G 3/4"    thread size, both ports
//      A/L  = 30        overall length
//      mass = 0.078 kg  (catalogue value)
//
//  The passport does not dimension the outside diameter.  It is taken as
//  32 mm from the product photograph and the catalogue mass: a 32 mm body
//  with a full-depth G 3/4" through thread weighs about 0.078 kg in brass,
//  matching the stated 0.078 kg (a 34 mm body would weigh about 0.10 kg).
//
//  The outer body is a plain cylinder with a 45 deg chamfer on both end
//  edges, as in the passport section drawing and the product photograph.
//  The internal BSPP thread runs the full length of the coupling; both
//  mouths carry a small 45 deg countersink.
//
//  Simplified / omitted: casting texture, maker's marks ("Made in Italy"),
//  the shallow turning marks on the outside, and the nickel plating
//  thickness.  The finish is applied by the wrapper .scad file.
//
//  Coordinate system:
//      origin  centre of the coupling, on the through axis
//      +Z      first G 3/4" port, face at Z = +L / 2
//      -Z      second G 3/4" port, face at Z = -L / 2
//
//  Units: mm.
// ============================================================================

$fn = 72;
EPS = 0.05;

// ----------------------------------------------------------------------------
//  ISO 228-1 (BSPP) nominal thread (major) diameters, mm
// ----------------------------------------------------------------------------
function stout_thread_d(size) =
    size == "1/8"   ?  9.728 :
    size == "1/4"   ? 13.157 :
    size == "3/8"   ? 16.662 :
    size == "1/2"   ? 20.955 :
    size == "3/4"   ? 26.441 :
    size == "1"     ? 33.249 :
    size == "1 1/4" ? 41.910 :
    size == "1 1/2" ? 47.803 :
    size == "2"     ? 59.614 : 0;

// ----------------------------------------------------------------------------
//  ISO 228-1 (BSPP) thread root (minor) diameters, mm
// ----------------------------------------------------------------------------
function stout_thread_minor_d(size) =
    size == "1/8"   ?  8.566 :
    size == "1/4"   ? 11.445 :
    size == "3/8"   ? 14.950 :
    size == "1/2"   ? 18.631 :
    size == "3/4"   ? 24.117 :
    size == "1"     ? 30.291 :
    size == "1 1/4" ? 38.952 :
    size == "1 1/2" ? 44.845 :
    size == "2"     ? 56.656 : 0;

// ----------------------------------------------------------------------------
//  ISO 228-1 (BSPP) pitch, mm
// ----------------------------------------------------------------------------
function stout_thread_pitch(size) =
    size == "1/8"   ? 0.907 :
    size == "1/4"   ? 1.337 :
    size == "3/8"   ? 1.337 :
    size == "1/2"   ? 1.814 :
    size == "3/4"   ? 1.814 :
    size == "1"     ? 2.309 :
    size == "1 1/4" ? 2.309 :
    size == "1 1/2" ? 2.309 :
    size == "2"     ? 2.309 : 0;

// ----------------------------------------------------------------------------
//  Helical thread groove as a closed trapezoidal ribbon swept along +Z.
//  The section lies in a radial plane and is wide enough in Z to read as a
//  real thread crest.  Same construction as the STOUT elbow libraries.
// ----------------------------------------------------------------------------
module stout_helical_groove(l, r_in, r_out, pitch, width,
                            phase = 0, steps_per_turn = 64) {
    turns = l / pitch;
    steps = max(8, ceil(turns * steps_per_turn));
    w2    = width / 2;

    pts = [for (j = [0 : steps])
        let(z = l * j / steps,
            a = 360 * turns * j / steps + phase)
        for (q = [[r_in, z - w2],
                  [r_out, z - w2 * 0.55],
                  [r_out, z + w2 * 0.55],
                  [r_in, z + w2]])
            [q[0] * cos(a), q[0] * sin(a), q[1]]
    ];

    faces = concat(
        [for (j = [0 : steps - 1])
            for (k = [0 : 3])
                let(a = j * 4 + k,
                    b = j * 4 + (k + 1) % 4,
                    c = (j + 1) * 4 + (k + 1) % 4,
                    d = (j + 1) * 4 + k)
                    each [[a, b, c], [a, c, d]]],
        [[3, 2, 1, 0],
         [steps * 4, steps * 4 + 1,
          steps * 4 + 2, steps * 4 + 3]]
    );

    polyhedron(points = pts, faces = faces, convexity = 8);
}

// ----------------------------------------------------------------------------
//  Internal BSPP thread cut, built along +Z.  The bore is at the thread root
//  diameter; the helical groove opens it out to the crest.  Used from one
//  mouth to the other, so the coupling is threaded straight through.
// ----------------------------------------------------------------------------
module stout_female_thread_cut(l, d_major, d_minor, pitch) {
    r_root  = d_minor / 2;
    r_crest = d_major / 2;

    union() {
        cylinder(h = l + EPS, r = r_root);

        translate([0, 0, -EPS])
            stout_helical_groove(l + 2 * EPS, r_root - 0.25,
                                 r_crest + EPS, pitch,
                                 width = pitch * 0.48);
    }
}

// ----------------------------------------------------------------------------
//  Thread-mouth countersink, built along +Z from the face at Z = 0 inward:
//  the opening is widest at the face and narrows to the thread crest.
// ----------------------------------------------------------------------------
module stout_mouth_chamfer(ch, d_major) {
    cylinder(h = ch + EPS, r1 = d_major / 2 + ch, r2 = d_major / 2);
}

// ----------------------------------------------------------------------------
//  Plain outer body, built along Z from -l/2 to +l/2, with 45 deg chamfers on
//  the two end edges.
// ----------------------------------------------------------------------------
module stout_coupling_body(l, od, ch) {
    r = od / 2;

    rotate_extrude(convexity = 4)
        polygon([
            [0, -l / 2],
            [r - ch, -l / 2],
            [r, -l / 2 + ch],
            [r, l / 2 - ch],
            [r - ch, l / 2],
            [0, l / 2]
        ]);
}

// ----------------------------------------------------------------------------
//  Equal female/female straight coupling ("муфта ВВ").
//
//      l           overall length
//      od          outside diameter
//      d_major     thread crest diameter
//      d_minor     thread root diameter
//      pitch       thread pitch
//      edge_ch     chamfer on the outer end edges
//      mouth_ch    thread entry countersink at both faces
// ----------------------------------------------------------------------------
module stout_coupling_ff(l, od, d_major, d_minor, pitch,
                         edge_ch = 1.0, mouth_ch = 1.2) {
    difference() {
        stout_coupling_body(l, od, edge_ch);

        // Full-length internal thread.
        translate([0, 0, -l / 2 - EPS])
            stout_female_thread_cut(l + 2 * EPS, d_major, d_minor, pitch);

        // Mouth countersinks, one at each face, cutting inward.
        translate([0, 0, l / 2]) rotate([180, 0, 0])
            stout_mouth_chamfer(mouth_ch, d_major);
        translate([0, 0, -l / 2])
            stout_mouth_chamfer(mouth_ch, d_major);
    }
}

// ============================================================================
//  STOUT SFT-0006-003434 - Муфта ВВ 3/4" (никелированная)
//  Model: stout-0006-003434-mufta-vv-l30-f34-f34
// ============================================================================

// G 3/4" ports, faces at Z = +/-L/2
MUF_D      = stout_thread_d("3/4");        // 26.441  thread crest
MUF_DM     = stout_thread_minor_d("3/4");  // 24.117  thread root
MUF_P      = stout_thread_pitch("3/4");    // 1.814   pitch
MUF_L      = 30;                           // overall length
MUF_OD     = 32.0;                         // outside diameter (photo/mass)
MUF_EDGE_CH = 0.8;                         // outer edge chamfer
MUF_MOUTH_CH = 0.6;                        // thread entry countersink
MUF_MASS   = 0.078;                        // catalogue mass, kg

module stout_mufta_f34_f34() {
    stout_coupling_ff(MUF_L, MUF_OD, MUF_D, MUF_DM, MUF_P,
                      edge_ch = MUF_EDGE_CH,
                      mouth_ch = MUF_MOUTH_CH);
}
