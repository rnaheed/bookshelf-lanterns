/*
================================================================
 * shares controller parameters via include.
 *
 * Copyright (c) 2026 Ross Naheedy
 * Version: 1.0.0
 *
 * SPDX-License-Identifier: CC-BY-NC-SA-4.0
 *
 * Licensed under the Creative Commons Attribution-
 * NonCommercial-ShareAlike 4.0 International License.
 *
 * https://creativecommons.org/licenses/by-nc-sa/4.0/
 *
 * Additional limited commercial permission is granted
 * for the sale of up to four physical products per
 * calendar month, subject to COMMERCIAL_PERMISSION.txt.
 *
 * Commercial redistribution of digital design files
 * is not permitted.
 *
 * Third-party artwork remains subject to its
 * respective copyright and licensing terms.
 *
 * See LICENSE.txt and COMMERCIAL_PERMISSION.txt
 * for complete licensing terms.
 *
 * Project website: https://naheedy.com/ross
 ================================================================
*/
// ---------- Christmas lantern: lantern + independent candy cane pole ----------
// Six gently bowed ribs, a broad base, and an upper bayonet collar.
// Roof tabs enter the collar's vertical pockets, then rotate under a lip.
// The outer ribs and the scene insert share one radial profile.
// All Z values here are measured from the bottom of the lantern body.
function christmas_rib_radius(z) =
    let(t=max(0,min(1,(z-3.5)/(christmas_body_h-5.5))))
    (christmas_body_bottom_d/2+0.25)*(1-t)
    +(christmas_body_top_d/2-1.3)*t
    +1.8*sin(180*t);
// Three straight-push snap catches. The roof ring remains the diffuser stop.
christmas_lock_ring_d = christmas_body_top_d+1.5; // 30.5 mm, room for pegs around diffuser opening
christmas_lock_ring_inner_d = christmas_body_top_d-8.6; // roof: 20.4 mm
// Open the body collar for inserting the diffuser from above.
christmas_body_ring_inner_d = 25.2;
christmas_lock_ring_height = 2.0;
christmas_lock_roof_ring_h = 1.9;
christmas_pin_angles = [0,120,240];
christmas_pin_d = 1.8;
christmas_pin_h = 2.2;
christmas_pin_clearance = 0.20; // diametral clearance, tune after test
christmas_pin_r = 13.85; // supported by 25.2-mm body opening

module christmas_roof_inside_clip(overlap=0.25) {
    translate([0,0,-EPS])
        cylinder(h=christmas_roof_h-christmas_roof_wall+EPS,
                 d1=christmas_body_top_d+7-2*christmas_roof_wall+overlap,
                 d2=christmas_pole_d+5-2*christmas_roof_wall+overlap,$fn=6);
}

// Straight friction-fit pegs, with a slight taper at the tips.
module christmas_alignment_pin() {
    cylinder(d=christmas_pin_d,h=christmas_pin_h-0.45,$fn=40);
    translate([0,0,christmas_pin_h-0.45])
        cylinder(d1=christmas_pin_d,d2=christmas_pin_d-0.45,h=0.45,$fn=40);
}

module christmas_body() {
    ring(christmas_body_bottom_d+3,christmas_body_bottom_d-4,2.2);
    translate([0,0,2.2])
        cylinder(d1=christmas_body_bottom_d+1,d2=christmas_body_bottom_d-1,h=2);
    for(a=[0:360/christmas_spokes:359])
        rotate([0,0,a])
            for(i=[0:23]) {
                z0=3.5+(christmas_body_h-5.5)*i/24;
                z1=3.5+(christmas_body_h-5.5)*(i+1)/24;
                strut([christmas_rib_radius(z0),0,z0],
                      [christmas_rib_radius(z1),0,z1],
                      christmas_rib_d,christmas_rib_d);
            }
    // Restored body collar; pegs are bonded into the ring by 0.25 mm.
    translate([0,0,christmas_body_h-christmas_lock_ring_height])
        ring(christmas_lock_ring_d,christmas_body_ring_inner_d,
             christmas_lock_ring_height);
    for(a=christmas_pin_angles) rotate([0,0,a])
        translate([christmas_pin_r,0,christmas_body_h-0.25])
            christmas_alignment_pin();
}

