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
// ---------- Spherical diffuser ----------
// North pole is ALWAYS opened for the LED. The user cutoff parameter
// controls the SOUTH pole, not the LED end. Printable part has its lowest
// point at Z=0, with north pointing upward.
module globe_diffuser() {
    R=globe_d/2;
    bottom_angle=max(0,min(89,globe_top_cutoff_angle));
    bottom_z=-R*cos(bottom_angle);
    top_z=sqrt(max(0,R*R-pow(globe_led_opening_d/2,2)));
    translate([0,0,-bottom_z])
    difference() {
        intersection() {
            sphere(r=R);
            translate([-R-1,-R-1,bottom_z])
                cube([2*R+2,2*R+2,top_z-bottom_z]);
        }
        // Always hollow interior, with selectable open or solid bottom.
        // "solid" means closed bottom, not a completely solid 40 mm ball.
        if(globe_bottom_mode=="open")
            sphere(r=max(0.1,R-globe_wall));
        else
            intersection() {
                sphere(r=max(0.1,R-globe_wall));
                translate([-R-1,-R-1,bottom_z+globe_wall])
                    cube([2*R+2,2*R+2,2*R+2]);
            }
        // Enforce a through-opening for LED at the north pole.
        translate([0,0,top_z-2*globe_wall])
            cylinder(d=globe_led_opening_d,h=2*globe_wall+2);
        // For open mode, flatten the south opening even if a full sphere
        // is requested; the previous globe_opening_d remains the minimum.
        if(globe_bottom_mode=="open")
            translate([0,0,bottom_z-1])
                cylinder(d=globe_opening_d,h=2);
    }
}
// Paper lantern: shell and reinforcement bands are independent optical thicknesses.
// All reinforcing material is inside the outer spherical surface.
function paper_varied_width(base,index,offset=0) =
    base * (1 + variance/100 * rands(-1,1,1,seed+index+offset)[0]);

// Reuse the globe's south opening and top LED opening for every shell layer.
module paper_spherical_layer(thickness) {
    R=globe_d/2;
    bottom_angle=max(0,min(89,globe_top_cutoff_angle));
    bottom_z=-R*cos(bottom_angle);
    top_z=sqrt(max(0,R*R-pow(globe_led_opening_d/2,2)));
    translate([0,0,-bottom_z]) difference() {
        intersection() {
            difference() {
                sphere(r=R);
                sphere(r=max(0.1,R-thickness));
            }
            translate([-R-1,-R-1,bottom_z])
                cube([2*R+2,2*R+2,top_z-bottom_z]);
        }
        translate([0,0,top_z-2*thickness-1])
            cylinder(d=globe_led_opening_d,h=2*thickness+3);
        translate([0,0,bottom_z-1])
            cylinder(d=globe_opening_d,h=3);
    }
}

module paper_globe() {
    R=globe_d/2;
    paper_spherical_layer(paper_thickness*multiplier_a);
    // Each vertical seam is one constant-width radial strip, varied by seed.
    // A half-strip starts at the center and extends to the positive radius,
    // preventing an unintended seam on the opposite side.
    for(i=[0:vertical_seams-1]) {
        w=paper_varied_width(vertical_width,i,1000);
        rotate([0,0,i*360/vertical_seams])
            intersection() {
                paper_spherical_layer(paper_thickness*multiplier_b);
                translate([0,-w/2,-1])
                    cube([R+1,w,globe_d+2]);
            }
    }
    // Horizontal bands: one consistent randomized width per latitude.
    for(i=[1:horizontal_rings]) {
        w=paper_varied_width(horizontal_width,i,2000);
        z=i*globe_d/(horizontal_rings+1);
        intersection() {
            paper_spherical_layer(paper_thickness*multiplier_c);
            translate([-R-1,-R-1,z-w/2])
                cube([2*R+2,2*R+2,w]);
        }
    }
}

// Paper-cylinder surface, in local coordinates from bottom to top.
function pc_shoulder() = max(0,paper_shoulder_height);
function pc_height() = 2*pc_shoulder()+max(1,paper_cylinder_height);
function pc_radius(z) =
    let(R=globe_d/2, a=max(1,min(85,paper_end_angle)), S=pc_shoulder(), H=max(1,paper_cylinder_height))
    S<=0 ? R :
    z<S ? R*cos(a*(1-z/S)) :
    z<=S+H ? R :
    R*cos(a*(z-S-H)/S);
