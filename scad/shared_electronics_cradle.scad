/*
================================================================
 * Modular Bookshelf Lighting System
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

// Shared Step 7 USB + optional thumbwheel module. Source: physically fitted standalone Step 7.
// Local coordinates: X across module, Y from USB port to wiring exit, Z upward.
// Only the tested cradle and removable parts are defined here; no preview PCBs.
// Shared dimensions: single source of truth for cradle and base.
inner_width=18.5;
usb_pcb_width=14.14;
usb_pcb_length=17.81;
usb_pcb_thickness=1.6;
pcb_clearance=0.25;
wall_thickness=1.4;
floor_thickness=1.4;
usb_pcb_bottom_z=2.1;
usb_wall_height=5.5;
front_clearance=1.0;
usb_port_open_w=10;
usb_port_open_h=5.5;
usb_port_bottom_z=1.4;
usb_front_wall_height=8;
rear_clearance=1;
rear_wall_thickness=1.6;
usb_rear_corner_grip=(inner_width+2*wall_thickness)*0.25; // 25% of outer width per rear corner; middle 50% open
pot_pin_dimple_depth=0.8; // spherical dimple depth, half plate thickness
pot_pin_dimple_radius=2.0; // sphere radius; shallow spherical cap
peg_size=2.4;
peg_clearance=0.22;
usb_peg_inset_from_back=3; // center of USB keeper is 3 mm INSIDE PCB rear edge
peg_offset_above_board_bottom=3;
peg_support_depth=4;
peg_head_height=1;
peg_head_overhang=1;
// Pot plate: retain verified 18.5 x 23 x 1.6 footprint.
pot_plate_width=18.5;
pot_plate_length=23;
pot_plate_thickness=1.6;
pot_plate_clearance=0.2;
pot_plate_front_clearance=0.35;
usb_to_pot_clearance=1;
pot_shelf_usb_clearance_z=usb_wall_height+usb_to_pot_clearance;
pot_shelf_peg_clearance=0.5;
// Calculated below, after the USB peg center is established.
pot_shelf_width=2.0;
pot_shelf_thickness=1.3;
pot_shelf_rear_stop_thickness=1.5;
pot_keeper_back_gap=0.3; // gap from peg rear face to the rear edge of the plate
pot_keeper_vertical_gap=0.25;
pot_keeper_support_height=2.0;
pot_slit_width=15;
pot_slit_height=5;
pcb_x=(inner_width-usb_pcb_width)/2;
pcb_front_y=wall_thickness+front_clearance;
pcb_back_y=pcb_front_y+usb_pcb_length;
usb_peg_y=pcb_back_y-usb_peg_inset_from_back;
usb_peg_z=usb_pcb_bottom_z+peg_offset_above_board_bottom;
usb_rear_wall_y=pcb_back_y+rear_clearance; // rear wall follows the USB board, not the keeper
usb_peg_hole_top_z=usb_peg_z+(peg_size+2*peg_clearance)/2;
pot_shelf_z=max(pot_shelf_usb_clearance_z,usb_peg_hole_top_z+pot_shelf_peg_clearance);
pot_slit_bottom_z=pot_shelf_z+pot_plate_thickness;
pot_front_y=wall_thickness+pot_plate_front_clearance;
pot_back_y=pot_front_y+pot_plate_length;
pot_stop_y=pot_back_y+pot_plate_clearance;
// Keeper overlaps the REAR of the pot plate; it is in front of the backstop.
pot_peg_y=pot_back_y-pot_keeper_back_gap-peg_size/2;
pot_peg_z=pot_shelf_z+pot_plate_thickness+pot_keeper_vertical_gap+peg_size/2;
outer_width=inner_width+2*wall_thickness;
outer_length=max(usb_rear_wall_y+rear_wall_thickness,pot_stop_y+pot_shelf_rear_stop_thickness);
pot_top_z=pot_peg_z+peg_size/2+pot_keeper_support_height;

module shared_electronics_cradle(pot_enabled=true, wall_top=undef) {
inner_width=18.5;
usb_pcb_width=14.14;
usb_pcb_length=17.81;
usb_pcb_thickness=1.6;
pcb_clearance=0.25;
wall_thickness=1.4;
floor_thickness=1.4;
usb_pcb_bottom_z=2.1;
usb_wall_height=5.5;
front_clearance=1.0;
usb_port_open_w=10;
usb_port_open_h=5.5;
usb_port_bottom_z=1.4;
usb_front_wall_height=8;
rear_clearance=1;
rear_wall_thickness=1.6;
usb_rear_corner_grip=(inner_width+2*wall_thickness)*0.25; // 25% of outer width per rear corner; middle 50% open
pot_pin_dimple_depth=0.8; // spherical dimple depth, half plate thickness
pot_pin_dimple_radius=2.0; // sphere radius; shallow spherical cap
peg_size=2.4;
peg_clearance=0.22;
usb_peg_inset_from_back=3; // center of USB keeper is 3 mm INSIDE PCB rear edge
peg_offset_above_board_bottom=3;
peg_support_depth=4;
peg_head_height=1;
peg_head_overhang=1;
// Pot plate: retain verified 18.5 x 23 x 1.6 footprint.
pot_plate_width=18.5;
pot_plate_length=23;
pot_plate_thickness=1.6;
pot_plate_clearance=0.2;
pot_plate_front_clearance=0.35;
usb_to_pot_clearance=1;
pot_shelf_usb_clearance_z=usb_wall_height+usb_to_pot_clearance;
pot_shelf_peg_clearance=0.5;
// Calculated below, after the USB peg center is established.
pot_shelf_width=2.0;
pot_shelf_thickness=1.3;
pot_shelf_rear_stop_thickness=1.5;
pot_keeper_back_gap=0.3; // gap from peg rear face to the rear edge of the plate
pot_keeper_vertical_gap=0.25;
pot_keeper_support_height=2.0;
pot_slit_width=15;
pot_slit_height=5;
$fn=32;
pcb_x=(inner_width-usb_pcb_width)/2;
pcb_front_y=wall_thickness+front_clearance;
pcb_back_y=pcb_front_y+usb_pcb_length;
usb_peg_y=pcb_back_y-usb_peg_inset_from_back;
usb_peg_z=usb_pcb_bottom_z+peg_offset_above_board_bottom;
usb_rear_wall_y=pcb_back_y+rear_clearance; // rear wall follows the USB board, not the keeper
usb_peg_hole_top_z=usb_peg_z+(peg_size+2*peg_clearance)/2;
pot_shelf_z=max(pot_shelf_usb_clearance_z,usb_peg_hole_top_z+pot_shelf_peg_clearance);
pot_slit_bottom_z=pot_shelf_z+pot_plate_thickness;
pot_front_y=wall_thickness+pot_plate_front_clearance;
pot_back_y=pot_front_y+pot_plate_length;
pot_stop_y=pot_back_y+pot_plate_clearance;
// Keeper overlaps the REAR of the pot plate; it is in front of the backstop.
pot_peg_y=pot_back_y-pot_keeper_back_gap-peg_size/2;
pot_peg_z=pot_shelf_z+pot_plate_thickness+pot_keeper_vertical_gap+peg_size/2;
outer_width=inner_width+2*wall_thickness;
outer_length=max(usb_rear_wall_y+rear_wall_thickness,pot_stop_y+pot_shelf_rear_stop_thickness);
pot_top_z=pot_peg_z+peg_size/2+pot_keeper_support_height;
side_wall_height=max(pot_enabled ? max(usb_front_wall_height,pot_top_z) : usb_wall_height, is_undef(wall_top) ? 0 : wall_top);
module cradle(){
 difference(){
  union(){
   cube([outer_width,outer_length,floor_thickness]);
   cube([outer_width,wall_thickness,side_wall_height]);
   for(x=[0,outer_width-wall_thickness])
    translate([x,0,floor_thickness]) cube([wall_thickness,outer_length,side_wall_height-floor_thickness]);
   // Lower USB support pads (the PCB slides in from the rear).
   for(x=[wall_thickness,wall_thickness+pcb_x+usb_pcb_width+pcb_clearance])
    translate([x,pcb_front_y,floor_thickness])
     cube([max(0.1,pcb_x-pcb_clearance),usb_pcb_length+rear_clearance,usb_wall_height-floor_thickness]);
   // Rear USB stop: 25% at each end; central 50% open for USB and pot wiring.
   for(x=[0,outer_width-usb_rear_corner_grip])
    translate([x,usb_rear_wall_y,floor_thickness])
     cube([usb_rear_corner_grip,rear_wall_thickness,usb_wall_height-floor_thickness]);
   // USB peg supports are now within the board footprint, ahead of its rear edge.
   for(x=[wall_thickness,outer_width-wall_thickness-(pcb_x-pcb_clearance)])
    translate([x,usb_peg_y-peg_support_depth/2,floor_thickness])
     cube([pcb_x-pcb_clearance,peg_support_depth,max(usb_wall_height,usb_peg_z+peg_size/2+0.8)-floor_thickness]);
   if(pot_enabled){
    // Just two shelves on the existing side walls. No second enclosure.
    for(x=[wall_thickness,outer_width-wall_thickness-pot_shelf_width])
     translate([x,pot_front_y,pot_shelf_z-pot_shelf_thickness])
      cube([pot_shelf_width,pot_stop_y+pot_shelf_rear_stop_thickness-pot_front_y,pot_shelf_thickness]);
    // Front retaining tabs: 3 mm along Y, 1 mm inward, 1 mm high.
    // Leave 0.2 mm above the plate for sliding assembly.
    for(x=[wall_thickness-0.05,outer_width-wall_thickness-1])
     translate([x,pot_front_y,pot_shelf_z+pot_plate_thickness+0.2])
      cube([1.05,3,1]);
    // Rear stop tabs retain the pot plate at its sides; center stays open for DuPont pin access.
    for(x=[wall_thickness,outer_width-wall_thickness-pot_shelf_width])
     translate([x,pot_stop_y,pot_shelf_z-pot_shelf_thickness])
      cube([pot_shelf_width,pot_shelf_rear_stop_thickness,pot_plate_thickness+pot_shelf_thickness]);
   }
  }
  translate([(outer_width-usb_port_open_w)/2,-0.1,usb_port_bottom_z])
   cube([usb_port_open_w,wall_thickness+0.2,usb_port_open_h]);
  translate([-0.1,usb_peg_y-(peg_size+2*peg_clearance)/2,usb_peg_z-(peg_size+2*peg_clearance)/2])
   cube([outer_width+0.2,peg_size+2*peg_clearance,peg_size+2*peg_clearance]);
  if(pot_enabled){
   translate([(outer_width-pot_slit_width)/2,-0.1,pot_slit_bottom_z])
    cube([pot_slit_width,wall_thickness+0.2,pot_slit_height]);
   // Upper keeper runs through existing side walls, over rear edge of plate.
   translate([-0.1,pot_peg_y-(peg_size+2*peg_clearance)/2,pot_peg_z-(peg_size+2*peg_clearance)/2])
    cube([outer_width+0.2,peg_size+2*peg_clearance,peg_size+2*peg_clearance]);
  }
 }
}
module peg(){
 union(){
  cube([outer_width+0.2,peg_size,peg_size]);
  translate([-peg_head_overhang,0,0]) cube([peg_head_overhang,peg_size,peg_size+peg_head_height]);
 }
}
module usb_board(){ color("seagreen") cube([usb_pcb_width,usb_pcb_length,usb_pcb_thickness]); }
module pot_board(){
 color("goldenrod") difference(){
  cube([pot_plate_width,pot_plate_length,pot_plate_thickness]);
  // Five THROUGH holes, with shallow spherical dimples on the TOP face.
  // A sphere centered above the plate cuts a 0.8 mm deep spherical cap.
  for(dx=[-4.5,0,4.5]){
   translate([pot_plate_width/2+dx,12.5,-0.1]) cylinder(d=1.6,h=pot_plate_thickness+0.2);
   translate([pot_plate_width/2+dx,12.5,pot_plate_thickness+pot_pin_dimple_radius-pot_pin_dimple_depth])
    sphere(r=pot_pin_dimple_radius);
  }
  // Three wire passages behind the rear potentiometer pins.
  for(dx=[-4.5,0,4.5])
   translate([pot_plate_width/2+dx,16.5,-0.1]) cylinder(d=2,h=pot_plate_thickness+0.2);
  for(dx=[-5,5]){
   translate([pot_plate_width/2+dx,1.6,-0.1]) cylinder(d=1.6,h=pot_plate_thickness+0.2);
   translate([pot_plate_width/2+dx,1.6,pot_plate_thickness+pot_pin_dimple_radius-pot_pin_dimple_depth])
    sphere(r=pot_pin_dimple_radius);
  }
 }
}

  cradle();
}

// Separate parts, from the same exact geometry, for printing.
module shared_electronics_parts(pot_enabled=true, kind="pot_plate") {
inner_width=18.5;
usb_pcb_width=14.14;
usb_pcb_length=17.81;
usb_pcb_thickness=1.6;
pcb_clearance=0.25;
wall_thickness=1.4;
floor_thickness=1.4;
usb_pcb_bottom_z=2.1;
usb_wall_height=5.5;
front_clearance=1.0;
usb_port_open_w=10;
usb_port_open_h=5.5;
usb_port_bottom_z=1.4;
usb_front_wall_height=8;
rear_clearance=1;
rear_wall_thickness=1.6;
usb_rear_corner_grip=(inner_width+2*wall_thickness)*0.25; // 25% of outer width per rear corner; middle 50% open
pot_pin_dimple_depth=0.8; // spherical dimple depth, half plate thickness
pot_pin_dimple_radius=2.0; // sphere radius; shallow spherical cap
peg_size=2.4;
peg_clearance=0.22;
usb_peg_inset_from_back=3; // center of USB keeper is 3 mm INSIDE PCB rear edge
peg_offset_above_board_bottom=3;
peg_support_depth=4;
peg_head_height=1;
peg_head_overhang=1;
// Pot plate: retain verified 18.5 x 23 x 1.6 footprint.
pot_plate_width=18.5;
pot_plate_length=23;
pot_plate_thickness=1.6;
pot_plate_clearance=0.2;
pot_plate_front_clearance=0.35;
usb_to_pot_clearance=1;
pot_shelf_usb_clearance_z=usb_wall_height+usb_to_pot_clearance;
pot_shelf_peg_clearance=0.5;
// Calculated below, after the USB peg center is established.
pot_shelf_width=2.0;
pot_shelf_thickness=1.3;
pot_shelf_rear_stop_thickness=1.5;
pot_keeper_back_gap=0.3; // gap from peg rear face to the rear edge of the plate
pot_keeper_vertical_gap=0.25;
pot_keeper_support_height=2.0;
pot_slit_width=15;
pot_slit_height=5;
$fn=32;
pcb_x=(inner_width-usb_pcb_width)/2;
pcb_front_y=wall_thickness+front_clearance;
pcb_back_y=pcb_front_y+usb_pcb_length;
usb_peg_y=pcb_back_y-usb_peg_inset_from_back;
usb_peg_z=usb_pcb_bottom_z+peg_offset_above_board_bottom;
usb_rear_wall_y=pcb_back_y+rear_clearance; // rear wall follows the USB board, not the keeper
usb_peg_hole_top_z=usb_peg_z+(peg_size+2*peg_clearance)/2;
pot_shelf_z=max(pot_shelf_usb_clearance_z,usb_peg_hole_top_z+pot_shelf_peg_clearance);
pot_slit_bottom_z=pot_shelf_z+pot_plate_thickness;
pot_front_y=wall_thickness+pot_plate_front_clearance;
pot_back_y=pot_front_y+pot_plate_length;
pot_stop_y=pot_back_y+pot_plate_clearance;
// Keeper overlaps the REAR of the pot plate; it is in front of the backstop.
pot_peg_y=pot_back_y-pot_keeper_back_gap-peg_size/2;
pot_peg_z=pot_shelf_z+pot_plate_thickness+pot_keeper_vertical_gap+peg_size/2;
outer_width=inner_width+2*wall_thickness;
outer_length=max(usb_rear_wall_y+rear_wall_thickness,pot_stop_y+pot_shelf_rear_stop_thickness);
pot_top_z=pot_peg_z+peg_size/2+pot_keeper_support_height;
side_wall_height=pot_enabled ? max(usb_front_wall_height,pot_top_z) : usb_wall_height;
module cradle(){
 difference(){
  union(){
   cube([outer_width,outer_length,floor_thickness]);
   cube([outer_width,wall_thickness,side_wall_height]);
   for(x=[0,outer_width-wall_thickness])
    translate([x,0,floor_thickness]) cube([wall_thickness,outer_length,side_wall_height-floor_thickness]);
   // Lower USB support pads (the PCB slides in from the rear).
   for(x=[wall_thickness,wall_thickness+pcb_x+usb_pcb_width+pcb_clearance])
    translate([x,pcb_front_y,floor_thickness])
     cube([max(0.1,pcb_x-pcb_clearance),usb_pcb_length+rear_clearance,usb_wall_height-floor_thickness]);
   // Rear USB stop: 25% at each end; central 50% open for USB and pot wiring.
   for(x=[0,outer_width-usb_rear_corner_grip])
    translate([x,usb_rear_wall_y,floor_thickness])
     cube([usb_rear_corner_grip,rear_wall_thickness,usb_wall_height-floor_thickness]);
   // USB peg supports are now within the board footprint, ahead of its rear edge.
   for(x=[wall_thickness,outer_width-wall_thickness-(pcb_x-pcb_clearance)])
    translate([x,usb_peg_y-peg_support_depth/2,floor_thickness])
     cube([pcb_x-pcb_clearance,peg_support_depth,max(usb_wall_height,usb_peg_z+peg_size/2+0.8)-floor_thickness]);
   if(pot_enabled){
    // Just two shelves on the existing side walls. No second enclosure.
    for(x=[wall_thickness,outer_width-wall_thickness-pot_shelf_width])
     translate([x,pot_front_y,pot_shelf_z-pot_shelf_thickness])
      cube([pot_shelf_width,pot_stop_y+pot_shelf_rear_stop_thickness-pot_front_y,pot_shelf_thickness]);
    // Front retaining tabs: 3 mm along Y, 1 mm inward, 1 mm high.
    // Leave 0.2 mm above the plate for sliding assembly.
    for(x=[wall_thickness-0.05,outer_width-wall_thickness-1])
     translate([x,pot_front_y,pot_shelf_z+pot_plate_thickness+0.2])
      cube([1.05,3,1]);
    // Rear stop tabs retain the pot plate at its sides; center stays open for DuPont pin access.
    for(x=[wall_thickness,outer_width-wall_thickness-pot_shelf_width])
     translate([x,pot_stop_y,pot_shelf_z-pot_shelf_thickness])
      cube([pot_shelf_width,pot_shelf_rear_stop_thickness,pot_plate_thickness+pot_shelf_thickness]);
   }
  }
  translate([(outer_width-usb_port_open_w)/2,-0.1,usb_port_bottom_z])
   cube([usb_port_open_w,wall_thickness+0.2,usb_port_open_h]);
  translate([-0.1,usb_peg_y-(peg_size+2*peg_clearance)/2,usb_peg_z-(peg_size+2*peg_clearance)/2])
   cube([outer_width+0.2,peg_size+2*peg_clearance,peg_size+2*peg_clearance]);
  if(pot_enabled){
   translate([(outer_width-pot_slit_width)/2,-0.1,pot_slit_bottom_z])
    cube([pot_slit_width,wall_thickness+0.2,pot_slit_height]);
   // Upper keeper runs through existing side walls, over rear edge of plate.
   translate([-0.1,pot_peg_y-(peg_size+2*peg_clearance)/2,pot_peg_z-(peg_size+2*peg_clearance)/2])
    cube([outer_width+0.2,peg_size+2*peg_clearance,peg_size+2*peg_clearance]);
  }
 }
}
module peg(){
 union(){
  cube([outer_width+0.2,peg_size,peg_size]);
  translate([-peg_head_overhang,0,0]) cube([peg_head_overhang,peg_size,peg_size+peg_head_height]);
 }
}
module usb_board(){ color("seagreen") cube([usb_pcb_width,usb_pcb_length,usb_pcb_thickness]); }
module pot_board(){
 color("goldenrod") difference(){
  cube([pot_plate_width,pot_plate_length,pot_plate_thickness]);
  // Five THROUGH holes, with shallow spherical dimples on the TOP face.
  // A sphere centered above the plate cuts a 0.8 mm deep spherical cap.
  for(dx=[-4.5,0,4.5]){
   translate([pot_plate_width/2+dx,12.5,-0.1]) cylinder(d=1.6,h=pot_plate_thickness+0.2);
   translate([pot_plate_width/2+dx,12.5,pot_plate_thickness+pot_pin_dimple_radius-pot_pin_dimple_depth])
    sphere(r=pot_pin_dimple_radius);
  }
  // Three wire passages behind the rear potentiometer pins.
  for(dx=[-4.5,0,4.5])
   translate([pot_plate_width/2+dx,16.5,-0.1]) cylinder(d=2,h=pot_plate_thickness+0.2);
  for(dx=[-5,5]){
   translate([pot_plate_width/2+dx,1.6,-0.1]) cylinder(d=1.6,h=pot_plate_thickness+0.2);
   translate([pot_plate_width/2+dx,1.6,pot_plate_thickness+pot_pin_dimple_radius-pot_pin_dimple_depth])
    sphere(r=pot_pin_dimple_radius);
  }
 }
}

  if(kind=="pot_plate" && pot_enabled) pot_board();
  else if(kind=="usb_keeper") peg();
  else if(kind=="pot_keeper" && pot_enabled) peg();
}
