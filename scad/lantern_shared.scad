/*
================================================================
 * Shared mounting test and connector entry points.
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
module shared_build(part="connector_fit_test") {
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


    include <lantern_common.scad>;
    if(part=="header_fit_test") header_fit_test();
    else if(part=="lantern_socket_test") lantern_socket_test();
    else if(part=="connector_fit_test") connector_fit_test();
    else if(part=="upper_connector") upper_connector();
    else if(part=="suspension_tube") suspension_tube();
}
