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
module lighthouse_build(selected_part="assembled") {
    // Lighthouse lantern V18 — all dimensions mm
    // Clear insert: roll scrap PET around the circular lips; no printed diffuser.
    part=selected_part; // assembled, base, roof, layout
    $fn=72;
    N=6;
    base_r=15.2; roof_r=14.0; roof_z=27;
    glass_r=8.1; lip_h=1.2; lip_wall=1.2; // bottom lip inner radius = 6.9 mm, matching roof bore
    // Post center at base edge (including post thickness), then leans inward to glass lip.
    post_bottom_r=12.25;
    post_top_r=9.0;
    post_d=1.8;
    peg_d=1.5; peg_h=1.6; peg_clearance=.4;
    cupola_r=6; cupola_h=4.6; dome_h=3.2;
    cupola_lower_plate_r=6.9; // foundation for all six upper pillars
    cupola_upper_plate_r=7.0; // overhang above all six pillars
    cupola_plate_h=.85;
    dome_trim_d=.65; // four raised curved strips on dome
    dome_trim_count=4;
    dome_trim_rotation=45; // rotate trims away from the ring plane
    cupola_drum_h=1.65; // solid annular foundation directly below cupola windows
    roof_slope_h=3.65;
    roof_inner_end_r=5.65; // canopy extends under the cupola drum // tapered roof stops at drum, not inside it
    drum_taper_h=cupola_lower_plate_r-roof_inner_end_r; // 45-degree flare: 1.25mm
    drum_overlap=.15; // internal overlap for watertight union
    ring_outer_d=5; ring_tube_d=2;
    // Wire passage: full ellipse dimensions, in mm.
    wire_x=2.5; wire_y=2.5;
    wire_exit_y=1.5; // offset perpendicular to hanging loop
    wire_bend_start_z=roof_z+.9+roof_slope_h+cupola_drum_h+1.2;
    wire_bend_end_z=roof_z+.9+roof_slope_h+cupola_drum_h+cupola_h+.4;
    // Opposing horizontal LED lead sockets, along the hanging-loop axis.
    led_socket_d=1.2;
    led_socket_depth=1.5;
    led_socket_z=roof_z+2.75;
    module lighthouse_led_sockets(){
      for(side=[-1,1])
        translate([side*(glass_r-lip_wall-.4-.1),0,led_socket_z])
          rotate([0,side*90,0])
            cylinder(d=led_socket_d,h=led_socket_depth+.1,$fn=48);
    }
    module wire_slice(y,z,h=.02){
      translate([0,y,z]) scale([wire_x/2,wire_y/2,1]) cylinder(r=1,h=h,$fn=64);
    }
    module lighthouse_wire_passage(){
      hull(){wire_slice(0,roof_z-1); wire_slice(0,wire_bend_start_z);}
      hull(){wire_slice(0,wire_bend_start_z); wire_slice(wire_exit_y,wire_bend_end_z+2);}
      wire_slice(wire_exit_y,wire_bend_end_z,4);
    }
    module lighthouse_lip(z){translate([0,0,z])difference(){cylinder(r=glass_r,h=lip_h);translate([0,0,-.1])cylinder(r=glass_r-lip_wall,h=lip_h+.2);}}
    module lighthouse_post(i){a=i*360/N;
     p0=[post_bottom_r*cos(a),post_bottom_r*sin(a),7];
     p1=[post_top_r*cos(a),post_top_r*sin(a),roof_z];
     // Trim lower spherical ends flush to the top plate and inside its perimeter.
     intersection(){
      hull(){translate(p0)sphere(d=post_d,$fn=24);translate(p1)sphere(d=post_d,$fn=24);}
      translate([0,0,7.05])cylinder(r=13.15,h=roof_z-7.05+post_d);
     }
     translate(p1)cylinder(d=peg_d,h=peg_h,$fn=32);
    }
    module lighthouse_base(){difference(){union(){
     cylinder(r=base_r,h=.8);
     translate([0,0,.8])cylinder(r1=base_r-.3,r2=11.8,h=4.7);
     // 45-degree underside shifted down 0.45mm; full-height vertical rim holds studs.
     translate([0,0,5.05])cylinder(r1=11.8,r2=13.2,h=1.4);
     translate([0,0,6.45])cylinder(r=13.2,h=1.0);
     for(i=[0:N-1])lighthouse_post(i);
     lighthouse_lip(7.15);
     // raised circular bottom band around transparent enclosure
     translate([0,0,6.95])difference(){cylinder(r=glass_r+1.1,h=.8);translate([0,0,-.1])cylinder(r=glass_r-.1,h=1);}
     for(i=[0:17])rotate([0,0,i*20])translate([13.17,0,6.95])sphere(d=.85,$fn=12);
     }translate([0,0,-.1])cylinder(d=3,h=9);}}
    module lighthouse_ring(z){translate([0,0,z])rotate([90,0,0])rotate_extrude($fn=72)translate([(ring_outer_d-ring_tube_d)/2,0,0])circle(d=ring_tube_d,$fn=24);}
    module lighthouse_roof_raw(){union(){
     translate([0,0,roof_z])cylinder(r=roof_r,h=.9,$fn=N);
     translate([0,0,roof_z+.9])cylinder(r1=roof_r-.3,r2=roof_inner_end_r,h=roof_slope_h,$fn=N);
     for(i=[0:N-1])rotate([0,0,i*360/N])hull(){translate([roof_r-1,0,roof_z+1.1])sphere(d=.75,$fn=12);translate([roof_inner_end_r+.2,0,roof_z+.9+roof_slope_h])sphere(d=.75,$fn=12);}
     // Recessed 1.2 mm continuous enclosure, behind the six existing uprights.
     translate([0,0,roof_z+.9+roof_slope_h+cupola_drum_h-.20])
       difference(){
         cylinder(r=5.65,h=cupola_h+.40);
         translate([0,0,-.1])cylinder(r=4.45,h=cupola_h+.60);
       }
     // Thin internal shelf, bonded to the drum; the central wire bore is cut later.
     translate([0,0,roof_z+.9+roof_slope_h+cupola_drum_h-.35])
       cylinder(r=5.1,h=.8);
     for(k=[0:1])
       translate([k==0?-2.65:2.65,0,
         roof_z+.9+roof_slope_h+cupola_drum_h+.45])
         rotate([0,0,k*180])
           linear_extrude(height=.65)
             text("6",size=2.5,halign="center",valign="center",font="Liberation Sans:style=Bold");
     // Interior conical support reaches the dome's starting Z, with overlap.
     translate([0,0,roof_z+.9+roof_slope_h+cupola_drum_h+.45])
       cylinder(r1=.90,r2=5.10,
         h=cupola_h+cupola_plate_h-.45-.18+.15,$fn=96);
     // Upper chamber plates and six external uprights
     // Broad lower plate mates cupola to roof; upper plate covers all six uprights.
     // Full cylindrical drum below the six cupola uprights, bonded to roof.
     translate([0,0,roof_z+.9+roof_slope_h-drum_overlap])difference(){
       union(){
         cylinder(r1=roof_inner_end_r,r2=cupola_lower_plate_r,h=drum_taper_h);
         translate([0,0,drum_taper_h-.01])
           cylinder(r=cupola_lower_plate_r,h=cupola_drum_h+drum_overlap-drum_taper_h+.01);
       }
       translate([0,0,-.1])cylinder(r=cupola_r-1.1,h=cupola_drum_h+drum_overlap+.2);
     }
     translate([0,0,roof_z+.9+roof_slope_h+cupola_drum_h+cupola_h-.18])difference(){
       cylinder(r=cupola_upper_plate_r,h=cupola_plate_h);
       translate([0,0,-.1])cylinder(r=cupola_r-1.1,h=cupola_plate_h+.2);
     }
     for(i=[0:N-1])rotate([0,0,i*360/N])translate([cupola_r-.65,-.75,roof_z+.9+roof_slope_h+cupola_drum_h-.15])cube([1.3,1.5,cupola_h+.38]);
     translate([0,0,roof_z+.9+roof_slope_h+cupola_drum_h+cupola_h+cupola_plate_h-.18])intersection(){scale([1,1,dome_h/cupola_r])sphere(r=cupola_r);cylinder(r=cupola_r+.1,h=dome_h+.1);}
     // Four raised meridian strips follow the ellipsoidal dome from its rim to the apex.
     for(i=[0:dome_trim_count-1])
       rotate([0,0,dome_trim_rotation+i*360/dome_trim_count])
       for(j=[0:17]){
         t0=j*90/18;
         t1=(j+1)*90/18;
         hull(){
           translate([(cupola_r+.04)*cos(t0),0,
             roof_z+.9+roof_slope_h+cupola_drum_h+cupola_h+cupola_plate_h-.18+(dome_h+.04)*sin(t0)])
             sphere(d=dome_trim_d,$fn=16);
           translate([(cupola_r+.04)*cos(t1),0,
             roof_z+.9+roof_slope_h+cupola_drum_h+cupola_h+cupola_plate_h-.18+(dome_h+.04)*sin(t1)])
             sphere(d=dome_trim_d,$fn=16);
         }
       }
     translate([0,0,roof_z+.9+roof_slope_h+cupola_drum_h+cupola_h+cupola_plate_h+dome_h-.1])cylinder(d=3.2,h=1);
     lighthouse_ring(roof_z+.9+roof_slope_h+cupola_drum_h+cupola_h+cupola_plate_h+dome_h+2.4);
     // downward glass-shaping lip
     // Upper lip removed: PET seats directly against the existing roof opening.
     }}
    module lighthouse_roof(){difference(){lighthouse_roof_raw();
     // Hollow the sloped canopy ONLY up to the drum's underside.
     // The former 6.9mm radius bore cut away the ENTIRE 6.9mm drum!
     // Use a smaller opening through the drum so it remains a real annulus.
     translate([0,0,roof_z-.05])cylinder(r=glass_r-lip_wall-.4,h=.9+roof_slope_h-1.05);
     translate([0,0,roof_z+.9+roof_slope_h-.05])
       cylinder(r=cupola_r-1.1,h=cupola_drum_h+.15);
     for(i=[0:N-1])rotate([0,0,i*360/N])translate([post_top_r,0,roof_z-.15])cylinder(d=peg_d+peg_clearance,h=peg_h+.45,$fn=32);
     lighthouse_wire_passage();
     lighthouse_led_sockets();
     }}
    // One post's locating peg and its matching roof socket.
    // Keep a generous roof wedge to retain surrounding socket material.
    module lighthouse_fit_test(){
      intersection(){lighthouse_post(0);translate([post_top_r-3,-3,roof_z-7])cube([7,6,9]);}
      translate([22,0,-roof_z])intersection(){lighthouse_roof();translate([post_top_r-4,-4,roof_z-.1])cube([9,8,4]);}
    }
    if(part=="fit_test")lighthouse_fit_test();
    else if(part=="base")lighthouse_base();
    else if(part=="roof")translate([0,0,-roof_z+lip_h])lighthouse_roof();
    else if(part=="all_parts" || part=="layout"){lighthouse_base();translate([36,0,-roof_z+lip_h])lighthouse_roof(); translate([0,43,0])lighthouse_fit_test();}
    else{lighthouse_base();lighthouse_roof();}
}

if (is_undef(lantern_style)) lighthouse_build("roof");
