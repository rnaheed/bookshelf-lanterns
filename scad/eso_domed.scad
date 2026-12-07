/*
================================================================
 * Self-contained wrapper: original settings and modules remain local.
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
module eso_domed_build(selected_part="assembled") {
    // ESO-inspired domed lantern V3, mm. Based on user's second reference.
    // Components: cage/base, domed cap, translucent hollow diffuser.
    // Change part to export one STL at a time.
    part=selected_part; // [assembled,cage,roof,diffuser,layout]
    $fn=80;
    R=10.5; // radius of roof and body
    base_h=3.2; // height of the base
    cage_z=22.0; // height of vertical posts (kinda)
    roof_overlap=0.4; // roof rim overlaps vertical ribs
    roof_bottom=cage_z-roof_overlap;
    roof_dome_h=10.0;
    rib_count=4; // Number of columns
    rib_radius=9.35; // radius of the column hole
    peg_d=1.55; // diameter of the columns
    peg_h=1.65; // height of hole in roof for the columns
    peg_clearance=.42; // clearance for the insert
    socket_extra=.4; // extra height for columns in roof
    ring_outer_d=6.4; // diameter of the hanging ring on top
    ring_tube_d=1.9; // diameter of the tube for the hanging ring
    ring_center_z=roof_bottom+roof_dome_h+2.25;
    wire_slot_x=1.7; // x of the wire hole
    wire_slot_y=1.05; // y of the wire hole
    diff_outer_r=7.55; // radius of the diffuser
    diff_wall=0.2; // thickness of the diffuser
    diffuser_top_opening_d=13.5; // diameter of open area on top of diffuser
    diff_height=roof_bottom+roof_dome_h-3.8;
    ornament_count=44; // number of dimples on top and bottom of body
    ornament_d=.48; // diameter of said dimples
    ornament_depth=.35; // protrusion of said dimples
    
    module eso_domed_textured_rect_post(z,h){
      for(i=[0:rib_count-1])
        rotate([0,0,i*360/rib_count])
        translate([rib_radius,0,z]){
          // rectangular rather than round iron bars
          translate([0,0,h/2])cube([1.9,2.1,h],center=true);
          // matching raised bosses on outward face, spaced vertically
          for(k=[1:9])
            translate([1.02,0,k*h/10])
              scale([.36,.48,.58])sphere(r=1,$fn=12);
          // locating peg on top, embedded into rectangular post
          translate([0,0,h-.12])cylinder(d=peg_d,h=peg_h+.12);
        }
    }
    module eso_domed_band(z,h=2.4){
     difference(){
      union(){
       translate([0,0,z])cylinder(r=R,h=h);
       translate([0,0,z+.3])cylinder(r=R+.3,h=.42);
       translate([0,0,z+h-.7])cylinder(r=R+.3,h=.42);
       // embossed vertical hammered ridges around the band
       for(i=[0:ornament_count-1])
        rotate([0,0,i*360/ornament_count])
        translate([R-.03,0,z+h/2])
        scale([ornament_depth,ornament_d, h*.33])sphere(r=1,$fn=12);
      }
      translate([0,0,z-.05])cylinder(r=R-1.45,h=h+.1);
     }
    }
    module eso_domed_cage(){
     union(){
      // solid floor; rings and ribs connect to it
      cylinder(r=R-.65,h=1.1);
      eso_domed_band(0,base_h);
      eso_domed_textured_rect_post(base_h-.25,cage_z-base_h+.25);
      // bottom diffuser retaining ring
      translate([0,0,1.05])difference(){
        cylinder(r=diff_outer_r+.8,h=.9);
        translate([0,0,-.05])cylinder(r=diff_outer_r+.2,h=1);
      }
     }
    }
    // Arc-shaped forged ribs over the domed cap. Printed with roof inverted if needed.
    module eso_domed_arch_rib(angle){
     // Rotate the entire rib AND its raised studs together.
     rotate([0,0,angle]) {
      for(j=[0:23]){
       t0=j/24*90;
       t1=(j+1)/24*90;
       hull(){
        translate([(R-.95)*cos(t0),0,roof_bottom+.65+roof_dome_h*sin(t0)])
          cube([1.8,2.1,1.05],center=true);
        translate([(R-.95)*cos(t1),0,roof_bottom+.65+roof_dome_h*sin(t1)])
          cube([1.8,2.1,1.05],center=true);
       }
      }
      // Project each stud along the local outward normal of the curved rib.
      // Near the apex this is primarily upward, not radial.
      for(k=[1:13]){
       t=k/14*90;
       translate([(R-.95)*cos(t)+1.02*cos(t),0,
                  roof_bottom+.65+roof_dome_h*sin(t)+1.02*sin(t)])
         scale([.48,.48,.52])sphere(r=1,$fn=16);
      }
     }
    }
    module eso_domed_roof_shell(){
     union(){
      // hollow hemispherical dome; rim hides the transition to the cage
      translate([0,0,roof_bottom+.55])
       intersection(){
        sphere(r=R-.75);
        cylinder(r=R,h=roof_dome_h);
       }
      eso_domed_band(roof_bottom,2.3);
      for(i=[0:rib_count-1])eso_domed_arch_rib(i*360/rib_count);
      // top boss and hanging eye
      translate([0,0,roof_bottom+roof_dome_h-.3])
       cylinder(d=4.4,h=1.2);
      translate([0,0,ring_center_z])rotate([90,0,0])
       rotate_extrude(convexity=6)
       translate([(ring_outer_d-ring_tube_d)/2,0,0])
       circle(d=ring_tube_d,$fn=32);
     }
    }
    module eso_domed_roof(){
     difference(){
      eso_domed_roof_shell();
      // hollow underside to receive domed diffuser
      translate([0,0,roof_bottom-.1])
       intersection(){
        sphere(r=R-2.15);
        cylinder(r=R,h=roof_dome_h+.1);
       }
      // socket mouths in lower rim
      for(i=[0:rib_count-1])
       rotate([0,0,i*360/rib_count])
        translate([rib_radius,0,roof_bottom-.1])
         cylinder(d=peg_d+peg_clearance,h=peg_h+socket_extra);
      // continuous wiring hole, oval oriented in ring plane
      translate([0,0,roof_bottom-.2])
       scale([wire_slot_x/2,wire_slot_y/2,1])
       cylinder(r=1,h=ring_center_z+ring_outer_d/2-roof_bottom+2,$fn=64);
     }
    }
    module eso_domed_diffuser(){
     // translucent cylinder with domed cap, hollow and open at the bottom
     difference(){
      union(){
       cylinder(r=diff_outer_r,h=diff_height-roof_dome_h*.78);
       translate([0,0,diff_height-roof_dome_h*.78])
        intersection(){
         scale([1,1,.78])sphere(r=diff_outer_r);
         cylinder(r=diff_outer_r,h=diff_outer_r);
        }
      }
      translate([0,0,-.1])
       union(){
        cylinder(r=diff_outer_r-diff_wall,h=diff_height-roof_dome_h*.78+.1);
        translate([0,0,diff_height-roof_dome_h*.78])
         intersection(){
          scale([1,1,.78])sphere(r=diff_outer_r-diff_wall);
          cylinder(r=diff_outer_r,h=diff_outer_r);
         }
       }
      // Wire feed-through at the diffuser crown, aligned with roof bore.
      translate([0,0,diff_height-roof_dome_h*.78-0.2])
        cylinder(d=diffuser_top_opening_d,h=diff_outer_r+3,$fn=48);
     }
    }
    // Test actual roof sockets, upper cage posts, and the diffuser dome together.
    // Three independent printable pieces, cropped from their original geometry.
    // Diffuser coupon is the BOTTOM 6 mm to check its retaining-ring fit and light transmission.
    module eso_domed_fit_test(){
      intersection(){eso_domed_cage();translate([-R-2,-R-2,cage_z-5])cube([2*R+4,2*R+4,5+peg_h+1]);}
      translate([31,0,-roof_bottom])intersection(){eso_domed_roof();translate([-R-2,-R-2,roof_bottom-.1])cube([2*R+4,2*R+4,4.5]);}
      translate([-28,0,0])intersection(){eso_domed_diffuser();translate([-diff_outer_r-1,-diff_outer_r-1,0])cube([2*diff_outer_r+2,2*diff_outer_r+2,6]);}
    }
    if(part=="fit_test")eso_domed_fit_test();
    else if(part=="cage")eso_domed_cage();
    else if(part=="roof")translate([0,0,-roof_bottom])eso_domed_roof();
    else if(part=="diffuser")eso_domed_diffuser();
    else if(part=="all_parts" || part=="layout"){
     eso_domed_cage();
     translate([28,0,-roof_bottom])eso_domed_roof();
     translate([-24,0,0])eso_domed_diffuser();
     translate([0,39,0])eso_domed_fit_test();
    }
    else {
     eso_domed_cage();
     eso_domed_roof();
     translate([0,0,1.3])color([1,.8,.5,.48])eso_domed_diffuser();
    }
}
if (is_undef(lantern_style)) eso_domed_build();
