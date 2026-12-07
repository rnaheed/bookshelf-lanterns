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
// Entry: cage_build(part="assembly")

module cage_build(part="assembly") {
    $fn=72;


/* [Universal suspension] */
// Connector dimensions below affect upper_connector and connector_fit_test,
// not the cage shell. Tube socket parameters affect the cage in tube mode.
suspension_mode = "wires"; // [wires,tube] Applies to lantern-side top socket

// Shared mounting and 20 mm press-fit header parameters.
include <lantern_mount_parameters.scad>;
include <lantern_header_parameters.scad>;

/* [Print settings] */
preview_gap = 9;
EPS = 0.02;

/* [Globe and cage] */
cage_d = 40; // Nominal outside diameter at the equator
globe_d_override = 40; // 0 = derive from the cage
cage_clearance = 0; // clearance between the globe and the cageee
globe_wall = 0.9;
globe_opening_d = 12; // Diameter of open bottom
globe_top_cutoff_angle = 0; // [0:1:90] Legacy: now used as bottom cutoff angle (from south pole)
globe_bottom_mode = "open"; // [open,solid] Open-bottom shell or closed-bottom shell
globe_led_opening_d = 7.5; // Always-open hole at north pole for LED
cup_d = 23;
cup_depth = 5;
cage_pattern = "claw"; // [victorian,longitude,belt,belt2,belt3,japanese,grid1,grid2,grid3,minimal,plate_only,claw]
cage_spokes = 8;
belt_pair_spacing = 11; // Angular separation between the two ribs of each of four belts
belt_rib_width = 1.25; // Width of the doubled longitude ribs
belt_frame_latitude = 76; // Upper crosspiece; lower is mirrored across the equator
cage_twist_angle = 0; // Degrees of rotation per hemisphere; 0 retains original geometry
reverse_twist_direction = false; // Reverse lower hemisphere twist while maintaining equator alignment
cage_rib_width = 2.2;
victorian_rib_width = 1.25; // Thin ribs for Victorian cage pattern
japanese_rib_width = 1.25; // Thin ribs for original Japanese cage pattern
cage_rib_depth = 1.6;
cage_equator_width = 3; // Radial ring width
cage_equator_thickness = 1.2; // Axial thickness of each equator ring
cage_clip_count = 4; // Number of separate friction clips
cage_clip_width = 0; // Tangential width; 0 = half equator width
cage_clip_wall = 0.6; // U-channel back and end wall
cage_clip_grip = 0.10; // Interference across combined ring thickness
cage_clip_extra_depth = 0; // Additional radial engagement

equator_inner_d = cage_d - 2*cage_equator_width;
globe_d_auto = equator_inner_d - cage_clearance;
globe_d = globe_d_override > 0 ? globe_d_override : globe_d_auto;
cage_bottom_plate_d = 18;
cage_bottom_plate_h = 2;
minimal_support_angle = 180;
minimal_support_width = 1.4; // thin, flexible supports to show painted globe
claw_clearance_bias = 1; // Diametral seating bias; 0 = uniform clearance
claw_spokes = 3;
claw_thickness_top = 2.2;
claw_thickness_bottom = 1.2;
claw_end_angle = 135; // Degrees from north pole; tips stop before south pole

/* [Paper globe shell] */
globe_style = "paper_cylinder"; // [smooth,paper,paper_cylinder]
paper_thickness = 0.6;
paper_cylinder_height = 50; // Straight middle section of the new paper lantern
paper_end_angle = 70; // Angular extent of each shoulder; controls opening diameter
paper_shoulder_height = 7; // Height of EACH curved shoulder; increase for steeper, taller shoulders
paper_profile_steps = 48;
paper_cap_radial_clearance = 0.2; // Clearance between diffuser inner rim and cap locating lip
paper_cap_lip_depth = 2.5; // Insertion depth of cap lip // Smoothness of each curved end
multiplier_a = 1.0; // Paper shell thickness
multiplier_b = 1.7; // Vertical seam thickness
multiplier_c = 2.3; // Horizontal ring thickness
vertical_seams = 6;
horizontal_rings = 10;
vertical_width = 2.0;
horizontal_width = 0.8;
variance = 20; // +/- percent
seed = 69;

// Paper-cylinder decoration (independent of the spherical paper style)
paper_open_bottom = true;
paper_bottom_clearance = 0.4; // Added to cup_d to pass the existing connector/cup from below
paper_random_seed = 69; // 0 uses OpenSCAD unseeded rands()
paper_latitude_n = 8; // Includes the first and last latitude
paper_latitude_thickness = 0.8; // Height of each horizontal band
paper_latitude_weight = 1.7; // Radial thickness as multiplier of paper_thickness
paper_latitude_spacing_variance = 0; // +/- percent
paper_latitude_thickness_variance = 0; // +/- percent
paper_longitude_n = 12;
paper_longitude_width = 0.8; // Tangential width of each vertical seam
paper_longitude_weight = 2.3; // Radial thickness as multiplier of paper_thickness
paper_longitude_spacing_variance = 0; // +/- percent
paper_longitude_thickness_variance = 0; // +/- percent
// Non-printing guides for positioning lettering (OpenSCAD preview only)
paper_debug_latitudes = true;
paper_debug_longitudes = true;
paper_debug_zero_longitude = true;
paper_debug_line_width = 0.35;
paper_letter_size = 7;
paper_letter_relief = 0.5; // Outward projection; independent of stroke weight
paper_letter_boldness_step = 0.4; // mm of 2D offset per +1.0 weight multiplier
paper_letter_wrap_slices = 16; // Number of narrow strips per glyph for cylindrical wrapping
paper_letter_font = "Noto Sans CJK SC:style=Regular";
paper_lettering = [ // [text, angle (degrees), top margin (mm), stroke weight multiplier]
    ["罗斯", 0, 5, 1.5],     // Ross
    ["爱", 90, 5, 1.5],      // Loves
    ["雪莉", 180, 5, 1.5]   // Shelley
];

    // Shared geometry is local to this design.
    include <lantern_common.scad>;
    include <lantern_globe_geometry.scad>;
    include <lantern_cage_geometry.scad>;

    if(part=="assembly") cage_assembly();
    else if(part=="upper") cage_upper();
    else if(part=="lower") {
        if(cage_pattern=="minimal") cage_minimal();
        else if(cage_pattern=="plate_only" || cage_pattern=="claw") bottom_plate();
        else cage_lower();
    }
    else if(part=="diffuser") globe_diffuser();
    else if(part=="clips") cage_clips_print();
    else if(part=="upper_connector") upper_connector();
    else if(part=="connector_fit_test") connector_fit_test();
    else if(part=="header_fit_test") header_fit_test();
    else if(part=="suspension_tube") suspension_tube();
    else if(part=="lantern_socket_test") lantern_socket_test();
    else if(part=="plate") bottom_plate();
    else if(part=="all_parts") {
        cage_upper();
        translate([globe_d+preview_gap,0,0]) {
            if(cage_pattern=="minimal") globe_diffuser();
            else if(cage_pattern=="plate_only" || cage_pattern=="claw") bottom_plate();
            else cage_lower();
        }
        translate([2*(globe_d+preview_gap),0,0]) globe_diffuser();
        if(suspension_mode=="tube")
            translate([3*(globe_d+preview_gap),0,0]) upper_connector();
        translate([4*(cage_d+preview_gap),0,0]) cage_clips_print();
    }
}

if (is_undef(lantern_style)) cage_build();
