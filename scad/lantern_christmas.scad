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
// Entry: christmas_build(part="assembly")

// Edit parameters here. They are top-level so OpenSCAD Customizer exposes them.
// This file also renders directly; the main controller imports christmas_build().
$fn=72;

/* [Shared mounting and electronics] */
wire_hole_d = 2.4; // diameter of wire hole on top
// Female Dupont socket slides into this rectangular receiver. Tune to your connector.



/* [Universal suspension] */
// NOTE: Connector dimensions affect the upper_connector and connector_fit_test
// parts, not the candy-cane roof. The default direct-file view is all_parts
// so these parts are always visible while tuning dimensions.

christmas_suspension = "candy_cane"; // [candy_cane,wires,tube] Controls roof and assembled suspension
suspension_mode = christmas_suspension == "tube" ? "tube" : "wires"; // derived for shared helpers



// Shared mounting and 20 mm press-fit header parameters.
include <lantern_mount_parameters.scad>;
include <lantern_header_parameters.scad>;

/* [Print settings] */
fit_clearance = 0.25;
EPS = 0.02;



/* [Christmas lantern] */
christmas_body_h = 30;
christmas_body_bottom_d = 19;
christmas_body_top_d = 29;
christmas_roof_h = 11;
christmas_pole_h = 45;
christmas_pole_d = 8;
christmas_pole_bore = 3;
christmas_spiral_pitch = 12;
christmas_spiral_width = 2.4;
christmas_spiral_depth = 1.0;
christmas_peg_d = 2.6;
christmas_peg_spacing = 5;
christmas_spokes = 6;
christmas_rib_d = 2.0;
christmas_insert_mode = "scene"; // [none,scene,diffuser]
christmas_insert_wall = 0.4;
christmas_insert_bottom = 1.0;
christmas_scene_cutoff_z = 13; // absolute height from lantern base; open scene cup above this Z
christmas_insert_clearance = 0.65; // radial clearance from spokes
christmas_roof_wall = 1.5;
christmas_header_body_w = 5.2;
christmas_header_body_d = 2.8;
christmas_header_body_h = 2.6;
christmas_bridge_width = 2.4;



module christmas_build(part="assembly") {
    // Shared geometry is local to this design.
    include <lantern_common.scad>;
    include <lantern_christmas_geometry.scad>;

    if(part=="assembly") christmas_assembly();
    else if(part=="body") christmas_body();
    else if(part=="roof") christmas_roof();
    else if(part=="diffuser") {
        if(christmas_insert_mode=="diffuser") translate([0,0,-3]) christmas_diffuser();
        else translate([0,0,-3]) christmas_scene_insert();
    }
    else if(part=="pole") christmas_pole();
    else if(part=="spiral") christmas_spiral();
    else if(part=="upper_connector") upper_connector();
    else if(part=="connector_fit_test") connector_fit_test();
    else if(part=="header_fit_test") header_fit_test();
    else if(part=="suspension_tube") suspension_tube();
    else if(part=="lantern_socket_test") lantern_socket_test();
    else if(part=="christmas_lock_test") christmas_lock_test();
    else if(part=="all_parts") {
        christmas_body();
        translate([35,0,0]) christmas_roof();
        if(christmas_suspension=="candy_cane") {
            translate([60,0,4]) christmas_pole();
            translate([80,0,4]) christmas_spiral();
        }
        // Universal connector and fit test are ALWAYS offered as printable
        // optional components, even with candy-cane suspension selected.
//        translate([120,0,0]) upper_connector();
//        translate([145,0,0]) connector_fit_test();
        if(christmas_insert_mode=="scene") translate([180,0,-3]) christmas_scene_insert();
        if(christmas_insert_mode=="diffuser") translate([180,0,-3]) christmas_diffuser();
    }
}
// Direct-open default: show all printable pieces, including the universal
// connector. Override with -D or change this to "assembly" for a preview.
standalone_part = "all_parts"; // [assembly,all_parts,body,roof,diffuser,pole,spiral,upper_connector,connector_fit_test,suspension_tube,lantern_socket_test,christmas_lock_test]
if (is_undef(lantern_style)) christmas_build(standalone_part);
