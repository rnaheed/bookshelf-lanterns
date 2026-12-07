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
// tube_length measures only the tube BELOW the connector; zero omits it.
module upper_connector(len=tube_length) {
    assert(len>=0, "tube_length must not be negative");
    difference() {
        union() {
            // Tube is integral with the upper connector: no joint or stops.
            if(len>0)
                cylinder(d=tube_outer_d,h=len);
            translate([0,0,len])
                cylinder(d=connector_body_d,h=connector_body_h);
        }
        // Rectangular Dupont cavity, open at the very top.
        translate([-(connector_header_w+connector_header_clearance)/2,
                   -(connector_header_d+connector_header_clearance)/2,
                   len+connector_body_h-connector_header_h])
            cube([connector_header_w+connector_header_clearance,
                  connector_header_d+connector_header_clearance,
                  connector_header_h+EPS]);
        // Through-hole: from the tube tip to the 2 mm header support floor.
        translate([0,0,-EPS])
            cylinder(d=tube_inner_d,
                     h=len+connector_body_h-connector_header_h+2*EPS);
    }
}
// Optional standalone tube for compatibility with older part selections.
module suspension_tube(len=tube_length) {
    difference() {
        cylinder(d=tube_outer_d,h=len);
        translate([0,0,-EPS]) cylinder(d=tube_inner_d,h=len+2*EPS);
    }
}
// Lantern-side socket; its bottom face bonds to the existing lantern top.
module lantern_tube_socket() {
    socket_h=tube_insert_depth+connector_socket_wall;
    difference() {
        cylinder(d=tube_outer_d+2*connector_socket_wall,h=socket_h);
        translate([0,0,-EPS])
            cylinder(d=tube_outer_d+tube_fit_clearance,h=socket_h+2*EPS);
    }
}
module lantern_socket_test() {
    // Includes a backing boss so a hidden annular floor cannot go unnoticed.
    mounting_boss();
}
// One-piece fit sample, 30 mm integral tube.
module connector_fit_test() {
    upper_connector(len=connector_fit_tube_length);
}

module z_cylinder(d,h) { cylinder(d=d,h=h); }
module ring(od,id,h) { difference() { cylinder(d=od,h=h); translate([0,0,-EPS]) cylinder(d=id,h=h+2*EPS); } }
// Connector is entered from the TOP; two LED leads pass through its floor.
// The LED body seats from below, with a wider recess for its flange.
// LED enters from below. A larger chamber ABOVE the LED body provides
// solder/lead clearance, then a wire passage continues through the top.
// Applied only to tube-suspended hurricane, globe and cage.
module led_socket_from_below(base_z=0) {
    translate([0,0,base_z-EPS])
        cylinder(d=led_friction_d,h=led_friction_depth+EPS);
    translate([0,0,base_z+led_friction_depth-EPS])
        cylinder(d=led_flange_d,h=led_wire_space_h+2*EPS);
}
// Press-fit 20 mm two-pin header. Insert soldered LED/header from below.
// The metal pins grip the two square holes; the black spacer is only a guide.
function header_stack_h() = header_top_depth + header_separator_h + header_holder_recess_h;
module header_pin_passages(z=0) {
    for(x=[-header_pin_spacing/2,header_pin_spacing/2])
        translate([x-header_pin_hole/2,-header_pin_hole/2,z-EPS])
            cube([header_pin_hole,header_pin_hole,header_separator_h+2*EPS]);
}
module header_cavity_cuts(base_z=0) {
    // Bottom recess receives the movable black 2-pin plastic spacer.
    translate([-(header_holder_w+header_holder_clearance)/2,
               -(header_holder_d+header_holder_clearance)/2,base_z-EPS])
        cube([header_holder_w+header_holder_clearance,
              header_holder_d+header_holder_clearance,
              header_holder_recess_h+EPS]);
    translate([0,0,base_z+header_holder_recess_h]) header_pin_passages();
    // Upper female DuPont connector cavity.
    translate([-(dupont_width+dupont_clearance)/2,
               -(dupont_depth+dupont_clearance)/2,
               base_z+header_holder_recess_h+header_separator_h])
        cube([dupont_width+dupont_clearance,dupont_depth+dupont_clearance,
              header_top_depth+EPS]);
}
module header_mount(d=mount_d) {
    assert(d >= max(dupont_width+dupont_clearance,header_holder_w+header_holder_clearance)+2,
           "Header boss too narrow");
    difference() {
        cylinder(d=d,h=header_stack_h());
        header_cavity_cuts();
    }
}
// Use this for the short, directly wired roof connector. The original
// socket remains available for tube-suspended variants.
module mounting_boss(d=mount_d,h=mount_h) {
    if(suspension_mode=="tube") {
        socket_h=tube_insert_depth+connector_socket_wall;
        difference() {
            union() {
                cylinder(d=d,h=h);
                translate([0,0,h-EPS]) lantern_tube_socket();
            }
            translate([0,0,-EPS])
                cylinder(d=tube_outer_d+tube_fit_clearance,
                         h=h+socket_h+2*EPS);
        }
    } else header_mount(d);
}
module hanging_led_seat(d=mount_d,h=mount_h) {
    mounting_boss(d=d,h=h);
}
// Small standalone print to check whether 0.64 mm pins bite in the separator.
module header_fit_test() { header_mount(); }
module strut(a,b,w1,w2) {
    hull() {
        translate(a) sphere(d=w1,$fn=16);
        translate(b) sphere(d=w2,$fn=16);
    }
}
module radial_segment(r,z,a1,a2,w) {
    for (a=[a1:4:a2-4]) {
        aa=min(a+4,a2);
        strut([r*cos(a)*cos(aa*0+a),r*sin(a),z],
              [r*cos(aa),r*sin(aa),z],w,w);
    }
}