module christmas_roof() {
    bridge_z=5.4;
    if(christmas_suspension=="tube")
        translate([0,0,christmas_roof_h+2-EPS]) lantern_tube_socket();
    // Annulus sits flush with the bottom of the hood. It touches the
    // sloping roof panels directly and is clipped to their inside contour.
    difference() {
        union() {
            difference() {
                union() {
                    cylinder(h=christmas_roof_h,
                             d1=christmas_body_top_d+7,
                             d2=christmas_pole_d+5,$fn=6);
                    translate([0,0,christmas_roof_h])
                        cylinder(d=christmas_pole_d+4,h=2);
                }
                christmas_roof_inside_clip(0);
            }
            intersection() {
                difference() {
                    cylinder(d=christmas_lock_ring_d,
                             h=christmas_lock_roof_ring_h,$fn=96);
                    translate([0,0,-EPS])
                        cylinder(d=christmas_lock_ring_inner_d,
                                 h=christmas_lock_roof_ring_h+2*EPS,$fn=96);
                }
                christmas_roof_inside_clip(0.3);
            }
            // Clip the bridge against the roof's INNER surface, keeping
            // its top below the exterior six-sided panels.
            intersection() {
                translate([0,0,bridge_z])
                    cube([christmas_lock_ring_inner_d+1,
                          christmas_bridge_width,1.8],center=true);
                christmas_roof_inside_clip(0);
            }
        }
        // Three blind mating holes: straight push-fit, no locking tabs.
        for(a=christmas_pin_angles) rotate([0,0,a])
            translate([christmas_pin_r,0,-EPS])
                cylinder(d=christmas_pin_d+christmas_pin_clearance,
                         h=christmas_pin_h+0.4,$fn=40);
        // Two distinct LED-lead holes through the bridge.
        for(x=[-led_lead_spacing/2,led_lead_spacing/2])
            translate([x,0,bridge_z-1.1])
                cylinder(d=led_lead_d+0.2,h=2.3,$fn=24);
        if(christmas_suspension=="candy_cane")
            for(x=[-christmas_peg_spacing/2,christmas_peg_spacing/2])
                translate([x,0,bridge_z+1])
                    cylinder(d=christmas_peg_d+fit_clearance,
                             h=christmas_roof_h+4);
        translate([0,0,bridge_z+1])
            cylinder(d=christmas_suspension=="tube" ? tube_inner_d : wire_hole_d,
                     h=christmas_roof_h+4);
    }
}

