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
module bookshelf_build(selected_part="assembled") {
/* BOOKSHELF LANTERN — inspect with view="section" (F6 recommended)
       Parts: open frame, hollow translucent sleeve, removable hollow roof.
       Body prints inverted (top rim down); roof prints mouth down; sleeve upright.
    */
    view=selected_part; // section, assembled, exploded, print_layout, body, roof, insert, section_body, section_roof, section_insert
    $fn=64;
    body_h=25; // body height
    bottom_w=19; // body bottom width
    top_w=24; // body top width
    post=2.1; // body post thickness
    band=2.1; // body band thickness
    roof_h=8; // roof height
    overhang=2.5; // roof overhang
    plateau=8; // imaginary top to the plateau
    shell=1.35; // roof shell thickness
    seat_depth=1.7; // height of the roof square bottom
    seat_clearance=1.25; // clearance for the fit between root and body
    roof_lip=1.2; // thickness of roof's square bottom
    led_bore=5.2; // diameter of LED area
    led_depth=5.5; // depth of LED cavity
    boss_wall=1.25; // thickness of LED cylinder
    sleeve_wall=.20; // diffuser thickness
    sleeve_clear=.3; // diffuser clearance
    sleeve_bottom=2.4;
    sleeve_top=2.5;
    eye_od=5.5; // hanger outer diameter
    eye_id=2.5; // hanger inner diameter
    eye_t=2; // hanger thickness
    eye_wire_w=2.5; // wire hole through the hanger width
    eye_wire_h=1.25; // wire hole through the hanger length
    finial_h=4; // finial at bottom of body's height
    bridge_w=1.8; // finial at bottom of body's width
    explode=9;
    function bookshelf_w(z)=bottom_w+(top_w-bottom_w)*z/body_h;
    function bookshelf_sw(z)=bookshelf_w(z)-2*(post+sleeve_clear);
    module bookshelf_frustum(z0,z1,a,b){ hull(){translate([0,0,z0]) linear_extrude(.02) square([a,a],center=true);translate([0,0,z1-.02]) linear_extrude(.02) square([b,b],center=true);} }
    module bookshelf_ring(z0,z1,a,b,t){difference(){bookshelf_frustum(z0,z1,a,b);translate([0,0,-.03]) bookshelf_frustum(z0,z1+.06,a-2*t,b-2*t);}}
    module bookshelf_body(){
     union(){
      for(x=[-1,1],y=[-1,1]) hull(){
       translate([x*(bottom_w-post)/2,y*(bottom_w-post)/2,0]) linear_extrude(.04) square([post,post],center=true);
       translate([x*(top_w-post)/2,y*(top_w-post)/2,body_h-.04]) linear_extrude(.04) square([post,post],center=true);
      }
      bookshelf_ring(0,band,bottom_w,bookshelf_w(band),post);
      bookshelf_ring(body_h-band,body_h,bookshelf_w(body_h-band),top_w,post);
      // The lower cross is attached to the frame; the center supports the finial.
      translate([0,0,.9]) {cube([bottom_w-1,bridge_w,1.8],center=true);cube([bridge_w,bottom_w-1,1.8],center=true);}
      translate([0,0,-finial_h]) cylinder(h=finial_h+1,r1=.65,r2=2.2);
     }
    }
    module bookshelf_insert(){
     h=body_h-sleeve_bottom-sleeve_top;
     difference(){bookshelf_frustum(0,h,bookshelf_sw(sleeve_bottom),bookshelf_sw(body_h-sleeve_top));
     // extend cavity beyond both ends, maintaining taper at both ends
     translate([0,0,-.1]) bookshelf_frustum(0,h+.2,bookshelf_sw(sleeve_bottom)-2*sleeve_wall,bookshelf_sw(body_h-sleeve_top)-2*sleeve_wall);
     }
    }
    module bookshelf_roof_shell(){
     lower=top_w+2*overhang;
     difference(){
      union(){linear_extrude(roof_lip) square([lower,lower],center=true);
       bookshelf_frustum(roof_lip-.02,roof_h,lower-.5,plateau);}
      // wide open lower mouth, with roof seating over the body's upper band
      translate([0,0,-.1]) linear_extrude(seat_depth+.1) square([top_w+2*seat_clearance,top_w+2*seat_clearance],center=true);
      // hollow tapered roof interior, ending below the crown
      bookshelf_frustum(seat_depth-.01,roof_h-shell,
         top_w+2*seat_clearance,plateau-2*shell);
     }
    }
    module bookshelf_roof(){
     boss_d=led_bore+2*boss_wall;
     difference(){union(){
      bookshelf_roof_shell();
      // Boss is fused to the crown, and projects into the open cavity.
      cylinder(d=boss_d,h=roof_h-.35);
      // horizontal hanging eye on the crown
      translate([0,0,roof_h+1.8]) rotate([90,0,0]) linear_extrude(eye_t,center=true)
       difference(){circle(d=eye_od);circle(d=eye_id);}
     }
     // Open LED socket from below, blind at its upper end.
     translate([0,0,-.1]) cylinder(d=led_bore,h=led_depth+.1);
     // Centered 2.5 x 1.25 mm elliptical lead passage, matching the hanging eye bore.
     translate([0,0,led_depth-.04])
      scale([eye_wire_w/2,eye_wire_h/2,1])
       cylinder(r=1,h=roof_h+1.25-led_depth+.04,$fn=96);
     // Vertical elliptical bore through the top of the hanging eye.
     // Ellipse is 2.5 mm across X and 1.25 mm across Y.
     translate([0,0,roof_h+1.8+(eye_od+eye_id)/4])
      scale([eye_wire_w/2,eye_wire_h/2,1])
       cylinder(r=1,h=eye_od-eye_id+1,center=true,$fn=96);
     }
    }
    module bookshelf_assembled(){
     color("dimgray") bookshelf_body();
     color([.72,.86,.95,.45]) translate([0,0,sleeve_bottom]) bookshelf_insert();
     color("gray") translate([0,0,body_h]) bookshelf_roof();
    }
    // Cut on a plane through the LED socket; no colored preview-only subtraction.
    module bookshelf_half_section(){difference(){children();translate([-50,-50,-15]) cube([100,50,100]);}}
    module bookshelf_sectioned(){
     color("dimgray") bookshelf_half_section() bookshelf_body();
     color([.4,.75,.9]) bookshelf_half_section() translate([0,0,sleeve_bottom]) bookshelf_insert();
     color("silver") bookshelf_half_section() translate([0,0,body_h]) bookshelf_roof();
    }
    // Top 7mm of tapered frame, roof mouth, and matching top 7mm of sleeve.
    module bookshelf_fit_test(){
      intersection(){bookshelf_body();translate([-top_w/2-2,-top_w/2-2,body_h-7])cube([top_w+4,top_w+4,8]);}
      translate([39,0,0])intersection(){bookshelf_roof();translate([-top_w/2-overhang-2,-top_w/2-overhang-2,0])cube([top_w+2*overhang+4,top_w+2*overhang+4,seat_depth+3]);}
      translate([77,0,-(body_h-sleeve_bottom-sleeve_top-7)])intersection(){bookshelf_insert();translate([-top_w/2,-top_w/2,body_h-sleeve_bottom-sleeve_top-7])cube([top_w,top_w,7.1]);}
    }
    if(view=="fit_test")bookshelf_fit_test();
    else if(view=="body") bookshelf_body();
    else if(view=="roof") bookshelf_roof();
    else if(view=="insert") bookshelf_insert();
    else if(view=="assembled") bookshelf_assembled();
    else if(view=="section") bookshelf_sectioned();
    else if(view=="section_body") bookshelf_half_section() bookshelf_body();
    else if(view=="section_roof") bookshelf_half_section() bookshelf_roof();
    else if(view=="section_insert") bookshelf_half_section() bookshelf_insert();
    else if(view=="exploded"){
     color("dimgray") bookshelf_body();
     color([.72,.86,.95,.65]) translate([0,0,sleeve_bottom+explode/2]) bookshelf_insert();
     color("gray") translate([0,0,body_h+explode]) bookshelf_roof();
    }
    else if(view=="all_parts" || view=="print_layout"){
     // Body inverted: broad top band on bed, finial pointing up. Roof mouth on bed.
     translate([0,0,body_h]) rotate([180,0,0]) bookshelf_body();
     translate([40,0,0]) bookshelf_roof();
     translate([78,0,0]) bookshelf_insert();
     translate([0,48,0]) bookshelf_fit_test();
    }
}

if (is_undef(lantern_style)) bookshelf_build();
