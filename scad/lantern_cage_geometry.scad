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
// Geometry on a sphere: angles measured from the north pole.
function polar_pt(rad,theta,phi) = [rad*sin(theta)*cos(phi),rad*sin(theta)*sin(phi),rad*cos(theta)];
// twist_mode: 0 = no twist, 1 = upper hemisphere, 2 = lower hemisphere.
// Both halves meet at the same angular offset at the equator.
// Normal: lower half continues twisting; reversed: it unwinds toward the bottom.
function cage_twist_offset(theta,twist_mode=0) =
    twist_mode==0 ? 0 : cage_twist_angle *
    (twist_mode==1 ? (theta-18)/72 :
        (reverse_twist_direction ? (theta-18)/72 : 2-(theta-18)/72));
function cage_point(rad,theta,phi,twist_mode=0) =
    polar_pt(rad,theta,phi+cage_twist_offset(theta,twist_mode));
module meridian(theta0,theta1,phi,w_top,w_bottom,twist_mode=0) {
    R=(cage_d-cage_rib_width)/2;
    steps=max(2,ceil(abs(theta1-theta0)/6));
    for (i=[0:steps-1]) {
        t1=theta0+(theta1-theta0)*i/steps;
        t2=theta0+(theta1-theta0)*(i+1)/steps;
        w1=w_top+(w_bottom-w_top)*(t1-theta0)/max(0.01,theta1-theta0);
        w2=w_top+(w_bottom-w_top)*(t2-theta0)/max(0.01,theta1-theta0);
        strut(cage_point(R,t1,phi,twist_mode),cage_point(R,t2,phi,twist_mode),w1,w2);
    }
}
module latitude_ring(theta,segments=72,w=cage_rib_width) {
    R=(cage_d-cage_rib_width)/2;
    for(i=[0:segments-1])
        strut(polar_pt(R,theta,360*i/segments),polar_pt(R,theta,360*(i+1)/segments),w,w);
}