// When the bottom is widened for connector insertion, clip away the narrow tip.
function pc_bottom_z() =
    let(R=globe_d/2, target=(cup_d+paper_bottom_clearance)/2,
        a=max(1,min(85,paper_end_angle)), S=pc_shoulder())
    !paper_open_bottom || S==0 || target<=R*cos(a) ? 0 :
    S*(1-acos(min(0.9999,target/R))/a);

module paper_cylinder_layer(thickness) {
    R=globe_d/2;
    a=max(1,min(85,paper_end_angle));
    H=max(1,paper_cylinder_height);
    n=max(12,paper_profile_steps);
    S=pc_shoulder();
    // A single revolved polygon, with coincident shoulder points removed for S=0.
    outer = S==0 ? [[R,0],[R,H]] : concat(
        [for(i=[0:n]) [R*cos(a*(1-i/n)),S*i/n]],
        [[R,S+H]],
        [for(i=[1:n]) [R*cos(a*i/n),S+H+S*i/n]]);
    // Offset the inner surface along the profile normal, not just radially.
    // The latter makes curved shoulder walls approach zero normal thickness.
    inner = [for (i=[0:len(outer)-1])
        let(prev=outer[max(0,i-1)], next=outer[min(len(outer)-1,i+1)],
            dr=next[0]-prev[0], dz=next[1]-prev[1],
            length=sqrt(dr*dr+dz*dz),
            nr=-dz/length, nz=dr/length)
        [max(0.1,outer[i][0]+thickness*nr),outer[i][1]+thickness*nz]];
    profile=concat(outer,[for(i=[len(inner)-1:-1:0]) inner[i]]);
    difference() {
        rotate_extrude(convexity=10) polygon(points=profile);
        translate([0,0,pc_height()-2*thickness])
            cylinder(d=globe_led_opening_d,h=2*thickness+2);
        if(paper_open_bottom && pc_bottom_z()>0)
            translate([-R-2,-R-2,-1])
                cube([2*R+4,2*R+4,pc_bottom_z()+1]);
    }
}

// Unseeded rands() is OpenSCAD's native non-repeatable mode; explicit seeds
// reproduce the same result. Independent channels avoid cross-feature coupling.
function pc_rand(i,channel) = paper_random_seed==0 ?
    rands(-1,1,1)[0] : rands(-1,1,1,paper_random_seed+channel*100003+i*7919)[0];
function pc_weight(base,variance,i,channel) =
    max(0.05,base*(1+variance/100*pc_rand(i,channel)));
function pc_steps(n,variance,channel) =
    [for(i=[0:n-2]) max(0.01,1+variance/100*pc_rand(i,channel))];
// sum() isn't provided in older OpenSCAD versions; use recursion.
function pc_sum(a,i=0) = i>=len(a) ? 0 : a[i]+pc_sum(a,i+1);
function pc_prefix_sum(a,n,i=0) = i>=n ? 0 : a[i]+pc_prefix_sum(a,n,i+1);
function pc_fraction(i,n,variance,channel) =
    let(steps=pc_steps(n,variance,channel))
    n<=1 ? 0 : pc_prefix_sum(steps,i)/pc_sum(steps);