module christmas_insert_profile(h,closed_bottom=true) {
    // Revolved profile closely follows the six outer ribs, while leaving
    // room for the rib thickness and clearance. The interior is hollow.
    zstart=3;
    ztop=max(zstart+2,min(h,christmas_body_h-2));
    module surface_profile(radial_offset=0) {
        rotate_extrude($fn=96)
            polygon(points=concat(
                [[0,zstart]],
                [for(i=[0:40])
                    let(z=zstart+(ztop-zstart)*i/40)
                    [max(2,christmas_rib_radius(z)-christmas_rib_d/2
                         -christmas_insert_clearance-radial_offset),z]],
                [[0,ztop]]));
    }
    difference() {
        surface_profile();
        // Closed bottom for the snow scene; optionally open for diffuser.
        translate([0,0,closed_bottom?christmas_insert_bottom:0])
            surface_profile(christmas_insert_wall);
        if(!closed_bottom)
            translate([0,0,-EPS]) cylinder(d=christmas_body_bottom_d,h=zstart+2*EPS);
    }
}
module christmas_scene_insert() {
    // Top is cropped at the user-selected absolute Z height.
    christmas_insert_profile(christmas_scene_cutoff_z,true);
}
module christmas_diffuser() {
    christmas_insert_profile(christmas_body_h-3,false);
}
module christmas_pole() {
    difference() {
        union() {
            cylinder(d=christmas_pole_d,h=christmas_pole_h);
            for(x=[-christmas_peg_spacing/2,christmas_peg_spacing/2])
                translate([x,0,-4]) cylinder(d=christmas_peg_d,h=4+EPS);
        }
        translate([0,0,-5]) cylinder(d=christmas_pole_bore,h=christmas_pole_h+10);
        // Male 2-pin GPIO header: solder wires, pull them through the
        // central bore, then seat its plastic spacer at the TOP.
        // Exposed male pins mate with the female Dupont on the arm.
        translate([-(christmas_header_body_w+fit_clearance)/2,
                   -(christmas_header_body_d+fit_clearance)/2,
                   christmas_pole_h-christmas_header_body_h])
            cube([christmas_header_body_w+fit_clearance,
                  christmas_header_body_d+fit_clearance,
                  christmas_header_body_h+EPS]);
        for(a=[0:6:360*christmas_pole_h/christmas_spiral_pitch]) {
            z=christmas_spiral_pitch*a/360;
            rotate([0,0,a]) translate([christmas_pole_d/2-christmas_spiral_depth/2,0,z])
                sphere(d=christmas_spiral_width,$fn=20);
        }
    }
}
module christmas_spiral() {
    // Clip the spherical ends of the helical sweep to the pole's flat
    // Z=0 and Z=pole_h planes for clean, flush red/white assembly.
    intersection() {
        translate([-christmas_pole_d,-christmas_pole_d,0])
            cube([2*christmas_pole_d,2*christmas_pole_d,christmas_pole_h]);
        union()
            for(a=[0:6:360*christmas_pole_h/christmas_spiral_pitch-6]) {
                z1=christmas_spiral_pitch*a/360;
                z2=christmas_spiral_pitch*(a+6)/360;
                strut([(christmas_pole_d/2)*cos(a),(christmas_pole_d/2)*sin(a),z1],
                      [(christmas_pole_d/2)*cos(a+6),(christmas_pole_d/2)*sin(a+6),z2],
                      christmas_spiral_width,christmas_spiral_width);
            }
    }
}
module christmas_assembly() {
    christmas_body();
    {
        if(christmas_insert_mode=="scene")
            color("lightcyan",0.55) christmas_scene_insert();
        if(christmas_insert_mode=="diffuser")
            color("ivory",0.7) christmas_diffuser();
    }
    translate([0,0,christmas_body_h]) christmas_roof();
    if(christmas_suspension=="candy_cane")
        translate([0,0,christmas_body_h+christmas_roof_h+2]) {
            christmas_pole();
            color("firebrick") christmas_spiral();
        }
    else if(christmas_suspension=="tube")
        translate([0,0,christmas_body_h+christmas_roof_h+2+tube_insert_depth+connector_socket_wall])
            upper_connector();
}

// ---------- Christmas friction-fit coupons ----------
module christmas_lock_test() {
    translate([-20,0,0]) {
        ring(christmas_lock_ring_d,christmas_body_ring_inner_d,
             christmas_lock_ring_height);
        for(a=christmas_pin_angles) rotate([0,0,a])
            translate([christmas_pin_r,0,christmas_lock_ring_height-0.25])
                christmas_alignment_pin();
    }
    translate([20,0,0]) difference() {
        ring(christmas_lock_ring_d,christmas_lock_ring_inner_d,
             christmas_lock_roof_ring_h);
        for(a=christmas_pin_angles) rotate([0,0,a])
            translate([christmas_pin_r,0,-EPS])
                cylinder(d=christmas_pin_d+christmas_pin_clearance,
                         h=christmas_lock_roof_ring_h+2*EPS,$fn=40);
    }
}
