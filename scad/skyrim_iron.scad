/*
================================================================
 * Standalone lantern design. Edit this file to change its parameters.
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
module skyrim_iron_build(selected_part="assembled") {
    // Skyrim-inspired miniature iron lantern V6
    // Units: mm. Approx 40 mm including loop.
    // Export each component by setting part to "roof", "cage", or "diffuser".
    // For assembly preview use "assembled"; "layout" arranges parts for printing.
    part=selected_part; // [assembled,roof,cage,diffuser,layout]
    $fn=72;
    
    // Dimensions
    outer_r=10.4; // radius of the top and bottom largest circles
    base_z=0;
    base_h=4.0; // height of the base
    cage_h=23.0; // height measured from base_z
    cage_top=base_z+cage_h;
    roof_overlap=0.25; // roof lip overlap
    roof_bottom=cage_top-roof_overlap;
    roof_top=36.2;
    bar_count=8;
    bar_d=1.35;
    bar_radius=9.15;
    // Slip-fit roof-to-cage alignment: sockets are deliberately loose.
    peg_d=1.6;
    peg_height=2.0;
    peg_clearance=0.40; // ADJUSTABLE diametral clearance for roof sockets (try 0.3-0.6 for 0.6mm nozzle)
    peg_socket_extra_depth=.4;
    bar_flare_d=2.75; // decorative cone diameter at ends of vertical bars
    bar_flare_h=1.0; // length of each taper
    ring_outer_d=6.4; // overall outside diameter of hanging ring (mm)
    ring_tube_d=1.9; // thickness of ring material (mm)
    ring_center_z=roof_top+2.0; // vertical position of ring center
    wire_slot_x=2.0; // long axis parallel to suspension ring (X/Z plane)
    wire_slot_y=1.1; // narrow axis perpendicular to ring plane
    // Hollow central diffuser (print translucent)
    diff_outer_r=5.9;
    diff_inner_r=diff_outer_r-0.2; // 0.2 mm radial diffuser wall
    diff_bottom=4.1;
    diff_height=22.2; // extends into roof recess, hiding LED from side view
    
    module skyrim_iron_rounded_cylinder(r,h,rounding=.5){
      // printable stepped approximation, no costly Minkowski operation
      union(){
        cylinder(r=r-rounding,h=h);
        translate([0,0,rounding])cylinder(r=r,h=h-2*rounding);
        cylinder(r1=r-rounding,r2=r,h=rounding);
        translate([0,0,h-rounding])cylinder(r1=r,r2=r-rounding,h=rounding);
      }
    }
    
    module skyrim_iron_cage(){
     union(){
       // substantial cast-iron foot with rounded edges and raised lip
       skyrim_iron_rounded_cylinder(outer_r,base_h,.55);
       translate([0,0,1.0])cylinder(r=outer_r+.25,h=.6);
       translate([0,0,base_h-.8])cylinder(r=outer_r+.1,h=.65);
       // open cage, with narrow vertical iron rods
       for(i=[0:bar_count-1]){
         rotate([0,0,i*360/bar_count])translate([bar_radius,0,base_h-.15])
           union(){
             cylinder(d=bar_d,h=cage_top-base_h+.15);
             // flared foot rises from the base and tapers into the rod
             cylinder(d1=bar_flare_d,d2=bar_d,h=bar_flare_h);
             // inverted flare just below the roof, leaving rod above it
             translate([0,0,cage_top-base_h-.15-bar_flare_h])
               cylinder(d1=bar_d,d2=bar_flare_d,h=bar_flare_h);
           }
       }
       // short locating pegs rise into roof sockets
       for(i=[0:bar_count-1])
         rotate([0,0,i*360/bar_count])translate([bar_radius,0,cage_top-.1])
           cylinder(d=peg_d,h=peg_height+.1);
       // diffuser centering rim; open through center
       translate([0,0,base_h-.05])difference(){
         cylinder(r=diff_outer_r+.85,h=.75);
         translate([0,0,-.1])cylinder(r=diff_outer_r+.18,h=.95);
       }
     }
    }
    
    module skyrim_iron_roof_shell(){
     union(){
       // heavy flared bell shoulder and characteristic squat chimney
       translate([0,0,roof_bottom])cylinder(r=outer_r+.1,h=1.2);
       translate([0,0,roof_bottom+1.2])cylinder(r1=outer_r+1.0,r2=outer_r+1.1,h=1.15);
       translate([0,0,roof_bottom+2.35])cylinder(r1=outer_r+1.1,r2=outer_r+.45,h=1.25);
       translate([0,0,roof_bottom+3.6])cylinder(r1=outer_r+.45,r2=8.5,h=1.55);
       translate([0,0,roof_bottom+5.15])cylinder(r1=8.5,r2=7.8,h=.9);
       translate([0,0,roof_bottom+6.05])cylinder(r=7.8,h=roof_top-(roof_bottom+6.05));
       translate([0,0,roof_top-.5])cylinder(r=8.0,h=.5);
       // cap and suspension eye, printed as a solid torus
       translate([0,0,roof_top])cylinder(r=2.8,h=.8);
       translate([0,0,roof_top+.8])cylinder(r=1.6,h=.8);
       translate([0,0,ring_center_z])rotate([90,0,0])
         rotate_extrude(convexity=8)
           translate([(ring_outer_d-ring_tube_d)/2,0,0])
             circle(d=ring_tube_d,$fn=24);
     }
    }
    
    module skyrim_iron_roof(){
     difference(){
      skyrim_iron_roof_shell();
      // The underside remains hollow to clear the taller diffuser and LED.
      translate([0,0,roof_bottom-.02])cylinder(r=diff_outer_r+.45,h=6.4);
      // Eight sockets for the bars' locating pegs.
      for(i=[0:bar_count-1])
        rotate([0,0,i*360/bar_count])translate([bar_radius,0,roof_bottom-.02])
          cylinder(d=peg_d+peg_clearance,h=peg_height+peg_socket_extra_depth);
      // Oval wire passage continuously through the roof and suspension boss.
      // Extends beyond both ends so no solid cap blocks the wires.
      translate([0,0,roof_bottom-.1])
        scale([wire_slot_x/2,wire_slot_y/2,1])
          cylinder(r=1,h=roof_top-roof_bottom+5.5,$fn=72);
     }
    }
    
    module skyrim_iron_diffuser(){
     // Open at both ends. Bottom rests inside the base's centering rim.
     difference(){
      cylinder(r=diff_outer_r,h=diff_height);
      translate([0,0,-.1])cylinder(r=diff_inner_r,h=diff_height+.2);
     }
    }
    
    // Upper 6mm of cage with locating pegs, roof socket rim, and diffuser top.
    module skyrim_iron_fit_test(){
      intersection(){skyrim_iron_cage();translate([-outer_r-2,-outer_r-2,cage_top-6])cube([2*outer_r+4,2*outer_r+4,6+peg_height+1]);}
      translate([31,0,-roof_bottom])intersection(){skyrim_iron_roof();translate([-outer_r-3,-outer_r-3,roof_bottom-.1])cube([2*outer_r+6,2*outer_r+6,4]);}
      translate([-23,0,-(diff_height-6)])intersection(){skyrim_iron_diffuser();translate([-diff_outer_r-1,-diff_outer_r-1,diff_height-6])cube([2*diff_outer_r+2,2*diff_outer_r+2,6.1]);}
    }
    if(part=="fit_test")skyrim_iron_fit_test();
    else if(part=="roof")translate([0,0,-roof_bottom])skyrim_iron_roof();
    else if(part=="cage")skyrim_iron_cage();
    else if(part=="diffuser")skyrim_iron_diffuser();
    else if(part=="all_parts" || part=="layout"){
     skyrim_iron_cage();
     translate([31,0,-roof_bottom])skyrim_iron_roof();
     translate([-22,0,0])skyrim_iron_diffuser();
     translate([0,40,0])skyrim_iron_fit_test();
    }
    else {
     skyrim_iron_cage();
     skyrim_iron_roof();
     translate([0,0,diff_bottom])color([1,.7,.25,.5])skyrim_iron_diffuser();
    }
}
if (is_undef(lantern_style)) skyrim_iron_build();
