// ============================================================================
//  STOUT type SFT threaded brass fittings - female/female 90 deg elbow
//  Library
//
//  Product:  STOUT "Угольник ВВ" (elbow, female x female), type SFT,
//            cast brass CW617N (CuZn40Pb2), PN 16, medium water / glycol
//            mixtures up to 30 %, -30 ... +120 °C, threads to ISO 228-1
//            (BSPP, parallel).
//
//  Article modelled here:  SFT-0013-003412, "Угольник ВВ 3/4" x 1/2""
//
//  Dimensions from the STOUT technical passport "Фитинги резьбовые латунные,
//  тип SFT", section "УГОЛЬНИК ПЕРЕХОДНОЙ С ВНУТРЕННЕЙ РЕЗЬБОЙ"
//  (ред. 2, 09.07.2019, п. 22; also ред. 5, 13.02.2023, п. 23):
//
//      G   = G 3/4"     large port thread
//      G1  = G 1/2"     small port thread
//      L   = 33.5       axis of the G 1/2" port to the G 3/4" port face
//      H   = 33         axis of the G 3/4" port to the G 1/2" port face
//      mass = 0.115 kg  (catalogue value; not used to drive the geometry)
//
//  The passport lists the article as "3/4" x 1/2"" and its dimension sketch
//  shows the larger socket on the horizontal (L) leg, so L belongs to the
//  G 3/4" port and H to the G 1/2" port.
//
//  The passport only dimensions L, H and the thread sizes.  The remaining
//  dimensions below were estimated from the product photographs, at the
//  proportions of a slim cast brass fitting: the corner is a bent pipe
//  ("knee") noticeably smaller than either socket, the sockets flare from it,
//  the rims stand proud and the walls just cover the thread crests:
//
//      socket outside diameter at the neck D 28.6 (G 3/4" end)
//                                           D 24.2 (G 1/2" end)
//      knee outside diameter                D 19.5 (about 60 % of the G 3/4"
//                                           collar and 80 % of the G 1/2"
//                                           socket, as in the photographs)
//      bend centre-line radius              14 (cast bend; the inner crotch
//                                           radius is then 4.25)
//      collar (face rim) diameter           D 32.5 (G 3/4" end)
//                                           D 27.0 (G 1/2" end)
//      collar length                        4.2, 1.1 chamfer on the face edge
//      concave fillet at the collar base     1.2
//      threaded depth                       13   (G 3/4"),  12  (G 1/2")
//      waterway through the bend            15.5 (about the G 1/2" nominal
//                                           bore); each socket steps up to
//                                           its thread crest over 2.5 mm
//
//  The cast body at the bend is a quarter torus: a pipe of the knee diameter
//  bent on a 14 mm centre-line radius, joining the two port axes.  Each socket
//  leaves the knee as a short tangential flare (smootherstep) and grows into its
//  cylindrical socket, so the knee is the narrowest part of the body between
//  the two proud rims, as in the photographs.  The threaded sockets are plain
//  bores at the thread crest diameter.
//
//  Modelled: the two socket flares with their face collars and collar chamfers,
//  the cast knee at the bend, plain bores at the thread crest diameter, the
//  steps from both thread bores down to the waterway and the thread entry
//  chamfers.
//
//  Simplified / omitted: the thread helix (bores are plain cylinders at the
//  crest diameter), the casting texture, the maker's marks, the nickel or
//  chrome plating of the plated variants.
//
//  Coordinate system:
//      origin  intersection of the two port axes (the "corner")
//      +X      G 3/4" port axis, face at X = +L1, i.e. the port points +X
//      -Z      G 1/2" port axis, face at Z = -L2, i.e. the port points -Z
//      +Y      across the bend, the fitting is symmetric about Y = 0
//
//  Units: mm.
// ============================================================================

$fn = 64;
EPS = 0.05;

// ----------------------------------------------------------------------------
//  ISO 228-1 (BSPP) nominal thread diameters, mm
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
//  Outer radius of a socket flare at distance t from the knee.
//  Smootherstep from the knee radius to the socket radius: tangent to the knee
//  at t = 0 and tangent to the socket at t = h, with matching curvature at both
//  ends, so the cast swell has no visible seam where it leaves the knee.
// ----------------------------------------------------------------------------
function stout_neck_r(t, h, r_knee, r_socket) =
    let (u = min(max(t / max(h, 1e-6), 0), 1))
    r_knee + (r_socket - r_knee) * u * u * u * (u * (6 * u - 15) + 10);

