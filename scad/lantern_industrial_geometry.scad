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
// ---------- Industrial enamel pendant ----------
module industrial_shade() {
    difference() {
        union() {
            cylinder(h=shade_rim_h,d=shade_d);
            translate([0,0,shade_rim_h]) cylinder(h=shade_h-shade_rim_h,d1=shade_d-2,d2=mount_d+3);
            translate([0,0,shade_h]) mounting_boss();
        }
        translate([0,0,-EPS]) cylinder(h=shade_rim_h+EPS,d=shade_d-2*shade_wall);
        translate([0,0,shade_rim_h-0.1]) cylinder(h=shade_h-shade_rim_h+0.2,d1=shade_d-2*shade_wall-2,d2=led_hole_d);
        // Open the underside up to the lower holder cavity in the header boss.
        translate([0,0,shade_h-0.2])
            translate([-(header_holder_w+header_holder_clearance)/2,
                       -(header_holder_d+header_holder_clearance)/2,0])
                cube([header_holder_w+header_holder_clearance,
                      header_holder_d+header_holder_clearance,0.3]);

    }
}

