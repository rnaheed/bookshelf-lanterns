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
// ---------- Miniature hurricane lantern ----------
// Body and cap are independent pieces. Two resilient upper arms have shallow
// spherical sockets that clip over the cap's lateral bumps. No friction post
// receivers. The metal bail goes through paired eyelets on the arm bends.
// Right-arm silhouette in X/Z. Angles use 0 degrees = 3 o'clock,
// 90 degrees = straight up. Three smooth Bezier segments provide:
// 20-degree outward departure, approximately 110-degree inward-leaning rise,
// and a tighter 165-degree inward approach to the snap socket.
// Left arm is an exact mirror. Adjust the shoulder and elbow dimensions
// with cap snap receivers tracking the moved arm tips.
hurricane_arm_start_x = hurricane_base_d/2-1.4;
hurricane_arm_start_z = 5;
hurricane_arm_shoulder_x = hurricane_base_d/2+2.6;
hurricane_arm_shoulder_z = 7.3;
hurricane_arm_elbow_x = hurricane_arm_shoulder_x-3.5;
hurricane_arm_elbow_z = hurricane_h-1.75;
hurricane_arm_tip_x = hurricane_cap_d/2-0.7;
hurricane_arm_tip_z = hurricane_h-1;
function h_bezier(a,b,c,d,t) =
    a*pow(1-t,3) + 3*b*pow(1-t,2)*t + 3*c*(1-t)*t*t + d*t*t*t;
function h_segment(t,p0,p1,p2,p3) =
    [h_bezier(p0[0],p1[0],p2[0],p3[0],t),
     h_bezier(p0[1],p1[1],p2[1],p3[1],t)];
// The upper run stays almost straight to near the cap. The last bend
// approaches the cap horizontally (180 degrees, right arm), so the tip
// can be a simple inward-facing hemispherical stud.
function hurricane_arm_xz(t) =
    t <= 0.20 ? h_segment(t/0.20,
        [hurricane_arm_start_x,hurricane_arm_start_z],
        [hurricane_arm_start_x+1.2,hurricane_arm_start_z+1.2*tan(20)],
        [hurricane_arm_shoulder_x-0.9,hurricane_arm_shoulder_z-0.35],
        [hurricane_arm_shoulder_x,hurricane_arm_shoulder_z]) :
    t <= 0.92 ? h_segment((t-0.20)/0.72,
        [hurricane_arm_shoulder_x,hurricane_arm_shoulder_z],
        [hurricane_arm_shoulder_x-1.4,hurricane_arm_shoulder_z+4],
        [hurricane_arm_elbow_x+1.4,hurricane_arm_elbow_z-4],
        [hurricane_arm_elbow_x,hurricane_arm_elbow_z]) :
    h_segment((t-0.92)/0.08,
        [hurricane_arm_elbow_x,hurricane_arm_elbow_z],
        [hurricane_arm_elbow_x-0.05,hurricane_arm_elbow_z+0.75],
        [hurricane_arm_tip_x+1.5,hurricane_arm_tip_z],
        [hurricane_arm_tip_x,hurricane_arm_tip_z]);
function hurricane_arm_point(side,t) =
    [side*hurricane_arm_xz(t)[0],0,hurricane_arm_xz(t)[1]];