// ----------------------------------------------------------------------------
//  Quarter-torus knee: a pipe of radius r_tube bent on a centre-line radius
//  r_bend.  It runs from the G 3/4" axis (+X) to the G 1/2" axis (-Z), the
//  bend centre sitting at (r_bend, 0, -r_bend).  The torus is swept a little
//  past 90 deg at both ends ("lead") so that it penetrates the socket flares;
//  this keeps the union free of coincident faces and leaves the crotch a
//  clean cast blend instead of a curled lip.
// ----------------------------------------------------------------------------
module stout_bend(r_bend, r_tube, lead = 10) {
    translate([r_bend, 0, -r_bend])
        rotate([0, -90, 0])
        rotate([0, lead, 0])
        rotate([90, 0, 0])
        rotate_extrude(angle = 90 + 2 * lead, convexity = 4)
        translate([r_bend, 0])
        circle(r = r_tube);
}

// ----------------------------------------------------------------------------
//  One socket boss, built along +Z from the knee (Z = 0) to the face (Z = l):
//  a tangential flare from the knee radius up to the socket radius, a
//  cylindrical section, a concave fillet into the flat back face of the
//  collar, the collar and the face chamfer.
// ----------------------------------------------------------------------------
module stout_boss(l, od, r_knee, rim, rim_w, rim_ch, neck_l, fillet_r,
                  profile_n = 24) {
    h  = l - rim_w;                    // back face of the collar
    rn = od / 2;                       // socket radius
    rr = rim / 2;
    f  = min(fillet_r, rr - rn);       // concave fillet at the collar base
    tf = max(h - f, 0);
    hn = min(neck_l, tf);              // end of the flare

    profile = concat(
        [for (i = [0:profile_n]) let (t = hn * i / profile_n)
             [stout_neck_r(t, hn, r_knee, rn), t]],
        (hn < tf ? [[rn, tf]] : []),
        [for (i = [1:5]) let (a = 180 - 90 * i / 5)
             [rn + f + f * cos(a), tf + f * sin(a)]],
        [[rr, h],
         [rr, l - rim_ch],
         [rr - rim_ch, l]]
    );

    rotate_extrude(angle = 360)
        polygon(concat([[0, 0]], profile, [[0, l]]));
}

