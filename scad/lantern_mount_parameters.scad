/*
================================================================
 * Common mounting and suspension defaults for the modern lanterns.
 * Hurricane retains its 14 mm mounting diameter pending cap redesign.
 * Christmas candy-cane pole retains its own connector geometry.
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

led_hole_d = 5.2;
mount_d = 8; // Nominal connector boss diameter (hurricane currently overrides this)
mount_h = 5;
dupont_width = 5.15;
dupont_depth = 2.8;
dupont_clearance = 0.25;
led_flange_d = 8; // Recess under the connector for LED flange
led_lead_spacing = 2.54;
led_lead_d = 1.0;
tube_length = 50;
tube_outer_d = 5;
tube_inner_d = 2.5;
tube_insert_depth = 5;
tube_fit_clearance = 0.20; // diametral
connector_body_d = 9; // Compact connector; ~1.2 mm minimum corner wall
connector_body_h = 15.5; // 13.5 mm Dupont pocket + 2 mm solid floor
connector_header_w = 5.2;
connector_header_d = 2.8;
connector_header_h = 13.5; // 2.5 mm male header base + 11 mm female housing
connector_header_clearance = 0.45; // forgiving broken header ends
connector_socket_wall = 1.7;
connector_fit_tube_length = 30; // integrated fit-test extension
led_friction_d = 5.2; // LED body socket; tune to actual LED
led_friction_depth = 4.5;
led_wire_space_h = 5; // Above LED for bent leads/solder joints