module pc_latitudes() {
    n=max(0,floor(paper_latitude_n));
    lo=pc_shoulder(); hi=pc_shoulder()+max(1,paper_cylinder_height);
    if(n>0) for(i=[0:n-1]) {
        z=lo+(hi-lo)*pc_fraction(i,n,paper_latitude_spacing_variance,11);
        w=pc_weight(paper_latitude_thickness,paper_latitude_thickness_variance,i,12);
        intersection() {
            paper_cylinder_layer(paper_thickness*paper_latitude_weight);
            translate([-globe_d,-globe_d,z-w/2]) cube([2*globe_d,2*globe_d,w]);
        }
    }
}
module pc_longitudes() {
    n=max(0,floor(paper_longitude_n));
    if(n>0) for(i=[0:n-1]) {
        angle=360*pc_prefix_sum(pc_steps(n+1,paper_longitude_spacing_variance,21),i)/pc_sum(pc_steps(n+1,paper_longitude_spacing_variance,21));
        w=pc_weight(paper_longitude_width,paper_longitude_thickness_variance,i,22);
        rotate([0,0,angle]) intersection() {
            paper_cylinder_layer(paper_thickness*paper_longitude_weight);
            translate([0,-w/2,-1]) cube([globe_d,w,pc_height()+2]);
        }
    }
}
// Wrap each character onto the cylindrical wall by slicing the 2D glyph
// into narrow vertical strips. Each strip is tangent to the cylinder at
// its own angular location; small overlaps avoid gaps between slices.
// The fourth array field controls 2D stroke boldness, not size or relief.
module pc_wrapped_glyph(character, angle, z, weight) {
    R=globe_d/2;
    slices=max(4,floor(paper_letter_wrap_slices));
    glyph_width=paper_letter_size*1.25; // accommodates full-width CJK glyphs
    strip=glyph_width/slices;
    embed=0.12; // overlap with shell for printable union
    for(k=[0:slices-1]) {
        x=-glyph_width/2+(k+0.5)*strip;
        rotate([0,0,angle+x*180/(PI*R)])
            translate([R-embed,0,z])
                rotate([90,0,90])
                    linear_extrude(height=paper_letter_relief+embed,convexity=5)
                        intersection() {
                            translate([-x,0])
                                offset(delta=(weight-1)*paper_letter_boldness_step)
                                    text(character,size=paper_letter_size,
                                         font=paper_letter_font,
                                         halign="center",valign="center");
                            square([strip+0.06,paper_letter_size*2],center=true);
                        }
    }
}
module pc_lettering() {
    S=pc_shoulder(); H=max(1,paper_cylinder_height);
    for(col=paper_lettering) if(len(col)>=4) {
        char_height=paper_letter_size;
        for(j=[0:len(col[0])-1]) {
            z=S+H-col[2]-(j+0.5)*char_height;
            if(z-char_height/2>=S && z+char_height/2<=S+H)
                pc_wrapped_glyph(col[0][j],col[1],z,max(0,col[3]));
        }
    }
}
// These guides share the exact placement calculations used by the printed ribs.
// The % modifier marks them as background geometry, excluded from STL output.
module pc_debug_latitudes() {
    n=max(0,floor(paper_latitude_n));
    lo=pc_shoulder(); hi=pc_shoulder()+max(1,paper_cylinder_height);
    if(n>0) for(i=[0:n-1]) {
        z=lo+(hi-lo)*pc_fraction(i,n,paper_latitude_spacing_variance,11);
        color([1,0.15,0.15,0.85])
            translate([0,0,z]) rotate_extrude($fn=max(96,$fn))
                translate([globe_d/2+0.5,0])
                    circle(d=paper_debug_line_width,$fn=10);
    }
}
// A surface-following ribbon outside the diffuser, not an intersection with
// the diffuser wall (which would hide the guide inside the opaque preview).
module pc_debug_longitude_strip(angle, radial_offset=0.85, width_scale=1) {
    steps=max(24,paper_profile_steps*2);
    z0=pc_bottom_z();
    z1=pc_height();
    // Tiny radial thickness makes a visible preview-only ribbon.
    for(k=[0:steps-1]) {
        z_a=z0+(z1-z0)*k/steps;
        z_b=z0+(z1-z0)*(k+1)/steps;
        r_a=pc_radius(z_a)+radial_offset;
        r_b=pc_radius(z_b)+radial_offset;
        half=paper_debug_line_width*width_scale/2;
        rotate([0,0,angle])
            polyhedron(
                points=[
                    [r_a,-half,z_a],[r_a,half,z_a],
                    [r_b,-half,z_b],[r_b,half,z_b],
                    [r_a+0.12,-half,z_a],[r_a+0.12,half,z_a],
                    [r_b+0.12,-half,z_b],[r_b+0.12,half,z_b]
                ],
                faces=[
                    [0,2,3,1],[4,5,7,6],
                    [0,4,6,2],[1,3,7,5],
                    [0,1,5,4],[2,6,7,3]
                ],convexity=2);
    }
}
module pc_debug_longitudes() {
    n=max(0,floor(paper_longitude_n));
    if(n>0) for(i=[0:n-1]) {
        angle=360*pc_prefix_sum(pc_steps(n+1,paper_longitude_spacing_variance,21),i)/pc_sum(pc_steps(n+1,paper_longitude_spacing_variance,21));
        color([0.15,0.4,1,0.95]) pc_debug_longitude_strip(angle);
    }
}
// Fixed angular reference for lettering, independent of longitude variance.
module pc_debug_zero_longitude() {
    color([0.1,1,0.2,0.95])
        pc_debug_longitude_strip(0,1.12,2);
}
module pc_debug_guides() {
    if(paper_debug_latitudes) %pc_debug_latitudes();
    if(paper_debug_longitudes) %pc_debug_longitudes();
    if(paper_debug_zero_longitude) %pc_debug_zero_longitude();
}

