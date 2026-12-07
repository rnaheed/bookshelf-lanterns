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
/* [Diffuser dimensions] */
// Outside diameter (mm)
diffuser_diameter = 13;
// Overall outside height, including end caps (mm)
diffuser_height = 60;
// Radial wall thickness (mm)
diffuser_wall = 0.4;
/* [Top] */
diffuser_top_closed = true;
diffuser_top_thickness = 1.6;
// Hole diameter (0 = solid cap; ignored when open)
diffuser_top_hole = 5;
/* [Bottom] */
diffuser_bottom_closed = false;
diffuser_bottom_thickness = 0.8;
// Hole diameter (0 = solid cap; ignored when open)
diffuser_bottom_hole = 0;
/* [Hidden] */
$fn = 128;
module lantern_diffuser(d=diffuser_diameter,h=diffuser_height,w=diffuser_wall,
    tc=diffuser_top_closed,tt=diffuser_top_thickness,th=diffuser_top_hole,
    bc=diffuser_bottom_closed,bt=diffuser_bottom_thickness,bh=diffuser_bottom_hole) {
    $fn=128;
    e=0.01;
    t=tc?tt:0;
    b=bc?bt:0;
    assert(d>2*w && w>0 && h>t+b && t>=0 && b>=0);
    assert(!tc || (tt>0 && th>=0 && th<d-2*w));
    assert(!bc || (bt>0 && bh>=0 && bh<d-2*w));
    difference() {
        cylinder(d=d,h=h);
        translate([0,0,b-(bc?0:e)])
            cylinder(d=d-2*w,h=h-t-b+(bc?0:e)+(tc?0:e));
        if(tc && th>0) translate([0,0,h-t-e]) cylinder(d=th,h=t+2*e);
        if(bc && bh>0) translate([0,0,-e]) cylinder(d=bh,h=b+2*e);
    }
}
lantern_diffuser();
