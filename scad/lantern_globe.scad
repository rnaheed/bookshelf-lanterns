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
// Entry: globe_build(part="assembly")

module globe_build(part="assembly") {
    $fn=72;

/* [Shared mounting and electronics] */
// Female Dupont socket slides into this rectangular receiver. Tune to your connector.



/* [Universal suspension] */
suspension_mode = "wires"; // [wires,tube] Applies to lantern-side top socket



// Shared mounting and 20 mm press-fit header parameters.
include <lantern_mount_parameters.scad>;
include <lantern_header_parameters.scad>;

/* [Print settings] */
preview_gap = 9;
EPS = 0.02;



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
seed = 42;

// Paper-cylinder decoration (independent of the spherical paper style)
paper_open_bottom = true;
paper_bottom_clearance = 0.4; // Added to cup_d to pass the existing connector/cup from below
paper_random_seed = 0; // 0 uses OpenSCAD unseeded rands()
paper_latitude_n = 6; // Includes the first and last latitude
paper_latitude_thickness = 0.8; // Height of each horizontal band
paper_latitude_weight = 1.7; // Radial thickness as multiplier of paper_thickness
paper_latitude_spacing_variance = 10; // +/- percent
paper_latitude_thickness_variance = 10; // +/- percent
paper_longitude_n = 4;
paper_longitude_width = 3; // Tangential width of each vertical seam
paper_longitude_weight = 2.3; // Radial thickness as multiplier of paper_thickness
paper_longitude_spacing_variance = 10; // +/- percent
paper_longitude_thickness_variance = 20; // +/- percent
// Non-printing guides for positioning lettering (OpenSCAD preview only)
paper_debug_latitudes = false;
paper_debug_longitudes = false;
paper_debug_zero_longitude = false;
paper_debug_line_width = 0.35;
paper_letter_size = 12;
paper_letter_relief = 0.9; // Outward projection; independent of stroke weight
paper_letter_boldness_step = 0.4; // mm of 2D offset per +1.0 weight multiplier
paper_letter_wrap_slices = 16; // Number of narrow strips per glyph for cylindrical wrapping
paper_letter_font = "Noto Sans CJK SC:style=Regular";
paper_lettering = [ // [text, angle (degrees), top margin (mm), stroke weight multiplier]
    ["罗斯", -30, 10, 1],     // Ross
    ["爱", 20, 10, 1],      // Loves
    ["雪莉", 70, 10, 1]   // Shelley
];

/* [Globe and cage] */
globe_d = 40;
globe_wall = 0.9;
globe_opening_d = 15; // Diameter of open bottom
globe_top_cutoff_angle = 0; // [0:1:90] Legacy: now used as bottom cutoff angle (from south pole)
globe_bottom_mode = "open"; // [open,solid] Open-bottom shell or closed-bottom shell
globe_led_opening_d = 7.5; // Always-open hole at north pole for LED
cup_d = 13; // Diameter of the electrical connection cup
cup_depth = 5;
cage_clearance = 0.7;
cage_bottom_plate_d = 18;
cage_bottom_plate_h = 2;



    // Shared geometry is local to this design.
    include <lantern_common.scad>;
    include <lantern_globe_geometry.scad>;

    if(part=="assembly") globe_assembly();
    else if(part=="upper") {
        if(globe_style=="paper_cylinder") paper_cylinder_cup();
        else globe_cup();
    }
    else if(part=="diffuser") globe_shell();
    else if(part=="all_parts") {
        if(globe_style=="paper_cylinder") paper_cylinder_cup();
        else globe_cup();
        translate([globe_d+preview_gap,0,0]) globe_shell();
    }
}
