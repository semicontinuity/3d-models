// ============================================================================
//  REHAU RAUTITAN MX - wall elbow / water socket 16 x Rp 1/2
//  Library
//
//  Product:  REHAU "Водорозетка РЕХАУ с внутр. резьбой 16-Rp 1/2 MX",
//            art. 11001 109663.  A cast-brass wall elbow ("water socket") for
//            RAUTITAN MX pipework: one PEX 16 expansion spigot, one Rp 1/2
//            female threaded socket, and a two-hole mounting flange for
//            screwing the fitting to a wall or a mounting rail.
//
//  Finish:   bare cast brass, not plated.
//
//  Dimensions
//  ----------
//  Retail data for the product:
//
//      envelope                58 x 54 x 41 mm
//      mass                    0.116 kg
//
//  The retail data do not dimension the individual features.  The following
//  values were estimated from the product photographs, using the Rp 1/2
//  thread crest (20.955 mm) as the scale reference:
//
//      socket face to PEX axis                29.0
//      PEX spigot tip beyond PEX axis         42.9
//      socket body outside diameter           29.3
//      socket face rim outside diameter       30.2
//      socket rim length                       2.6
//      Rp 1/2 threaded depth                  11.8
//      mounting flange width (across ears)    54.0
//      mounting flange thickness               4.6
//      mounting hole centres, across          41.8  (at Y = +/-20.9)
//      mounting hole diameter                  6.2
//      flange top above PEX axis              12.0
//      cast elbow body envelope               30.0 x 28.8 x 18.4
//      PEX collar outside diameter            23.7
//      PEX collar length                       5.0
//      PEX barb crest diameter                16.9
//      PEX spigot bore                        13.1
//
//  Threads are to ISO 228-1 (BSPP, parallel):
//
//      Rp 1/2  major diameter                 20.955
//              minor diameter                 18.631
//              pitch                           1.814
//
//  Shape of the body
//  -----------------
//  The socket barrel is one turned/cast profile from the threaded mouth up
//  to the cast elbow mass.  The elbow mass itself is a squashed ellipsoid,
//  broad across the socket axis and shallow along it, so the transition from
//  the barrel to the horizontal PEX leg reads as a single cast surface.
//
//  The mounting flange is a flat plate normal to the socket axis, spanning
//  +/-Y.  Its ears are round with chamfered through-holes; the middle of the
//  plate is wider than the ears and blends into the elbow body.
//
//  The PEX end is an expansion-style spigot: a cast boss, a polished collar,
//  four rounded barb rings and a short plain land at the tip.  The bore is
//  open through to the elbow.
//
//  Female thread
//  -------------
//  The Rp 1/2 socket is modelled as a real internal thread: the bore is at
//  the thread root (minor) diameter and a helical trapezoidal groove is cut
//  out to the thread crest (major) diameter.  A countersink opens the mouth.
//
//  The blank raised pad on the socket barrel stands in for the cast "REHAU"
//  marking plate.  The cast lettering itself is omitted.
//
//  Simplified / omitted: cast lettering and size markings ("REHAU",
//  "CR 16x2.2"), casting texture, and the exact manufacturer's casting draft.
//
//  Coordinate system:
//      origin      intersection of the socket axis and the PEX spigot axis
//      -Z          Rp 1/2 female socket axis; face at Z = -29, port points -Z
//      +X          PEX 16 spigot axis; tip at X = +42.9, port points +X
//      +Y          across the mounting flange, symmetric about Y = 0
//      flange      normal to Z, from Z = 7.4 to Z = 12.0
//
//  Units: mm.
// ============================================================================

$fn = 96;
EPS = 0.05;

// ----------------------------------------------------------------------------
//  Rp 1/2 female socket, along -Z from the cast body.
// ----------------------------------------------------------------------------
RW_SOCKET_FACE_Z   = -29.0;      // socket face, mouth at -Z
RW_SOCKET_R        = 14.65;      // socket barrel outside radius
RW_SOCKET_RIM_R    = 15.10;      // face rim outside radius
RW_SOCKET_RIM_L    = 2.6;        // length of the face rim
RW_SOCKET_END_Z    = -7.5;       // barrel runs into the elbow mass here