module hurricane_arm_solid(side) {
    steps=48;
    for(i=[0:steps-1]) {
        t1=i/steps; t2=(i+1)/steps;
        strut(hurricane_arm_point(side,t1),hurricane_arm_point(side,t2),
              hurricane_arm_width,hurricane_arm_width);
    }
    // Longitudinal fluting on the curved arms.
    if(hurricane_arm_grooves>0)
        for(k=[0:hurricane_arm_grooves-1])
            for(i=[3:44]) {
                t1=i/48; t2=(i+1)/48;
                p1=hurricane_arm_point(side,t1);
                p2=hurricane_arm_point(side,t2);
                yoff=(k-(hurricane_arm_grooves-1)/2)*0.72;
                strut([p1[0]+side*hurricane_arm_width*0.43,yoff,p1[2]],
                      [p2[0]+side*hurricane_arm_width*0.43,yoff,p2[2]],
                      hurricane_arm_groove_d,hurricane_arm_groove_d);
            }
    // Eyelet on the OUTER upper shoulder, before the horizontal inward turn.
    // The through-hole runs front-to-back (Y axis) for a bent wire bail.
    eye=hurricane_arm_point(side,0.925);
    eye_center=[eye[0]+side*(hurricane_arm_width*0.35+hurricane_bail_eyelet_offset),0,eye[2]+0.95];
    // Smaller, slightly higher eyelets, fused to the arm by a short web.
    // The bail eye is exclusively mechanical.
    difference() {
        union() {
            translate(eye_center)
                rotate([90,0,0]) cylinder(d=hurricane_bail_eyelet_od,h=2.4,center=true,$fn=40);
            strut(eye,eye_center,1.25,1.25);
        }
        translate(eye_center)
            rotate([90,0,0]) cylinder(d=hurricane_bail_wire_d+fit_clearance,h=3.2,center=true,$fn=32);

    }
    // Inward-facing hemisphere: its flat face is at the arm endpoint.
    // This avoids an angled socket and is easy to mate to the cap.
    tip=hurricane_arm_point(side,1);
    translate(tip) intersection() {
        sphere(d=hurricane_snap_ball_d,$fn=48);
        translate([-side*hurricane_snap_ball_d/2,-hurricane_snap_ball_d,-hurricane_snap_ball_d])
            cube([hurricane_snap_ball_d/2,2*hurricane_snap_ball_d,2*hurricane_snap_ball_d]);
    }
}
module hurricane_arm(side) {
    // Straight passage: insert the LED lead downward from the upper exit.
    eye=hurricane_arm_point(side,0.925);
    tip=hurricane_arm_point(side,1);
    eye_center=[eye[0]+side*(hurricane_arm_width*0.35+hurricane_bail_eyelet_offset),0,eye[2]+0.95];
    // Lower the inner entrance toward the underside of the arm tip.
    hole_z=tip[2]-hurricane_arm_width-0.2;
    start_x=abs(tip[0])-hurricane_snap_ball_d-0.5;
    exit_x=abs(eye_center[0])-hurricane_bail_eyelet_od/2-hurricane_lead_hole_d/2-0.1;
    exit_z=max(tip[2],eye[2])+hurricane_arm_width/2+1;
    difference() {
        hurricane_arm_solid(side);
        hull() {
            translate([side*start_x,0,hole_z]) sphere(d=hurricane_lead_hole_d,$fn=24);
            translate([side*exit_x,0,exit_z]) sphere(d=hurricane_lead_hole_d,$fn=24);
        }
    }
}

