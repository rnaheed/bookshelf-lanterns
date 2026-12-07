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
module gothic3_build(selected_part="assembled") {
    /* Gothic Lantern #3 V18 detachable Gothic crosses — parametric miniature. Units mm.
       Three parts: roof, body, optional diffuser. 0.6mm nozzle target.
       Views: assembled, exploded, body, roof, insert, print_layout.
    */
    view=selected_part;
    $fn=48;
    W=19.6; // width of body
    H=26.2; // height of body
    wall=1.55; // thickness of walls of body
    fit=.24; // clearance for the fit between top and bottom
    roofW=22.5; // width of roof
    led_d=5.2; // diameter of LED hole
    led_depth=4.8; // depth of the LED hole
    insert_wall=.2; // thickness of the diffuser
    insert_gap=.3; // clearance for the insert
    roof_seat=1.5; // overlap of roof over body
    crown_thickness=1.75; // thickness of the frame on roof
    // Keyed cross stem and recessed roof socket (mm).
    peg_width=1.9;
    peg_length=2.4;
    peg_clearance=.25; // total clearance per dimension
    peg_hole_depth=2.65;
    socket_wall=.65;
    crown_radius=roofW*.63;
    corner_post_base_z=1.6; // corner-post base position
    corner_post_h=3.75; // corner-post height
    post_top_z=corner_post_base_z+corner_post_h;
    // 2D face coordinates x horizontally, y vertically (z on assembled lantern).
    function gothic3_bez(a,b,c,t)=(1-t)*(1-t)*a+2*(1-t)*t*b+t*t*c;
    function gothic3_curve(p,q,r,n=16)=[for(i=[0:n]) [gothic3_bez(p[0],q[0],r[0],i/n),gothic3_bez(p[1],q[1],r[1],i/n)]];
    module gothic3_stroke(points,d=1.05){for(i=[0:len(points)-2]) hull(){translate(points[i])circle(d=d);translate(points[i+1])circle(d=d);}}
    // The single main pointed arch: two curved halves joining at one apex.
    left_outer=gothic3_curve([-8.1,12.3],[-7.9,22.0],[0,25.15]);
    right_outer=gothic3_curve([0,25.15],[7.9,22.0],[8.1,12.3]);
    // The TWO internal arch branches, rising from the central mullion and
    // TERMINATING AT THE MAIN ARCH. No extra arch lines from side posts.
    left_branch=gothic3_curve([0,13.1],[-1.65,19.6],[-4.65,21.65]);
    right_branch=gothic3_curve([0,13.1],[1.65,19.6],[4.65,21.65]);
    module gothic3_face2d(){
     union(){
       // Full-width pointed arch, with its vertical side posts.
       gothic3_stroke(left_outer,1.18);gothic3_stroke(right_outer,1.18);
       gothic3_stroke([[-8.1,2.5],[-8.1,12.4]],1.2);
       gothic3_stroke([[8.1,2.5],[8.1,12.4]],1.2);
       // Just one arch from the center to each half of the main arch.
       gothic3_stroke(left_branch,1.15);gothic3_stroke(right_branch,1.15);
       gothic3_stroke([[0,2.5],[0,13.3]],1.18);
       // Solid bottom band and five small embossed circles.
       translate([-9.8,0])square([19.6,2.55]);
       for(x=[-7.35,-3.68,0,3.68,7.35])translate([x,1.15])circle(d=1.2);
       // circular mid-height medallions, deliberately blank
       for(x=[-8.1,0,8.1])translate([x,12.7])circle(d=(x==0?2.35:1.75));
       // lower quarter-circle fillets, left and right
       for(s=[-1,1])translate([s*7.9,2.65])
         intersection(){difference(){circle(r=1.9);circle(r=1.12);}
           translate([s==1?-2:0,0])square([2,2]);}
     }
    }
    module gothic3_body(){
     // Four corners, continuous base band, and four open tracery faces.
     union(){
      for(x=[-1,1],y=[-1,1])translate([x*(W/2-wall/2),y*(W/2-wall/2),H/2])cube([wall,wall,H],center=true);
      difference(){translate([-W/2,-W/2,0])cube([W,W,2.55]);translate([0,0,1.25])cube([W-2*wall,W-2*wall,2.8],center=true);}
      translate([0,0,H-1.55])difference(){translate([-W/2,-W/2,0])cube([W,W,1.55]);translate([0,0,.75])cube([W-2*wall,W-2*wall,2.0],center=true);}
      for(a=[0:90:270])rotate([0,0,a])translate([0,W/2-.52,0])rotate([90,0,0])linear_extrude(1.15,center=true)gothic3_face2d();
      // Four inward-facing corner shelves support the bottom of the loose diffuser.
      // The diffuser starts at z=2.7; leave its lower rim on the shelves.
      for (x=[-1,1],y=[-1,1])
        translate([x*(W/2-wall-0.7), y*(W/2-wall-0.7), 2.15])
          cube([1.6,1.6,1.1],center=true);
      // Five projecting bosses on EACH lower rail, attached by overlapping band.
      for(a=[0:90:270])rotate([0,0,a])for(x=[-7.35,-3.68,0,3.68,7.35])
        translate([x,W/2+.13,1.2])rotate([90,0,0])cylinder(d=1.12,h=.5,center=true);
      // medallions raised above the tracery surface
      for(a=[0:90:270])rotate([0,0,a])for(x=[-8.1,0,8.1])
        translate([x,W/2+.13,12.7])rotate([90,0,0])cylinder(d=(x==0?2.3:1.7),h=.45,center=true);
     }
    }
    module gothic3_insert(){
     iw=W-2*(wall+insert_gap); ih=H-3.5;
     translate([0,0,ih/2+2.7])difference(){cube([iw,iw,ih],center=true);cube([iw-2*insert_wall,iw-2*insert_wall,ih+.4],center=true);}
    }
    // V9 — French Quarter wrought-iron interpretation.
    // All decorative relief remains integral with solid parapets.
    module gothic3_petal_path(pts,th=.5){gothic3_stroke(pts,th);}
    module gothic3_fleur2d(){
     union(){
      // Central lancet, with softened bulbous shoulders.
      offset(r=.18)polygon([[-.42,0],[.42,0],[.58,1.4],[.42,2.7],
        [.82,3.75],[.64,4.7],[0,6.1],[-.64,4.7],[-.82,3.75],[-.42,2.7],[-.58,1.4]]);
      for(s=[-1,1]){
       // Side petals curl outward and turn upward, like cast iron fleurs.
       hull(){translate([s*.45,1.35])circle(r=.62);translate([s*1.6,2.15])circle(r=.48);}
       hull(){translate([s*1.6,2.15])circle(r=.49);translate([s*2.15,3.45])circle(r=.34);}
       hull(){translate([s*2.15,3.45])circle(r=.34);translate([s*2.02,4.15])circle(r=.16);}
       translate([s*1.62,1.15])circle(r=.48);
      }
      translate([0,.9])offset(r=.16)square([3.45,.48],center=true);
     }
    }
    module gothic3_crown_silhouette(){
     // Full-height solid rail, its crest follows two broad curling waves.
     union(){
      translate([-10.65,0])square([21.3,1.45]);
      polygon([[-10.65,1.2],[-10.65,3.0],[-9.9,4.0],[-8.8,4.1],
        [-7.7,3.2],[-6.8,2.45],[-5.6,2.35],[-4.3,3.1],
        [-2.8,4.35],[-1.5,4.7],[0,4.1],[1.5,4.7],
        [2.8,4.35],[4.3,3.1],[5.6,2.35],[6.8,2.45],
        [7.7,3.2],[8.8,4.1],[9.9,4.0],[10.65,3.0],[10.65,1.2]]);
     }
    }
    module gothic3_crown_relief(){
     // Freestanding, connected wrought-iron tracery: NO solid backing panel.
     // Narrower strokes preserve the scroll shapes; thicker in depth for strength.
     translate([-10.65,0])square([21.3,1.25]); // continuous lower attachment rail
     for(s=[-1,1]){
      // Lower center of the arch into the lower rail; both halves self-anchor.
    //  stroke(curve([s*.3,.98],[s*3.5,5.0],[s*5.65,2.15],30),.57);
      gothic3_stroke(gothic3_curve([s*.15,.98],[s*3.5,5.0],[s*5.85,2.15],30),.57);
    //  stroke(curve([s*5.65,2.15],[s*8.1,.65],[s*9.1,3.35],28),.57);
      gothic3_stroke(gothic3_curve([s*5.65,1.85],[s*8.1,.65],[s*9.1,3.35],28),.57);
      // End scroll terminates against a straight, solid corner post.
      gothic3_stroke(gothic3_curve([s*9.1,3.35],[s*9.45,3.65],[s*9.55,3.3],16),.49);
      // Quarter-position curls now rise to join the upper sweep instead
      // of ending in a downward unsupported hook.
    //  stroke(curve([s*5.65,2.15],[s*4.45,3.65],[s*3.55,3.82],22),.47);
    //  stroke(curve([s*3.55,3.82],[s*3.15,4.25],[s*2.85,4.15],14),.44);
      translate([s*5.65,2.15])circle(r=.39);
      // Tie scroll ends into the base rail to avoid floating islands.
      // Rectangular corner replaces the downward-sloping support.
      translate([s*9.65-1.0,0])square([2.0,3.75]);
      // No diagonal support needed at the quarter-position curls.
     }
     translate([0,1.55])scale([.46,.44])gothic3_fleur2d();
    }
    // Broader, taller French Quarter fleur with strongly recurved outer petals.
    module gothic3_corner_fleur(){
     union(){
      scale([1.13,1.20])gothic3_fleur2d();
      for(side=[-1,1]){
       gothic3_stroke(gothic3_curve([side*1.9,2.8],[side*3.5,4.1],[side*3.25,5.25],24),.60);
       translate([side*3.25,5.25])circle(r=.30);
      }
     }
    }
    module gothic3_raised_corner_fleur(){
     // No pedestal: lower stem directly joins the solid square corner post.
     gothic3_corner_fleur();
    }
    // Gothic cross after supplied reference: four flared concave-pointed tips.
    // Lower stem has a flat foot extended into a solid peg.
    module gothic3_gothic_cross2d(){
     union(){
     polygon([
     // bottom foot and lower flared tip
     [-peg_width/2,-peg_length],[peg_width/2,-peg_length],
     [peg_width/2,0],[.95,.80],[1.25,1.15],[1.70,1.65],
     [1.35,2.0],[.88,2.40],[.78,2.95],
     // right edge of vertical shaft and underside of right arm
     [.78,8.72],[2.05,8.72],[2.62,8.60],[3.18,8.24],
     [3.53,7.95],[3.90,8.62],[4.32,8.97],[5.00,9.35],
     [4.32,9.72],[3.90,10.10],[3.53,10.78],
     [3.18,10.48],[2.62,10.10],[2.05,9.98],[.78,9.98],
     // right edge of upper shaft and top flared tip
     [.78,12.55],[.88,13.08],[1.35,13.48],[1.70,13.82],
     [1.25,14.18],[.65,14.78],[0,15.65],
     [-.65,14.78],[-1.25,14.18],[-1.70,13.82],
     [-1.35,13.48],[-.88,13.08],[-.78,12.55],
     // left side of upper shaft and left arm
     [-.78,9.98],[-2.05,9.98],[-2.62,10.10],[-3.18,10.48],
     [-3.53,10.78],[-3.90,10.10],[-4.32,9.72],[-5,9.35],
     [-4.32,8.97],[-3.90,8.62],[-3.53,7.95],
     [-3.18,8.24],[-2.62,8.60],[-2.05,8.72],[-.78,8.72],
     [-.78,2.95],[-.88,2.40],[-1.35,2.0],[-1.70,1.65],
     [-1.25,1.15],[-.95,.80],[-peg_width/2,0]
     ]);
     }
    }
    cross_thickness=1.7;
    // Solid rectangular extension of the cross foot.
    module gothic3_cross_local(){
     rotate([90,0,90])linear_extrude(cross_thickness,center=true)gothic3_gothic_cross2d();
    }
    module gothic3_crown_at(a){
     translate([roofW/2,roofW/2,0])rotate([0,0,a])
     translate([crown_radius,0,post_top_z])gothic3_cross_local();
    }
    module gothic3_crowns(){for(a=[45:90:315])gothic3_crown_at(a);}
    // Separately printable set, each cross laid flat, spaced for slicing.
    // Crosses lie on their broad faces; the solid pegs lie flat.
    module gothic3_crowns_print(){
     for(i=[0:3])translate([(i%2)*14,(floor(i/2))*21,cross_thickness/2])
     rotate([90,0,0])rotate([0,0,90])gothic3_cross_local();
    }
    // Same 45-degree local frame as the assembled cross.
    module gothic3_socket_frame(){
      for(a=[45:90:315])
        translate([roofW/2,roofW/2,0])rotate([0,0,a])
          translate([crown_radius,0,post_top_z])children();
    }
    module gothic3_socket_bosses(){
      gothic3_socket_frame()
        translate([0,0,-(post_top_z-1.6)/2])
          cube([cross_thickness+peg_clearance+2*socket_wall,
                peg_width+peg_clearance+2*socket_wall,post_top_z-1.6],center=true);
    }
    module gothic3_socket_cuts(){
      gothic3_socket_frame()
        translate([0,0,-peg_hole_depth/2+.05])
          cube([cross_thickness+peg_clearance,peg_width+peg_clearance,peg_hole_depth+.1],center=true);
    }
    module gothic3_roof(){
     union(){
     difference(){
      union(){
       gothic3_socket_bosses();
       // Flat cornice, shallow domed/pyramidal cap, crowned on all four sides.
       cube([roofW,roofW,2.0],center=false);
       translate([roofW/2,roofW/2,2])hull(){
        linear_extrude(.05)square([roofW-1.8,roofW-1.8],center=true);
        translate([0,0,3.5])linear_extrude(.05)square([7,7],center=true);
       }
       for(a=[0:90:270])translate([roofW/2,roofW/2,0])rotate([0,0,a]){
         // Open scrollwork, thickened front-to-back; overlaps cornice below.
         translate([0,roofW/2-1.0,1.6])rotate([90,0,0])
           linear_extrude(crown_thickness,center=true)gothic3_crown_relief();
       }
       translate([roofW/2,roofW/2,2])cylinder(d=7.6,h=4.2);
       translate([roofW/2,roofW/2,8.65])rotate([90,0,0])linear_extrude(1.9,center=true)difference(){circle(d=5.5);circle(d=2.6);}
      }
    
      gothic3_socket_cuts();
      // Socket and snug slip fit at bottom. Roof local origin is lower left.
      translate([(roofW-W-2*fit)/2,(roofW-W-2*fit)/2,-.1])cube([W+2*fit,W+2*fit,roof_seat+.1]);
      translate([roofW/2,roofW/2,-.1])cylinder(d=led_d,h=led_depth+.1);
      translate([roofW/2,roofW/2,led_depth-.15])scale([1.25,.625,1])cylinder(r=1,h=8);
     }

     }
    }
    module gothic3_roof_centered(){translate([-roofW/2,-roofW/2,0])gothic3_roof();}
    module gothic3_assembled(){color("#393532")gothic3_body();color("#efebe1")gothic3_insert();
     color("#393532")translate([0,0,H-roof_seat]){gothic3_roof_centered();translate([-roofW/2,-roofW/2,0])gothic3_crowns();}}
    // Top mating square only: 3mm of upper body, roof socket, 10mm of diffuser.
    module gothic3_fit_test(){
      translate([0,0,-(H-3)])intersection(){gothic3_body();translate([-W/2-1,-W/2-1,H-3])cube([W+2,W+2,3]);}
      translate([32,0,0])intersection(){gothic3_roof_centered();translate([-roofW/2-1,-roofW/2-1,0])cube([roofW+2,roofW+2,2.7]);}
      translate([64,0,-2.7])intersection(){gothic3_insert();translate([-W/2,-W/2,2.7])cube([W,W,10]);}
    }
    // One actual roof corner including its recessed socket, plus one detachable cross.
    module gothic3_cross_fit_test(){
      intersection(){gothic3_roof();translate([roofW/2,roofW/2,0])cube([roofW+5,roofW+5,post_top_z+peg_length+2]);}
      translate([29,0,0])gothic3_crowns_print_one();
    }
    module gothic3_crowns_print_one(){
      translate([0,0,cross_thickness/2])rotate([90,0,0])rotate([0,0,90])gothic3_cross_local();
    }
    if(view=="fit_test")gothic3_fit_test();
    else if(view=="cross_fit_test")gothic3_cross_fit_test();
    else if(view=="body")gothic3_body();
    else if(view=="roof")gothic3_roof_centered();
    else if(view=="crowns")gothic3_crowns_print();
    else if(view=="crowns_assembled")translate([-roofW/2,-roofW/2,0])gothic3_crowns();
    else if(view=="insert")gothic3_insert();
    else if(view=="assembled")gothic3_assembled();
    else if(view=="exploded"){
     gothic3_body();translate([30,0,0])gothic3_insert();translate([0,0,H+10])gothic3_roof_centered();
     translate([37,-10,0])gothic3_crowns_print();
    }
    else if(view=="all_parts" || view=="print_layout"){
     translate([0,0,H])rotate([180,0,0])gothic3_body();
     translate([35,0,0])gothic3_roof_centered();
     translate([65,0,0])gothic3_insert();
     // Include the separate detachable crown set in the complete print layout.
     translate([96,0,0]) gothic3_crowns_print();
     translate([0,55,0]) gothic3_fit_test();
     translate([0,95,0]) gothic3_cross_fit_test();
    }
}

if (is_undef(lantern_style)) gothic3_build();
