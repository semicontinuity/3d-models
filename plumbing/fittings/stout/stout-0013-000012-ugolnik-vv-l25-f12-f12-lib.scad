// ============================================================================
//  STOUT type SFT threaded brass fittings - female/female 90 deg elbow
//  Library
//
//  Product:  STOUT "Угольник ВВ" (elbow, female x female), type SFT,
//            cast brass CW617N (CuZn40Pb2), PN 16, medium water / glycol
//            mixtures up to 30 %, -30 ... +120 °C, threads to ISO 228-1
//            (BSPP, parallel).
//
//  Article modelled here:  SFT-0013(14)-000012, "Угольник ВВ 1/2""
//            (0013 = bare brass, (14) = nickel-plated; same body, two
//            finishes).  Both ports are female, i.e. the threads are cut
//            inside the sockets.
//
//  Dimensions from the STOUT technical passport "Фитинги резьбовые латунные,
//  тип SFT", section 22 "УГОЛЬНИК РАВНОПРОХОДНОЙ С ВНУТРЕННЕЙ РЕЗЬБОЙ"
//  (ред. 5, 13.02.2023):
//
//      G    = G 1/2"    thread size, both ports
//      L    = 25        axis to one face
//      H    = 25        axis to the other face (equal here)
//      mass = 0.072 kg  (catalogue value; not used to drive the geometry)
//
//  Shape of the cast body
//  ----------------------
//  Two cylinders of the socket diameter whose axes meet at right angles at
//  the origin, plus a sphere of the same radius centred on the origin.  The
//  sphere closes the outer corner with a smooth quarter-ball and buries the
//  inner ends of both cylinders, exactly as in the catalogue drawing and
//  photograph.  The waterway is the same three solids at the thread root
//  radius, so the outer wall of the bend is a smooth ball too.
//
//  Each face carries a rim built from a short cylinder (the flange band at
//  the face) and a cone (the cast transition down to the socket), with a
//  small chamfer on the outer edge of the face.
//
//  Female threads
//  --------------
//  Each port has an ISO 228-1 BSPP internal thread.  The bore is at the thread
//  root (minor) diameter and a helical trapezoidal groove is cut out to the
//  thread crest (major) diameter.  A 45 deg countersink opens the mouth.
//
//  Simplified / omitted: casting texture, maker's marks and the nickel plating
//  thickness.  The finish is applied by the wrapper .scad file.
//
//  Coordinate system:
//      origin  intersection of the two port axes (the "corner")
//      +X      first G 1/2" port axis, face at X = +25
//      -Z      second G 1/2" port axis, face at Z = -25
//      +Y      across the bend, the fitting is symmetric about Y = 0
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
//  Outer body: two cylinders meeting at the origin plus the corner sphere.
//  Built for the +X and -Z ports; the sphere is the whole outer corner.
// ----------------------------------------------------------------------------
module stout_body(r, l) {
    // +X port
    rotate([0, 90, 0]) cylinder(h = l, r = r);
    // -Z port
    rotate([180, 0, 0]) cylinder(h = l, r = r);
    // outer corner
    sphere(r = r);
}

// ----------------------------------------------------------------------------
//  One face rim, built along +Z from the face at Z = 0 inward to the socket.
//
//      band     length of the cylindrical flange band at the face
//      cone     length of the conical transition down to the socket
//      chamfer  chamfer on the outer edge of the face
// ----------------------------------------------------------------------------
module stout_rim(r_body, r_rim, band, cone, chamfer, overlap = 0.4) {
    rotate_extrude(convexity = 4)
        polygon([
            [0, 0],
            [r_rim - chamfer, 0],
            [r_rim, chamfer],
            [r_rim, band],
            [r_body, band + cone],
            [r_body, band + cone + overlap],
            [0, band + cone + overlap]
        ]);
}