module hurricane_body() {
    // Rolled fuel tank base with ridged bottom lip.
    cylinder(d=hurricane_base_d+2,h=1.3);
    translate([0,0,1.3]) cylinder(d1=hurricane_base_d+1,d2=hurricane_base_d-1,h=3.5);
    translate([0,0,4.8]) cylinder(d=hurricane_base_d+0.5,h=1.2);
    translate([0,0,6]) cylinder(d1=hurricane_base_d-2,d2=hurricane_diffuser_d-1,h=2);
    // Smaller filler on the sloping upper shoulder of the enlarged tank.
    // Its axis points outward toward the front and upward, not horizontally.
    translate([0,-hurricane_base_d/2+2.1,6.05])
        rotate([48,0,0]) {
            cylinder(d=hurricane_oil_filler_d-0.6,h=hurricane_oil_filler_h,$fn=32);
            translate([0,0,hurricane_oil_filler_h-0.9])
                cylinder(d=hurricane_oil_filler_d,h=1.1,$fn=32);
        }
    for(side=[-1,1]) hurricane_arm(side);
    // Open underside to accept LED or optional diffuser light path.
    translate([0,0,7.5]) ring(hurricane_diffuser_d+0.8,
        hurricane_diffuser_neck_d+hurricane_diffuser_neck_clearance,1.3);
}
module hurricane_diffuser() {
    // Hollow elliptical shell. Keep the user's corrected outer dimensions
    // and the z=0 bottom clipping plane; remove the interior, not merely
    // a narrow central cylinder.
    bottom=4.8;
    top=hurricane_h;
    H=top-bottom+4.8;
    wall=0.2;
    intersection() {
        difference() {
            // Existing exterior: unchanged.
            translate([0,0,-4.8])
                scale([1,1,H/hurricane_diffuser_d])
                    translate([0,0,hurricane_diffuser_d/2])
                        sphere(d=hurricane_diffuser_d);
            // Concentric ellipsoidal cavity. Its bottom lies below z=0,
            // so the diffuser is open across its clipped bottom face.
            translate([0,0,-4.8+H/2])
                scale([1,1,(H-2*wall)/(hurricane_diffuser_d-2*wall)])
                    sphere(d=hurricane_diffuser_d-2*wall);
            // Preserve the LED opening at the upper end.
            translate([0,0,-EPS])
                cylinder(d=led_hole_d+1,h=H+2*EPS);
        }
        translate([-hurricane_diffuser_d,-hurricane_diffuser_d,0])
            cube([2*hurricane_diffuser_d,2*hurricane_diffuser_d,H+EPS]);
    }
}
module hurricane_cap() {
    // Bottom at local z=0. Concentric rolled hood, ventilator windows,
    // tapered chimney and single flared crown like the reference oil lantern.
    difference() {
        union() {
            cylinder(d=hurricane_cap_d+2,h=1.4);
            translate([0,0,1.4]) cylinder(d1=hurricane_cap_d+2,d2=hurricane_cap_d-1,h=1.5);
            translate([0,0,2.9]) cylinder(d=hurricane_cap_d-1,h=3.6);
            translate([0,0,6.5]) cylinder(d1=hurricane_cap_d-1,d2=hurricane_cap_d+1,h=1.2);
            translate([0,0,7.7]) cylinder(d1=hurricane_cap_d+3,d2=hurricane_cap_d-2,h=2.1);
            translate([0,0,9.8]) cylinder(d=mount_d-1,h=2.2);
            // Sockets are carved directly into the cap's sidewall.
            // No raised balls here: the studs are on the flexible arms.
        }
        // Hollow underside for soldering access and wire slack.
        translate([0,0,-EPS]) cylinder(d=hurricane_diffuser_neck_d+hurricane_diffuser_neck_clearance,h=7.4);
        translate([0,0,7.35]) cylinder(d1=hurricane_diffuser_neck_d+hurricane_diffuser_neck_clearance,d2=mount_d-3,h=3.65);
        // Vent holes around chimney.
        for(a=[0:360/hurricane_top_vent_count:359])
            rotate([0,0,a]) translate([hurricane_cap_d/2-1.0,0,4.5])
                rotate([0,90,0]) cylinder(d=2.4,h=4,center=true,$fn=20);
        // Spherical cavities with narrower radial entry holes. The old
        // cavities were buried in the cap: no usable side opening existed.
        for(side=[-1,1]) {
            // Keep the snap socket but prevent its spherical floor from
            // breaking through the underside as a separate round hole.
            intersection() {
                translate([side*hurricane_arm_tip_x,0,1.5])
                    sphere(d=hurricane_snap_ball_d+hurricane_snap_clearance,$fn=48);
                translate([-hurricane_cap_d,-hurricane_cap_d,0.4])
                    cube([2*hurricane_cap_d,2*hurricane_cap_d,12]);
            }
            translate([side*hurricane_arm_tip_x,0,1.5])
                rotate([0,90,0])
                    cylinder(d=hurricane_snap_mouth_d,h=10,center=true,$fn=48);
            // Open the radial lead path to the bottom edge for assembly
            // over the already installed LED (0.54 mm leads).
            translate([side*hurricane_arm_tip_x-5,-0.4,-EPS])
                cube([10,0.8,1.5+EPS]);
        }

    }
}
module hurricane_assembly() {
    hurricane_body();
    translate([0,0,8]) hurricane_diffuser();
    // Cap lateral pockets align with horizontal arm studs at z=hurricane_h-1.
    translate([0,0,hurricane_h-2.5]) hurricane_cap();
}

