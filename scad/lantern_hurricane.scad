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
// Entry: hurricane_build(part="assembly")

module hurricane_build(part="assembly") {
    $fn=72;

/* [Shared mounting and electronics] */
// Female Dupont socket slides into this rectangular receiver. Tune to your connector.



/* [Universal suspension] */
suspension_mode = "wires"; // [wires,tube] Applies to lantern-side top socket



// Shared mounting and 20 mm press-fit header parameters.
include <lantern_mount_parameters.scad>;
mount_d = 14; // Hurricane-specific cap geometry: retain until redesigned
include <lantern_header_parameters.scad>;

/* [Print settings] */
fit_clearance = 0.25;
EPS = 0.02;



/* [Hurricane lantern] */
hurricane_h = 36;
hurricane_base_d = 26;
hurricane_diffuser_d = 17;
hurricane_diffuser_neck_d = 12.4; // Fits the lower retaining ring and cap recess
hurricane_diffuser_neck_clearance = 0.35;
hurricane_cap_d = 18;
hurricane_arm_width = 3.3;
hurricane_arm_grooves = 3; // [0:1:3]
hurricane_arm_groove_d = 0.42;
hurricane_snap_ball_d = 2.8;
hurricane_snap_clearance = 0.55;
hurricane_snap_mouth_d = 2.85; // Smaller than the stud: retains the snap
hurricane_oil_filler_d = 4.2;
hurricane_oil_filler_h = 3.5;
hurricane_top_vent_count = 8;
hurricane_bail_wire_d = 1.3;
hurricane_bail_eyelet_od = 3.3;
hurricane_bail_eyelet_offset = 0.35;
hurricane_lead_hole_d = 1.0;



    // Shared geometry is local to this design.
    include <lantern_common.scad>;
    include <lantern_hurricane_geometry.scad>;

    if(part=="assembly") hurricane_assembly();
    else if(part=="body") hurricane_body();
    else if(part=="diffuser") hurricane_diffuser();
    else if(part=="cap") hurricane_cap();
    else if(part=="all_parts") {
        hurricane_body();
        translate([30,0,0]) hurricane_diffuser();
        translate([55,0,0]) hurricane_cap();
    }
}

if (is_undef(lantern_style)) hurricane_build("all_parts");