// ----------------------------------------------------------------------------
//  Helical thread groove as a closed trapezoidal ribbon swept along +Z.
//  The section lies in a radial plane and is wide enough in Z to read as a
//  real thread crest.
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
//  Internal BSPP thread cut, built along +Z from the mouth (Z = 0) inward to
//  the socket bottom (Z = l).  The bore is at the thread root diameter; the
//  helical groove opens it out to the crest.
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
//  Equal female/female 90 deg elbow.
//
//      d, depth         thread crest diameter and threaded depth
//      l                face distance from the origin (both ports)
//      body_d, rim_d    socket and face-rim outside diameters
//      d_minor, pitch   thread root diameter and pitch
//      pass_d           waterway diameter
//      band, cone       rim flange length and conical transition length
//      rim_ch           chamfer on the outer face edge
//      mouth_ch         thread entry countersink
// ----------------------------------------------------------------------------
module stout_elbow_ff_equal(d, l, depth,
                            body_d, rim_d, d_minor, pitch,
                            pass_d = 0,
                            band = 2.2, cone = 3.2,
                            rim_ch = 0.9, mouth_ch = 1.0) {

    r_body  = body_d / 2;
    r_rim   = rim_d / 2;
    r_pass  = (pass_d > 0 ? pass_d : d_minor) / 2;
    rim_len = band + cone + 0.4;   // last term overlaps the socket

    difference() {
        // --- cast body -----------------------------------------------------
        union() {
            stout_body(r_body, l);

            // +X face rim, face at X = +l, body side toward -X
            translate([l, 0, 0]) rotate([0, -90, 0])
                stout_rim(r_body, r_rim, band, cone, rim_ch);

            // -Z face rim, face at Z = -l, body side toward +Z
            translate([0, 0, -l])
                stout_rim(r_body, r_rim, band, cone, rim_ch);
        }

        // --- waterway: same cylinders + ball at the thread root ------------
        stout_body(r_pass, l);

        // --- +X port: internal thread and mouth countersink ----------------
        translate([l - depth, 0, 0]) rotate([0, 90, 0])
            stout_female_thread_cut(depth, d, d_minor, pitch);

        translate([l, 0, 0]) rotate([0, -90, 0])
            stout_mouth_chamfer(mouth_ch, d);

        // --- -Z port: internal thread and mouth countersink ----------------
        translate([0, 0, -l])
            stout_female_thread_cut(depth, d, d_minor, pitch);

        translate([0, 0, -l])
            stout_mouth_chamfer(mouth_ch, d);
    }
}

// ============================================================================
//  STOUT SFT-0013(14)-000012 - Угольник ВВ 1/2" (равный)
//  Model: stout-0013-000012-ugolnik-vv-l25-f12-f12
// ============================================================================

// G 1/2" ports, +X and -Z (equal ports)
FF_D      = stout_thread_d("1/2");        // 20.955  thread crest
FF_DM     = stout_thread_minor_d("1/2");  // 18.631  thread root
FF_P      = stout_thread_pitch("1/2");    // 1.814   pitch
FF_L      = 25;                           // axis to face, both ports
FF_DEPTH  = 11.5;                         // threaded depth

// Cast body and rims (estimated from the catalogue drawing and photograph)
FF_BODY_D   = 26.0;                 // socket outside diameter
FF_RIM_D    = 28.4;                 // face rim outside diameter
FF_RIM_BAND = 2.2;                  // cylindrical flange at the face
FF_RIM_CONE = 3.2;                  // conical transition to the socket
FF_RIM_CH   = 0.9;                  // chamfer on the outer face edge
FF_MOUTH_CH = 1.0;                  // thread entry countersink
FF_PASS_D   = 0;                    // 0 = waterway at the thread root
FF_MASS     = 0.072;                // catalogue mass, kg

module stout_elbow_f12_f12() {
    stout_elbow_ff_equal(FF_D, FF_L, FF_DEPTH,
                         FF_BODY_D, FF_RIM_D, FF_DM, FF_P,
                         pass_d = FF_PASS_D,
                         band = FF_RIM_BAND, cone = FF_RIM_CONE,
                         rim_ch = FF_RIM_CH, mouth_ch = FF_MOUTH_CH);
}