// ----------------------------------------------------------------------------
//  Female/female 90 deg elbow.
//
//      d1, l1, od1, rim1, depth1   larger port on +X: thread crest, face
//                                   distance, socket OD at the neck, collar
//                                   OD, threaded depth
//      d2, l2, od2, rim2, depth2   smaller port on -Z, same fields
//
//      knee_d      knee outside diameter (the narrow bend between the ports)
//      bend_r      bend centre-line radius
//      neck_l      length of the flare from the knee to the socket cylinder
//      rim_w       collar length along the port axis
//      rim_ch      chamfer on the collar's face edge
//      fillet_r    concave fillet at the back face of the collar
//      mouth_ch    thread entry chamfer
//      step_l      socket thread bore to waterway step
//      passage_d   waterway diameter (default: the smaller thread crest)
//      profile_n   flare sampling, higher values give a smoother flare
// ----------------------------------------------------------------------------
module stout_elbow_ff(d1, l1, od1, rim1, depth1,
                      d2, l2, od2, rim2, depth2,
                      knee_d = 19.5, bend_r = 14, neck_l = 6,
                      rim_w = 4.2, rim_ch = 1.1, fillet_r = 1.2,
                      mouth_ch = 1.0, step_l = 2.5,
                      passage_d = 0, profile_n = 24) {

    pd = passage_d > 0 ? passage_d : min(d1, d2);
    rk = knee_d / 2;
    rb = bend_r;
    lb1 = l1 - rb;                     // flare length, G 3/4" leg
    lb2 = l2 - rb;                     // flare length, G 1/2" leg

    difference() {
        union() {
            // Cast knee: bent pipe, narrowest part of the body.
            stout_bend(rb, rk);

            // Larger port: flare and collar, +X
            translate([rb, 0, 0]) rotate([0, 90, 0])
                stout_boss(lb1, od1, rk, rim1, rim_w, rim_ch,
                           neck_l, fillet_r, profile_n);

            // Smaller port: flare and collar, -Z
            translate([0, 0, -rb]) rotate([180, 0, 0])
                stout_boss(lb2, od2, rk, rim2, rim_w, rim_ch,
                           neck_l, fillet_r, profile_n);
        }

        // --- waterway -----------------------------------------------------
        // Bore follows the knee: the same quarter torus, smaller.
        stout_bend(rb, pd / 2);

        // Larger socket, +X: waterway, step up to the thread bore, thread
        // bore and mouth chamfer.
        translate([rb - 1, 0, 0]) rotate([0, 90, 0])
            cylinder(h = l1 - depth1 - step_l - rb + 1.5, r = pd / 2);
        translate([l1 - depth1 - step_l, 0, 0]) rotate([0, 90, 0])
            cylinder(h = step_l + EPS, r1 = pd / 2, r2 = d1 / 2);
        translate([l1 - depth1, 0, 0]) rotate([0, 90, 0])
            cylinder(h = depth1 + EPS, d = d1);
        translate([l1 - mouth_ch, 0, 0]) rotate([0, 90, 0])
            cylinder(h = mouth_ch + EPS, r1 = d1 / 2, r2 = d1 / 2 + mouth_ch);

        // Smaller socket, -Z: waterway, step up to the thread bore, thread
        // bore and mouth chamfer.
        translate([0, 0, -(rb - 1)]) rotate([180, 0, 0])
            cylinder(h = l2 - depth2 - step_l - rb + 1.5, r = pd / 2);
        translate([0, 0, -(l2 - depth2)])
            cylinder(h = step_l + EPS, r1 = d2 / 2, r2 = pd / 2);
        translate([0, 0, -l2])
            cylinder(h = depth2 + EPS, d = d2);
        translate([0, 0, -l2])
            cylinder(h = mouth_ch + EPS, r1 = d2 / 2 + mouth_ch, r2 = d2 / 2);
    }
}

// ============================================================================
//  STOUT SFT-0013-003412 - Угольник ВВ 3/4" x 1/2"
//  Model: stout-0013-003412-ugolnik-vv-l33.5-f34-f12
// ============================================================================

// G 3/4" port, +X
S_D1     = stout_thread_d("3/4");   // 26.441  thread crest diameter
S_L1     = 33.5;                    // axis of the G 1/2" port to the face
S_OD1    = 28.6;                    // socket OD at the neck
S_RIM1   = 32.5;                    // collar diameter - proud rim per photo
S_DEPTH1 = 13;                      // threaded depth

// G 1/2" port, -Z
S_D2     = stout_thread_d("1/2");   // 20.955
S_L2     = 33;                      // axis of the G 3/4" port to the face
S_OD2    = 24.2;                    // socket OD at the neck
S_RIM2   = 27.0;                    // collar diameter - proud rim per photo
S_DEPTH2 = 12;                      // threaded depth

// Shared
S_KNEE_D   = 19.5;                  // knee - smaller than either socket
S_BEND_R   = 14;                    // bend centre-line radius
S_NECK_L   = 6;                     // knee-to-socket flare length
S_RIM_W    = 4.2;                   // collar length at both faces
S_RIM_CH   = 1.1;                   // chamfer on the collar's face edge
S_FILLET_R = 1.2;                   // concave fillet at the collar base
S_MOUTH_CH = 1.0;                   // thread entry chamfer
S_STEP_L   = 2.5;                   // thread bore to waterway step
S_PASS_D   = 15.5;                  // waterway through the knee
S_MASS     = 0.115;                 // catalogue mass, kg

module stout_elbow_f34_f12() {
    stout_elbow_ff(S_D1, S_L1, S_OD1, S_RIM1, S_DEPTH1,
                   S_D2, S_L2, S_OD2, S_RIM2, S_DEPTH2,
                   knee_d = S_KNEE_D, bend_r = S_BEND_R,
                   neck_l = S_NECK_L,
                   rim_w = S_RIM_W, rim_ch = S_RIM_CH,
                   fillet_r = S_FILLET_R,
                   mouth_ch = S_MOUTH_CH, step_l = S_STEP_L,
                   passage_d = S_PASS_D);
}
