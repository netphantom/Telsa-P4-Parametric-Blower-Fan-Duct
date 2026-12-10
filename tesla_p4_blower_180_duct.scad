/*
  Tesla P4 rear blower adapter — compact horizontal 180-degree U duct
  Units: mm

  Geometry intent:
  - Both rectangular terminal openings lie on the SAME vertical plane: X = 0.
  - The two opening normals are opposite (+X and -X).
  - The duct turns 180 degrees in the vertical XZ plane.
  - Both opening centers share the same Y coordinate and differ in Z.
  - Blower opening: fits over the fan outlet, 42.34 x 12.10 inside
    + 1.5 mm fan wall = 45.34 x 15.10 mm.
  - Tesla P4 rear opening: P4 outer body 54 x 18 mm.

  This is a geometric prototype. Mounting details for the PCIe bracket and
  blower housing are intentionally omitted until their real dimensions exist.
*/

$fn = 48;
color("DimGray");

// Real parts (measured)
fan_inner_width  = 42.34;   // fan outlet, inside
fan_inner_height = 12.10;
fan_wall         = 1.5;     // fan outlet wall thickness
p4_outer_width   = 54;      // Tesla P4 body, outside
p4_outer_height  = 18;

// Clear internal opening dimensions of the duct (= outer size of the parts)
blower_width  = fan_inner_width  + 2*fan_wall;   // 45.34
blower_height = fan_inner_height + 2*fan_wall;   // 15.10
p4_width  = p4_outer_width;                      // 54
p4_height = p4_outer_height;                     // 18

// Duct parameters
wall = 2.0;                 // wall thickness
bend_radius = 15.0;         // centerline radius; opening-center spacing = 2*radius
blower_extension = 10.0;   // straight hollow extension at the blower opening
blower_lower_wall_extension = 50.0; // extra X length for the lower wall only
segments = 64;              // higher = smoother bend

// Print on its side (+/-Y face on the bed): the outer side faces of bend,
// collar and plate are made flat and flush with the clip uprights.
flat_sides        = true;
flat_sides_collar = true;   // set false if the thicker collar sides hit the fan housing

show_cutaway = false;       // set true to expose the internal air passage in the preview

// ---- Clip arms (U cradle under the long plate) --------------------------
// Each arm has a foot fused to the edge and TOP of the long plate
// (its underside stays perfectly flat: nothing protrudes below it)
// (blower_lower_wall), rises in +Z along the card flank (+/-Y) up to the top
// of the P4 body (Z = 24) and ends with an inward hook over the card.
enable_clip_arms   = true;
p4_body_y          = p4_outer_width;                       // 54 mm
clip_top_z         = bend_radius + p4_outer_height/2;      // 24 = top of P4 body
clip_clearance     = 0.3;   // hook-to-card top (Z)
pcb_side_extra     = 0;     // v6 used 0.5 (replaced by the v8 groove): extra room per side (Y) — the P4 PCB is wider than the 54 mm body
clip_side_clearance = clip_clearance + pcb_side_extra;   // 0.8 per side, upright-to-card
clip_extra_height  = 0;     // raise uprights/hook (v7 tried 1.5: not wanted)
clip_wrap_extra    = 1.5;   // v7: hook and bottom stop reach 1.5 mm further inward (Y)
// v8: instead of widening the cradle, a groove in each upright for the PCB edge
pcb_groove           = true;
pcb_groove_z         = 20;    // v10: groove lower edge (nominal), ~4 mm below the card top (Z = 24)
pcb_groove_into_duct = 1.0;   // v10: groove continues this far (+X) into the P4 mouth side walls
pcb_groove_height    = 1.5;   // ~PCB thickness
pcb_groove_clearance = 0.3;   // added to the height (split above/below)
pcb_groove_depth     = 0.8;   // into the 2 mm upright (PCB sticks out ~0.5 + 0.3)
p4_clip_zone       = 23;    // free shroud length from the P4 tail (X=0) before the PCB/connector
clip_arm_x         = -p4_clip_zone/2;   // arm center along X, centered in the free zone
clip_arm_span      = 14;    // arm width along X
clip_arm_thickness = 2.0;   // flexing thickness (Y)
clip_foot_overlap  = 3.0;   // how far the foot reaches over the plate top from its edge
clip_hook_depth    = 1.5;   // how far the hook protrudes inward over the card
clip_hook_height   = 1.5;   // hook height; = depth gives a 45-degree ramp (printable on its side)
clip_stop_depth    = 3.0;   // bottom stop: how far it reaches under the card
clip_stop_thick    = 0.4;   // bottom stop: tip thickness (45-degree wedge, printable on its side)
clip_bottom_z      = bend_radius - p4_outer_height/2;  // 6 = underside of P4 body

