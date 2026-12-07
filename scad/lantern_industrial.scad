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
// Entry: industrial_build(part="assembly")

module industrial_build(part="assembly") {
    $fn=72;

/* [Shared mounting and electronics] */
// Female Dupont socket slides into this rectangular receiver. Tune to your connector.



/* [Universal suspension] */
suspension_mode = "wires"; // [wires,tube] Applies to lantern-side top socket



// Shared mounting and 20 mm press-fit header parameters.
include <lantern_mount_parameters.scad>;
include <lantern_header_parameters.scad>;

/* [Print settings] */
EPS = 0.02;



/* [Industrial shade] */
shade_d = 48;
shade_h = 11;
shade_wall = 1.4;
shade_rim_h = 1.8;



    // Shared geometry is local to this design.
    include <lantern_common.scad>;
    include <lantern_industrial_geometry.scad>;

    industrial_shade();
}