RW_THREAD_MAJOR_D  = 20.955;     // ISO 228-1 Rp 1/2, thread crest
RW_THREAD_MINOR_D  = 18.631;     // ISO 228-1 Rp 1/2, thread root
RW_THREAD_PITCH    = 1.814;      // ISO 228-1 Rp 1/2
RW_THREAD_DEPTH    = 11.8;       // threaded depth
RW_THREAD_MOUTH_CH = 1.15;       // 45 deg countersink at the mouth
RW_THREAD_STEP_L   = 2.0;        // cone from thread runout into the waterway
RW_SOCKET_STEP_Z   = RW_SOCKET_FACE_Z + RW_THREAD_DEPTH;

// ----------------------------------------------------------------------------
//  Two-hole mounting flange, normal to the socket axis.
// ----------------------------------------------------------------------------
RW_FLANGE_Z0       = 7.4;        // underside, toward the body
RW_FLANGE_Z1       = 12.0;       // top face
RW_FLANGE_T        = RW_FLANGE_Z1 - RW_FLANGE_Z0;
RW_FLANGE_HALF_X   = 8.4;        // half-width of the central bar along X
RW_FLANGE_END_R    = 6.1;        // ear radius
RW_EAR_HOLE_R      = 3.1;        // mounting hole radius
RW_EAR_HOLE_Y      = 20.9;       // hole centres, symmetric in Y
RW_EAR_CH          = 0.55;       // countersink/chamfer on the holes

// ----------------------------------------------------------------------------
//  Cast elbow mass: squashed ellipsoid around the corner.
// ----------------------------------------------------------------------------
RW_BODY_C          = [0, 0, 2.1];
RW_BODY_RX         = 15.0;
RW_BODY_RY         = 14.4;
RW_BODY_RZ         = 9.2;

// ----------------------------------------------------------------------------
//  PEX 16 expansion spigot, along +X at Z = 0.
// ----------------------------------------------------------------------------
RW_PEX_Z           = 0.0;
RW_PEX_BOSS_X      = 13.0;       // cast boss ends here
RW_PEX_BOSS_R      = 10.4;
RW_PEX_ROOT_R      = 12.0;

RW_PEX_COLLAR_X0   = 13.0;       // polished collar
RW_PEX_COLLAR_L    = 5.0;
RW_PEX_COLLAR_R    = 11.85;

RW_BARB_X0         = 17.4;       // first barb ring
RW_BARB_X1         = 38.0;       // end of the barbed section
RW_BARB_CORE_R     = 7.05;
RW_BARB_CREST_R    = 8.45;
RW_BARB_TIP_X      = 42.9;       // spigot tip
RW_PIPE_BORE_R     = 6.55;
RW_N_BARBS         = 4;

// ----------------------------------------------------------------------------
//  Waterway through the bend.
// ----------------------------------------------------------------------------
RW_WATERWAY_R          = 6.55;
RW_WATERWAY_SPHERE_R   = 6.90;

// ----------------------------------------------------------------------------
//  Retail data, for the wrapper echo and documentation.
// ----------------------------------------------------------------------------
RW_ENVELOPE_L      = 58.0;       // X, socket rim to spigot tip
RW_ENVELOPE_W      = 54.0;       // Y, across the flange ears
RW_ENVELOPE_H      = 41.0;       // Z, socket face to flange top
RW_MASS            = 0.116;      // catalogue mass, kg

// ----------------------------------------------------------------------------
//  Mounting flange outline in the XY plane: two round ears on a tapered bar.
// ----------------------------------------------------------------------------
module rw_flange_outline() {
    hull() {
        translate([0,  RW_EAR_HOLE_Y]) circle(r = RW_FLANGE_END_R);
        translate([0, -RW_EAR_HOLE_Y]) circle(r = RW_FLANGE_END_R);
        square([2 * RW_FLANGE_HALF_X,
                2 * (RW_EAR_HOLE_Y - RW_FLANGE_END_R)],
               center = true);
    }
}