// Outer half-width of the flat print side (= outer face of the clip uprights).
flat_half_y = p4_body_y/2 + clip_side_clearance + clip_arm_thickness;   // 29.8

// End 0 is blower; end 1 is Tesla P4.
function lerp(a,b,t) = a + (b-a)*t;
function theta(i) = -90 + 180*i/segments;
function width_at(i) = lerp(blower_width, p4_width, i/segments);
function height_at(i) = lerp(blower_height, p4_height, i/segments);
function px(i) = bend_radius*cos(theta(i));
function pz(i) = bend_radius*sin(theta(i));

// A thin rectangular section normal to the local path tangent.
// Local X is the radial width direction; local Y is the tangent direction.
module section(i, outer=false) {
    a = theta(i);
    w = outer ? (flat_sides ? 2*flat_half_y : width_at(i) + 2*wall)
              : width_at(i);
    h = height_at(i) + (outer ? 2*wall : 0);
    step_thickness = 2*bend_radius*sin(90/segments)*1.15 + 0.25;

    // Frame axes: width along Y, path tangent in XZ, height radial in XZ.
    // This keeps each terminal opening on a YZ plane with constant Y center.
    multmatrix([
        [0, -sin(a), cos(a), px(i)],
        [1, 0,       0,      0],
        [0, cos(a),  sin(a), pz(i)],
        [0, 0,       0,      1]
    ])
        cube([w, step_thickness, h], center=true);
}

// Local hulls form a swept solid without globally convex-hulling the U.
module swept_solid(outer=false) {
    union() {
        for (i = [0:segments-1])
            hull() {
                section(i, outer);
                section(i+1, outer);
            }
    }
}

// Clip at X=0 so both terminal faces are exactly coplanar.
module halfspace_clip() {
    translate([500,0,0]) cube([1000,1000,1000], center=true);
}

// Hollow duct: outer swept volume minus inner swept passage, then clipped.
module duct_body() {
    intersection() {
        halfspace_clip();
        difference() {
            swept_solid(true);
            swept_solid(false);
        }
    }
}

// Rectangular collar and passage, lengthened only along X.
module blower_extension_outer() {
    translate([-blower_extension/2, 0, -bend_radius])
        cube([blower_extension,
              (flat_sides && flat_sides_collar) ? 2*flat_half_y : blower_width + 2*wall,
              blower_height + 2*wall], center=true);
}

module blower_extension_void() {
    // Extend the inner cut 1 mm into the bend to keep the passage open.
    translate([-blower_extension/2 + 0.5, 0, -bend_radius])
        cube([blower_extension + 1.0, blower_width, blower_height], center=true);
}

// Continue only the wall opposite the lower side beyond the 10 mm collar.
module blower_lower_wall() {
    translate([-(blower_extension + blower_lower_wall_extension/2), 0,
               -bend_radius + blower_height/2 + wall/2])
        cube([blower_lower_wall_extension, 2*plate_half_y, wall], center=true);
}

plate_half_y = flat_sides ? flat_half_y : blower_width/2 + wall;  // 29.8
plate_bot_z  = -bend_radius + blower_height/2;            // -7.45

// One arm on the +Y side, centered on X = 0, minus the PCB-edge groove.
// The groove goes clip_groove_reach into the upright and also clears the
// foot fillet inboard of it, so the PCB edge can slide in.
module clip_arm() {
    y0 = p4_body_y/2 + clip_side_clearance;
    gz = pcb_groove_z - pcb_groove_clearance/2;
    difference() {
        clip_arm_solid();
        if (pcb_groove)
            translate([-clip_arm_span/2 - 1, y0 - clip_foot_overlap - 0.5, gz])
                cube([clip_arm_span + 2,
                      clip_foot_overlap + 0.5 + pcb_groove_depth,
                      pcb_groove_height + pcb_groove_clearance]);
    }
}