module paper_cylinder_globe() {
    union() {
        paper_cylinder_layer(paper_thickness*multiplier_a);
        pc_latitudes();
        pc_longitudes();
        pc_lettering();
    }
    pc_debug_guides();
}

module globe_shell() {
    if(globe_style=="paper_cylinder") paper_cylinder_globe();
    else if(globe_style=="paper") paper_globe();
    else globe_diffuser();
}

// Cup's concave underside follows globe; LED opening runs through it.
// A physical LED sleeve, not merely a cylindrical subtraction in the globe cavity.
// The socket is open underneath; the wider upper chamber gives solder joints room.
// Flat mating face and cylindrical locating lip for the paper-cylinder shell.
// The rim is narrow: this is a glue joint, not a snap fit.
module paper_cylinder_cup() {
    R=globe_d/2;
    a=max(1,min(85,paper_end_angle));
    opening_outer_r=R*cos(a);
    opening_inner_r=opening_outer_r-paper_thickness*multiplier_a;
    lip_r=opening_inner_r-paper_cap_radial_clearance;
    assert(lip_r>led_friction_d/2+0.5,
        "Paper top opening too small for LED holder and locating lip");
    difference() {
        union() {
            cylinder(d=cup_d,h=cup_depth);
            translate([0,0,cup_depth]) mounting_boss();
            translate([0,0,-paper_cap_lip_depth])
                cylinder(r=lip_r,h=paper_cap_lip_depth+EPS);
            
        }
        translate([0,0,-paper_cap_lip_depth-EPS])
            translate([-(header_holder_w+header_holder_clearance)/2,
                           -(header_holder_d+header_holder_clearance)/2,0])
                cube([header_holder_w+header_holder_clearance,
                      header_holder_d+header_holder_clearance,
                      paper_cap_lip_depth+cup_depth+EPS]);
    }
}
module globe_cup() {
    R=globe_d/2;
    difference() {
        union() {
            // Keep the original spherical seating surface.
            difference() {
                union() {
                    cylinder(d=cup_d,h=cup_depth);
                    translate([0,0,cup_depth]) mounting_boss();
                }
                translate([0,0,-R+1.5]) sphere(r=R+cage_clearance/2);
            }
            // This sleeve extends into the spherical cavity and is not cut away.
            
        }
        // Straight central passage above the wire chamber, in both suspension modes.
        translate([0,0,-EPS])
            translate([-(header_holder_w+header_holder_clearance)/2,
                           -(header_holder_d+header_holder_clearance)/2,0])
                cube([header_holder_w+header_holder_clearance,
                      header_holder_d+header_holder_clearance,cup_depth+EPS]);
    }
}

module bottom_plate() {
    difference() {
        cylinder(d=cage_bottom_plate_d,h=cage_bottom_plate_h);
        translate([0,0,cage_bottom_plate_h+globe_d/2-1]) sphere(d=globe_d+cage_clearance);
    }
}
// ---------- Plain globe ----------
module globe_assembly() {
    R=globe_d/2;
    diffuser_center=sqrt(max(0,R*R-pow(globe_opening_d/2,2)));
    if(globe_style=="paper_cylinder") {
        top_z=2*max(1,paper_shoulder_height)+paper_cylinder_height;
        translate([0,0,top_z]) paper_cylinder_cup();
    } else translate([0,0,R+diffuser_center]) globe_cup();
    %globe_shell();
}