// Patterns are built around a sphere centered at z=0. Top/bottom sections
// use the same pattern generator; a flat equatorial glue ring is added.
// Upper and lower cage patterns are generated from a common northern
// hemisphere, then mirrored. The equator is trimmed perfectly flat at z=0.
module cage_north_pattern(twist_mode=1) {
    R=(cage_d-cage_rib_width)/2;
    intersection() {
        union() {
            if(cage_pattern=="longitude") {
                for(i=[0:cage_spokes-1])
                    meridian(18,90,i*360/cage_spokes,cage_rib_width,cage_rib_width,twist_mode);
            }
            if(cage_pattern=="belt") {
                // Four paired meridians. Each pair has short crosspieces at
                // theta=76 and at the equator. Mirroring creates the lower
                // crosspiece and a continuous rectangular frame across z=0.
                // Twist is applied to every point, including the crosspieces.
                for (i=[0:3]) {
                    center=i*90;
                    left=center-belt_pair_spacing/2;
                    right=center+belt_pair_spacing/2;
                    for(phi=[left,right])
                        meridian(18,90,phi,belt_rib_width,belt_rib_width,twist_mode);
                    for(t=[belt_frame_latitude,90])
                        for(j=[0:7])
                            strut(cage_point(R,t,left+(right-left)*j/8,twist_mode),
                                  cage_point(R,t,left+(right-left)*(j+1)/8,twist_mode),
                                  belt_rib_width,belt_rib_width);
                }
            }
            if(cage_pattern=="belt2") {
                // Four paired spokes terminate in HALF of a square frame.
                // The reflected lower half completes each equatorial square.
                // Two circumferential rails connect neighboring frames.
                box_top=76;
                box_half_width=belt_pair_spacing/2+3;
                rail_thetas=[82,87];
                arc_steps=12;
                for(i=[0:3]) {
                    center=i*90;
                    left=center-belt_pair_spacing/2;
                    right=center+belt_pair_spacing/2;
                    outer_left=center-box_half_width;
                    outer_right=center+box_half_width;
                    next_outer_left=center+90-box_half_width;
                    // Spokes stop at the box, rather than crossing its face.
                    for(phi=[left,right])
                        meridian(18,box_top,phi,belt_rib_width,belt_rib_width,twist_mode);
                    // Short shoulders join the spokes to the square's top edge.
                    for(j=[0:arc_steps-1])
                        strut(cage_point(R,box_top,outer_left+(outer_right-outer_left)*j/arc_steps,twist_mode),
                              cage_point(R,box_top,outer_left+(outer_right-outer_left)*(j+1)/arc_steps,twist_mode),
                              belt_rib_width,belt_rib_width);
                    // Two vertical sides of the upper half-square.
                    for(phi=[outer_left,outer_right])
                        meridian(box_top,90,phi,belt_rib_width,belt_rib_width,twist_mode);
                    // Double lines linking adjacent squares, with no equator ring.
                    for(t=rail_thetas)
                        for(j=[0:arc_steps-1])
                            strut(cage_point(R,t,outer_right+(next_outer_left-outer_right)*j/arc_steps,twist_mode),
                                  cage_point(R,t,outer_right+(next_outer_left-outer_right)*(j+1)/arc_steps,twist_mode),
                                  belt_rib_width,belt_rib_width);
                }
            }
            if(cage_pattern=="belt3") {
                // Four doubled spokes terminate in solid equatorial square pads.
                // Each hemisphere supplies one half of each solid square.
                // A single rail near the equator joins neighboring pads
                // on each half; no outer rail or equatorial glue ring.
                box_half_width=belt_pair_spacing/2+3;
                // Equal angular width and total height: square at the equator.
                box_top=90-box_half_width;
                pad_thickness=max(cage_rib_depth,belt_rib_width);
                rail_theta=87; // Keep only the rail closest to the equator
                arc_steps=12;
                for(i=[0:3]) {
                    center=i*90;
                    left=center-belt_pair_spacing/2;
                    right=center+belt_pair_spacing/2;
                    outer_left=center-box_half_width;
                    outer_right=center+box_half_width;
                    next_outer_left=center+90-box_half_width;
                    for(phi=[left,right])
                        meridian(18,box_top,phi,belt_rib_width,belt_rib_width,twist_mode);
                    // Square-edged solid half-pad. The mirrored half makes
                    // a full square, rather than the previous tall rectangle.
                    // Small tangent-aligned cubes give the hull crisp corners.
                    hull()
                        for(t=[box_top,90])
                            for(phi=[outer_left,outer_right])
                                translate(cage_point(R,t,phi,twist_mode))
                                    rotate([0,0,phi+cage_twist_offset(t,twist_mode)])
                                        rotate([0,t,0])
                                            cube([pad_thickness,pad_thickness,pad_thickness],center=true);
                    // One circumferential rail between each adjacent pair
                    // of solid pads (mirrored to the lower hemisphere).
                    for(j=[0:arc_steps-1])
                        strut(cage_point(R,rail_theta,outer_right+(next_outer_left-outer_right)*j/arc_steps,twist_mode),
                              cage_point(R,rail_theta,outer_right+(next_outer_left-outer_right)*(j+1)/arc_steps,twist_mode),
                              belt_rib_width,belt_rib_width);
                }
            }
            if(cage_pattern=="victorian") {
                // Victorian cast-iron arches: each upright splits into two
                // rounded half-arches. Adjacent arches meet at the equator.
                // The lower hemisphere mirrors the shape and continues the twist.
                // There is deliberately NO equatorial circumferential ring.
                bay=360/cage_spokes;
                crown_theta=52;
                arch_steps=14;
                for(i=[0:cage_spokes-1]) {
                    center=i*bay;
                    meridian(18,crown_theta,center,
                             victorian_rib_width,victorian_rib_width,twist_mode);
                    // Left and right rounded branches from the crown to
                    // the equatorial joints, each tracing a quarter ellipse
                    // in angular coordinates on the sphere.
                    for(side=[-1,1])
                        for(j=[0:arch_steps-1]) {
                            u1=90*j/arch_steps;
                            u2=90*(j+1)/arch_steps;
                            t1=crown_theta+(90-crown_theta)*sin(u1);
                            t2=crown_theta+(90-crown_theta)*sin(u2);
                            p1=center+side*(bay/2)*(1-cos(u1));
                            p2=center+side*(bay/2)*(1-cos(u2));
                            strut(cage_point(R,t1,p1,twist_mode),
                                  cage_point(R,t2,p2,twist_mode),
                                  victorian_rib_width,victorian_rib_width);
                        }
                }
            }
            if(cage_pattern=="japanese") {
                // Irregular, intentionally asymmetrical stepped lattice.
                // Each upright wanders in angle and has staggered horizontal
                // connections. Deterministic (no random seed surprises).
                step=360/cage_spokes;
                for(i=[0:cage_spokes-1]) {
                    phi=i*step;
                    t_low=34+((i*7)%13);
                    t_high=59+((i*11)%16);
                    drift=step*(0.12+((i*3)%5)*0.045);
                    // Three different longitudinal positions, with short
                    // connecting elbows at both staggered levels.
                    meridian(18,t_low,phi,japanese_rib_width,japanese_rib_width,twist_mode);
                    for(j=[0:5])
                        strut(cage_point(R,t_low,phi+drift*j/6,twist_mode),
                              cage_point(R,t_low,phi+drift*(j+1)/6,twist_mode),
                              japanese_rib_width,japanese_rib_width);
                    meridian(t_low,t_high,phi+drift,japanese_rib_width,japanese_rib_width,twist_mode);
                    for(j=[0:5])
                        strut(cage_point(R,t_high,phi+drift-drift*j/6,twist_mode),
                              cage_point(R,t_high,phi+drift-drift*(j+1)/6,twist_mode),
                              japanese_rib_width,japanese_rib_width);
                    meridian(t_high,90,phi,japanese_rib_width,japanese_rib_width,twist_mode);
                    // Short, uneven crossbars rather than continuous rings.
                    for(k=[0:1]) {
                        t=k==0?t_low:t_high;
                        start=k==0?phi:phi+drift;
                        arc=step*(0.26+((i+k*3)%4)*0.085);
                        for(j=[0:7])
                            strut(cage_point(R,t,start+arc*j/8,twist_mode),
                                  cage_point(R,t,start+arc*(j+1)/8,twist_mode),
                                  japanese_rib_width*0.85,japanese_rib_width*0.85);
                    }
                }
            }
            if(cage_pattern=="grid1") {
                // Shoji-inspired cage: straight radial uprights and a single
                // low crossbar per hemisphere. No staggered or wandering ribs.
                // Slimmer than the other cage patterns for an airy appearance.
                shoji_w = 1.25;
                shoji_cross_w = 1.15;
                for(i=[0:cage_spokes-1])
                    meridian(18,90,i*360/cage_spokes,shoji_w,shoji_w,twist_mode);
                latitude_ring(69,w=shoji_cross_w);
            }
            if(cage_pattern=="grid2") {
                // Shoji panels: strong continuous posts, a low transom,
                // and an off-center slender muntin in each bay.
                // Deliberately unequal panel widths, not a uniform grid.
                bay=360/cage_spokes;
                post_w=1.65;
                muntin_w=0.95;
                transom_w=1.10;
                for(i=[0:cage_spokes-1]) {
                    phi=i*bay;
                    meridian(18,90,phi,post_w,post_w,twist_mode);
                    // The off-center muntin begins below the open upper panel.
                    meridian(55,90,phi+bay*0.39,muntin_w,muntin_w,twist_mode);
                    // Low transom across the whole bay, following the sphere.
                    for(j=[0:9])
                        strut(cage_point(R,73,phi+bay*j/10,twist_mode),
                              cage_point(R,73,phi+bay*(j+1)/10,twist_mode),
                              transom_w,transom_w);
                }
            }
            if(cage_pattern=="grid3") {
                // Simple repeating shoji bays. All positions are fixed,
                // not staggered or pseudo-random.
                bay=360/cage_spokes;
                post_w=1.45;
                lattice_w=0.95;
                // The lower hemisphere continues the same twist through the equator.
                for(i=[0:cage_spokes-1]) {
                    phi=i*bay;
                    // Primary uprights form the panel boundaries.
                    meridian(18,90,phi,post_w,post_w,twist_mode);
                    // A narrow, centered muntin runs between the upper
                    // frame and the low crosspiece.
                    meridian(18,70,phi+bay/2,lattice_w,lattice_w,twist_mode);
                    // One transom across each bay; short segmented arc
                    // follows the existing spherical cage surface.
                    for(j=[0:11])
                        strut(cage_point(R,70,phi+bay*j/12,twist_mode),
                              cage_point(R,70,phi+bay*(j+1)/12,twist_mode),
                              lattice_w,lattice_w);
                }
            }
        }
        translate([-R-5,-R-5,0]) cube([2*R+10,2*R+10,R+10]);
    }
    // Other patterns retain the equatorial glue ring; Victorian joins at arch tips.
    if(cage_pattern!="victorian" && cage_pattern!="belt" && cage_pattern!="belt2" && cage_pattern!="belt3")
        ring(cage_d,equator_inner_d,cage_equator_thickness);
}
// Single-piece minimal cage: cup, two slender bowed arms, and bottom plate.
// The globe is pressed in sideways by temporarily spreading the arms.
module cage_minimal() {
    R=globe_d/2;
    shell_r=R+cage_clearance/2+cage_rib_depth/2;
    translate([0,0,R]) globe_cup();
    translate([0,0,-R-1]) bottom_plate();
    for(i=[0:1]) rotate([0,0,i*minimal_support_angle]) {
        // Positive overlaps at cup and plate avoid disconnected STL shells.
        strut([cup_d/2-2,0,R+1],
              polar_pt(shell_r,27,0),
              minimal_support_width,minimal_support_width);
        meridian(27,153,0,minimal_support_width,minimal_support_width);
        strut(polar_pt(shell_r,153,0),
              [cage_bottom_plate_d/2-2,0,-R-0.3],
              minimal_support_width,minimal_support_width);
    }
}
// Claw is sized from the actual globe, not the unused equatorial ring.
// Clearance is diametral; negative values preload the flexible arms.
module claw_arm(phi) {
    R=globe_d/2;
    steps=max(2,ceil(abs(claw_end_angle-18)/3));
    function width(t)=claw_thickness_top+(claw_thickness_bottom-claw_thickness_top)*t;
    function angle(t)=18+(claw_end_angle-18)*t;
    // Positive bias opens the upper arc and tightens the lower arc.
    function bias(a)=claw_clearance_bias*(a<=90 ? (90-a)/72 :
                         -(a-90)/max(0.01,claw_end_angle-90));
    function point(t)=polar_pt(R+(cage_clearance+bias(angle(t)))/2+width(t)/2,
                               angle(t),phi)+[0,0,1.5];
    p=point(0);
    // Join the arm to the solid underside of the cup.
    strut(p,[p[0],p[1],R+2.5],width(0),width(0));
    for(i=[0:steps-1])
        strut(point(i/steps),point((i+1)/steps),width(i/steps),width((i+1)/steps));
}
module cage_upper() {
    R=globe_d/2;
    if(cage_pattern=="minimal") {
        cage_minimal();
    } else if(cage_pattern=="claw") {
        translate([0,0,R]) globe_cup();
        for(i=[0:claw_spokes-1])
            claw_arm(i*360/claw_spokes);
    } else if(cage_pattern=="plate_only") {
        translate([0,0,R]) globe_cup();
    } else {
        cage_north_pattern();
        translate([0,0,R]) globe_cup();
    }
}
module cage_lower() {
    R=globe_d/2;
    // Plate rests at z=0; equatorial flat face is at z=R.
    translate([0,0,R]) mirror([0,0,1]) cage_north_pattern(2);
    bottom_plate();
}
module cage_assembly() {
    R=globe_d/2;
    // Diffuser's center is determined by its open-bottom cut.
    diffuser_center=sqrt(max(0,R*R-pow(globe_opening_d/2,2)));
    if(cage_pattern=="plate_only") {
        translate([0,0,R]) cage_upper();
        bottom_plate();
    } else if(cage_pattern=="claw") {
        translate([0,0,R]) cage_upper();
    } else if(cage_pattern=="minimal") {
        cage_minimal();
    } else {
        translate([0,0,R]) cage_upper();
        cage_lower();
        if(cage_pattern!="victorian" && cage_pattern!="belt" && cage_pattern!="belt2" && cage_pattern!="belt3")
            cage_clips_assembly(R);
    }
            %translate([0,0,R-diffuser_center+(cage_pattern=="claw" ? 1.5 : 0)]) globe_diffuser();
}