module clip_arm_solid() {
    t   = clip_arm_thickness;
    y0  = p4_body_y/2 + clip_side_clearance;   // inner face of the upright
    z0  = plate_bot_z;                    // foot bottom flush with plate underside
    zt  = clip_top_z + clip_clearance + clip_extra_height;    // underside of the hook
    s   = clip_arm_span;
    // Foot: flush with the plate underside, bridging plate edge to upright
    // (only matters when flat_sides = false and the plate is narrower).
    yf = min(plate_half_y, y0) - 0.01;
    translate([-s/2, yf, z0])
        cube([s, y0 + t - yf, wall]);
    // ...plus a 45-degree fillet on the plate TOP, clip_foot_overlap wide,
    // at the root of the upright (no flat overhang when printed on its side).
    pt = z0 + wall;   // plate top
    rotate([90, 0, 90])
        translate([0, 0, -s/2])
            linear_extrude(height = s)
                polygon([
                    [y0 + 0.01,              pt - 0.01],
                    [y0 - clip_foot_overlap, pt - 0.01],
                    [y0 + 0.01,              pt + clip_foot_overlap]
                ]);
    // Upright along +Z (the PCB groove is cut in clip_arm()).
    translate([-s/2, y0, z0])
        cube([s, t, zt + clip_hook_height - z0]);
    // Bottom stop: ledge under the card (top face at clip_bottom_z), carried
    // only by the upright so the arm keeps its full flex length.
    // 45-degree gusset underneath: printable without supports.
    zb = clip_bottom_z;
    d  = clip_stop_depth + pcb_side_extra + clip_wrap_extra;
    rotate([90, 0, 90])
        translate([0, 0, -s/2])
            linear_extrude(height = s)
                polygon([
                    [y0 + 0.01, zb],
                    [y0 - d,    zb],
                    [y0 - d,    zb - clip_stop_thick],
                    [y0 + 0.01, zb - clip_stop_thick - d - 0.01]
                ]);
    // Hook: flat retaining face downward on the card top,
    // ramp on top so the card snaps in from above.
    rotate([90, 0, 90])
        translate([0, 0, -s/2])
            linear_extrude(height = s)
                polygon([
                    [y0 + 0.01,            zt],
                    [y0 - clip_hook_depth - pcb_side_extra - clip_wrap_extra, zt],
                    [y0 + 0.01,            zt + clip_hook_height]
                ]);
}

// Same groove cut into the side walls of the P4 mouth, from X = 0 to
// pcb_groove_into_duct, open toward the passage.
module pcb_groove_duct() {
    y0 = p4_body_y/2 + clip_side_clearance;
    yi = p4_width/2 - 0.5;   // start inside the passage so the groove is open
    for (m = [0, 1]) mirror([0, m, 0])
        translate([-0.01, yi, pcb_groove_z - pcb_groove_clearance/2])
            cube([pcb_groove_into_duct + 0.01, y0 + pcb_groove_depth - yi,
                  pcb_groove_height + pcb_groove_clearance]);
}

module clip_arms() {
    assert(clip_arm_x + clip_arm_span/2 <= 0 &&
           clip_arm_x - clip_arm_span/2 >= -p4_clip_zone,
           "clip arms fall outside the free zone at the P4 tail");
    translate([clip_arm_x, 0, 0])
        for (m = [0, 1])
            mirror([0, m, 0]) clip_arm();
}

module complete_duct() {
    difference() {
        union() {
            duct_body();
            blower_extension_outer();
            blower_lower_wall();
            if (enable_clip_arms) clip_arms();
        }
        blower_extension_void();
        if (enable_clip_arms && pcb_groove && pcb_groove_into_duct > 0) pcb_groove_duct();
    }
}

if (show_cutaway) {
    // Visual-only half section: removes the upper half to reveal the passage.
    intersection() {
        complete_duct();
        translate([-10,-100,-500]) cube([200,200,500]);
    }
} else {
    complete_duct();
}