// ----------------------------------------------------------------------------
//  Raised cast marking pad on the -Y side of the socket barrel.  The pad is
//  sunk deeply enough that its back face remains inside the curved barrel
//  over its whole width, so no edge is left floating.
// ----------------------------------------------------------------------------
module rw_marking_pad(zc, w, h, raise = 0.55, embed = 1.4, r = 1.7) {
    translate([0, -RW_SOCKET_R + embed, zc])
        rotate([90, 0, 0])
            linear_extrude(height = raise + embed, convexity = 4)
                offset(r = r)
                    square([w - 2 * r, h - 2 * r], center = true);
}

module rw_marking_pads() {
    translate([0, 0, RW_SOCKET_FACE_Z + 12.9])
        rw_marking_pad(0, 9.6, 11.4);
}

// ----------------------------------------------------------------------------
//  Internal BSPP thread groove as a closed trapezoidal ribbon swept along +Z.
//  This is only the helical part; the straight bore at the minor diameter is
//  cut separately, so CGAL never has to union a twisted polyhedron with a
//  cylinder.
// ----------------------------------------------------------------------------
module rw_helical_groove(l, r_in, r_out, pitch, width,
                         steps_per_turn = 80, phase = 0) {
    turns = l / pitch;
    steps = max(16, ceil(turns * steps_per_turn));
    w2 = width / 2;

    pts = [for (j = [0 : steps])
        let(z = l * j / steps,
            a = 360 * turns * j / steps + phase)
        for (q = [[r_in, z - w2],
                  [r_out, z - w2 * 0.56],
                  [r_out, z + w2 * 0.56],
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
//  Socket barrel: one closed outer profile from the mouth rim to the cast
//  body, built about the Z axis.
// ----------------------------------------------------------------------------
module rw_socket_barrel() {
    rotate_extrude(convexity = 8)
        polygon([
            [0, RW_SOCKET_FACE_Z],
            [RW_SOCKET_RIM_R - 0.55, RW_SOCKET_FACE_Z],
            [RW_SOCKET_RIM_R, RW_SOCKET_FACE_Z + 0.55],
            [RW_SOCKET_RIM_R, RW_SOCKET_FACE_Z + RW_SOCKET_RIM_L - 0.35],
            [RW_SOCKET_RIM_R - 0.35, RW_SOCKET_FACE_Z + RW_SOCKET_RIM_L],
            [RW_SOCKET_R + 0.45, RW_SOCKET_FACE_Z + RW_SOCKET_RIM_L],
            [RW_SOCKET_R, RW_SOCKET_FACE_Z + RW_SOCKET_RIM_L + 0.45],
            [RW_SOCKET_R, RW_SOCKET_END_Z - 0.8],
            [RW_SOCKET_R - 0.8, RW_SOCKET_END_Z],
            [0, RW_SOCKET_END_Z]
        ]);
}

module rw_elbow_mass() {
    translate(RW_BODY_C)
        scale([RW_BODY_RX, RW_BODY_RY, RW_BODY_RZ])
            sphere(r = 1.0, $fn = 128);

    // A short cast neck ties the barrel into the elbow mass.
    translate([0, 0, RW_SOCKET_END_Z - 1.0])
        cylinder(h = 5.0, r1 = RW_SOCKET_R, r2 = RW_SOCKET_R - 0.15,
                 $fn = 120);
}

// ----------------------------------------------------------------------------
//  Socket cut: straight bore at the thread root, helical groove to the crest,
//  mouth countersink, runout relief, and a cone into the waterway.
// ----------------------------------------------------------------------------
module rw_socket_cut() {
    // Minor-diameter bore.
    translate([0, 0, RW_SOCKET_FACE_Z - EPS])
        cylinder(h = RW_THREAD_DEPTH + 2 * EPS,
                 r = RW_THREAD_MINOR_D / 2, $fn = 120);

    // Female Rp 1/2 helical thread groove.
    translate([0, 0, RW_SOCKET_FACE_Z])
        rw_helical_groove(RW_THREAD_DEPTH + 0.55,
                          RW_THREAD_MINOR_D / 2 - 0.25,
                          RW_THREAD_MAJOR_D / 2 + 0.35,
                          RW_THREAD_PITCH, RW_THREAD_PITCH * 0.52);

    // Entry chamfer.
    translate([0, 0, RW_SOCKET_FACE_Z - EPS])
        cylinder(h = RW_THREAD_MOUTH_CH + EPS,
                 r1 = RW_THREAD_MAJOR_D / 2 + RW_THREAD_MOUTH_CH,
                 r2 = RW_THREAD_MAJOR_D / 2, $fn = 120);

    // Relief at the thread runout.
    translate([0, 0, RW_SOCKET_STEP_Z - 0.55])
        cylinder(h = 0.55 + EPS,
                 r = RW_THREAD_MAJOR_D / 2 + 0.4, $fn = 96);

    // Cone from the socket into the waterway.
    translate([0, 0, RW_SOCKET_STEP_Z])
        cylinder(h = RW_THREAD_STEP_L + EPS,
                 r1 = RW_THREAD_MAJOR_D / 2 + 0.4,
                 r2 = RW_WATERWAY_R, $fn = 96);
}

// ----------------------------------------------------------------------------
//  Mounting flange: a plate with chamfered top/bottom edges and a chamfered
//  through-hole in each ear.  The countersink is on the room side only; the
//  wall side is left plain.
// ----------------------------------------------------------------------------
module rw_flange_plate() {
    difference() {
        hull() {
            translate([0, 0, RW_FLANGE_Z0])
                linear_extrude(height = EPS, convexity = 8)
                    offset(delta = -0.9) rw_flange_outline();
            translate([0, 0, RW_FLANGE_Z0 + 0.9])
                linear_extrude(height = EPS, convexity = 8)
                    rw_flange_outline();
            translate([0, 0, RW_FLANGE_Z1 - 0.9])
                linear_extrude(height = EPS, convexity = 8)
                    rw_flange_outline();
            translate([0, 0, RW_FLANGE_Z1])
                linear_extrude(height = EPS, convexity = 8)
                    offset(delta = -0.9) rw_flange_outline();
        }

        for (sy = [-1, 1])
            translate([0, sy * RW_EAR_HOLE_Y, 0]) {
                translate([0, 0, RW_FLANGE_Z0 - EPS])
                    cylinder(h = RW_FLANGE_T + 2 * EPS, r = RW_EAR_HOLE_R,
                             $fn = 48);
                translate([0, 0, RW_FLANGE_Z0 - EPS])
                    cylinder(h = RW_EAR_CH + EPS,
                             r1 = RW_EAR_HOLE_R + RW_EAR_CH,
                             r2 = RW_EAR_HOLE_R, $fn = 48);
            }
    }
}

// ----------------------------------------------------------------------------
//  PEX spigot: cast boss, polished collar, four barbs, plain tip land.
// ----------------------------------------------------------------------------
module rw_pex_boss() {
    hull() {
        translate([0, 0, RW_PEX_Z])
            rotate([0, 90, 0])
                cylinder(h = EPS, r = RW_PEX_ROOT_R, $fn = 120);
        translate([RW_PEX_BOSS_X - 2.5, 0, RW_PEX_Z])
            rotate([0, 90, 0])
                cylinder(h = EPS, r = RW_PEX_BOSS_R, $fn = 120);
    }

    translate([RW_PEX_BOSS_X - 2.0, 0, RW_PEX_Z])
        rotate([0, 90, 0])
            cylinder(h = 2.3, r1 = RW_PEX_BOSS_R,
                     r2 = RW_PEX_BOSS_R + 0.7, $fn = 120);
}

module rw_pex_collar() {
    rotate([0, 90, 0])
        translate([0, 0, RW_PEX_COLLAR_X0])
            rotate_extrude(convexity = 8)
                polygon([
                    [6.20, 0.00],
                    [8.80, 0.00],
                    [10.10, 0.25],
                    [11.20, 0.95],
                    [RW_PEX_COLLAR_R, 1.95],
                    [RW_PEX_COLLAR_R, 3.35],
                    [11.30, 4.20],
                    [10.25, 4.75],
                    [8.60, RW_PEX_COLLAR_L],
                    [6.20, RW_PEX_COLLAR_L]
                ]);
}

module rw_pex_barbs() {
    translate([RW_BARB_X0 - 0.7, 0, RW_PEX_Z])
        rotate([0, 90, 0])
            cylinder(h = RW_BARB_TIP_X - RW_BARB_X0 + 0.7,
                     r = RW_BARB_CORE_R, $fn = 120);

    barb_len = (RW_BARB_X1 - RW_BARB_X0) / RW_N_BARBS;
    for (i = [0 : RW_N_BARBS - 1]) {
        x0 = RW_BARB_X0 + i * barb_len;
        translate([x0, 0, RW_PEX_Z])
            rotate([0, 90, 0])
                rotate_extrude(convexity = 8)
                    polygon([
                        [RW_BARB_CORE_R - 0.25, 0.05],
                        [RW_BARB_CORE_R + 0.20, 0.35],
                        [RW_BARB_CREST_R - 0.30, 0.95],
                        [RW_BARB_CREST_R, 1.70],
                        [RW_BARB_CREST_R, barb_len - 1.80],
                        [RW_BARB_CREST_R - 0.30, barb_len - 1.05],
                        [RW_BARB_CORE_R + 0.20, barb_len - 0.45],
                        [RW_BARB_CORE_R - 0.25, barb_len - 0.10]
                    ]);
    }

    // Rounded end land and a soft lip at the tip.
    translate([RW_BARB_X1 - 0.7, 0, RW_PEX_Z])
        rotate([0, 90, 0])
            cylinder(h = RW_BARB_TIP_X - RW_BARB_X1 + 0.7,
                     r1 = RW_BARB_CREST_R, r2 = 8.05, $fn = 120);
}

module rw_pex_end() {
    union() {
        rw_pex_boss();
        rw_pex_collar();
        rw_pex_barbs();
    }
}

module rw_pex_cut() {
    translate([RW_PEX_BOSS_X - 1.0, 0, RW_PEX_Z])
        rotate([0, 90, 0])
            cylinder(h = RW_BARB_TIP_X - RW_PEX_BOSS_X + 1.0 + EPS,
                     r = RW_PIPE_BORE_R, $fn = 120);

    // Chamfer at the pipe entry.
    translate([RW_BARB_TIP_X - 0.9, 0, RW_PEX_Z])
        rotate([0, 90, 0])
            cylinder(h = 1.0 + EPS,
                     r1 = RW_PIPE_BORE_R,
                     r2 = RW_PIPE_BORE_R + 1.0, $fn = 120);
}

// ----------------------------------------------------------------------------
//  Complete wall elbow.
// ----------------------------------------------------------------------------
module rehau_vodorozetka_16_rp12() {
    difference() {
        union() {
            rw_socket_barrel();
            rw_elbow_mass();
            rw_flange_plate();
            rw_pex_end();
            rw_marking_pads();
        }

        rw_socket_cut();

        // Waterway from the socket step to the elbow.
        translate([0, 0, RW_SOCKET_STEP_Z + RW_THREAD_STEP_L - 0.1])
            cylinder(h = -RW_SOCKET_STEP_Z - RW_THREAD_STEP_L + 0.6,
                     r = RW_WATERWAY_R, $fn = 96);

        // Rounded elbow corner.  Slightly larger than the bores, so the flat
        // end of the horizontal bore is buried inside the sphere.
        sphere(r = RW_WATERWAY_SPHERE_R, $fn = 72);

        // Waterway into the PEX bore.
        translate([0, 0, RW_PEX_Z])
            rotate([0, 90, 0])
                cylinder(h = RW_PEX_BOSS_X + 1.0, r = RW_WATERWAY_R,
                         $fn = 96);

        rw_pex_cut();
    }
}