// Straight U-shaped equator clips. The U opening faces radially inward.
// In print mode each clip is rotated onto its side for support-free printing.
function cage_clip_tangential_w() = cage_clip_width > 0 ? cage_clip_width : cage_equator_width/2;
function cage_clip_radial_depth() = cage_equator_width + cage_clip_extra_depth;
function cage_clip_outer_h() = 2*cage_equator_thickness - cage_clip_grip + 2*cage_clip_wall;
module cage_clip() {
    d=cage_clip_radial_depth();
    w=cage_clip_tangential_w();
    h=cage_clip_outer_h();
    assert(d>cage_clip_wall && w>0 && 2*cage_equator_thickness>cage_clip_grip,
           "Invalid cage clip dimensions");
    difference() {
        cube([d,w,h]);
        // Channel open on the inner radial face, across the entire tangential width.
        translate([-EPS,-EPS,cage_clip_wall])
            cube([d-cage_clip_wall+EPS,w+2*EPS,2*cage_equator_thickness-cage_clip_grip]);
    }
}
module cage_clips_print() {
    // Rotate to lay a broad flat face on the print bed; U opens sideways.
    for(i=[0:cage_clip_count-1])
        translate([i*(cage_clip_radial_depth()+3),0,cage_clip_tangential_w()])
            rotate([90,0,0]) cage_clip();
}
module cage_clips_assembly(equator_z=0) {
    for(i=[0:cage_clip_count-1])
        rotate([0,0,i*360/cage_clip_count])
            translate([cage_d/2-cage_clip_radial_depth(),-cage_clip_tangential_w()/2,
                       equator_z-cage_clip_outer_h()/2]) cage_clip();
}
