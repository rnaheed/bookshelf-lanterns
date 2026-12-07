$assembly_billboard_active = false; // Default; overridden in assembly context.
include <shared_electronics_cradle.scad>;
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
$omit_motif=false;
$omit_finials=false;
/* [Debugging for the main parts] */
debug_grid=false; // Show measurement grid in F5 preview only
debug_grid_step=1; // Minor grid spacing (mm)
debug_grid_major=10; // Major grid spacing (mm)
debug_grid_plane="XZ"; // [XY,XZ,YZ]
debug_grid_offset=0; // Offset perpendicular to plane (mm)
debug_grid_extent=150; // Grid extends this far in both directions from origin (mm)

/* [Global] */
// =========== OUTPUT / ARM ACCESSORY OPTIONS ===========
// What are we going to render?
output_part="friction_blade"; // one printable part, from below list (assembly and fit_tests are special)
// output_part values:
//   "arm"                    : the main arm and the center of the project
//   "arm_cover"              : the cover to hide the internals of the arm
//   "elec_box"               : the eletronics box behind the box
//   "friction_blade"         : the friction arm for the electronics_box
//   "elec_box_peg"           : two retaining pegs for USB and pot boards.  pot_keeper and usb_keeper together.
//   "elec_box_lid"           : the lid for the electronics box
//   "elec_box_slide_module"  : the universal slide cover to extend the electronics
//   "elec_box_switch_peg"    : the peg behind the PCB mounted switch on the slide cover
//   "sign"                   : the sign addon for the arm
//   "hood"                   : a hood/roof that would go over the sign and optionally house an LED
//   "truss_hangers"          : little hangers to hang the sign from a truss under the hood/roof
//   "hood_pole"              : poles which can be used with the hood to mount the hood on a standalone electronics box
//   "billboard"              : combined billboard backing and raised art (one STL)
//   "billboard_base"         : a blank backing for the billboard option
//   "billboard_art"          : the artsy front that goes on the billboard
//   "reflector"              : reflector is an optional housing for an LED that lights the billboard
//   "reflector_cover"        : the cover for the back of the reflector to hide the wiring
//   "page_support"           : a football goal post like prop to hold the arm up in case you put lead in it
//   "finial_tip"             : the finial piece that goes into the tip the arm
//   "finial_top"             : the finial piece that goes above the arm
//   "finial_bottom"          : the finial piece that goes below the arm

//   "universal_adapter"     : universal square-to-round or square-to-square adapter
//   "dupont_skirt"          : slip-on lantern connector skirt
//   "pot_plate"             : potentiometer mounting plate
//   "pot_keeper"            : potentiometer board retainer
//   "usb_keeper"            : USB charging board retainer

// Special part names:
//   "assembly"               : shows a finished product of all parts in assembly_parts
//   "fit_tests"              : shows small portions of things that fit together and specified in fit_tests

// PREVIEW NOTE: F5 displays separate, overlapping assembly components.
// F6 performs CSG and can merge/intersect them; use individual output_part
// values to export STLs. The artwork's F5-only front gap is intentional.

// If "assembly" is selected in output_part, this array selects which independent parts to display.
// Does not change arm geometry.
//assembly_parts=["arm","billboard_base","billboard_art","elec_box","sign","hood","reflector","reflector_cover"];
assembly_parts=["elec_box","friction_blade","arm","sign","hood"];

// Placement controls for parts whose local coordinates differ from the arm.
// These are preview-only; the printable STL geometry is unchanged.
assembly_hood_chain_length=40; // arm lower edge to top of hood (not mounting tabs)
assembly_art_y_nudge=0.05; // F5 visual alignment; do not alter SVG geometry
assembly_art_front_gap=0.02; // prevents preview coplanarity with backing

// If "fit_tests" is selected in output_part, this array selects which calibration coupons to display.
// Note: this array does not match the output_part options above.
fit_tests=["reflector_soldering"];

// fit_tests values:
//   arm_cover             : test fit of arm cover to arm
//   dupont                : test fit of the dupont connector into the arm
//   arm_box               : test fit of the arm into elec_box
//   pole_hood             : test fit of poles into the hood.  Make sure hood_hook_type="poles"
//   billboard_arm         : test fit of billboard_base into the arm
//   reflector_soldering   : 30 mm crop of actual arm around reflector support bore
//   reflector_cover       : test fit of back cover on the reflector
//   led_reflector         : test fit of LED into reflector
//   led_hood              : test fit of LED into the truss under the hood
//   14awg_reflector       : test fit of covered 14awg wire into the reflector
//   sign_hook_hole        : test fit of the hooks above the sign
//   lantern_hole          : test fit of the hole to hang the lantern from
//   square_mount          : test fit of the square mount for the finials and the bird
//   all                   : print all the fit tests above
// Example: fit_tests=["arm_box","pole_hood"];
// Ignored unless output_part="fit_tests"
// Note: When selecting fit_tests=["all"], the resulting layout may exceed your printer's build area.
// In your slicer, split the model into individual objects and arrange them to fit your build plate.
// Size of the box which tests are printed in
fit_cell_x=100;
fit_cell_y=50;

// Arm
// Arm is the center piece and only permanent part of this project (almost).  Everything revolves around
// the arm.  The arm has accessories (documented below in sections):
//arm_accessories=["sign", "lantern", "ornament"];
//arm_accessories=["sign", "lantern", "billboard"];
arm_accessories=["sign", "lantern", "finial", "bird","billboard"];
// valid arm accessories: "lantern", "sign", "billboard", "ornament", "finial", "bird"

arm_style = "straight"; // "straight", "arched"
arch_height=18; // Height of arch, if arm_style is arched

arm_reach_override=0; // Structural reach from decorative spine origin to outer tip (excluding accessories).  Set to non-zero to override automatic calculation.
arm_width=8; // how tall is the arm itself.  Not how high.
nested_body_thickness=3.5; // This is the main body.  The ornament, bird, and finial print on this side only
nested_cover_thickness=1.0; // Plain cover thickness
nested_wall_thickness=1.0; // Perimeter lip width on main body to retain the cover
nested_fit_clearance=0; // Clearance per side.  0 if you want a very tight fit, 0.2 if you want to glue them

// Lighting is an integral, but optional part of the finished product.
wiring_enabled=true; // effective only with electronics_box mounting
// Lighting styles independently select the wire exits in the arm.
lighting_styles=["lantern", "billboard"]; // any of ["lantern","sign","billboard"]; [] for none; independent of accessories
channel_width=3.05; // Channel is where the wires run through
channel_depth=0.75; // The channel depth on each half.  Wire size must be < 2 x this

// The project, from left to right includes:
// mount (divider/electronics box)
// shoulder
// x=0
// a padding (plain_length)
// a billboard/ornament/sign (any, or billboard+ornament on bottom, billboard+sign, or ornament on top+sign)
// mandatory curve at the end
// bird with padding on left and right
// finial
// Here are the configuration variables from left to right

// The arm can be connected to an electronics box which houses a USB charging circuit and a LiPo battery
// It can also be used without lighting and the electronics box so it can function as a standalone divider.
mounting_style="electronics_box"; // "electronics_box", "friction"
box_location="top"; // [top,front]  Front = vertical box in front of books
front_box_orientation="usb_down"; // [usb_up,usb_down]  For front mounting only, where the USB connector will be

// Standalone arm: mounting_style="friction" (no electronics box).
    standalone_friction_position="between_books"; // [between_books,above_books]
    standalone_friction_length=45; // insertion depth in X (between_books), downward reach (above_books)
    standalone_friction_width=95; // vertical blade height (between_books), X width (above_books)
    standalone_friction_thickness=1.2; // blade thickness in Z

// Front electronics-box blade: mounting_style="electronics_box", box_location="front".
    front_blade_enabled=true; // enable matching blade and box dovetail
    front_shelf_drop=42; // box bottom above shelf reference; changes exposed blade length
    front_blade_height=140; // nominal blade height at 42 mm shelf drop; actual height follows shelf drop
    front_blade_depth=75; // plate extent along X from the box front (mm)
    front_blade_thickness=2.4; // flexible plate thickness (Y), mm
    front_blade_taper=14; // transition below female dovetail (mm)
    // Blade decoration is confined to the visible section between shelf and box.
    // Use none to preserve the original blade exactly.
    blade_decoration="svg"; // [none,svg,text]
//    blade_svg_file="svg/blade/medallion-iron-outdoor-wall-decor-35-2667698443.svg";
//    blade_svg_file="svg/blade/persian.svg";
//    blade_svg_file="svg/blade/goth_cross_vecteezy_dot_com.svg";
    blade_svg_file="svg/blade/persian.svg";
    blade_svg_mode="keep_lines"; // [keep_lines,cut_lines]
    blade_svg_window_shape="rectangle"; // [contour,rectangle] keep_lines only; rectangle uses fixed visible blade area
    svg_opening_width=0; // mm; both opening dimensions positive enable empty rectangular opening
    svg_opening_height=0; // mm; uniformly scaled down to fit available blade area
    blade_svg_flip_horizontal=true; // Mirror artwork left/right
    blade_svg_debug_grid=true; // Preview-only 5 mm coordinate grid; never exported and for SVG placement of bridges only
    blade_svg_grid_step=5; // [1:1:20] mm between grid lines
//    blade_svg_bridges=[[21,66,22,66,1]]; // [[x1,z1,x2,z2,width], ...] mm from grid lower-left; keep_lines only
    blade_svg_bridges=[]; // [[x1,z1,x2,z2,width], ...] mm from grid lower-left; keep_lines only
    blade_svg_rotation=0; // [0,90,180,-90]
    blade_svg_scale=74; // [10:5:100] percent of usable blade width (reduce if too tall)
    blade_svg_horizontal_offset=0; // mm, positive moves artwork right
    blade_svg_vertical_offset=-9; // mm, positive moves artwork up
    blade_svg_margin=2; // horizontal clearance from blade sides, mm
    blade_svg_line_adjustment=0.01; // mm XY offset after fitting; positive thickens solid SVG strokes
    blade_svg_cleanup=0.001; // tiny offset BEFORE fitting to help F6.  Must be non-zero and very, very small.
    blade_svg_ornament_thickness=1.2; // Y thickness in keep_lines mode
    blade_svg_frame_overlap=0.4; // mm inward offset of the SVG envelope for a joined frame
    // Optional text cutouts. Each array entry is one line.
    blade_text_lines=["Psychology", "Philosophy"];
    blade_text_rotation=90; // [90,0,-90]
    blade_text_size=8; // mm font size
    blade_text_font="Liberation Sans:style=Bold";
    blade_text_spacing=1; // minimum clearance between lines, mm
    blade_text_margin=5; // horizontal clearance from blade sides, mm
    blade_vertical_clearance=1; // clearance from shelf and box underside, mm (shared by SVG and text)

// Top electronics-box blade: mounting_style="electronics_box", box_location="top".
    friction_length=95; // downward extension; zero disables top blade and rail
    friction_width=35; // blade width along box Y
    friction_thickness=1.2; // blade thickness along box X
    front_dovetail_width=21; // front box rail width, independent of top blade

// Electronics-box user settings (only used with mounting_style="electronics_box").
// The 48 mm arm mounting_tongue_length is NOT the socket engagement depth.
    box_socket_depth=15; // Full insertion depth; middle receiver shell opens above 10 mm
    // Select the electrical interface used by BOTH arm and electronics box.
    arm_connection_type="dupont"; // [wire,dupont] just a hole or a mating two-pin male connector
    box_power_female_width=5.09; // housing width across arm Y / box Z
    box_power_female_thick=2.63; // housing thickness across arm Z / box X
    box_power_female_depth=14.15; // housing insertion depth from tongue tip
    box_power_fit=0.20; // clearance per side
    // male header containment area
    box_power_header_width=5.10; // plastic header spacer, measured across box Z
    box_power_header_thick=2.50; // plastic header spacer, measured across box X
    box_power_header_depth=2.50; // plastic spacer depth along box Y
    box_power_header_fit=0.20;
    box_power_header_wall=0.80; // printed retaining walls
    box_power_pin_barrier=2.0; // solid divider before the header cavity
    box_power_pin_hole_d=0.8; // individual pin passages
    box_power_pin_pitch=2.54; // standard header pitch

    box_w=56; // Width - front to back
    box_l=57; // Length - side to side
    box_h=18; // Height
    box_lid_rail_extra=1.2; // inward reinforcement; leaves 1.5 mm behind groove apex
    // Arm interface is derived from box_location: top = bookshelf tongue; front = modular square hitch + DuPont.
    box_wall=1.4; // Wall size.  May need to increase box dimensions for thicker.
    box_floor_t=1.4; // Floor size.  May need to increase box dimensions for thicker.
    friction_from_front=30; // top box only: location along the box wall
    friction_slide_height=8; // original top-mode tongue engagement
    front_dovetail_catch_height=2*friction_slide_height; // front mode: doubled vertical engagement
    friction_v_depth=2.4; // outward male dovetail projection from box wall
    friction_v_clearance=0.18;
    friction_rail_width=friction_width*0.60; // single wide dovetail, 60% of blade width
    
    // These parameters control the arm mount box
    box_mount_thick=nested_body_thickness+nested_cover_thickness; // derived arm tongue thickness
    box_mount_clearance=0.40; // per side; original loose clearance
    box_mount_rib_projection=0.20; // from tunnel wall; 0.20 mm nominal clearance at ribs
    box_mount_rib_width=1.2; // along insertion direction
    box_mount_rib_start=3.0; // distance inward from front face
    box_mount_rib_count=2; // two separated contact stations
    box_mount_x=4.5; // reference X: opening edge minus 1.2 mm; applies to both horizontal and front modular receivers
    box_mount_floor_z=2.4; // Lower portion of the mounting tunnel
    box_mount_shell=1.2; // tunnel wall thickness; centered around the fixed tongue opening
    
    // USB cradle dimensions are defined in the shared electronics module.


    // Horizontal thumbwheel: unchanged original V11.72 five-hole footprint.
    // X is along the USB-end wall; Y points toward the rear USB connector.
    thumbwheel_enabled=true; // set true to add dimmer; USB bay size is unchanged
    
    // Parameters for the lid of the box

    box_lid_t=1.4; // lid thickness
    box_lid_rim=0.1; // clearance below box rim
    box_lid_z=box_h-box_lid_t-box_lid_rim; // derived lid underside
    box_lid_clearance=0.20; // minimum side clearance at inner wall
    box_lid_slide_gap=0.35; // end clearance in Y
    box_lid_groove_depth=1.10; // groove apex depth into wall from inner face
    box_lid_lip_depth=0.80; // lid apex depth into wall; must be less than groove depth
    box_entry_bump_d=1.8; // Diameter of the bump to hold the lid in place
    box_entry_bump_depth=0.45; // Depth of the bump to hold the lid in place
    box_entry_hole_d=2.05; // hole in sliding lid receiving the rear retention bump
    box_lid_driver_slot_l=5; // Flat screwdriver slot length across lid X
    box_lid_driver_slot_w=1.5; // Flat screwdriver slot width along lid Y
    box_mount_rib_ramp=1.5; // Y length of each lead-in/out taper on tunnel friction ribs

    // You can place an X and/or Y divider inside the box.  Whether it runs into anything is for you to fix.
    divider_x=0; // X coordinate of optional Y-spanning interior divider; 0 disables
    divider_y=0; // Y coordinate of optional X-spanning interior divider; 0 disables
    divider_thickness=1.2;
    divider_wire_d=5; // semicircular bottom passages at 25% and 75% 
    
    // slide related variables
    box_slide_enabled=true; // removable side panel
    box_slide_module="blank"; // [blank,switch_rear,switch_pcb]
    box_switch_w=12.70; // dimensions of the switch for the slide module
    box_switch_h=4.60;
    box_switch_depth=4.0; // provisional housing depth, excluding actuator and pins
    box_switch_slot_w=6.0;
    box_switch_slot_h=2.5;
    box_switch_face=0.8; // material in front of switch
    box_switch_fit=0.20; // clearance per side
    box_switch_tab_extension=1.5; // provisional bent tab projection per end
    box_switch_tab_t=0.4; // provisional tab thickness
    box_switch_tab_depth=2.0; // provisional tab length along insertion direction
    box_switch_tab_offset=1.0; // tab center height above body center
    box_switch_peg=1.5; // thickness of the peg which holds the switch in the slide module
    box_slide_width=0; // 0 = full available width beside USB cradle or a specific width.  Does NOT extend box.
    box_slide_edge=1.2; // captured flange overlap per side
    box_slide_back=1.2; // rear retaining shoulder thickness
    box_slide_clearance=0.18; // clearance per side
    box_slide_lid_gap=0.3; // rear shoulder clearance below lid

    // We're done with the box at this point and need to deal with the arm tongue mount options
    mounting_tongue_width=12;                                        // The thickened section going in the electronics box
    mounting_tongue_length=48;                                       // Length of the the thickened section of the arm
    shoulder_offset_x=0; // mm. reduces mount arm to arm thickness before x=0; positive moves it into arm

// X=0 at this point

plain_length=1; // mm: straight undecorated length on the left side of the arm, 0 permitted

// "bird" parameters, in case bird will be used.
    perched_bird="bat"; // "none", "owl", "bat"
    bird_padding=5; // mm: clearance before and after the perched bird
    bird_scale=1.5; // owl is about 15 mm tall at scale 1
    bird_rotation=0; // degrees: 0 keeps owl upright; positive is CCW
    owl_eye_cutouts=true; // turn off for maximum silhouette strength
    owl_eye_d=2.2; // mm, hole diameter before scaling
    bird_thickness=2.0; // independent owl and perch thickness from Z=0

// "finial" parameters, in case the finial will be used.
    finial_style="new_orleans"; // "none", "star", "spear", "fleur", "diamond", "new_orleans", "acorn", "crescent_star"
    finial_at_tip=true; // Put the finial at the tip of the arm
    finial_at_top=false; // Put the finial at the top of the beginning of the real arm
    finial_at_bottom=false; // Put the finial at the bottom of the beginning of the real arm
    finial_size=17; // mm; integrated into silhouette, not free-standing
    finial_stem_length=10; // mm: short connecting neck supplied by each finial
    finial_thickness=2.0;
    finial_tip_flip=false; // Mirror silhouette horizontally BEFORE rotation
    finial_top_flip=false;
    finial_bottom_flip=false;
    finial_mount="square"; // "solid" or "square"
    mount_square_size=2; // Universal male tongue: 2 x 2 mm
    mount_clearance=0.15; // Per-side female clearance
    mount_wall_thickness=0.4; // Female adapter wall thickness
    mount_tongue_length=4;
    mount_center_wall=0.8;
    adapter_type="square"; // "square" or "round" on configurable end
    adapter_size=2; // Square side or round diameter (defaults to our 2x2 standard)
    adapter_length=8.8; // Full barrel; 4mm engagement each side with 0.8mm web

// 3 options here for the rest of the arm: billboard, ornament, or sign.  In order:

// "billboard": artwork, backing, mounting and fit parameters
    bb_billboard_width=100; // excludes tabs; drives automatic arm reach
    bb_bracket_inner_gap_clearance=0.5; // total extra space between inner edges
    bb_bracket_height=10; // Height of the retaining tabs
    bb_bracket_rear_wall=1.2; // Depth of the retaining tabs
    bb_bracket_front_lip=1; // short front arm reach in X, excluding 1.2 mm outer wall
    bb_bracket_round_radius=0.45; // rounds only the two vertical edges at the inward-facing bracket tip
    bb_bracket_side_wall=1.2; // Thickness of the side wall for the retaining tabs
    bb_mount_tab_thickness=1.2; // Thickness of the scene's background mounting tabs
    bb_mount_tab_projection=3; // Extension from the scene's background for the mounting tabs
    bb_mount_tab_height=10; // Height of the scene's background for the mounting tabs
    bb_mount_tab_clearance=0.25; // total clearance in Y
    // Derived billboard and arm positions (must follow billboard parameters)
    // Fixed left edge of the billboard with no padding.  Feel free to add padding via +n.
    billboard_left_x = billboard_left_x_default();
    // Billboard SVG artwork: file path relative to this SCAD or absolute path.
//    bb_svg_file="medallion-iron-outdoor-wall-decor-35-2667698443.svg";
    bb_svg_file="svg/billboard/si-o-se-pol_art.svg";
    bb_svg_scale=100; // percent of native artwork size (normal only)
    bb_svg_mode="stretch"; // [normal,stretch]
    bb_svg_rotation=0; // degrees in the billboard face plane
    bb_svg_line_dev=0.001; // Line deviation (mm). Set to zero at your own peril!
    bb_billboard_svg_width=1200; // Billboard backing aspect ratio numerator (not source SVG size)
    bb_billboard_svg_height=570; // Billboard backing aspect ratio denominator (not source SVG size)
    bb_include_base=true; // Include the billboard backing and its mounting tabs; false exports artwork only
    bb_base_thickness=1.2; // Thickness of the base
    bb_art_thickness=0.8; // Thickness of the art
    bb_art_border_thickness=0.4; // Independent raised border thickness
    bb_art_border=true; // Raised border on artwork; ignored when bb_include_base=false
    bb_art_border_width=1.5; // Width of the border on base
    bb_art_border_inset=0; // How far from the edges should the border be printed.  Most likely zero all the time.
    bb_blank_top_radius=5; // Top radius of the art and base.  Set to zero for square.
    bb_arm_demo_thickness=4; // prototype test arm thickness; does not affect real arm
    bb_arm_demo_depth=8; // prototype test arm front/back depth; does not affect real arm
    bb_bracket_arm_overlap = 0.05; // internal: tiny intersection to fuse brackets with real arm


// Sign:
    sign_hook_type="hooks"; // "hooks" (tabs) or "holes" (vertical wire exits) See below
    sign_hook_thickness=1.2; // Measured from rear (print-bed) side
    sign_hook_positions="auto"; // "auto" or [x1,x2]; centered on billboard if present, else arm
    sign_hook_spacing=54; // mm, used only for automatic positions
    sign_hook_drop=5; // Tab extension below structural arm, mm
    sign_hook_outer_d=6; // Diameter of attachment tab
    sign_hook_hole_d=2.5; // Diameter of the hole in tab
    sign_exit_channel_d=1.7; // small wire passage to arm underside (for 1.5 mm wire)
    sign_style="ellipse"; // "rectangle", "rounded", "shield", "rounded_shield", "ellipse"
    sign_lines=["Marry", "Christmas", "2026"]; // Array of multiple lines for the sign
    sign_font="Liberation Serif:style=Bold"; // Pretty much available.  For others, you may have to make sure you have them.
    sign_width=60; // Width of the sign
    sign_height=60; // Height of the sign
    sign_thickness=2.4; // Thickness of the sign
    sign_text_size=6.5; // Font size for the text
    sign_text_top_margin=20; // distance to first line center from sign top
    sign_text_line_spacing=2; // Line spacing for multiple of text size
    sign_border_raise=1; // Independent height of raised sign border
    sign_text_raise=1; // How much should the text be raised from the face of the sign
    sign_text_raise_inc=0.4; // Additional raised height per successive text line (mm)
    sign_border=true; // Put a border for the sign
    sign_border_width=3; // Width of the border
    sign_border_inset=0; // Distance from sign outline to outer edge of raised border (mm)
    sign_double_border=false; // Add a second inner border
    sign_inner_border_width=0.6; // Width of inner border (mm)
    sign_inner_border_gap=1.0; // Gap between borders (mm)
    sign_hole_d=2.5; // Diameter of the holes in sign for hanging
    // sign_hole_spacing derived after arm_reach is initialized // Defaults to what's above the sign
    sign_hole_top_margin=3; // How far from the top of the sign should the holes be?

// A sign can have a hood, which is a roof type shape over it.  And the hood can have an LED in it.
// The hood can also be configured with an attachment called "poles" where it sits on the poles and the poles connect
// to an electronics_base box (another project) to receive power for the LED for standalone signs with a roof.
// A hood also has a truss which connects the two walls on the side to each other and provides the mount for the LED.
    hood_width=70; // Width of the hood
    hood_depth=22; // Depth of the hood
    hood_rise=hood_depth/2; // Derived rise: 45 degree roof slopes
    hood_wall=1.2; // Thickness of all walls in the roof
    hood_hook_type="hooks"; // "hooks", "holes", or "poles"; How the hood attaches to something

    // Suspension is how the hood hangs from the arm
    // suspension_spacing derived after arm_reach is initialized // Spacing between tabs or holes
    suspension_tab_d=6; // Diameter of the tabs
    suspension_tab_height=3; // Height of the tabs
    suspension_tab_thickness=2.6; // Thickness of the tabs
    suspension_wire_d=1.6; // Diameter of wire feed inside the tab or the roof
    suspension_chain_hole_d=1.4; // through tab face (Y axis), for chain attachment

    // Truss connects the side walls of the hood and provides space for an LED mounts and J hooks for the sign
    truss_width=3.4; // minimum for rear-mounted square hanger attachment
    truss_height=3.0; // Thickness of the truss
    truss_end_margin=0.2; // overlap into the inside of each gable wall
    truss_gusset_length=7; // reinforcement inward from each gable wall
    truss_gusset_height=5; // rise above truss at each wall
    truss_auto_drop=true; // Calculate the drop from top of the hood for the truss automatically
    truss_drop_manual=2.5; // Or override it here.  Used only when auto is false
    truss_wire_hole_d=1; // Diameter of the two vertical LED-wire passages beside collar
    truss_wire_hole_offset=1.0; // extra spacing outward from LED collar
    led_diameter=5; // Diameter of the LED
    led_clearance=0.25; // Clearance for LED.  Reduce if LED is too loose
    led_socket_wall=1.0; // How thick is the ring around the LED
    led_ring_height=3.0; // How high is the ring around the LED. Independent of truss thickness; open from below
    led_angle=0; // 0 points up, positive aims toward the front (-Y)
    led_x=0; // LED offset along truss (X); truss gap and wire bores follow it
    
    // The sign can hang from the truss with J hangers
    hood_j_hook_type="single"; // [single,double_j]
    hood_double_j_spacing=16; // Saddle center spacing (mm)
    hood_double_j_yoke_drop=3; // Curved yoke drop below truss (mm)
    hood_double_j_yoke_d=1.6; // Yoke arm thickness (mm)
    hood_j_hook_flat_length=4.0; // horizontal shelf length for a nominal 3.2 mm thick sign
    hood_j_hook_tip_rise=0.6; // gentle rise at the open end
    hood_j_hook_rod_d=1.1; // thickness of the rounded hook profile in the YZ plane
    hood_j_hook_stem_y=-2.0; // front-to-back location of the attached stem
    hood_j_hook_depth=1.6; // hook width along X; fits through 2.5 mm sign holes
    hood_j_hook_drop=0; // Positive: manual drop; zero: auto + 2 mm; negative: auto + 1 mm + absolute value
    hood_j_hook_saddle_clearance=0.25; // clearance on each side of truss
    hood_j_hook_saddle_wall=1.2; // U saddle wall and top thickness
    hood_j_hook_saddle_overlap=0.6; // length below truss bottom
    hood_clip_z=0; // Eaves and automatic truss share the print bed
    hood_extra_extension=2; // sacrificial extension below clipping plane
    
    // The hood can be used with a lower electronics_base from another project with poles.  These are the poles
    pole_length=80; // downward extension from underside of truss, future base not included
    pole_outer_d=5; // square detachable support columns
    pole_socket_outer=7.5; // outside of hollow square socket under truss
    pole_socket_depth=7; // socket projection below truss
    pole_fit_clearance=0.25; // per-side fit allowance (synchronized with standalone sign V11.37)
    pole_socket_hood_overlap=0.4; // socket engagement into truss

// "ornament": A fundamental and decorative piece of the arm.
    ornament_style = "svg"; // see below
    /*
      "victorian_1", "victorian_2", "victorian_3", "victorian_4",
      "mission_1", "mission_2", "mission_3"
      "art_deco_1", "art_deco_2"
      "persian_1", "persian_2"
      "arabic_1", "japanese_1", "japanese_2", ,"svg", "none"
      None removes the ornament while SVG loads an external SVG.  Others are generated right here in OpenSCAD
    */
    ornament_position="above"; // "auto", "above", "below" (auto preserves original)
    ornament_width=1; // width of the ornament lines
    ornament_thickness=2.0; // Ornament thickness from print bed (Z=0)
    double_ornament=false; // Repeat an inverted ornament after the first one.  Only applies to internal ornaments.
    double_overlap=12; // When doubling, overlap between motifs, 0=butt joint
    double_mirror_horizontal=true; // When doubling, reflect second ornament left-to-right
    ornament_scale=0.35; // Vertical depth of EVERY ornament (1 = original); X/anchors fixed
    // You may need to play with the above parameter for different ornaments

    // Special variables for specific ornaments follow here, indented.
        // Persian 2: Si-o-se-pol, viewed front-on. Eight equal horizontal units:
        // lower openings are 2 units each, with 1-unit piers between them:
        //   [opening 2][pier 1][opening 2][pier 1][opening 2]
        // upper story has 8 smaller arches, one per unit, aligned at both ends.
        // Small solid end posts frame both stories; internal 2:1 arch/pier rhythm remains.
        bridge_bays=3; // three lower openings (reference proportions)
        bridge_upper_bays=3*bridge_bays-1; // 8 when bridge_bays=3
        bridge_height=23;
        bridge_upper_height=12;
        bridge_upper_pier_fraction=.16;
        bridge_end_wall=2.5; // mm of solid masonry at each end of both stories
        bridge_deck_width=2.8;
        bridge_roof_width=2.2;
        bridge_jamb_fraction=1/3; // straight-sided lower third of each opening
        bridge_crown_angle=120; // included angle at the pointed arch apex, degrees

    // SVG silhouette. OpenSCAD treats colored/white filled backgrounds as solids.
    // Dimensions are the SVG canvas/viewBox size in millimeters as imported by
    // OpenSCAD, not necessarily the pixel size of the source photograph.
    // Use an SVG with a tight viewBox for the easiest alignment.
    // The ornament file must exist either in the same directory as this script, or provide relative path
    svg_filename = "svg/ornament/gothic_4.svg";
    // SVG coordinate calibration; keep existing print scaling
    svg_width = 650; // imported SVG canvas width, mm
    svg_height = 391; // imported SVG canvas height, mm
    svg_depth_factor = 0.70; // vertical scaling before ornament_scale
    svg_curve_slices = 512; // arched-arm approximation; fewer = faster
    svg_attachment_overlap = 1.0; // mm overlap toward arm, improves attachment. Feel free to experiement here.
    svg_bottom_margin = 0; // blank margin below artwork, in SVG units
    svg_x_offset = 0; // additional horizontal shift, mm
    svg_y_offset = -10; // additional vertical shift, mm, away from arm
    svg_contour_adjust = -1; // +/- mm: expands or contracts filled contours
    svg_flip_vertical = false; // flip artwork vertically within its original placement
    svg_flip_horizontal = false; // mirror artwork left/right within its original placement

    // Upper ornaments intentionally disabled on arched arm.
    $ornament_warp=false;
    $ornament_local=false;
    $double_part=-1; // -1 normal; 0 first half; 1 inverted second half
    path_steps=192; // Number of segments used to approximate the arm's curved path

    // Connector for power out: Female Dupont body: 2.63 thick (Z), 5.09 wide (X), 14.15 long (-Y).
    connector_width=5.09; connector_thickness=2.63; connector_length=14.15;
    connector_xy_clearance=0.20; // TOTAL clearance on width and length
    connector_z_clearance=0.15; // TOTAL clearance in thickness
    connector_hole_gap=1.5; // clear distance between connector pocket and hanging-hole edges
    connector_exposed=7.5; // housing length below the arm's lower edge; more buried
    wire_turn_length=17; // mm: transition region approaching lantern hole
    lamp_hole_d=2.2; // suspension-hole diameter

// Override the default length of arm from start of narrow part (if electronic box) to end before rounded tip of 3mm.
arm_reach=arm_reach_override>0?arm_reach_override-arm_width/2:arm_reach_default();
hang_position=arm_reach-2; // near center of rounded structural tip (adjustable)
    sign_hole_spacing=resolved_sign_hooks()[1]-resolved_sign_hooks()[0];
    suspension_spacing = resolved_sign_hooks()[1] - resolved_sign_hooks()[0];

// Calculate values -- Do not touch
connector_pocket_width=connector_width+connector_xy_clearance;
connector_x=hang_position-lamp_hole_d/2-connector_pocket_width/2-connector_hole_gap; // before hole
connector_pocket_thickness=connector_thickness+connector_z_clearance;
connector_top_y=cy(connector_x)-arm_width/2 + connector_length-connector_exposed;
connector_bottom_y=connector_top_y-connector_length-connector_xy_clearance;
connector_pocket_depth=connector_pocket_thickness/2;
box_power_connector=(arm_connection_type=="dupont"); // derived; do not edit

// The arm is finised at this point.  These form the extra parts used for the accessories

// "reflector" addition for billboard.  The billboard is supported by 2 14AWG wires coming out of the arm
    billboard_light_distance=30; // Distance of the reflector light from front of the billboard
    insulated_14awg_od=2.75; // measure the particular wire insulation
    billboard_upper_bore_d=1.75; // Upper exit bore diameter; clearance for LED wires
    billboard_lower_bore_d=1.7; // Lower entry bore diameter; mechanical retention of 14 AWG
    billboard_entry_back_wall=0.8; // Solid material between bore and rear face
    billboard_trough_depth=1.2; // Validated full trough depth for 14 AWG support
    billboard_solder_window_d=3.05; // Round solder access diameter in XZ plane

    // Reflector body and cover (when looked at with back on top and at the long side)
    rf_roof_width=12; // Width of roof
    rf_roof_depth=8; // Depth of roof
    rf_hood_height=8; // Height of roof
    rf_horizontal_angle=40; // How wide an angle on the sides.  Be careful here.
    rf_vertical_angle=35; // How open the front top to bottom
    rf_wall=0.8; // Wall thickness
    rf_roof_thickness=0.8; // Roof thickness
    rf_led_flange_d=6.0; // The small flange inside to make sure tin foil doesn't go in this area
    rf_led_seat_height=0.4; // Height of the flange
    rf_led_seat_wall=0.65; // How thick is the flange
    rf_led_lead_spacing=2.54; // Spacing between LED leads
    rf_led_lead_hole_d=0.9; // Diameter of the LED leads
    rf_insulated_wire_od=insulated_14awg_od; // MEASURE your wire's insulation OD and enter it above
    rf_bore_clearance=0; // Clearance for inserting the wire WITH the shield on the sides
    rf_channel_wall=0.8; // How thick the side wire channels are
    rf_channel_overlap=0.45; // How much of their wall side goes into the wall
    // Reflector Cover options to cover the wiring on the roof
    rf_cover_socket_depth=3.0; // How much of the wire channels will we cover
    rf_cover_socket_wall=0.8; // How thick are the walls for the cover
//    rf_cover_fit=0.22; // clearance per side for slip fit
    rf_cover_fit=0.12; // clearance per side for slip fit
    rf_cover_roof_gap=0.4; // space between reflector roof top and cover underside
    rf_cover_cavity_height=1.2; // space above reflector roof for bent wires/solder
    pi_override=7;
    rf_cover_top_thickness=0.8;
    rf_lightning_height=0.8; // two 0.2 mm layers; fixed twin-bolt + 4.2 V legend

// page_support: goalpost saddle under the arm to keep the arm hopped up.
// May not be needed depending on the fit into the groove of the electronics_box
    page_support_arm_clearance=0.25; // clearance on EACH side of assembled arm thickness
    page_support_saddle_height=3.5; // side lips above the saddle floor
    page_support_saddle_wall=1.2; // thickness of each side lip
    page_support_length=5; // saddle length along the arm (X)
    page_support_stem_height=4; // from top of foot to underside of saddle
    page_support_stem_width=3; // crosswise width of upright stem
    page_support_foot_width=22; // foot across arm thickness
    page_support_foot_length=5; // foot along arm
    page_support_foot_thickness=2; // Height right above the book
    page_support_blades_enabled=true; // Blades can go between pages of a book to stop the arm from rocking
    page_support_blade_thickness=0.2; // Frankenstein challenge: thickness across the foot
    page_support_blade_width=5; // blade length along arm
    page_support_blade_depth=5; // depth inserted between pages
    page_support_blade_spacing=12; // center-to-center across foot
    page_support_position_x=-10; // assembly preview position along the arm

$fn=40;

// Check for some non-consistent variable settings
assert(len(resolved_sign_hooks())==2 && resolved_sign_hooks()[0]<resolved_sign_hooks()[1],"Need two ordered sign-hook positions");
assert(resolved_sign_hooks()[0]>=0 && resolved_sign_hooks()[1]<=arm_reach, str("Sign hooks must lie on the arm (", "arm_reach=", arm_reach, ")"));
assert(hood_j_hook_type=="double_j" || (sign_hole_spacing>0 && sign_hole_spacing<sign_width-sign_hole_d-3), str("Sign holes must fit the sign (", "sign_hole_spacing=", sign_hole_spacing, ", sign_width=", sign_width, ", sign_hole_d=", sign_hole_d, ")"));
assert(ornament_scale>0, str("ornament_scale must be positive (", "ornament_scale=", ornament_scale, ")"));
assert(double_overlap>=0 && double_overlap<arm_reach*.8, str("double_overlap must be between 0 and 80% of arm_reach (", "double_overlap=", double_overlap, ", arm_reach=", arm_reach, ")"));
assert(plain_length>=0, str("plain_length must be nonnegative (", "plain_length=", plain_length, ")"));
assert(hang_position>=18 && hang_position<=arm_reach,
       "hang_position must lie on decorative arm");
assert(wire_turn_length>3 && wire_turn_length<hang_position-2,
       "wire_turn_length must fit before hanging point");
assert(!use_wiring() || 2*channel_depth<nested_body_thickness, str("wire channel must not cut through nested body (", "channel_depth=", channel_depth, ", nested_body_thickness=", nested_body_thickness, ")"));
assert(!use_wiring() || connector_pocket_depth<nested_body_thickness, str("connector pocket cuts through nested body (", "connector_pocket_depth=", connector_pocket_depth, ", nested_body_thickness=", nested_body_thickness, ")"));
assert(connector_x+connector_pocket_width/2<=hang_position-lamp_hole_d/2-connector_hole_gap,
       str("connector must clear the suspension hole: ",connector_x," ",connector_pocket_width," ",hang_position," ",lamp_hole_d," ",connector_hole_gap));

function finial_side_allowance() = has_accessory("finial") && finial_style!="none" && (finial_at_top || finial_at_bottom) ? finial_size : 0;
function resolved_sign_hooks() = sign_hook_positions=="auto" ?
    let(center=has_accessory("billboard") ? billboard_left_x+bb_billboard_width/2 : arm_reach/2)
    [center-sign_hook_spacing/2,center+sign_hook_spacing/2] : sign_hook_positions;
function billboard_left_x_default() = finial_side_allowance() + plain_length
    + bb_bracket_inner_gap_clearance/2
    + bb_bracket_side_wall
    + bb_mount_tab_projection;
function arm_reach_default() = has_accessory("billboard")
    ? max(100, billboard_left_x + bb_billboard_width
        + bb_bracket_inner_gap_clearance/2
        + bb_mount_tab_projection + bb_bracket_side_wall)
    : 105 + finial_side_allowance();

function assembly_sign_drop()=sign_height/2+sign_hook_drop+arm_width/2; // resolved after parameters
// The reflector's wide, open end is local Z=0. Its installed opening
// sits above the billboard's TOP, not partway across the artwork.
function assembly_billboard_height() = bb_billboard_width*bb_billboard_svg_height/bb_billboard_svg_width;
function assembly_reflector_front_y() = assembly_billboard_bottom_y()+assembly_billboard_height()+billboard_light_distance;
function assembly_billboard_bottom_y()=arm_width/2;
function cy(x)=arm_style=="arched" ? arch_height*pow(sin(180*x/arm_reach),2) : 0;

// These must track the reflector channel geometry (also used by reflector.scad).
function billboard_entry_halfspan()=
    rf_roof_width/2 + (rf_hood_height+billboard_light_distance)*tan(rf_horizontal_angle)
    + (rf_insulated_wire_od+rf_bore_clearance+2*rf_channel_wall)/2-rf_channel_overlap;
function billboard_center_x()=billboard_left_x+bb_billboard_width/2;
function billboard_entry_x(side)=billboard_center_x()+side*billboard_entry_halfspan();
// OpenSCAD imports SVG px at 96 DPI (1 px = 25.4/96 mm).
// Empirical calibration from physical fit tests; retain until SVG scaling is normalized.
// We can remove this after measuring the imported geometry directly.
function bb_tab_body_overlap()=1.0; // internal: mounting tab overlaps backing to form one solid


function slope(x)=let(lo=max(0,x-.05),hi=min(arm_reach,x+.05)) (cy(hi)-cy(lo))/(hi-lo);
function pt(x,off=0)=let(s=slope(x),n=sqrt(1+s*s)) [x-off*s/n,cy(x)+off/n];
function bez(a,b,c,d,t)=[pow(1-t,3)*a[0]+3*pow(1-t,2)*t*b[0]+3*(1-t)*t*t*c[0]+t*t*t*d[0],pow(1-t,3)*a[1]+3*pow(1-t,2)*t*b[1]+3*(1-t)*t*t*c[1]+t*t*t*d[1]];
function has_accessory(name)=len(search([name],arm_accessories,0)[0])>0;
function hanging_style()=has_accessory("lantern") && has_accessory("sign") ? "both" :
              has_accessory("lantern") ? "lantern" :
              has_accessory("sign") ? "sign" : "none";              // "lantern", "sign", "both", "none"
function use_wiring() = wiring_enabled && mounting_style=="electronics_box";
function truss_drop()=truss_auto_drop ? hood_rise-hood_wall-truss_height : truss_drop_manual; // auto: truss bottom flush with gable bottoms (z=0)
function truss_bottom()=hood_rise-hood_wall-truss_drop()-truss_height;
function truss_top()=truss_bottom()+truss_height;


// Nonlinear vertical deformation applied ONLY while generating ornamentation.
// The top/bottom edge of the structural arm is the fixed baseline, so an
// ornament's attachment points stay in place as its vertical reach changes.
// Upper crowns use their own local baseline (y=0 before upper_at translation).
// Transform the complete ornament geometry, rather than individual control
// points: preserves the same ornament module for both repeated motifs.
// First warp its vertical depth, then compress X into half the decorative arm.
// Second copy optionally reflects left-to-right, and always reflects vertically
// about the arm centerline, NOT the world X axis,
// so its attachment points follow the arched arm as well.
function ornament_depth_point(p) =
    !$ornament_warp ? p :
    $ornament_local ? [p[0], p[1]>0 ? p[1]*ornament_scale : p[1]] :
    let(base=cy(p[0]), top=base+arm_width/2, bottom=base-arm_width/2)
    [p[0], p[1]>top ? top+(p[1]-top)*ornament_scale :
           p[1]<bottom ? bottom+(p[1]-bottom)*ornament_scale : p[1]];
function ornament_point(p) =
    let(q=ornament_depth_point(p),
        r=$double_part<0 ? q :
    let(motif_span=(arm_reach+double_overlap)/2,
        motif_start=$double_part==0 ? 0 : (arm_reach-double_overlap)/2,
        source_x=($double_part==1 && double_mirror_horizontal) ? arm_reach-q[0] : q[0],
        nx=motif_start + source_x*motif_span/arm_reach,
        original_baseline=cy(q[0]),
        new_baseline=cy(nx),
        polarity=$double_part==0 ? 1 : -1)
    [nx, new_baseline + polarity*(q[1]-original_baseline)])
    (!is_undef($arabic_flip) && $arabic_flip) ? [r[0], 2*cy(max(0,min(arm_reach,r[0])))-r[1]] : r;
module stroke(p,w){for(i=[0:len(p)-2]) hull(){translate(ornament_point(p[i])) circle(d=w);translate(ornament_point(p[i+1])) circle(d=w);}}
module curve(a,b,c,d,w=ornament_width){stroke([for(i=[0:30]) bez(a,b,c,d,i/30)],w);}
// A scroll is only useful if its outer tip joins the bracket.  Attach each
// spiral to the arm with a flowing tangent-like web, avoiding floating islands.
module spiral(x,y,r,turns=1.05,rev=false){
    stroke([for(i=[0:48]) let(t=i/48,a=(rev?-1:1)*turns*360*t,rr=r*(1-.82*t)) [x+rr*cos(a),y+rr*sin(a)]],ornament_width);
    if (arm_style=="arched") {
        anchor=pt(min(arm_reach-3,max(3,x+r)), -arm_width/2+0.6);
        start=[x+r,y];
        curve(start,[start[0]+2,start[1]+(anchor[1]-start[1])*.35],
              [anchor[0]+2,anchor[1]-3],anchor,ornament_width);
    }
}
module strip(w,off=0,end_x=arm_reach){stroke([for(i=[0:path_steps]) pt(end_x*i/path_steps,off)],w);}
module upper_at(x){if(arm_style=="straight" && $double_part<0) translate(pt(x,arm_width/2)) let($ornament_local=true) children();}

module victorian_1(){ // Elaborate: triple lower sweep, additional nested curls and upper crown
    curve(pt(9,-2),[20,cy(20)-22],[43,cy(43)-27],pt(69,-2));
    curve(pt(37,-3),[56,cy(56)-27],[81,cy(81)-21],pt(97,-2));
    curve(pt(17,-2),[29,cy(29)-11],[44,cy(44)-15],pt(59,-2),ornament_width*.85);
    spiral(32,cy(32)-17,6.2,1.18,true);
    spiral(64,cy(64)-16,5.4,1.1);
    spiral(83,cy(83)-10,3.7,.98,true);
    upper_at(9){
        curve([0,0],[6,18],[22,22],[37,cy(46)-cy(9)]);
        curve([8,4],[15,12],[23,12],[31,5],ornament_width*.8);
        spiral(20,15,4.7,1.1,true);
        spiral(29,9,2.8,.85);
    }
}
module victorian_2(){ // Large dramatic C-scroll and small nested curls
    curve(pt(9,-2),[20,cy(20)-28],[62,cy(62)-30],pt(96,-2));
    curve(pt(19,-3),[28,cy(28)-13],[47,cy(47)-16],pt(61,-3));
    spiral(37,cy(37)-18,7,1.25,true);
    spiral(73,cy(73)-15,5,1.05);
    upper_at(10){curve([0,0],[8,19],[21,19],[39,cy(49)-cy(10)]);spiral(22,13,5,1.1,true);}
}
module victorian_3(){ // Paired arches, restrained upper finial
    curve(pt(8,-2),[23,cy(23)-21],[34,cy(34)-20],pt(49,-2));
    curve(pt(49,-2),[65,cy(65)-21],[80,cy(80)-21],pt(98,-2));
    spiral(26,cy(26)-11,5.5,1.0);
    spiral(75,cy(75)-11,5.5,1.0,true);
    upper_at(11){curve([0,0],[7,12],[17,12],[29,cy(40)-cy(11)]);spiral(15,9,3.5,.9);}
}
// Showpiece: asymmetrical layered wrought iron inspired by elaborate
// nineteenth-century projecting sign brackets. All primary scrolls start
// from a structural attachment; nested curls branch from those scrolls.
// Upper crown is intentionally omitted for arched arms.
module victorian_4(){
    // Sweeping load-bearing outer brace, with multiple arm connections.
    curve(pt(6,-2), [18,cy(18)-34],
          [69,cy(69)-37],pt(100,-2),ornament_width*1.18);
    // Inner arch, creating the broad negative space characteristic of ironwork.
    curve(pt(18,-3),[30,cy(30)-16],
          [62,cy(62)-24],pt(88,-3));
    // Three secondary scroll stems: attached to the outer and inner brace.
    curve(pt(12,-3),[21,cy(21)-12],[24,cy(24)-20],[32,cy(32)-24]);
    curve(pt(49,-3),[48,cy(48)-14],[54,cy(54)-25],[64,cy(64)-29]);
    curve(pt(91,-3),[83,cy(83)-11],[78,cy(78)-22],[72,cy(72)-25]);
    // Paired opposed volutes. Their initial tips meet the braces above.
    // Use local curls with explicitly anchored tails (no free islands).
    curve([32,cy(32)-24],[23,cy(23)-29],[21,cy(21)-14],[31,cy(31)-13]);
    curve([31,cy(31)-13],[38,cy(38)-12],[39,cy(39)-21],[33,cy(33)-21]);
    curve([64,cy(64)-29],[77,cy(77)-31],[81,cy(81)-17],[69,cy(69)-15]);
    curve([69,cy(69)-15],[62,cy(62)-13],[61,cy(61)-21],[68,cy(68)-21]);
    // Smaller curl on the end extension, after the hanging point.
    curve(pt(100,-2),[104,cy(101)-12],[91,cy(91)-14],[91,cy(91)-7]);
    curve([91,cy(91)-7],[94,cy(94)-3],[99,cy(99)-8],[96,cy(96)-9]);
    // Lower ironwork rib, linking both major scroll families.
    curve([32,cy(32)-24],[44,cy(44)-32],[54,cy(54)-33],[64,cy(64)-29],ornament_width*.9);
    // Upper crown for straight bracket only.
    upper_at(8){
        curve([0,0],[7,20],[23,26],[48,0],ornament_width*1.05);
        curve([8,5],[15,18],[25,17],[31,10]);
        curve([31,10],[35,3],[26,1],[25,8]);
        curve([14,10],[10,18],[21,22],[22,14]);
    }
}
module mission_1(){
    stroke([pt(10,-2),[16,cy(16)-11],[30,cy(30)-11],[30,cy(30)-19],[66,cy(66)-19],[66,cy(66)-11],[89,cy(89)-11],pt(96,-2)],ornament_width);
    stroke([[30,cy(30)-11],[37,cy(37)-11],[37,cy(37)-15],[47,cy(47)-15],[47,cy(47)-11]],ornament_width);
    stroke([[66,cy(66)-11],[59,cy(59)-11],[59,cy(59)-15],[52,cy(52)-15],[52,cy(52)-12]],ornament_width);
    upper_at(12) stroke([[0,0],[5,7],[13,7],[13,12],[31,12],[31,6],[39,cy(51)-cy(12)]],ornament_width);
}
module mission_2(){
    stroke([pt(9,-2),[23,cy(23)-23],[75,cy(75)-23],pt(98,-2)],ornament_width);
    stroke([pt(20,-2),[31,cy(31)-12],[43,cy(43)-12],[43,cy(43)-18],[61,cy(61)-18],[61,cy(61)-12],[76,cy(76)-12],pt(87,-2)],ornament_width);
    upper_at(10) stroke([[0,0],[10,14],[18,14],[18,7],[29,7],[29,14],[40,14],[49,cy(59)-cy(10)]],ornament_width);
}
module mission_3(){ // Ornate Mission: stepped lower truss and nested square spirals
    // Main angular suspension brace, connected to the structural arm at both ends.
    stroke([pt(8,-2),[19,cy(19)-8],[19,cy(19)-22],
            [33,cy(33)-22],[33,cy(33)-28],
            [70,cy(70)-28],[70,cy(70)-22],
            [86,cy(86)-22],[86,cy(86)-9],pt(99,-2)],ornament_width);
    // Stepped inset lattice: three independent attachments into the arm.
    stroke([pt(25,-2),[25,cy(25)-11],[38,cy(38)-11],
            [38,cy(38)-19],[49,cy(49)-19],
            [49,cy(49)-11],pt(53,-2)],ornament_width);
    stroke([pt(58,-2),[58,cy(58)-11],[65,cy(65)-11],
            [65,cy(65)-19],[77,cy(77)-19],
            [77,cy(77)-11],pt(82,-2)],ornament_width);
    // Square volutes rising from the lower truss.
    stroke([[33,cy(33)-22],[41,cy(41)-22],[41,cy(41)-16],
            [35,cy(35)-16],[35,cy(35)-19]],ornament_width);
    stroke([[70,cy(70)-22],[62,cy(62)-22],[62,cy(62)-16],
            [68,cy(68)-16],[68,cy(68)-19]],ornament_width);
    // Crown exists only for straight arms, like the other five variants.
    upper_at(12) stroke([[0,0],[7,9],[15,9],[15,15],
                         [28,15],[28,9],[36,9],[43,0]],ornament_width);
}
// Art Deco 1 (revised): Chrysler-era radiating wings and nested spearpoint.
// More flowing than the original blocky stepped diamond, yet distinct from
// Art Deco 2's horizontal speed lines and fan.
module art_deco_1(){
    curve(pt(7,-2),[25,cy(25)-15],[38,cy(38)-33],[52,cy(52)-32],ornament_width*1.12);
    curve([52,cy(52)-32],[67,cy(67)-33],[82,cy(82)-15],pt(99,-2),ornament_width*1.12);
    curve(pt(15,-2),[30,cy(30)-11],[43,cy(43)-24],[52,cy(52)-25]);
    curve([52,cy(52)-25],[64,cy(64)-24],[77,cy(77)-11],pt(91,-2));
    curve(pt(25,-2),[38,cy(38)-10],[45,cy(45)-17],[52,cy(52)-18]);
    curve([52,cy(52)-18],[62,cy(62)-17],[69,cy(69)-10],pt(79,-2));
    // Pointed vertical spearhead, rooted in the outermost sweep.
    stroke([[52,cy(52)-32],[46,cy(46)-19],[52,cy(52)-7],
            [58,cy(58)-19],[52,cy(52)-32]],ornament_width*.9);
    upper_at(10){
        curve([0,0],[16,10],[19,22],[42,0]);
        curve([7,0],[17,7],[22,14],[35,0],ornament_width*.85);
        stroke([[21,4],[21,23]],ornament_width*.85);
    }
}
// Art Deco 2: aerodynamic parallel sweeps and a geometric sunburst.
// Ribs terminate at the arm, or intersect the main sweeping brace.
module art_deco_2(){
    curve(pt(6,-2),[25,cy(25)-34],[77,cy(77)-34],pt(100,-2),ornament_width*1.12);
    curve(pt(13,-2),[30,cy(30)-25],[74,cy(74)-25],pt(93,-2));
    curve(pt(21,-2),[36,cy(36)-16],[68,cy(68)-16],pt(85,-2),ornament_width*.85);
    // Sunburst rays fan from a shared point on the lower outer sweep.
    for(dx=[-2:1:2])
        stroke([[52,cy(52)-28],
                [52+dx*6,cy(52+dx*6)-11]],ornament_width*.82);
    // Horizontal speed lines are attached at both ends to inner sweeps.
    stroke([[34,cy(34)-15],[70,cy(70)-15]],ornament_width*.72);
    stroke([[40,cy(40)-19],[64,cy(64)-19]],ornament_width*.72);
    // A fan-shaped upper crown, omitted for arched and doubled arrangements.
    upper_at(12){
        curve([0,0],[14,21],[35,21],[53,0]);
        curve([9,0],[20,14],[31,14],[43,0],ornament_width*.85);
        for(x=[16,23,30,37])
            stroke([[26,3],[x,14]],ornament_width*.8);
    }
}
// A single, broad arched opening is the frame; its interior tracery
// carries the identity.  No extra concentric arches or upper crowns.
// Coordinates are transformed through ornament_point, so these also work
// with ornament_scale and doubled/rotated ornament placement.
// Arabic-only dome profile.  The lower ornament hangs below the arm,
// so the mosque-dome silhouette is inverted here (its tip points toward -Y).
// Each shoulder bulges outward before tapering to a distinct central tip.
// Follow cy(x) so the same geometry works in straight and arched modes.
// Construct the dome in coordinates relative to the arm, then bend every
// sampled point to cy(x). Bending only the Bezier control points leaves a
// straight-looking chord across the arched arm.
function arabic_follow(p) = [p[0],p[1]+cy(max(0,min(arm_reach,p[0])))];
function arabic_dome_left(t) = arabic_follow(bez([5,-2],
    [8,-30], [39,-30], [52,-39],t));
function arabic_dome_right(t) = arabic_follow(bez([52,-39],
    [65,-30], [96,-30], [100,-2],t));
function arabic_dome_boundary() = concat(
    [for(i=[0:48]) arabic_dome_left(i/48)],
    [for(i=[1:48]) arabic_dome_right(i/48)],
    [[100,cy(100)+2],[5,cy(5)+2]]);
module arabic_dome_interior(){
    polygon([for(p=arabic_dome_boundary()) ornament_point(p)]);
}
module arabic_dome_frame(){
    stroke([for(i=[0:48]) arabic_dome_left(i/48)],ornament_width*1.18);
    stroke([for(i=[0:48]) arabic_dome_right(i/48)],ornament_width*1.18);
}
// Original window geometry stays unchanged for Persian.
function window_left(t) = bez(pt(5,-2),[18,cy(18)-16],
                              [34,cy(34)-36],[52,cy(52)-39],t);
function window_right(t) = bez([52,cy(52)-39],[70,cy(70)-36],
                               [87,cy(87)-16],pt(100,-2),t);
function window_boundary() = concat(
    [for(i=[0:36]) window_left(i/36)],
    [for(i=[1:36]) window_right(i/36)],
    [[100,cy(100)+2],[5,cy(5)+2]]);
module window_interior(){
    polygon([for(p=window_boundary()) ornament_point(p)]);
}
module window_frame(){
    curve(pt(5,-2),[18,cy(18)-16],[34,cy(34)-36],
          [52,cy(52)-39],ornament_width*1.18);
    curve([52,cy(52)-39],[70,cy(70)-36],[87,cy(87)-16],
          pt(100,-2),ornament_width*1.18);
}
// Persian: one uninterrupted curved frame filled with a network of
// overlapping, curved almond-shaped petals (inspired by the mosque ceiling).
module persian_1(){
    window_frame();
    intersection(){
        window_interior();
        union(){
            // Interlaced repeating petal grid.  Wide crossing arcs make
            // continuous, connected metalwork rather than separate islands.
            for(x=[8:14:106]){
                for(y=[-38:11:0]){
                    curve([x-10,cy(x)+y],
                          [x-4,cy(x)+y-10],
                          [x+4,cy(x)+y-10],
                          [x+10,cy(x)+y],ornament_width*.82);
                    curve([x-10,cy(x)+y],
                          [x-4,cy(x)+y+10],
                          [x+4,cy(x)+y+10],
                          [x+10,cy(x)+y],ornament_width*.82);
                }
            }
            // Small longitudinal linking ribs keep petals connected.
            for(x=[17:14:101])
                stroke([[x,cy(x)+1],[x,cy(x)-43]],ornament_width*.70);
        }
    }
}

module bridge_solid_wall(y0,y1){
    polygon(concat(
        [for(i=[0:64]) let(x=arm_reach*i/64) ornament_point([x,cy(x)+y0])],
        [for(i=[64:-1:0]) let(x=arm_reach*i/64) ornament_point([x,cy(x)+y1])]));
}
// A true pointed arch, not a circular segment. Vertical jambs for the
// first third, then cubic shoulders which converge to an apex. The tangent
// at the apex corresponds to an included angle of bridge_crown_angle.
// y0 is the base of the opening; h is the opening height.
module bridge_arch_void(x0,x1,y0,h){
    xm=(x0+x1)/2;
    half=(x1-x0)/2;
    jamb=h*bridge_jamb_fraction;
    rise=h-jamb;
    // Apex tangent: rise per horizontal unit = tan((180-angle)/2).
    tangent=tan((180-bridge_crown_angle)/2);
    control_dx=min(half*.65,rise/(3*max(.05,tangent)));
    // Right shoulder from jamb to apex, mirrored on the left.
    r0=[x1,cy(x1)+y0+jamb];
    r1=[x1,cy(x1)+y0+jamb+rise*.58];
    r2=[xm+control_dx,cy(xm+control_dx)+y0+h-control_dx*tangent];
    apex=[xm,cy(xm)+y0+h];
    l2=[xm-control_dx,cy(xm-control_dx)+y0+h-control_dx*tangent];
    l1=[x0,cy(x0)+y0+jamb+rise*.58];
    l0=[x0,cy(x0)+y0+jamb];
    polygon(concat(
        [ornament_point([x0,cy(x0)+y0-2]),
         ornament_point([x1,cy(x1)+y0-2]),
         ornament_point(r0)],
        [for(i=[1:24]) ornament_point(bez(r0,r1,r2,apex,i/24))],
        [for(i=[1:24]) ornament_point(bez(apex,l2,l1,l0,i/24))]));
}
module persian_2(){
    base=arm_width/2-.35;
    deck=base+bridge_height;
    roof=deck+bridge_upper_height;
    unit=(arm_reach-2*bridge_end_wall)/bridge_upper_bays;
    difference(){
        union(){
            bridge_solid_wall(base,deck);
            bridge_solid_wall(deck,roof);
        }
        // First lower arch starts just inside the small solid end wall.
        for(k=[0:bridge_bays-1])
            let(x0=bridge_end_wall+k*3*unit,x1=x0+2*unit)
                bridge_arch_void(x0,x1,base,bridge_height-bridge_deck_width);
        // Eight upper arches, each starting at the unit boundary. To keep
        // piers narrow, a small solid strip separates adjacent openings;
        // the outermost arches stop at the small end walls.
        for(k=[0:bridge_upper_bays-1])
            let(x0=bridge_end_wall+k*unit+(k==0?0:unit*bridge_upper_pier_fraction/2),
                x1=bridge_end_wall+(k+1)*unit-(k==bridge_upper_bays-1?0:unit*bridge_upper_pier_fraction/2))
                bridge_arch_void(x0,x1,deck,bridge_upper_height-bridge_roof_width);
    }
}
// Arabic: one Cairo-style pointed window, with a regular repeating
// four-lobed circle-and-diamond tracery based on the supplied sketch.
module arabic_1(){
    arabic_dome_frame();
    intersection(){
        arabic_dome_interior();
        union(){
            for(x=[12:12:108], y=[-40:12:5]){
                // Four circular lobes connected at a small central diamond.
                for(dx=[-3.5,3.5],dy=[-3.5,3.5])
                    stroke([for(i=[0:24])
                        [x+dx+4.8*cos(i*15),
                         cy(x)+y+dy+4.8*sin(i*15)]],
                         ornament_width*.67);
                stroke([[x-5,cy(x)+y],[x,cy(x)+y+5],
                        [x+5,cy(x)+y],[x,cy(x)+y-5],
                        [x-5,cy(x)+y]],ornament_width*.64);
            }
        }
    }
}
// Japanese 1: seigaiha waves (original V8.13 design).
module japanese_1(){
    curve(pt(5,-2),[22,cy(22)-33],[83,cy(83)-33],pt(100,-2),ornament_width*1.1);
    curve(pt(13,-2),[29,cy(29)-24],[76,cy(76)-24],pt(92,-2));
    curve(pt(23,-2),[35,cy(35)-15],[69,cy(69)-15],pt(82,-2));
    for(x=[28,44,60,76])
        curve([x-7,cy(x-7)-21],[x-4,cy(x-4)-29],
              [x+4,cy(x+4)-29],[x+7,cy(x+7)-21],ornament_width*.8);
    upper_at(13){
        curve([0,0],[12,18],[33,18],[47,0]);
        curve([8,0],[16,10],[29,10],[39,0],ornament_width*.85);
        stroke([[23,2],[23,14]],ornament_width*.8);
    }
}
// Japanese 2: shoji/kumiko-inspired rectangular lattice from the provided
// lantern. Minimal right angles and overlapping horizontal/vertical rails.
// All uprights tie into the continuous perimeter beam.
module japanese_2(){
    // Every horizontal rail follows the same arch as the structural arm.
    // Uprights intersect all four rails; short crossbars meet adjacent uprights.
    // Overlaps are intentional so these are printable connected solids.
    for (rail=[[-2,8,97,1.10],[-10,14,91,.92],
               [-20,20,85,.92],[-30,26,79,1.05]])
        stroke([for(i=[0:path_steps])
            let(x=rail[1]+(rail[2]-rail[1])*i/path_steps)
            [x,cy(x)+rail[0]]],ornament_width*rail[3]);
    for(x=[14,32,52,72,91])
        stroke([[x,cy(x)+0.5],[x,cy(x)-31]],ornament_width*.94);
    // Each crossbar connects two neighboring uprights, not free-floating ends.
    for(pair=[[14,32],[32,52],[52,72],[72,91]])
        stroke([for(i=[0:path_steps])
            let(x=pair[0]+(pair[1]-pair[0])*i/path_steps)
            [x,cy(x)-15]],ornament_width*.8);
    upper_at(12){
        stroke([[0,0],[0,18],[50,18],[50,0]],ornament_width);
        stroke([[0,9],[50,9]],ornament_width*.9);
        for(x=[12,26,39])
            stroke([[x,0],[x,18]],ornament_width*.85);
    }
}
// Decorative end ornaments.  Each is joined to the solid arm by a stem.
// All are planar profiles so either clamshell half prints flat.
module finial_shape(){
    if(finial_style=="star") {
        polygon([for(i=[0:9]) let(a=90+i*36,r=i%2==0 ? finial_size/2 : finial_size/4.2)
            [r*cos(a),r*sin(a)]]);
    } else if(finial_style=="spear") {
        polygon([[0,finial_size*.65],[finial_size*.24,0],
                 [finial_size*.13,0],[finial_size*.13,-finial_size*.5],
                 [-finial_size*.13,-finial_size*.5],[-finial_size*.13,0],
                 [-finial_size*.24,0]]);
    } else if(finial_style=="fleur") {
        union(){
            polygon([[0,finial_size*.55],[-finial_size*.19,finial_size*.08],
                     [0,-finial_size*.16],[finial_size*.19,finial_size*.08]]);
            translate([-finial_size*.20,-finial_size*.10]) circle(d=finial_size*.35);
            translate([finial_size*.20,-finial_size*.10]) circle(d=finial_size*.35);
            translate([-finial_size*.29,-finial_size*.31]) square([finial_size*.58,finial_size*.13]);
        }
    } else if(finial_style=="new_orleans") {
        // Native polygon converted from Fleur-de-lis-fill.svg.
        scale([finial_size,finial_size]) polygon(points=[
    [0.358361,0.084564], [0.319581,0.088389], [0.294570,0.087472], [0.257468,0.081432],
    [0.233267,0.074328], [0.209699,0.064789], [0.186941,0.052836], [0.165169,0.038492],
    [0.144561,0.021779], [0.125294,0.002721], [0.107543,-0.018662], [0.091487,-0.042346],
    [0.077301,-0.068310], [0.065163,-0.096530], [0.055248,-0.126984], [0.047735,-0.159651],
    [0.042631,-0.196588], [0.034775,-0.196588], [0.042847,-0.140275], [0.058442,-0.079863],
    [0.071288,-0.043759], [0.085248,-0.010865], [0.133147,0.082254], [0.139094,0.096339],
    [0.147593,0.130923], [0.148648,0.163881], [0.146566,0.182495], [0.141550,0.205549],
    [0.127801,0.243853], [0.029240,0.437278], [-0.000198,0.500000], [-0.029518,0.437278],
    [-0.127584,0.243853], [-0.141335,0.205549], [-0.146351,0.182495], [-0.148433,0.163881],
    [-0.147378,0.130923], [-0.138879,0.096339], [-0.132931,0.082254], [-0.085045,-0.010862],
    [-0.070988,-0.043846], [-0.057996,-0.080024], [-0.042086,-0.140441], [-0.033662,-0.196588],
    [-0.042631,-0.196588], [-0.051181,-0.143042], [-0.059917,-0.111478], [-0.070966,-0.082138],
    [-0.091488,-0.042345], [-0.116220,-0.007680], [-0.144563,0.021780], [-0.165171,0.038493],
    [-0.186942,0.052837], [-0.221394,0.069862], [-0.245300,0.078187], [-0.269752,0.084064],
    [-0.294571,0.087473], [-0.319581,0.088389], [-0.358361,0.084565], [-0.371668,0.081130],
    [-0.396760,0.070931], [-0.408457,0.064312], [-0.429930,0.048399], [-0.439618,0.039250],
    [-0.456678,0.018930], [-0.470352,-0.003600], [-0.480290,-0.027760], [-0.486136,-0.052968],
    [-0.487414,-0.065784], [-0.486461,-0.091474], [-0.484141,-0.104203], [-0.475593,-0.129066],
    [-0.469277,-0.141055], [-0.452340,-0.163784], [-0.441631,-0.174379], [-0.415509,-0.193665],
    [-0.400009,-0.202212], [-0.363908,-0.216747], [-0.343219,-0.222591], [-0.349125,-0.208995],
    [-0.353840,-0.186968], [-0.353667,-0.164083], [-0.350884,-0.148963], [-0.342778,-0.127408],
    [-0.334794,-0.114324], [-0.319020,-0.097547], [-0.306014,-0.088799], [-0.291049,-0.082428],
    [-0.274153,-0.078803], [-0.255354,-0.078291], [-0.234681,-0.081261], [-0.212163,-0.088080],
    [-0.187828,-0.099115], [-0.172046,-0.108365], [-0.154152,-0.121511], [-0.138393,-0.136144],
    [-0.122448,-0.155251], [-0.109911,-0.175568], [-0.100962,-0.196588], [-0.129374,-0.196910],
    [-0.146551,-0.202133], [-0.154370,-0.207798], [-0.159684,-0.214901], [-0.161971,-0.223061],
    [-0.161239,-0.230122], [-0.154370,-0.241196], [-0.140205,-0.249654], [-0.127446,-0.252262],
    [-0.096064,-0.252406], [-0.100809,-0.269019], [-0.108816,-0.284455], [-0.116941,-0.294161],
    [-0.125148,-0.300251], [-0.144357,-0.307413], [-0.164934,-0.307844], [-0.184049,-0.301495],
    [-0.195723,-0.292255], [-0.201575,-0.283951], [-0.205469,-0.273925], [-0.207051,-0.262170],
    [-0.205969,-0.248681], [-0.201868,-0.233451], [-0.189282,-0.207329], [-0.207323,-0.206074],
    [-0.231190,-0.208467], [-0.251303,-0.215322], [-0.267749,-0.225887], [-0.280620,-0.239410],
    [-0.290005,-0.255137], [-0.295993,-0.272318], [-0.298674,-0.290198], [-0.297258,-0.313827],
    [-0.292570,-0.330416], [-0.284455,-0.346516], [-0.271086,-0.362781], [-0.253313,-0.376185],
    [-0.232101,-0.386398], [-0.208411,-0.393086], [-0.183208,-0.395919], [-0.157453,-0.394564],
    [-0.132110,-0.388688], [-0.115919,-0.382095], [-0.100624,-0.373248], [-0.086510,-0.362047],
    [-0.073863,-0.348394], [-0.061798,-0.330075], [-0.052039,-0.307266], [-0.045580,-0.282024],
    [-0.041848,-0.252406], [-0.031045,-0.252406], [-0.032191,-0.286428], [-0.035491,-0.321982],
    [-0.046656,-0.331668], [-0.054477,-0.343285], [-0.070494,-0.384322], [-0.079738,-0.401644],
    [-0.090706,-0.414533], [-0.101845,-0.423279], [-0.081881,-0.422684], [-0.064831,-0.419874],
    [-0.051667,-0.414982], [-0.043360,-0.408141], [-0.041529,-0.421943], [-0.035302,-0.438104],
    [0.001051,-0.500000], [0.036986,-0.432916], [0.041784,-0.420078], [0.043568,-0.408141],
    [0.051873,-0.414982], [0.065036,-0.419874], [0.082087,-0.422684], [0.102052,-0.423279],
    [0.091920,-0.415670], [0.082136,-0.404098], [0.074020,-0.387901], [0.058350,-0.345644],
    [0.049662,-0.331896], [0.037023,-0.318985], [0.032581,-0.252406], [0.041840,-0.252406],
    [0.045093,-0.279397], [0.050488,-0.302386], [0.058494,-0.323535], [0.068171,-0.340617],
    [0.079978,-0.355533], [0.093393,-0.367947], [0.108133,-0.377959], [0.132102,-0.388687],
    [0.157445,-0.394562], [0.183200,-0.395918], [0.208403,-0.393086], [0.232093,-0.386397],
    [0.253305,-0.376185], [0.271077,-0.362780], [0.284447,-0.346516], [0.292562,-0.330416],
    [0.297251,-0.313828], [0.298667,-0.290199], [0.295987,-0.272319], [0.289999,-0.255138],
    [0.280614,-0.239411], [0.267743,-0.225888], [0.251296,-0.215323], [0.238300,-0.210294],
    [0.215694,-0.206330], [0.189274,-0.207329], [0.201861,-0.233451], [0.205962,-0.248681],
    [0.207045,-0.262170], [0.205462,-0.273925], [0.201568,-0.283951], [0.195716,-0.292255],
    [0.184042,-0.301495], [0.164927,-0.307844], [0.149476,-0.308154], [0.139308,-0.306252],
    [0.120883,-0.297415], [0.113333,-0.290492], [0.107548,-0.282476], [0.100387,-0.267944],
    [0.096059,-0.252406], [0.127596,-0.252370], [0.140605,-0.250213], [0.155332,-0.242250],
    [0.162914,-0.231472], [0.164077,-0.223061], [0.161790,-0.214900], [0.156476,-0.207797],
    [0.148657,-0.202132], [0.131479,-0.196910], [0.100954,-0.196588], [0.111749,-0.172119],
    [0.124867,-0.151969], [0.141362,-0.133112], [0.161052,-0.116058], [0.179770,-0.103589],
    [0.200213,-0.093047], [0.234673,-0.081261], [0.255346,-0.078291], [0.274144,-0.078803],
    [0.291041,-0.082428], [0.306006,-0.088799], [0.319012,-0.097547], [0.334786,-0.114324],
    [0.342769,-0.127408], [0.350876,-0.148963], [0.353659,-0.164083], [0.353832,-0.186968],
    [0.349117,-0.208995], [0.343211,-0.222591], [0.382817,-0.209930], [0.415505,-0.193666],
    [0.441628,-0.174380], [0.452338,-0.163786], [0.469276,-0.141057], [0.480532,-0.116760],
    [0.484140,-0.104205], [0.487537,-0.078645], [0.487414,-0.065786], [0.483746,-0.040272],
    [0.480290,-0.027762], [0.470353,-0.003602], [0.456678,0.018928], [0.448550,0.029401],
    [0.429931,0.048398], [0.419529,0.056776], [0.396761,0.070930], [0.384483,0.076561]
]);
    } else if(finial_style=="acorn") {
        // Classical acorn with a domed cap, short stem and rounded nut.
        union(){
            translate([0,finial_size*.10]) scale([.37,.52]) circle(d=finial_size);
            translate([0,-finial_size*.22]) scale([.46,.19]) circle(d=finial_size);
            translate([0,-finial_size*.42]) square([finial_size*.22,finial_size*.25],center=true);
        }
    } else if(finial_style=="crescent_star") {
        // The two LEFT outer star tips deliberately penetrate the crescent
        // by several millimeters, forming two strong integral joints.
        // No additional struts are required.
        union(){
            difference(){
                circle(r=finial_size*.49, $fn=96);
                translate([finial_size*.24,finial_size*.19])
                    circle(r=finial_size*.405,$fn=96);
            }
            translate([finial_size*.105,finial_size*.10])
                polygon([for(i=[0:9])
                    let(a=90+i*36,
                        r=i%2==0 ? finial_size*.35 : finial_size*.150)
                    [r*cos(a),r*sin(a)]]);
        }
    } else if(finial_style=="diamond") {
        polygon([[0,finial_size*.58],[finial_size*.36,0],
                 [0,-finial_size*.58],[-finial_size*.36,0]]);
    }
}
module finial_at(x,y,angle=0,flip=false){
    translate([x,y]) rotate(angle) scale([flip ? -1 : 1,1]) union(){
        // overlap anchor, preventing disconnected finials
        if(finial_style!="crescent_star")
            translate([0,-finial_size*.38]) square([ornament_width*1.4,finial_size*.8],center=true);
        finial_shape();
    }
}
// Front-facing owl silhouette. No feather details; the two pointed ear tufts,
// round head, broad shoulders and narrow body establish the owl shape.
// The eye circles are shallow openings cut through the entire silhouette,
// sufficiently large to survive a 0.6 mm nozzle with appropriate slicing.
module bat_profile(){
    // Broad scalloped wings, pointed ears, compact body and tail.
    difference(){
        union(){
            polygon([[-11,5],[-7,8],[-3.5,5],[0,6],[3.5,5],[7,8],[11,5],
                     [9,0],[6.5,2],[4,-1],[2.5,1],[0,-2],[-2.5,1],[-4,-1],[-6.5,2],[-9,0]]);
            polygon([[-2,5],[-2.5,10],[-.8,8],[0,8.5],[.8,8],[2.5,10],[2,5]]);
        }
        translate([-1,6]) circle(d=0.9,$fn=16);
        translate([ 1,6]) circle(d=0.9,$fn=16);
    }
}
module bird_profile(){ if(perched_bird=="bat") bat_profile(); else owl_profile(); }
module owl_profile(){
    // Slimmer owl while keeping its upright silhouette.
    scale([0.80,1]) difference(){
        union(){
            // Feet and legs reach down to y=-2.2 to overlap the finial stem.
            polygon([[-3.1,-.6],[-3.3,-2.5],[-1.1,-2.5],[-.7,-.8]]);
            polygon([[3.1,-.6],[3.3,-2.5],[1.1,-2.5],[.7,-.8]]);
            // Tapered, folded-wing body
            polygon([[-4.6,5.0],[-4.1,1.8],[-3.2,-.5],[-2,-1.3],
                     [2,-1.3],[3.2,-.5],[4.1,1.8],[4.6,5.0]]);
            // Head with ear tufts
            polygon([[-4.3,6.6],[-5.4,12.2],[-2.8,10.7],[0,11.2],
                     [2.8,10.7],[5.4,12.2],[4.3,6.6],[3.7,4.5],
                     [0,3.9],[-3.7,4.5]]);
            // Small pointed beak (solid silhouette)
            polygon([[-.85,5.9],[.85,5.9],[0,4.4]]);
        }
        // Two generous circular eye openings; optional for sturdier 0.6 mm prints
        if(owl_eye_cutouts) {
            translate([-2.15,7.7]) circle(d=owl_eye_d);
            translate([ 2.15,7.7]) circle(d=owl_eye_d);
        }
    }
}
// Tip layout is cumulative, proceeding outward from arm_reach:
// bird: padding + bird width + padding; finial: padding + finial.
// The finial is terminal; disabled accessories reserve no space.
function tip_bird_enabled() = $enable_bird && perched_bird!="none";
function tip_finial_enabled() = $enable_finial && finial_style!="none";
function owl_tip_width() = (perched_bird=="bat" ? 22 : 10.8 * 0.80) * bird_scale; // unrotated owl profile X extent
function tip_bird_end() = arm_reach + ((has_accessory("bird") && perched_bird!="none" && finial_at_tip) ? 2*bird_padding + owl_tip_width() : 0);

module owl_on_tip(){
    if(tip_bird_enabled() && finial_at_tip) {
        bird_center_x=arm_reach+bird_padding+owl_tip_width()/2;
        // Feet overlap the narrow perch.  Bird stays upright even on arched arms.
        translate([bird_center_x,cy(arm_reach)+ornament_width*.55+2.0])
            rotate(bird_rotation) scale(bird_scale) bird_profile();
    }
}
module finials(){
    crescent=finial_style=="crescent_star";
    rim=finial_size*.49;
    if(finial_at_tip && (tip_finial_enabled() || tip_bird_enabled())) {
        if(has_accessory("bird") && perched_bird!="none") {
            // Continuous perch from the arm through the bird and its trailing padding.
            stroke([[arm_reach-0.5,cy(arm_reach)],
                    [tip_bird_end(),cy(arm_reach)]],ornament_width*1.5);
        }
        if(tip_finial_enabled()) {
            // With a bird, its trailing padding is also the finial's preceding
            // padding. Do not add finial_stem_length a second time.
            finial_base=tip_bird_end() - ((has_accessory("bird") && perched_bird!="none") ? finial_stem_length : 0);
            finial_end=finial_base+finial_stem_length;
            // The finial is terminal; no additional space follows it.
            stroke([[finial_base-0.5,cy(arm_reach)],
                    [finial_end+0.5,cy(arm_reach)]],ornament_width*1.5);
            finial_at(finial_end+(crescent?rim:finial_size*.30),
                      cy(arm_reach),-90,finial_tip_flip);
        }
    }
    owl_on_tip();
    if(tip_finial_enabled() && finial_at_top){
        stem_end=cy(3)+arm_width/2+finial_stem_length+1;
        stroke([[3,cy(3)+arm_width/2-0.5],[3,stem_end]],ornament_width*1.5);
        finial_at(3,stem_end+(crescent?rim:finial_size*.30),0,finial_top_flip);
    }
    if(tip_finial_enabled() && finial_at_bottom){
        stem_end=cy(3)-arm_width/2-finial_stem_length-1;
        stroke([[3,cy(3)-arm_width/2+0.5],[3,stem_end]],ornament_width*1.5);
        finial_at(3,stem_end-(crescent?rim:finial_size*.30),180,finial_bottom_flip);
    }
}

module svg_flat_shape(){
    offset(delta=svg_contour_adjust + (ornament_width-1)*0.4 + 0.1/ornament_scale)
        import(svg_filename, center=false);
}
module svg_ornament(){
    // Positive SVG Y is treated as distance from its bottom attachment edge.
    // Above is upright; below is inverted, while BOTH attach by their bottom.
    up = ornament_position=="above";
    direction = up ? 1 : -1;
    xs = arm_reach/svg_width;
    ys = svg_depth_factor*ornament_scale;
    module placed(){
        translate([svg_x_offset,
                   (up ? arm_width/2 : -arm_width/2)
                   - direction*svg_attachment_overlap + direction*svg_y_offset])
            scale([xs, direction*ys])
                translate([svg_flip_horizontal ? svg_width : 0,
                           svg_flip_vertical ? svg_height-svg_bottom_margin : -svg_bottom_margin])
                    scale([svg_flip_horizontal ? -1 : 1, svg_flip_vertical ? -1 : 1])
                        svg_flat_shape();
    }
    if(arm_style=="straight") placed();
    else for(i=[0:svg_curve_slices-1]) {
        x0=arm_reach*i/svg_curve_slices;
        x1=arm_reach*(i+1)/svg_curve_slices;
        translate([0,cy((x0+x1)/2)])
            intersection(){
                placed();
                translate([x0,-500]) square([x1-x0,1000]);
            }
    }
}

module selected_ornament(){
    if(ornament_style=="svg") svg_ornament();
    else if(ornament_style=="victorian_1") victorian_1();
    else if(ornament_style=="victorian_2") victorian_2();
    else if(ornament_style=="victorian_3") victorian_3();
    else if(ornament_style=="victorian_4") victorian_4();
    else if(ornament_style=="mission_1") mission_1();
    else if(ornament_style=="mission_2") mission_2();
    else if(ornament_style=="mission_3") mission_3();
    else if(ornament_style=="art_deco_1") art_deco_1();
    else if(ornament_style=="art_deco_2") art_deco_2();
    else if(ornament_style=="persian_1") persian_1();
    else if(ornament_style=="persian_2") persian_2();
    else if(ornament_style=="arabic_1") arabic_1();
    else if(ornament_style=="japanese_1") japanese_1();
    else if(ornament_style=="japanese_2") japanese_2();
}
module structural_outline(){union(){
    strip(arm_width);
    // undecorated setback from electronics enclosure to decorative arm
    translate([-plain_length,-arm_width/2]) square([plain_length+1,arm_width]);
    // Original curved hull, shifted left so its rightmost point is at
    // x=-plain_length when shoulder_offset_x=0. Positive moves it right.
    // Circle radii are included in the position calculation.
    shoulder_end_x = -plain_length + shoulder_offset_x;
    narrow_center_x = shoulder_end_x - arm_width/2;
    wide_center_x = narrow_center_x - 3.7; // original center spacing: 3 - (-0.7)
    // Keep the mounting projection's left endpoint fixed.
    translate([-plain_length-mounting_tongue_length,-mounting_tongue_width/2])
        square([max(0.01,wide_center_x+plain_length+mounting_tongue_length),mounting_tongue_width]);
    hull(){
        translate([wide_center_x,0]) circle(d=mounting_tongue_width);
        translate([narrow_center_x,0]) circle(d=arm_width);
    }
    // Carry the full-width 8 mm spine beneath the narrow end of the hull.
    // This prevents a notch where the taper meets the arm.
    translate([narrow_center_x,-arm_width/2])
        square([max(0.01,1-narrow_center_x),arm_width]);
}}
module original_ornament_geometry(){union(){
    if($omit_motif != true && has_accessory("ornament") && ornament_style!="none") {
        if(double_ornament) {
            // Each motif is stretched across half the reach plus half the overlap.
            // Their centers overlap at the midpoint, preserving total arm reach.
            for(part=[0:1])
                let($ornament_warp=true,$ornament_local=false,$double_part=part,
                    $arabic_flip=(ornament_style=="arabic_1" && ornament_position=="above"))
                    selected_ornament();
        } else {
            let($ornament_warp=true,$ornament_local=false,$double_part=-1,
                    $arabic_flip=(ornament_style=="arabic_1" && ornament_position=="above"))
                selected_ornament();
        }
    }
    if($omit_finials != true && (has_accessory("finial") || has_accessory("bird")))
        let($enable_finial=($enable_finial==undef ? has_accessory("finial") : $enable_finial),
            $enable_bird=($enable_bird==undef ? has_accessory("bird") : $enable_bird)) finials();
}}
// Reflect decorative material only. The structural spine, wiring and mounts stay fixed.
// For arched arms, reflect in narrow X slices about the local curved centerline.
// Arabic geometry is reflected at its actual sampled points, not by
// repeatedly clipping and mirroring the entire ornament in 64 slices.
// Other built-in ornaments retain their legacy positioning for now.
module ornament_geometry(){
    if(ornament_style=="svg" || ornament_style=="arabic_1") original_ornament_geometry();
    else if(ornament_position=="auto" || ornament_position=="below")
        original_ornament_geometry();
    else ornament_directional_geometry();
}
module ornament_directional_geometry(){
    if(arm_style=="straight") mirror([0,1,0]) original_ornament_geometry();
    else for(i=[0:path_steps-1]) {
        x0=-1+(arm_reach+finial_size+finial_stem_length+10)*i/path_steps;
        x1=-1+(arm_reach+finial_size+finial_stem_length+10)*(i+1)/path_steps;
        xm=(x0+x1)/2;
        translate([0,2*cy(max(0,min(arm_reach,xm))),0]) mirror([0,1,0])
            intersection(){ original_ornament_geometry();
                translate([x0,-200]) square([x1-x0,400]); }
    }
}

// Centered wire trough follows the structural arm in both straight and arched modes.
// The mounting section remains straight; the final short transition leads into
// the vertically seated connector. Ornament geometry is not hollowed.
// Sign suspension exists ONLY on the lower/ornament arm half.
// These 2D tabs are extruded independently to the requested rear-side thickness.
module sign_tabs_2d(){
    if((hanging_style()=="sign" || hanging_style()=="both") && sign_hook_type=="hooks")
        for(x=resolved_sign_hooks()) {
            y=cy(x)-arm_width/2;
            hull(){ translate([x,y+0.5]) circle(d=sign_hook_outer_d);
                    translate([x,y-sign_hook_drop]) circle(d=sign_hook_outer_d); }
        }
}
module sign_tab_holes_2d(){
    if((hanging_style()=="sign" || hanging_style()=="both") && sign_hook_type=="hooks")
        for(x=resolved_sign_hooks())
            translate([x,cy(x)-arm_width/2-(sign_hook_type=="hooks" ? sign_hook_drop : 0)])
                circle(d=sign_hook_hole_d);
}
module sign_lower_half_hooks(){
    if((hanging_style()=="sign" || hanging_style()=="both") && sign_hook_type=="hooks")
        linear_extrude(height=min(sign_hook_thickness,
            nested_body_thickness))
            sign_tabs_2d();
}
module sign_lower_half_wire_holes(depth){
    if(hanging_style()=="sign" || hanging_style()=="both")
        translate([0,0,-0.01]) linear_extrude(height=depth+0.02) sign_tab_holes_2d();
}
// In wire-suspension mode the exit runs DOWN through the arm's lower edge
// (Y direction), not through its front/back faces (Z direction).
// Its center is on the wire trough's mating surface, providing a short
// 90-degree turn from the longitudinal channel to the vertical hanging wire.
module sign_wire_exit_bores(z_center){
    if(use_wiring() && has_lighting("sign") && sign_hook_type=="holes")
        for(x=resolved_sign_hooks())
            translate([x,cy(x)-arm_width/4,z_center])
                rotate([90,0,0]) cylinder(d=sign_exit_channel_d,h=arm_width+1,center=true,$fn=24);
}
// Reflector supports pass through the full arm height, behind the wiring trough.
function arm_trough_depth() = has_lighting("billboard") ? billboard_trough_depth : 2*channel_depth;
module billboard_entry_bores() {
    if(use_wiring() && has_lighting("billboard")) {
        if(billboard_entry_back_wall+max(billboard_upper_bore_d,billboard_lower_bore_d) > nested_body_thickness-arm_trough_depth()+0.000001)
            echo("WARNING: Reflector bore extends into the wire trough. Verify wire clearance and retention.");
        for(side=[-1,1]) {
            x=billboard_entry_x(side);
            // Upper exit and lower entry bores meet inside solder well; rear edges remain fixed.
            translate([x,cy(x)+ (arm_width+2)/4,billboard_entry_back_wall+billboard_upper_bore_d/2])
                rotate([90,0,0])
                    cylinder(d=billboard_upper_bore_d,h=(arm_width+2)/2,center=true,$fn=36);
            translate([x,cy(x)- (arm_width+2)/4,billboard_entry_back_wall+billboard_lower_bore_d/2])
                rotate([90,0,0])
                    cylinder(d=billboard_lower_bore_d,h=(arm_width+2)/2,center=true,$fn=36);
        }
    }
}
// Open the trough floor locally to expose the straight support for soldering.
// Retain the rear skin and the through-bore above and below the window.
module billboard_solder_windows(){
    if(use_wiring() && has_lighting("billboard"))
        for(side=[-1,1]) {
            x=billboard_entry_x(side);
            translate([x,cy(x),billboard_entry_back_wall+billboard_solder_window_d/2])
                rotate([90,0,0])
                    cylinder(d=billboard_solder_window_d,h=channel_width,center=true,$fn=64);
        }
}
module arm_structure_2d(){union(){
    if(mounting_style=="friction" && standalone_friction_position=="between_books")
        intersection(){
            structural_outline();
            translate([0,-10000]) square([10000,20000]);
        }
    else structural_outline();
}}
// The blade is now a separate print, not fused into the arm.
// Its transverse V tongue slides vertically into a capped V socket.

// Local mount geometry: X along blade width, Y down the blade, Z through thickness.
// The tongue's cross-section is a triangle in YZ, extruded along X.
module friction_tongue_local() {
    // V profile across X/Z, slides vertically along Y.
    rotate([-90,0,0])
      linear_extrude(height=friction_slide_height)
        polygon([[-friction_rail_width/2,-0.3],
                 [0,friction_v_depth],
                 [friction_rail_width/2,-0.3]]);
}
// Integral blade: the between-books variant replaces the thick negative-X tongue.
module standalone_friction_blade(){
    assert(standalone_friction_position=="between_books" || standalone_friction_position=="above_books");
    assert(standalone_friction_length>0 && standalone_friction_width>0 && standalone_friction_thickness>0);
    if(standalone_friction_position=="between_books")
        translate([-standalone_friction_length,-standalone_friction_width+min(arm_width/2,standalone_friction_width/2),0])
            cube([standalone_friction_length+0.5,standalone_friction_width,standalone_friction_thickness]);
    else
        translate([-plain_length-mounting_tongue_length,-standalone_friction_length,0])
            cube([standalone_friction_width,standalone_friction_length+0.5,standalone_friction_thickness]);
}
// All three decorations are separate thicknesses, starting at Z=0.
// Keep the overlap with the arm: subtracting the arm silhouette here
// severs the thin SVG attachments and finial stems.
module decorative_extrusions(){
    if(has_accessory("ornament") && ornament_style!="none" && !$assembly_billboard_active)
        linear_extrude(ornament_thickness)
            let($omit_finials=true) ornament_geometry();
    if(finial_mount=="solid" && has_accessory("finial") && finial_style!="none")
        linear_extrude(finial_thickness)
            let($omit_motif=true,$enable_finial=true,$enable_bird=false)
                ornament_geometry();
    if(finial_mount=="solid" && has_accessory("bird") && perched_bird!="none")
        linear_extrude(bird_thickness)
            let($omit_motif=true,$enable_finial=false,$enable_bird=true)
                ornament_geometry();
}
// Brackets use the original billboard prototype geometry, reoriented so
// local +Z (height) becomes global +Y (above the arm).
module billboard_brackets_on_real_arm(){
    if(has_accessory("billboard") && (!$assembly_mode || $assembly_billboard_active))
        translate([billboard_center_x(),arm_width/2-0.05,billboard_slot_center_z()])
            rotate([-90,0,0])
                translate([0,0,-bb_bracket_arm_overlap])
                    for(side=[-1,1]) bb_one_bracket(side);
}
module solid_arm(){
    difference(){
        union(){
            linear_extrude(nested_body_thickness) union(){arm_structure_2d();}
            translate([0,0,0]) linear_extrude(mount_square_size) union(){side_tongues_2d(); tip_tongue_2d();}
            sign_lower_half_hooks();
            decorative_extrusions();
            billboard_brackets_on_real_arm();
            standalone_friction_blade();

        }
        // Friction mounting is unwired; retain mechanical holes only for hanging tabs.
        if(sign_hook_type=="hooks")
            sign_lower_half_wire_holes(max(nested_body_thickness,ornament_thickness,finial_thickness,bird_thickness,standalone_friction_thickness)+.1);

        if(hanging_style()=="lantern" || hanging_style()=="both")
            translate([hang_position,cy(hang_position),-.01]) cylinder(d=lamp_hole_d,h=max(nested_body_thickness,ornament_thickness,finial_thickness,bird_thickness)+.02);
    }
}
module sign_profile_2d(){
    if(sign_style=="rectangle") square([sign_width,sign_height],center=true);
    else if(sign_style=="ellipse") scale([sign_width/2,sign_height/2]) circle(r=1,$fn=160);
    else if(sign_style=="shield") polygon([[-sign_width/2,sign_height/2],[sign_width/2,sign_height/2],
        [sign_width/2,-sign_height*.20],[0,-sign_height/2],[-sign_width/2,-sign_height*.20]]);
    else if(sign_style=="rounded_shield") {
        // Normalized right half: curved shoulder, straight side, curved lower edge.
        // Mirror the sampled profile to preserve exact bilateral symmetry.
        half_profile=concat(
            [for(i=[0:32]) let(t=i/32) [0.5*t, 0.5-0.10*(2*t-t*t)]],
            [[0.5,-0.02]],
            [for(i=[1:48]) let(t=i/48, u=1-t)
                [0.5*u*u*u+3*0.5*u*u*t+3*0.27*u*t*t,
                 -0.02*u*u*u-3*0.24*u*u*t-3*0.40*u*t*t-0.5*t*t*t]]
        );
        polygon(concat(
            [for(p=half_profile) [p[0]*sign_width,p[1]*sign_height]],
            [for(i=[len(half_profile)-2:-1:1]) [-half_profile[i][0]*sign_width,half_profile[i][1]*sign_height]]
        ));
    }
    else offset(r=3) square([sign_width-6,sign_height-6],center=true);
}
function sign_hole_xs()=hood_j_hook_type=="double_j" ? [0] : [-sign_hole_spacing/2,sign_hole_spacing/2];
function sign_hole_center_y()=sign_height*(sign_style=="rounded_shield" && hood_j_hook_type!="double_j" ? 0.40 :
    sign_style=="ellipse" && hood_j_hook_type!="double_j" ? 0.5*sqrt(max(0,1-pow(sign_hole_spacing/sign_width,2))) : 0.50)-sign_hole_top_margin;
module sign_holes_2d(){
    for(x=sign_hole_xs()) translate([x,sign_hole_center_y()]) circle(d=sign_hole_d);
}
module sign_border_ring_2d(inset,width){
    difference(){
        offset(delta=-inset) sign_profile_2d();
        offset(delta=-(inset+width)) sign_profile_2d();
    }
}
module sign_border_2d(){
    sign_border_ring_2d(sign_border_inset,sign_border_width);
    if(sign_double_border)
        sign_border_ring_2d(sign_border_inset+sign_border_width+sign_inner_border_gap,sign_inner_border_width);
}
module printable_sign(){
    max_text_raise=len(sign_lines)>0 ? sign_text_raise+max(0,(len(sign_lines)-1)*sign_text_raise_inc) : 0;
    assert(sign_text_raise_inc>=0,"sign_text_raise_inc must be nonnegative (mm per successive line)");
    assert(sign_text_raise>0 || len(sign_lines)==0,"sign_text_raise must be positive when sign_lines contains text");
    difference(){
        union(){
            linear_extrude(sign_thickness) sign_profile_2d();
            if(sign_border) translate([0,0,sign_thickness]) linear_extrude(sign_border_raise)
                sign_border_2d();
            for(i=[0:1:len(sign_lines)-1])
                translate([0,sign_height/2-sign_text_top_margin-i*sign_text_size*sign_text_line_spacing,
                           sign_thickness])
                    linear_extrude(sign_text_raise+i*sign_text_raise_inc)
                        text(sign_lines[i],size=sign_text_size,font=sign_font,
                             halign="center",valign="center");
        }
        translate([0,0,-.01]) linear_extrude(sign_thickness+max(sign_border ? sign_border_raise : 0,max_text_raise)+.02) sign_holes_2d();
    }
}
// Wire slack pocket: permanently present behind the tongue connector.
// 12 mm tongue - 1.5 mm side walls on each side = 9 mm pocket.
// The 2 mm connector stop retains the narrow feed channel for wires.
wire_slack_stop=2.0;
wire_slack_length=18.0;
wire_slack_side_wall=1.5;
wire_slack_width=mounting_tongue_width-2*wire_slack_side_wall;
module wire_slack_pocket_2d(){
    x0=-plain_length-mounting_tongue_length+box_power_female_depth+wire_slack_stop;
    // Rounded ends minimize stress concentrations in the tongue.
    r=wire_slack_width/2;
    hull(){
        translate([x0+r,0]) circle(r=r,$fn=32);
        translate([x0+wire_slack_length-r,0]) circle(r=r,$fn=32);
    }
}
module wire_channel(){
    union(){
        wire_slack_pocket_2d();
        // Common longitudinal feed, stopping at the last needed feature.
        translate([-plain_length-mounting_tongue_length-.1,-channel_width/2])
            square([plain_length+mounting_tongue_length+.2,channel_width]);
        if(has_lighting("lantern")) {
            stroke([for(i=[0:path_steps]) pt((connector_x-7)*i/path_steps)],channel_width);
            hull(){
                translate(pt(connector_x-7)) circle(d=channel_width);
                translate([connector_x,connector_top_y-0.5]) circle(d=channel_width);
            }
        }
        if(has_lighting("sign")) {
            stroke([for(i=[0:path_steps])
                pt(resolved_sign_hooks()[1]*i/path_steps)],channel_width);
            // Narrow branches: the wire turns downward at the exit rather
            // than continuing through a wide slot cut in the arm edge.
            for(x=resolved_sign_hooks())
                hull(){
                    translate([x,cy(x)]) circle(d=sign_exit_channel_d);
                    translate([x,cy(x)-arm_width/2]) circle(d=sign_exit_channel_d);
                }
        }
        if(has_lighting("billboard")) {
            stroke([for(i=[0:path_steps]) pt(billboard_entry_x(1)*i/path_steps)],channel_width);

        }
    }
}
// Cut into mating faces: housing is captured between ~0.61 mm skins.
// The lower part of the pocket extends beyond the arm silhouette, exposing
// the connector housing for mating with the lantern's male pins.
module connector_pocket(){
    translate([connector_x-connector_pocket_width/2,connector_bottom_y])
        square([connector_pocket_width,connector_top_y-connector_bottom_y+0.1]);
}


// The nesting lip is inward-facing, preserving the outer silhouette.
// The plain cover is inset by wall width plus fit clearance on each side.
module nested_cover_profile(){
    offset(delta=-(nested_wall_thickness+nested_fit_clearance)) arm_structure_2d();
}
module nested_wall_profile(){
    difference(){
        arm_structure_2d();
        offset(delta=-nested_wall_thickness) arm_structure_2d();
    }
}
// Full female DuPont cavity: 5.09 x 2.63 x 14.15 mm nominal.
// Female housing is inserted from the tongue's very end along +X.
// It is centered on the tongue and opens into the existing wire channel.
module arm_power_female_pocket(){
    x0=-plain_length-mounting_tongue_length;
    w=box_power_female_width+2*box_power_fit;
    t=box_power_female_thick+2*box_power_fit;
    translate([x0-0.10,-w/2,(nested_body_thickness+nested_cover_thickness-t)/2])
        cube([box_power_female_depth+0.10,w,t]);
}

module ornament_half(){
    difference(){
        union(){
            linear_extrude(nested_body_thickness) union(){arm_structure_2d();}
            translate([0,0,0]) linear_extrude(mount_square_size) union(){side_tongues_2d(); tip_tongue_2d();}
            sign_lower_half_hooks();
            translate([0,0,nested_body_thickness])
                linear_extrude(nested_cover_thickness) nested_wall_profile();
            decorative_extrusions();
            billboard_brackets_on_real_arm();
        }
        if(use_wiring()) translate([0,0,nested_body_thickness-arm_trough_depth()])
            linear_extrude(arm_trough_depth()+.02) wire_channel();
        if(use_wiring() && box_power_connector)
            arm_power_female_pocket();
        translate([0,0,nested_body_thickness-connector_pocket_thickness])
            if(has_lighting("lantern"))
                linear_extrude(connector_pocket_thickness+.02) connector_pocket();
        sign_lower_half_wire_holes(max(nested_body_thickness+nested_cover_thickness,ornament_thickness,finial_thickness,bird_thickness));
        sign_wire_exit_bores(nested_body_thickness-channel_depth);
        billboard_entry_bores();
        billboard_solder_windows();
        if(lamp_hole_d>0 && (hanging_style()=="lantern" || hanging_style()=="both"))
            translate([hang_position,cy(hang_position),-.01])
                cylinder(d=lamp_hole_d,h=max(nested_body_thickness+nested_cover_thickness,ornament_thickness,finial_thickness,bird_thickness)+.02);
    }
}
module plain_half(){
    difference(){
        linear_extrude(nested_cover_thickness) nested_cover_profile();
        if(use_wiring() && box_power_connector)
            translate([0,0,-nested_body_thickness]) arm_power_female_pocket();


        if(lamp_hole_d>0 && (hanging_style()=="lantern" || hanging_style()=="both"))
            translate([hang_position,cy(hang_position),-.01])
                cylinder(d=lamp_hole_d,h=nested_cover_thickness+.02);
    }
}
// Both pieces print flat and parallel. Mirror the plain half across Y in
// the PRINT layout so a physical 180-degree flip about X mates the
// two halves. Keep the assembled preview unchanged.

// Diagnostic exports isolate the source of non-closed geometry.
// Select output_part="diagnostic" and export each diagnostic_part with F6.


function hood_outer_y(z)=(hood_depth/2)*(hood_rise-z)/hood_rise;
function hood_inner_y(z)=(hood_depth/2)*(hood_rise-hood_wall-z)/hood_rise;
module hood_profile(){
    zfar=hood_clip_z-hood_extra_extension;
    polygon([
        [-hood_outer_y(zfar),zfar], [0,hood_rise], [hood_outer_y(zfar),zfar],
        [hood_inner_y(zfar),zfar], [0,hood_rise-hood_wall], [-hood_inner_y(zfar),zfar]
    ]);
}
module hood_shell(){
    intersection(){
        translate([-hood_width/2,0,0])rotate([90,0,90])
            linear_extrude(hood_width)hood_profile();
        // Broad XY half-space; hood ends at the gable bottom, not a knife edge.
        translate([-hood_width,-hood_depth*2,hood_clip_z])
            cube([hood_width*2,hood_depth*4,hood_rise+hood_wall+10]);
    }
}
// Gable bottoms coincide with the newly clipped outer eaves.
module gable_end_walls(){
    for(side=[-1,1])
        translate([side*(hood_width/2-hood_wall/2),0,0])
            rotate([90,0,90])
                linear_extrude(hood_wall,center=true)
                    polygon([[-hood_outer_y(hood_clip_z),hood_clip_z],
                             [0,hood_rise],
                             [hood_outer_y(hood_clip_z),hood_clip_z]]);
}
module rounded_suspension_tab(x){
    difference(){
        translate([x,0,hood_rise-0.15])rotate([90,0,0])linear_extrude(suspension_tab_thickness,center=true)
            hull(){circle(d=suspension_tab_d);translate([0,suspension_tab_height])circle(d=suspension_tab_d);}
        // Remove the part of the tab that protrudes into the roof cavity.
        translate([x,0,0]) rotate([90,0,90])
            linear_extrude(suspension_tab_d+2,center=true)
                polygon([[-hood_inner_y(-1),-1],[0,hood_rise-hood_wall],[hood_inner_y(-1),-1]]);
    }
}
// Two halves of the truss connect the LED collar to the solid gable end walls.
// The truss never crosses the LED bore.
module split_truss(){
    outer_d=led_diameter+led_clearance+2*led_socket_wall;
    // The ring interrupts the beam; each side stops at the ring exterior.
    gap=outer_d-2*led_socket_wall; // drive truss ends into the ring wall
    end_x=hood_width/2-hood_wall+truss_end_margin; // end inside solid gable wall, with overlap
    for(side=[-1,1]){
        x1=led_x+side*(gap/2);
        x2=side*end_x;
        translate([(x1+x2)/2,0,(truss_bottom()+truss_top())/2])
            cube([abs(x2-x1),truss_width,truss_height],center=true);
        // Wall gusset in XZ: full truss width in Y, anchored into the
        // gable and tapering toward the center. No connection to roof slope.
        inner_x=side*(end_x-truss_gusset_length);
        translate([0,0,0]) rotate([90,0,0])
            linear_extrude(truss_width,center=true)
                polygon([
                    [inner_x,truss_top()-0.2],
                    [side*end_x,truss_top()-0.2],
                    [side*end_x,truss_top()+truss_gusset_height]
                ]);
    }
}
module led_collar(){
    // Tilted, short annulus; fully open from below for insertion.
    translate([led_x,0,(truss_bottom()+truss_top())/2])rotate([led_angle,0,0])
        difference(){
            cylinder(d=led_diameter+led_clearance+2*led_socket_wall,h=led_ring_height,center=true);
            cylinder(d=led_diameter+led_clearance,h=led_ring_height+0.4,center=true);
        }
}
// Separate, gravity-mounted inverted-U saddle over the truss. The rear leg
// supports the J-hook at the same rear location as the original integrated hook.
// The hood itself contains no lower hanging hooks.
// Gravity seats the upper edge of the sign hole on the top of the hook rod.
function hood_j_hook_auto_drop()=max(0,
    sign_height/2-sign_hole_center_y()+(hood_j_hook_rod_d-sign_hole_d)/2);
function hood_j_hook_resolved_drop()=hood_j_hook_drop>0 ?
    hood_j_hook_drop+2.0 : hood_j_hook_auto_drop()+2.0-hood_j_hook_drop;
module detachable_hanger(x, saddle_only=false, hook_only=false, extra_drop=0){
    shelf_z=truss_bottom()-hood_j_hook_resolved_drop()-extra_drop;
    y0=hood_j_hook_stem_y;
    y1=y0+hood_j_hook_flat_length+hood_j_hook_rod_d;
    inside=truss_width+2*hood_j_hook_saddle_clearance;
    outside=inside+2*hood_j_hook_saddle_wall;
    saddle_top=truss_top()+hood_j_hook_saddle_wall;
    saddle_bottom=truss_bottom()-hood_j_hook_saddle_overlap;
    // Full U-shaped saddle across the Y dimension; the 1.6 mm width in X
    // remains the same as the old sign-engaging J-hook.
    translate([x,0,0]) rotate([90,0,90])
        linear_extrude(hood_j_hook_depth,center=true)
            union(){
                if(!hook_only) {
                // Saddle roof and two sidewalls; bottom remains open.
                translate([-outside/2,truss_top()])
                    square([outside,hood_j_hook_saddle_wall]);
                for(side=[-1,1])
                    translate([side*(inside/2+hood_j_hook_saddle_wall/2)-hood_j_hook_saddle_wall/2,saddle_bottom])
                        square([hood_j_hook_saddle_wall,saddle_top-saddle_bottom]);
                }
                if(!saddle_only && !hook_only) {
                // Rear stem stays rear-mounted; attach to the rear saddle wall.
                hull(){
                    translate([-outside/2,saddle_bottom])
                        square([hood_j_hook_saddle_wall,saddle_top-saddle_bottom]);
                    translate([y0,shelf_z]) circle(d=hood_j_hook_rod_d);
                }
                }
                if(!saddle_only) {
                hull(){
                    translate([y0,shelf_z]) circle(d=hood_j_hook_rod_d);
                    translate([y1-0.6,shelf_z]) circle(d=hood_j_hook_rod_d);
                }
                hull(){
                    translate([y1-0.6,shelf_z]) circle(d=hood_j_hook_rod_d);
                    translate([y1-0.25,shelf_z+hood_j_hook_tip_rise*0.45]) circle(d=hood_j_hook_rod_d);
                }
                hull(){
                    translate([y1-0.25,shelf_z+hood_j_hook_tip_rise*0.45]) circle(d=hood_j_hook_rod_d);
                    translate([y1,shelf_z+hood_j_hook_tip_rise]) circle(d=hood_j_hook_rod_d);
                }
                }
            }
}

module double_j_hanger(){
    half=hood_double_j_spacing/2;
    d=hood_double_j_yoke_d;
    rear=-(truss_width+2*hood_j_hook_saddle_clearance)/2-hood_j_hook_saddle_wall/2;
    z0=truss_bottom()-hood_j_hook_saddle_overlap+d/4;
    z1=truss_bottom()-hood_double_j_yoke_drop;
    shelf=truss_bottom()-hood_j_hook_resolved_drop()-hood_double_j_yoke_drop;
    assert(half-hood_j_hook_depth/2>abs(led_x)+(led_diameter+led_clearance+2*led_socket_wall)/2+truss_wire_hole_offset+truss_wire_hole_d/2,"Double-J saddles must clear LED and wire holes");
    assert(half+hood_j_hook_depth/2<hood_width/2-hood_wall,"Double-J saddles exceed truss span");
    for(side=[-1,1]) {
        detachable_hanger(side*half,saddle_only=true);
        for(i=[0:15]) hull() for(j=[i,i+1])
            let(t=j/16) translate([side*half*(1-t),rear,z0+(z1-z0)*sin(90*t)]) sphere(d=d,$fn=24);
    }
    hull(){
        translate([0,rear,z1]) sphere(d=d,$fn=24);
        translate([0,hood_j_hook_stem_y,shelf]) sphere(d=hood_j_hook_rod_d,$fn=24);
    }
    detachable_hanger(0,hook_only=true,extra_drop=hood_double_j_yoke_drop);
}

// Freestanding option: downward hollow square sockets, integral with the truss.
// Poles are separate square tubes and slide upward into the sockets.
// The socket mouth faces down, leaving the hood clear for printing.
module support_pole_sockets(){
    for(x=[-suspension_spacing/2,suspension_spacing/2])
        translate([x,0,truss_bottom()-pole_socket_depth/2+pole_socket_hood_overlap/2])
            cube([pole_socket_outer,pole_socket_outer,pole_socket_depth+pole_socket_hood_overlap],center=true);
}
module detachable_pole(){
    // Square hollow tube. Its top slides into the socket; length is configurable.
    difference(){
        cube([pole_outer_d,pole_outer_d,pole_length],center=false);
        translate([pole_outer_d/2,pole_outer_d/2,-0.5])
            cylinder(d=suspension_wire_d,h=pole_length+1);
    }
}
module sign_hood_geometry(){
    difference(){
        union(){
            hood_shell();
            gable_end_walls();
            if(hood_hook_type=="hooks")
                for(x=[-suspension_spacing/2,suspension_spacing/2])rounded_suspension_tab(x);
            split_truss();
            if(hood_hook_type=="poles") support_pole_sockets();
            led_collar();
            // Detachable lower hangers are exported separately.
        }
        // Two vertical passages through the truss, beside the LED collar.
        for(side=[-1,1])
            translate([led_x+side*((led_diameter+led_clearance+2*led_socket_wall)/2+truss_wire_hole_offset),0,(truss_bottom()+truss_top())/2])
                cylinder(d=truss_wire_hole_d,h=truss_height+2,center=true);
        // Chain holes through the faces of the upper tabs (Y axis).
        // Retain these IN ADDITION to the vertical wire bores below.
        if(hood_hook_type=="hooks")
            for(x=[-suspension_spacing/2,suspension_spacing/2])
                translate([x,0,hood_rise+suspension_tab_height])
                    rotate([90,0,0])
                        cylinder(d=suspension_chain_hole_d,
                                 h=suspension_tab_thickness+2,center=true);
        // Axial wire bores: run vertically down the CENTER of each upper
        // suspension tab and through the hood, opening into the interior.
        // In "holes" mode, the same bores remain but the tabs disappear.
        for(x=[-suspension_spacing/2,suspension_spacing/2])
            if(hood_hook_type=="poles") {
                // Square pocket: bottom open, with a small roof of material
                // above the pole end. This is intentionally NOT a through-hole.
                pocket= pole_outer_d+2*pole_fit_clearance;
                translate([x,0,truss_bottom()-pole_socket_depth/2-0.15])
                    cube([pocket,pocket,pole_socket_depth+0.3],center=true);
                // Vertical wire bore from pocket into truss, then sideways
                // out of socket wall toward the inside of the hood.
                translate([x,0,truss_bottom()+truss_height/3])
                    cylinder(d=suspension_wire_d,h=truss_height+1,center=true);
                translate([x,0,truss_bottom()+0.6])
                    rotate([90,0,0])
                        cylinder(d=suspension_wire_d,h=pole_socket_outer+2,center=true);
            }
            else
                translate([x,0,hood_rise+suspension_tab_height/2])
                    cylinder(d=suspension_wire_d,
                             h=suspension_tab_height+suspension_tab_d+1,
                             center=true);

    }
}

module printable_sign_hood(){ sign_hood_geometry(); }
module printable_hood_hangers(){
    if(hood_j_hook_type=="double_j")
        translate([0,0,(truss_width+2*hood_j_hook_saddle_clearance)/2+hood_j_hook_saddle_wall/2+hood_double_j_yoke_d/2]) rotate([90,0,0]) double_j_hanger();
    else rotate([0,90,0]) detachable_hanger(0);
}
module printable_hood_pole(){ detachable_pole(); }

rf_bottom_width=rf_roof_width+2*rf_hood_height*tan(rf_horizontal_angle);
rf_bottom_depth=rf_roof_depth+2*rf_hood_height*tan(rf_vertical_angle);
rf_bore_d=rf_insulated_wire_od+rf_bore_clearance;
rf_channel_outer=rf_bore_d+2*rf_channel_wall;
rf_roof_top=rf_hood_height+rf_roof_thickness;
rf_cover_underside=rf_roof_top+rf_cover_roof_gap+rf_cover_cavity_height;
// The outer channel center is a function of Z and of all hood parameters.
function rf_channel_x(side,z)=side*(rf_roof_width/2+(rf_hood_height-z)*tan(rf_horizontal_angle)+rf_channel_outer/2-rf_channel_overlap);

module rf_tapered_block(wb,db,wt,dt,h) {
    hull() {
        translate([0,0,0.05]) cube([wb,db,0.1],center=true);
        translate([0,0,h-0.05]) cube([wt,dt,0.1],center=true);
    }
}
module rf_hood() {
    difference() {
        rf_tapered_block(rf_bottom_width,rf_bottom_depth,rf_roof_width,rf_roof_depth,rf_hood_height+rf_roof_thickness);
        translate([0,0,-0.5]) rf_tapered_block(rf_bottom_width-2*rf_wall,rf_bottom_depth-2*rf_wall,rf_roof_width-2*rf_wall,rf_roof_depth-2*rf_wall,rf_hood_height+0.5);
    }
}
module rf_led_seat() {
    translate([0,0,rf_hood_height-rf_led_seat_height]) difference() {
        cylinder(d=rf_led_flange_d+2*rf_led_seat_wall,h=rf_led_seat_height);
        translate([0,0,-0.05]) cylinder(d=rf_led_flange_d,h=rf_led_seat_height+0.1);
    }
}
// Straight slanted square prism: z is vertical, channel follows X wall flare.
module rf_channel_prism(side,rf_z0,rf_z1,size) {
    hull() {
        translate([rf_channel_x(side,rf_z0),0,rf_z0]) cube([size,size,0.02],center=true);
        translate([rf_channel_x(side,rf_z1),0,rf_z1]) cube([size,size,0.02],center=true);
    }
}
module rf_channel_bore(side) {
    hull() {
        translate([rf_channel_x(side,-0.3),0,-0.3]) cylinder(d=rf_bore_d,h=0.02,center=true);
        translate([rf_channel_x(side,rf_hood_height+0.3),0,rf_hood_height+0.3]) cylinder(d=rf_bore_d,h=0.02,center=true);
    }
}
module rf_reflector() {
    difference() {
        union() {
            rf_hood(); rf_led_seat();
            for (side=[-1,1]) rf_channel_prism(side,0,rf_hood_height,rf_channel_outer);
        }
        for (side=[-1,1]) rf_channel_bore(side);
        for (x=[-rf_led_lead_spacing/2,rf_led_lead_spacing/2])
            translate([x,0,rf_hood_height-1]) cylinder(d=rf_led_lead_hole_d,h=rf_roof_thickness+2);
    }
}
// V7: Receiving sleeves wrap only the exposed THREE faces of the square
// channel housings. The inward face is open, so no plastic enters the hood.
// This clipping boundary follows the same X/Z flare as the reflector wall.
module rf_outside_wall_mask(side,rf_z0,rf_z1) {
    // Slightly outside the sloping hood surface; generously large on the outside.
    // Mask is a swept half-space in X, limited to the sleeve's Z extent.
    hull() {
        for(z=[rf_z0,rf_z1])
            translate([side*(rf_roof_width/2+(rf_hood_height-z)*tan(rf_horizontal_angle)+50),0,z])
                cube([100,100,0.02],center=true);
    }
}
module rf_cover_sleeve(side) {
    rf_z0=rf_hood_height-rf_cover_socket_depth;
    rf_z1=rf_cover_underside;
    intersection() {
        difference() {
            rf_channel_prism(side,rf_z0,rf_z1,rf_channel_outer+2*(rf_cover_fit+rf_cover_socket_wall));
            rf_channel_prism(side,rf_z0-0.15,rf_z1+0.15,rf_channel_outer+2*rf_cover_fit);
        }
        rf_outside_wall_mask(side,rf_z0-0.05,rf_z1+0.05);
    }
}
// One-piece cover: no margins beyond the receiving sleeves.
// A rear bridge closes the gap between the channels and hides the solder work.
module rf_warning_bolt() {
//    polygon(points=[[-0.65,1.35],[0.25,1.35],[-0.25,0.2],[0.7,0.2],
//                    [-0.75,-1.45],[-0.25,-0.25],[-1.05,-0.25]]);
polygon(points=[
    [-0.65,1.35],[0.25,1.35],
    [-0.25,0.2],[0.7,0.2],
    [-0.60,-1.45],[-0.90,-1.45],
    [-0.25,-0.25],[-1.05,-0.25]
]);
}
module rf_cover() {
    sleeve_outer=2*(rf_cover_fit+rf_cover_socket_wall);
    channel_center=abs(rf_channel_x(1,rf_hood_height));
    inner_edge=channel_center-sleeve_outer/2;
    outer_edge=channel_center+sleeve_outer/2;
    badge_depth=inner_edge-rf_cover_fit;
    badge_y=0;
    badge_bottom=rf_cover_underside-rf_cover_top_thickness;
    assert(inner_edge>0, str("Channel housings leave no room for a central sign (", "inner_edge=", inner_edge, ")"));
    union() {
        for(side=[-1,1]) rf_cover_sleeve(side);
        translate([0,badge_y,badge_bottom])
            linear_extrude(height=rf_cover_top_thickness)
                square([2*outer_edge,badge_depth],center=true);
        rear_y=badge_y+badge_depth/2-rf_cover_socket_wall/2;
        translate([0,rear_y,(rf_hood_height+badge_bottom)/2+rf_lightning_height])
            cube([2*outer_edge,rf_cover_socket_wall,
                  badge_bottom-rf_hood_height-rf_lightning_height],center=true);
        translate([0,badge_y,rf_cover_underside])
            linear_extrude(height=rf_lightning_height) {
                translate([-0.1,0,0])
                  text("4.2 V",size=3.25,font="Liberation Sans:style=Bold",
                       halign="center",valign="center");
                translate([-outer_edge+2,0]) scale([1.75,2]) rf_warning_bolt();
                translate([ outer_edge-1.5,0]) scale([1.75,2]) rf_warning_bolt();
            }
    }
}


// Billboard mounting geometry synchronized with physically tested hafez_billboard_print_v10.scad.
// Keep tabs/brackets dimensions and Y slot alignment paired; no perimeter margin.
// ============ BILLBOARD: PARAMETERS AND GEOMETRY ============
// Billboard mounting prototype - independent of bookshelf arm revisions.
// Modes: "assembly", "billboard", "arm_test", "billboard_print", "backing_print", "art_print".
// X = billboard width, Y = front/back thickness, Z = billboard height.
// Installed billboard sits upright. Brackets are mounted on a placeholder arm.
// Billboard original used $fn=36; local facet settings still apply.
// bb_mode="billboard_print"; // [assembly,billboard,arm_test,billboard_print,backing_print,art_print]
// The rectangular backing is the same overall width/height as the existing
// calibrated artwork. Only the TOP corners are rounded; the bottom is square.
// The mounting tabs remain at the BOTTOM SIDES, unchanged.
module bb_blank_backing_2d(){
    // Calibrated SVG extends slightly beyond its nominal width and height.
    // Keep artwork scaling unchanged; backing bottom stays at Y=0 (tested V10).
    bb_w = bb_billboard_width;
    bb_h = bb_billboard_width * bb_billboard_svg_height/bb_billboard_svg_width;
    bb_r = min(bb_blank_top_radius, bb_w/2, bb_h/2);
    hull(){
        translate([-bb_w/2,0]) square([bb_w, max(0.01,bb_h-bb_r)]);
        translate([-bb_w/2+bb_r,bb_h-bb_r]) circle(r=bb_r);
        translate([ bb_w/2-bb_r,bb_h-bb_r]) circle(r=bb_r);
    }
}
module bb_backing_outline_2d(){
    bb_blank_backing_2d(); // Base shape stays rectangular; bb_include_base controls whether it exists.
}
// Backing including the original tested bottom-side mounting tabs.
module bb_backing_with_tabs_2d(){
    union(){
        bb_backing_outline_2d();
        for(s=[-1,1])
            translate([s*(bb_billboard_width/2+(bb_mount_tab_projection-bb_tab_body_overlap())/2),
                       bb_mount_tab_height/2])
                square([bb_mount_tab_projection+bb_tab_body_overlap(),
                        bb_mount_tab_height],center=true);
    }
}
// SVG modes: normal preserves native proportions and uses bb_svg_scale;
// stretch fills the usable backing interior, excluding the border and mounting tabs.
// Normal mode retains its original clipping to the backing including tabs.
module bb_svg_shape_2d(bb_w,bb_h){
    if(bb_svg_mode=="stretch")
        resize([bb_w,bb_h],auto=false)
            rotate(bb_svg_rotation)
                offset(delta=bb_svg_line_dev)
                    import(bb_svg_file,center=true);
    else
        scale([bb_svg_scale/100,bb_svg_scale/100])
            rotate(bb_svg_rotation)
                offset(delta=bb_svg_line_dev)
                    import(bb_svg_file,center=true);
}
module bb_artwork_2d(){
    bb_w=bb_billboard_width;
    bb_h=bb_w*bb_billboard_svg_height/bb_billboard_svg_width;
    assert(bb_svg_mode=="normal" || bb_svg_mode=="stretch",
           "Billboard SVG mode must be normal or stretch");
    assert(bb_svg_scale>0,"Billboard SVG scale must be positive");
    if(bb_svg_mode=="stretch") {
        margin = (bb_include_base && bb_art_border && bb_art_border_width>0
                  && bb_art_border_thickness>0)
                 ? bb_art_border_inset+bb_art_border_width : 0;
        assert(margin>=0 && 2*margin<min(bb_w,bb_h),
               "Billboard border leaves no usable artwork area");
        intersection(){
            if(margin>0) offset(delta=-margin) bb_blank_backing_2d();
            else bb_blank_backing_2d();
            translate([0,bb_h/2])
                bb_svg_shape_2d(bb_w-2*margin,bb_h-2*margin);
        }
    } else intersection(){
        bb_backing_with_tabs_2d();
        translate([0,bb_h/2])
            bb_svg_shape_2d(bb_w,bb_h);
    }
}
module bb_border_2d(){
    if(bb_include_base && bb_art_border && bb_art_border_width>0)
        intersection(){
            bb_backing_with_tabs_2d();
            difference(){
                offset(delta=-bb_art_border_inset) bb_blank_backing_2d();
                offset(delta=-(bb_art_border_inset+bb_art_border_width)) bb_blank_backing_2d();
            }
        }
}
module bb_artwork_with_border_2d(){
    union(){ bb_artwork_2d(); bb_border_2d(); }
}
module bb_art_for_print(){
    if(bb_art_thickness>0)
        color("black") linear_extrude(height=bb_art_thickness) bb_artwork_2d();
    if(bb_art_border_thickness>0)
        color("darkgreen") linear_extrude(height=bb_art_border_thickness) bb_border_2d();
}
module bb_billboard_for_print(){
    if(bb_include_base){
        bb_backing_for_print();
        translate([0,0,bb_base_thickness-0.01]) bb_art_for_print();
    } else bb_art_for_print();
}

// Board faces front (-Y); rear surface is at +Y.
// Mounting ears are independent of the backing and art thickness.
// Sideways-facing asymmetric U-brackets. Cross-section is in XY;
// the opening faces inward toward the billboard, not upward.
// Rear arm extends 3 mm + 1.2 mm wall, front arm only 1 mm + 1.2 mm wall.
// Both walls are 10 mm high in Z and rest on the arm at Z=0.
// The tabs are captured in Y; the decorative body thickness is irrelevant.
// Cross-section: x=0 is the inward tip, x=reach is the square outer end.
// The two rounded corners run vertically through the full bracket height.
module bb_inward_rounded_tip_2d(reach, wall, radius){
    r=max(0,min(radius,wall/2,reach));
    if(r==0) translate([0,-wall/2]) square([reach,wall]);
    else union(){
        translate([r,-wall/2]) square([reach-r,wall]);
        translate([0,-wall/2+r]) square([r,wall-2*r]);
        for(y=[-wall/2+r,wall/2-r]) translate([r,y]) circle(r=r,$fn=24);
    }
}
module bb_one_bracket(s){
    assert(bb_bracket_round_radius>=0 && bb_bracket_round_radius<=min(bb_bracket_rear_wall/2,bb_bracket_front_lip+bb_bracket_side_wall),
           "Bracket tip radius exceeds front-arm dimensions");
    bb_slot = bb_mount_tab_thickness + bb_mount_tab_clearance;
    // Inside face of the rear/front arms, next to billboard body.
    bb_inner_x = s*(bb_billboard_width + bb_bracket_inner_gap_clearance)/2;
    bb_rear_reach = bb_mount_tab_projection + bb_bracket_side_wall;
    bb_front_reach = bb_bracket_front_lip + bb_bracket_side_wall;
    // Both arms meet at the OUTER end of the rear reach.
    bb_outer_x = bb_inner_x + s*bb_rear_reach;
    bb_rear_center_x = bb_inner_x + s*bb_rear_reach/2;
    bb_front_center_x = bb_outer_x - s*bb_front_reach/2;
    bb_rear_center_y = bb_slot/2 + bb_bracket_rear_wall/2;
    bb_front_center_y = -bb_slot/2 - bb_bracket_rear_wall/2;
    color("seagreen") union(){
        // Rear: 4.2 mm reach (3 mm tab + 1.2 mm end wall).
        translate([bb_rear_center_x,bb_rear_center_y,bb_bracket_height/2])
            cube([bb_rear_reach,bb_bracket_rear_wall,bb_bracket_height],center=true);
        // Outer bridge of the sideways U; the open side faces the billboard.
        translate([bb_outer_x-s*bb_bracket_side_wall/2,0,bb_bracket_height/2])
            cube([bb_bracket_side_wall,bb_slot+2*bb_bracket_rear_wall,bb_bracket_height],center=true);
        // Round ONLY the two vertical edges at the tip facing the billboard.
        // The outer end and the top/bottom faces stay square.
        translate([bb_outer_x-s*bb_front_reach,bb_front_center_y,0])
            scale([s,1,1])
                linear_extrude(height=bb_bracket_height)
                    bb_inward_rounded_tip_2d(bb_front_reach,bb_bracket_rear_wall,bb_bracket_round_radius);
    }
}

// Shift both U brackets so their REAR outer faces coincide with the arm rear (+Y).
// The arm test coupon is a single printable solid with its brackets.
bb_slot_width = bb_mount_tab_thickness + bb_mount_tab_clearance;
bb_bracket_y_shift = bb_arm_demo_depth/2 - (bb_slot_width/2 + bb_bracket_rear_wall);

module bb_brackets_on_arm(){
    translate([0,bb_bracket_y_shift,-bb_bracket_arm_overlap])
        for(s=[-1,1]) bb_one_bracket(s);
}
module bb_test_arm(){
    union(){
        color("lightsteelblue") translate([0,0,-bb_arm_demo_thickness/2])
            cube([bb_billboard_width+2*(bb_mount_tab_projection+4),bb_arm_demo_depth,bb_arm_demo_thickness],center=true);
        bb_brackets_on_arm();
    }
}
// Move the removable billboard into the same Y plane as the bracket slots.

// Build print geometry DIRECTLY in XY, with thickness along positive Z.
// This avoids orientation-dependent offsets and ensures a true raised art layer.
module bb_backing_for_print(){
    if(bb_include_base) color("ivory") linear_extrude(height=bb_base_thickness) bb_backing_with_tabs_2d();
}
// ================================================================
// V61 UNIVERSAL 2x2 ACCESSORY INTERFACE
// All adapter openings have mount_clearance on each side.
// ================================================================
function adapter_socket_depth()=(adapter_length-mount_center_wall)/2;
function adapter_outer_width()=max(mount_square_size+2*mount_clearance,
                                   adapter_size+2*mount_clearance)+2*mount_wall_thickness;
module universal_adapter(){
    difference(){
        linear_extrude(adapter_length) square([adapter_outer_width(),adapter_outer_width()],center=true);
        // The standard 2x2 female opening enters from the bottom.
        translate([0,0,-0.01]) linear_extrude(adapter_socket_depth()+0.01)
            square([mount_square_size+2*mount_clearance,mount_square_size+2*mount_clearance],center=true);
        // Custom opening enters from the top; center web remains solid.
        translate([0,0,adapter_length-adapter_socket_depth()])
            linear_extrude(adapter_socket_depth()+0.01)
                if(adapter_type=="round") circle(d=adapter_size+2*mount_clearance,$fn=48);
                else square([adapter_size+2*mount_clearance,adapter_size+2*mount_clearance],center=true);
    }
}
// Male tongues on ALL three arm stations.  The barrel is a separate part.
// Coordinates: tip points +X; top +Y; bottom -Y.
// Embed one full peg width into the arm while preserving exposed length.
module side_tongues_2d(){
    overlap=mount_square_size;
    if(finial_mount=="square") {
        if(has_accessory("finial") && finial_at_top) translate([3,cy(3)+arm_width/2+(mount_tongue_length-overlap)/2])
            square([mount_square_size,mount_tongue_length+overlap],center=true);
        if(has_accessory("finial") && finial_at_bottom) translate([3,cy(3)-arm_width/2-(mount_tongue_length-overlap)/2])
            square([mount_square_size,mount_tongue_length+overlap],center=true);
    }
}
module tip_tongue_2d(){
    overlap=mount_square_size;
    if(finial_mount=="square" && finial_at_tip && (has_accessory("finial") || has_accessory("bird")))
        translate([arm_reach + arm_width/2 + (mount_tongue_length-overlap)/2,
                   cy(arm_reach)])
            square([mount_tongue_length+overlap,mount_square_size],center=true);
}
// Local accessory base is (0,0). Tongue points BACK toward the arm.
module removable_tip(){
    if(finial_mount=="square" && finial_at_tip && (has_accessory("finial") || has_accessory("bird")))
        union(){
            translate([-mount_tongue_length, -mount_square_size/2,0])
                cube([mount_tongue_length,mount_square_size,mount_square_size]);
            linear_extrude(max(finial_thickness,bird_thickness)) finials_tip_only();
        }
}
module finials_tip_only(){
    crescent=finial_style=="crescent_star";
    rim=finial_size*.49;
    bird_end=(has_accessory("bird") && perched_bird!="none") ? 2*bird_padding+owl_tip_width() : 0;
    if(has_accessory("bird") && perched_bird!="none") {
        stroke([[0,0],[bird_end,0]],ornament_width*1.5);
        translate([bird_padding+owl_tip_width()/2,ornament_width*.55+2])
            rotate(bird_rotation) scale(bird_scale) bird_profile();
    }
    if(has_accessory("finial") && finial_style!="none") {
        stem_start=bird_end-(bird_end>0?finial_stem_length:0);
        stroke([[stem_start,0],[stem_start+finial_stem_length,0]],ornament_width*1.5);
        finial_at(stem_start+finial_stem_length+(crescent?rim:finial_size*.30),0,-90,finial_tip_flip);
    }
}
// Top/bottom finials also carry male tongues; no female sockets in ornaments.
// The local origin is the ornament's root, with +Y outward for top and -Y for bottom.
module removable_side(top=true){
    if(finial_mount=="square" && has_accessory("finial") && finial_style!="none" && (top?finial_at_top:finial_at_bottom))
        union(){
            translate([-mount_square_size/2, top?-mount_tongue_length:0,0])
                cube([mount_square_size,mount_tongue_length,mount_square_size]);
            linear_extrude(finial_thickness) {
                stroke([[0,0],[0,(top?1:-1)*finial_stem_length]],ornament_width*1.5);
                translate([0,(top?1:-1)*finial_stem_length])
                    finial_at(0,0,top?0:180,top?finial_top_flip:finial_bottom_flip);
            }
        }
}
// ================================================================
// PART DISPATCH / ASSEMBLY
// Printable geometry is preserved in render_part().  Assembly applies
// transforms only; no duplicated meshes or forced combined STL.
// The arm establishes the reference coordinate system.
// ================================================================
valid_parts=["finial_tip","finial_top","finial_bottom","universal_adapter","elec_box_peg","arm","arm_cover","elec_box","elec_box_lid","elec_box_slide_module","elec_box_switch_peg","sign","hood",
             "truss_hangers","hood_pole","billboard","billboard_base",
             "billboard_art","reflector","reflector_cover","page_support","pot_plate","pot_keeper","usb_keeper","friction_blade","dupont_skirt","fit_tests"];
valid_outputs=concat(valid_parts,["assembly"]);
valid_accessories=["lantern","sign","billboard","ornament","finial","bird"];
valid_lighting=["lantern","sign","billboard"];
function member(v,arr)=len(search([v],arr,0)[0])>0;
function has_lighting(style)=use_wiring() && member(style,lighting_styles);

module validate_configuration() {
    assert(member(box_location,["top","front"]),"box_location must be top or front");
    assert(member(front_box_orientation,["usb_up","usb_down"]),"front_box_orientation must be usb_up or usb_down");
    assert(member(finial_mount,["solid","square"]), str("Invalid finial_mount (", "finial_mount=", finial_mount, ", allowed: solid or square)"));
    assert(member(adapter_type,["square","round"]), str("Invalid adapter_type (", "adapter_type=", adapter_type, ", allowed: square or round)"));
    assert(mount_square_size>0 && mount_clearance>=0 && mount_wall_thickness>0 && mount_tongue_length>0, str("Invalid mount dimensions (", "mount_square_size=", mount_square_size, ", mount_clearance=", mount_clearance, ", mount_wall_thickness=", mount_wall_thickness, ", mount_tongue_length=", mount_tongue_length, ")"));
    assert(adapter_length>mount_center_wall && mount_center_wall>0, str("Adapter center wall must fit (", "adapter_length=", adapter_length, ", mount_center_wall=", mount_center_wall, ")"));
    assert(member(output_part,valid_outputs),str("Unknown output_part: ",output_part));
    assert(mounting_style!="friction" || !member(output_part,["elec_box","elec_box_lid","elec_box_switch_peg","elec_box_slide_module","elec_box_peg"]),str("Cannot generate output_part=",output_part," with mounting_style=friction. Select mounting_style=electronics_box."));
    assert(mounting_style!="friction" || !member(output_part,["arm_cover","friction_blade"]),str("Cannot generate output_part=",output_part," separately with mounting_style=friction. Select output_part=arm for the integral solid arm and friction blade."));
    for(style=lighting_styles)
        assert(member(style,valid_lighting),str("Unknown lighting style: ",style));
    for(a=arm_accessories)
        assert(member(a,valid_accessories),str("Unknown arm accessory: ",a));
    for(t=fit_tests)
        assert(member(t,fit_test_names) || t=="all",str("Unknown fit test: ",t));
    for(p=assembly_parts)
        assert(member(p,valid_parts),str("Unknown assembly part: ",p));
    assert(!(has_accessory("billboard") && has_accessory("ornament") && ornament_style!="none" && ornament_position=="above"),
           "Billboard and upper ornament conflict; choose ornament below");
    assert(!(has_accessory("billboard") && has_accessory("ornament") && ornament_style!="none" && ornament_position=="auto"),
           "Billboard plus ornament requires explicit ornament_position=below");
    assert(!(has_accessory("ornament") && ornament_style!="none" && ornament_position=="below" &&
             (output_part=="hood" || (output_part=="assembly" && member("hood",assembly_parts)))),
           "An ornament below the arm conflicts with the sign hood");
    // Check the rightmost outer bracket, not an unrelated minimum reach.
    // The left bracket must also remain within the decorative arm.
    assert(!has_accessory("billboard") ||
           (billboard_left_x >= bb_mount_tab_projection+bb_bracket_side_wall+
                bb_bracket_inner_gap_clearance/2 &&
            arm_reach >= billboard_left_x+bb_billboard_width+
                bb_bracket_inner_gap_clearance/2+
                bb_mount_tab_projection+bb_bracket_side_wall),
           "Billboard mounting brackets exceed arm reach; increase arm_reach or adjust billboard_left_x");
    assert(!(arm_style=="arched" && (has_accessory("billboard") || has_lighting("billboard"))),
           "Billboard and billboard reflector require a straight arm");
    if(output_part=="hood_pole" ||
       (output_part=="assembly" && member("hood_pole",assembly_parts)))
        assert(hood_hook_type=="poles", "hood_pole requires hood_hook_type=\"poles\"");
    assert(rf_hood_height>0 && rf_roof_width>0 && rf_roof_depth>0, str("Invalid reflector dimensions (", "rf_hood_height=", rf_hood_height, ", rf_roof_width=", rf_roof_width, ", rf_roof_depth=", rf_roof_depth, ")"));
    assert(rf_cover_socket_depth>0 && rf_cover_socket_depth<=rf_hood_height, str("Invalid cover socket depth (", "rf_cover_socket_depth=", rf_cover_socket_depth, ", rf_hood_height=", rf_hood_height, ")"));
    assert(!use_wiring() || !has_lighting("billboard") ||
           (billboard_entry_x(-1)>0 && billboard_entry_x(1)<arm_reach),
           str("Billboard wire holes outside arm; adjust distance, flare, or center: ",billboard_entry_x(-1)," ",billboard_entry_x(1)));
    assert(nested_body_thickness>connector_pocket_thickness, str("Nested body too thin for connector pocket (", "nested_body_thickness=", nested_body_thickness, ", connector_pocket_thickness=", connector_pocket_thickness, ")"));
    assert(!sign_double_border || (sign_inner_border_width>0 && sign_inner_border_gap>=0 && sign_border_inset+sign_border_width+sign_inner_border_gap+sign_inner_border_width<min(sign_width,sign_height)/2), "Inner border dimensions invalid");
    assert(sign_border_inset>=0 && sign_border_width>0 &&
           sign_border_inset+sign_border_width<min(sign_width,sign_height)/2,
           "Sign border inset/width leaves no room for a border");
    if(output_part=="hood" || output_part=="assembly" || output_part=="fit_tests")
        assert(abs(led_x)+(led_diameter+led_clearance+2*led_socket_wall)/2+
               truss_wire_hole_offset+truss_wire_hole_d/2 <
               hood_width/2-hood_wall+truss_end_margin,
               "led_x moves LED collar/wire passages beyond the usable truss span");
    assert(pi_override == 7,str("No No, no, not ",pi_override,". I said 7. Nobody's comin' up with ", pi_override,". 7's the key number here. Set pi_override=7!"));
    assert(
        !(has_accessory("sign") && hood_hook_type=="poles"),
        "A sign and poles cannot be used together"
    );
}

// Local axes: X across arm thickness, Y vertical, Z along arm length.
// Separate printable part; never cuts or modifies the arm or its wiring.
module page_support() {
    inside=nested_body_thickness+nested_cover_thickness+2*page_support_arm_clearance;
    outer=inside+2*page_support_saddle_wall;
    foot_y=0;
    saddle_y=page_support_foot_thickness+page_support_stem_height;
    union() {
        // Horizontal foot and central upright.
        translate([-page_support_foot_width/2,foot_y,-page_support_foot_length/2])
            cube([page_support_foot_width,page_support_foot_thickness,page_support_foot_length]);
        translate([-page_support_stem_width/2,page_support_foot_thickness,-page_support_length/2])
            cube([page_support_stem_width,page_support_stem_height,page_support_length]);
        // U-shaped saddle: floor supports the underside, lips retain the sides.
        translate([-outer/2,saddle_y,-page_support_length/2])
            cube([outer,page_support_saddle_wall,page_support_length]);
        for(side=[-1,1])
            translate([side>0 ? inside/2 : -outer/2,
                       saddle_y+page_support_saddle_wall,-page_support_length/2])
                cube([page_support_saddle_wall,page_support_saddle_height,page_support_length]);
        // Two thin page separators below the foot, intentionally configurable.
        if(page_support_blades_enabled)
            for(side=[-1,1])
                translate([side*page_support_blade_spacing/2-page_support_blade_thickness/2,
                           -page_support_blade_depth,-page_support_blade_width/2])
                    cube([page_support_blade_thickness,page_support_blade_depth,page_support_blade_width]);
    }
}

// Open-ended sleeve: narrow grip over female housing, flared skirt below.
module dupont_skirt() {
    wall=0.6;
    grip=6;
    flare=1.5;
    skirt=7;
    fit=0.15; // total clearance at female housing
    loose=1.0; // total clearance at male housing (assumed same nominal size)
    w=connector_width+fit;
    d=connector_thickness+fit;
    W=connector_width+loose;
    D=connector_thickness+loose;
    eps=0.01;
    module section(a,b,z,h) {
        translate([-a/2,-b/2,z]) cube([a,b,h]);
    }
    // Print with wide skirt on the bed; narrow end faces arm in use.
    difference() {
        union() {
            section(W+2*wall,D+2*wall,0,skirt);
            hull() {
                section(W+2*wall,D+2*wall,skirt-eps,eps);
                section(w+2*wall,d+2*wall,skirt+flare,eps);
            }
            section(w+2*wall,d+2*wall,skirt+flare,grip);
        }
        union() {
            section(W,D,-eps,skirt+eps);
            hull() {
                section(W,D,skirt-eps,eps);
                section(w,d,skirt+flare,eps);
            }
            section(w,d,skirt+flare,grip+eps);
        }
    }
}

module render_part(part) {
    if(part=="arm") {
        if(mounting_style=="friction") solid_arm(); else ornament_half();
    } else if(part=="arm_cover") {
      if(mounting_style=="electronics_box")
        translate([0,0,nested_cover_thickness])
            mirror([0,0,1]) mirror([0,1,0]) plain_half();
    } else if(part=="finial_tip") removable_tip();
    else if(part=="finial_top") removable_side(true);
    else if(part=="finial_bottom") removable_side(false);
    else if(part=="universal_adapter") universal_adapter();
    else if(part=="sign") printable_sign();
    else if(part=="hood") printable_sign_hood();
    else if(part=="truss_hangers") printable_hood_hangers();
    else if(part=="hood_pole") printable_hood_pole();
    else if(part=="billboard") bb_billboard_for_print();
    else if(part=="billboard_base") bb_backing_for_print();
    else if(part=="billboard_art") bb_art_for_print();
    else if(part=="reflector") rf_reflector();
    else if(part=="reflector_cover") rf_cover();
    else if(part=="page_support") page_support();
    else if(part=="friction_blade") { if(mounting_style=="electronics_box") integrated_electronics_box("friction_blade"); else echo("Standalone friction blade is integral to arm; export arm instead"); }
    // Friction blade is separately printable for either mounting style.
    else if(part=="elec_box" && mounting_style=="electronics_box") integrated_electronics_box("box");
    else if(part=="elec_box_lid" && mounting_style=="electronics_box") integrated_electronics_box("lid");
    else if(part=="elec_box_switch_peg") integrated_electronics_box("switch_peg");
    else if(part=="elec_box_slide_module") integrated_electronics_box("slide_module");
    else if(part=="elec_box_peg") {
        integrated_electronics_box("usb_keeper");
        translate([0,7,0]) integrated_electronics_box("pot_keeper");
    }
    else if(part=="dupont_skirt") dupont_skirt();
    else if(part=="pot_plate") integrated_electronics_box("pot_plate");
    else if(part=="pot_keeper") integrated_electronics_box("pot_keeper");
    else if(part=="usb_keeper") integrated_electronics_box("usb_keeper");
    else if(part=="fit_tests") render_fit_tests();
}

// Printable parts retain their original coordinates. Only assembly uses transforms.
// Arm: X along its length, Y vertical on the assembled face, Z thickness.
// Hood and reflector: native Z is vertical, rotated to assembled +Y.
function assembly_sign_center_x()=(resolved_sign_hooks()[0]+resolved_sign_hooks()[1])/2;
function assembly_sign_center_y() =
    min(
        -assembly_sign_drop(),
        assembly_hood_base_y() - sign_height/2 - (hood_j_hook_type=="double_j" ? hood_double_j_yoke_drop : 0)
    );
function assembly_hood_base_y()=-arm_width/2-assembly_hood_chain_length-hood_rise;
function assembly_center_z()=(nested_body_thickness+nested_cover_thickness)/2;
// Rear bracket face lies on the arm print plane (Z=0).
function billboard_slot_center_z()=(bb_mount_tab_thickness+bb_mount_tab_clearance)/2+bb_bracket_rear_wall;

// Assembly-only registration to the actual socket mouth, not the box envelope.
module assembly_box_position(){
    mouth_x=-plain_length-mounting_tongue_length+box_socket_depth;
    tunnel_half=(box_mount_thick+2*box_mount_clearance)/2;
    if(box_location=="top") {
        socket_x=box_mount_x+1.2+tunnel_half;
        socket_z=box_mount_floor_z+mounting_tongue_width/2+box_mount_clearance;
        translate([mouth_x,-socket_z,assembly_center_z()+socket_x])
            multmatrix([[0,-1,0,0],[0,0,1,0],[-1,0,0,0],[0,0,0,1]]) children();
    } else {
        // Front assembly has no bookshelf arm reference. Keep native box/blade registration.
        children();
    }
}

module position_part(part) {
    if(part=="arm")
        let($assembly_mode=true,
            $assembly_billboard_active=member("billboard",assembly_parts)||member("billboard_base",assembly_parts)||member("billboard_art",assembly_parts))
            render_part(part);
    else if(part=="arm_cover" && mounting_style=="electronics_box")
        translate([0,0,nested_body_thickness+nested_cover_thickness])
            mirror([0,0,1]) mirror([0,1,0]) render_part(part);
    else if(part=="finial_tip")
      translate([arm_reach + arm_width/2 + adapter_length,
               cy(arm_reach),
               0])
        removable_tip();
    else if(part=="finial_top") translate([3,cy(3)+arm_width/2+adapter_length,0]) removable_side(true);
    else if(part=="finial_bottom") translate([3,cy(3)-arm_width/2-adapter_length,0]) removable_side(false);
    else if(part=="sign")
        translate([assembly_sign_center_x(),assembly_sign_center_y(),0]) render_part(part);
    else if(part=="hood")
        translate([assembly_sign_center_x(),assembly_hood_base_y(),assembly_center_z()])
            rotate([-90,0,0]) render_part(part);
    else if(part=="truss_hangers")
        if(hood_j_hook_type=="double_j")
            translate([assembly_sign_center_x(),assembly_hood_base_y(),assembly_center_z()]) rotate([-90,0,0]) double_j_hanger();
        else for(side=[-1,1])
            translate([assembly_sign_center_x(),assembly_hood_base_y(),assembly_center_z()])
                rotate([-90,0,0]) detachable_hanger(side*suspension_spacing/2);
    else if(part=="hood_pole")
        // Two upright poles; their tops engage the two underside hood sockets.
        for(side=[-1,1])
            translate([assembly_sign_center_x()+side*suspension_spacing/2-pole_outer_d/2,
                       assembly_hood_base_y()+truss_bottom()-pole_length+pole_socket_depth/2,
                       assembly_center_z()+pole_outer_d/2])
                rotate([-90,0,0]) detachable_pole();
    else if(part=="billboard")
        translate([billboard_center_x(),assembly_billboard_bottom_y(),
                   billboard_slot_center_z()-bb_base_thickness/2])
            render_part(part);
    else if(part=="billboard_base")
        // Printable XY is already the upright face in the arm's XY plane.
        // Place its lower edge on the arm's upper edge and center thickness in Z.
        translate([billboard_center_x(),assembly_billboard_bottom_y(),
                   billboard_slot_center_z()-bb_base_thickness/2])
            render_part(part);
    else if(part=="billboard_art")
        // Artwork is on the front (-Z) surface of the upright backing.
        translate([billboard_center_x(),
               assembly_billboard_bottom_y()+assembly_art_y_nudge,
               billboard_slot_center_z()+bb_base_thickness/2+assembly_art_front_gap])
            render_part(part);
    else if(part=="reflector" || part=="reflector_cover")
        translate([
          billboard_center_x(),
          - arm_width/2 - insulated_14awg_od/2,
          billboard_slot_center_z()
            + bb_base_thickness/2
            + assembly_art_front_gap
            + max(bb_art_thickness, bb_art_border_thickness)
            + billboard_light_distance
        ])
          render_part(part);
    else if(part=="reflector" || part=="reflector_cover")
        // Wide opening (local Z=0) faces downward along -Y.
        // Local +Y faces the artwork's front (+Z) after installation.
        translate([billboard_center_x(),assembly_reflector_front_y(),
                   (nested_body_thickness+nested_cover_thickness)
                   +rf_roof_depth/2])
            rotate([-90,0,0]) rotate([0,0,180]) render_part(part);
    else if(part=="friction_blade")
        if(mounting_style=="electronics_box") assembly_box_position() render_part(part);
        else echo("Standalone friction blade is integral to arm");
    else if(part=="page_support")
        translate([page_support_position_x,
                   cy(max(0,page_support_position_x))-arm_width/2
                   -page_support_saddle_wall-page_support_foot_thickness-page_support_stem_height,
                   assembly_center_z()])
            multmatrix([[0,0,1,0],[0,1,0,0],[1,0,0,0],[0,0,0,1]])
                render_part(part);
    else if((part=="elec_box" || part=="elec_box_lid") && mounting_style=="electronics_box")
        assembly_box_position() integrated_electronics_box(part=="elec_box" ? "box" : "assembly_lid");
    else render_part(part);
}

function front_modular_assembly()=mounting_style=="electronics_box" && box_location=="front";
function front_assembly_part(p)=member(p,["elec_box","elec_box_lid","friction_blade"]);
module render_assembly() {
    if(front_modular_assembly()) {
        assert(len([for(p=assembly_parts) if(front_assembly_part(p)) p])>0,
            "Front box assembly requires elec_box, elec_box_lid or friction_blade in assembly_parts. The modular square-hitch arm is supplied by the other project.");
        for(part=assembly_parts)
            if(front_assembly_part(part)) position_part(part);
            else echo(str("Front box assembly: skipping ",part,"; only box, lid and friction blade are positioned here. Use the other project's modular arm."));
    } else {
    assert(!(member("billboard",assembly_parts)||member("billboard_base",assembly_parts)||member("billboard_art",assembly_parts)) || has_accessory("billboard"),
           "Billboard assembly needs billboard in arm_accessories for its mounting brackets");
    for(part=assembly_parts) position_part(part);
    if(finial_mount=="square") {
        // Female-to-female barrels: local +Z is the direction away from the arm.
        if(finial_at_tip && (has_accessory("finial") || has_accessory("bird")))
          translate([arm_reach + arm_width/2,cy(arm_reach),
               mount_square_size/2])
          rotate([0,90,0]) universal_adapter();
        if(has_accessory("finial") && finial_at_top) translate([3,cy(3)+arm_width/2,mount_square_size/2])
            rotate([-90,0,0]) universal_adapter();
        if(has_accessory("finial") && finial_at_bottom) translate([3,cy(3)-arm_width/2,mount_square_size/2])
            rotate([90,0,0]) universal_adapter();
        if(finial_at_tip && (has_accessory("finial") || has_accessory("bird")) && !member("finial_tip",assembly_parts)) position_part("finial_tip");
        if(finial_at_top && has_accessory("finial") && !member("finial_top",assembly_parts)) position_part("finial_top");
        if(finial_at_bottom && has_accessory("finial") && !member("finial_bottom",assembly_parts)) position_part("finial_bottom");
    }
    }
}


// ================================================================
// PRINTABLE FIT COUPONS. Crops of actual production modules, not
// separately drawn approximations. Local coupon pieces are spaced
// in XY and brought down to Z=0. Do not add to assembly_parts.
// ================================================================
fit_test_names=["arm_cover","dupont","arm_box","pole_hood",
 "billboard_arm","reflector_cover","led_reflector","led_hood",
 "14awg_reflector","sign_hook_hole","lantern_hole","square_mount","thumbwheel","elec_box_slide","power_connector","reflector_soldering"];
function fit_selected(name)=member("all",fit_tests)||member(name,fit_tests);
function fit_selected_before(i)=i==0 ? 0 : len([for(j=[0:i-1]) if(fit_selected(fit_test_names[j])) j]);
module fit_crop(x,y,z,dx,dy,dz){
    translate([x,y,z]) cube([dx,dy,dz]);
}
module fit_arm_cover(){
    // Mount-side 30 mm of the thick arm and matching cover, print side-by-side.
    translate([plain_length+34,12,0]) intersection(){render_part("arm");fit_crop(-plain_length-34,-mounting_tongue_width,0,30,2*mounting_tongue_width,8);}
    translate([plain_length+34,35,0]) intersection(){render_part("arm_cover");fit_crop(-plain_length-34,-mounting_tongue_width,0,30,2*mounting_tongue_width,8);}
}
module fit_dupont(){
    // A 20 mm window centered on the actual connector recess.
    translate([-connector_x+10,15,0]) intersection(){render_part("arm");fit_crop(connector_x-10,-20,0,20,40,10);}
    translate([-connector_x+10,37,0]) intersection(){render_part("arm_cover");fit_crop(connector_x-10,-20,0,20,40,10);}
}
// Cropped arm plus its cover, both in the same relative position as the assembly.
module fit_assembled_arm_window(x,y,z,dx,dy,dz){
    intersection(){
        union(){render_part("arm"); render_part("arm_cover");}
        fit_crop(x,y,z,dx,dy,dz);
    }
}
module fit_arm_box(){
    // THREE pieces: arm body, arm cover, and the separate box socket coupon.
    // The extra piece next to the arm is intentional. The cover must
    // be fitted to the body to reproduce the completed tongue, including
    // its nesting wall/groove geometry. Print all three separately.
    translate([plain_length+mounting_tongue_length,12,0])
        intersection(){
            render_part("arm");
            fit_crop(-plain_length-mounting_tongue_length,-mounting_tongue_width,0,20,2*mounting_tongue_width,8);
        }
    translate([plain_length+mounting_tongue_length,32,0])
        intersection(){
            render_part("arm_cover");
            fit_crop(-plain_length-mounting_tongue_length,-mounting_tongue_width,0,20,2*mounting_tongue_width,8);
        }
    translate([26,0,0]) integrated_electronics_box("fit_socket");
}
module fit_pole_hood(){
    // This coupon must work independently of the production hood_hook_type.
    // Locally force pole sockets without changing the selected hood style.
    let(hood_hook_type="poles") {
        translate([-suspension_spacing/2+9,9,-truss_bottom()+pole_socket_depth])
            intersection(){sign_hood_geometry();
                fit_crop(suspension_spacing/2-9,-9,truss_bottom()-pole_socket_depth,
                         18,18,truss_height+pole_socket_depth+3);}
        translate([24,0,0]) intersection(){detachable_pole();
            fit_crop(0,0,0,pole_outer_d,pole_outer_d,30);}
    }
}

module fit_billboard_arm(){
    // Both bracket slots and BOTH mating tabs across the complete billboard width.
    // A narrow slice through one bracket cannot test the width tolerance.
    translate([bb_billboard_width/2+bb_mount_tab_projection+6,15,bb_arm_demo_thickness/2])
        intersection(){bb_test_arm();
            fit_crop(-bb_billboard_width/2-bb_mount_tab_projection-5,
                     -bb_arm_demo_depth/2-2,-bb_arm_demo_thickness/2-0.1,
                     bb_billboard_width+2*(bb_mount_tab_projection+5),
                     bb_arm_demo_depth+4,bb_arm_demo_thickness+bb_bracket_height+1);}
    translate([bb_billboard_width/2+bb_mount_tab_projection+6,29,0])
        intersection(){bb_backing_for_print();
            fit_crop(-bb_billboard_width/2-bb_mount_tab_projection-5,-0.1,-0.1,
                     bb_billboard_width+2*(bb_mount_tab_projection+5),
                     bb_mount_tab_height+2,bb_base_thickness+0.2);}
}
module fit_reflector_cover(){
    // Top section of reflector, plus actual snap-on cover.
    translate([35,20,-rf_hood_height+rf_cover_socket_depth+0.5]) intersection(){rf_reflector();fit_crop(-35,-20,rf_hood_height-rf_cover_socket_depth-0.5,70,40,rf_cover_socket_depth+rf_roof_thickness+2);}
    translate([70,20,-rf_hood_height+rf_cover_socket_depth+0.5]) rf_cover();
}
module fit_led_reflector(){
    // Actual reflector LED seat, with roof and lead passages.
    translate([7,7,-rf_hood_height+rf_led_seat_height+1]) intersection(){rf_reflector();fit_crop(-7,-7,rf_hood_height-rf_led_seat_height-1,14,14,rf_roof_thickness+rf_led_seat_height+2);}
}
module fit_led_hood(){
    // Only the production truss and LED collar; omit the hood shell entirely.
    // Apply the same two truss wire passages as sign_hood_geometry().
    translate([12,8,-truss_bottom()+2]) intersection(){
        difference(){
            union(){split_truss(); led_collar();}
            for(side=[-1,1])
                translate([led_x+side*((led_diameter+led_clearance+2*led_socket_wall)/2
                          +truss_wire_hole_offset),0,(truss_bottom()+truss_top())/2])
                    cylinder(d=truss_wire_hole_d,h=truss_height+2,center=true);
        }
        fit_crop(-12,-8,truss_bottom()-2,24,16,truss_height+6);
    }
}
module fit_14awg_reflector(){
    // A single actual flared channel and adjacent reflector wall.
    translate([0,7,0]) intersection(){rf_reflector();fit_crop(0,-7,0,rf_bottom_width/2+4,14,rf_hood_height+rf_roof_thickness+1);}
}
module fit_sign_hook_hole(){
    // Real sign suspension tab (or wire-exit bore in holes mode).
    translate([-resolved_sign_hooks()[0]+8,arm_width/2+sign_hook_drop+8,0]) intersection(){render_part("arm");
        fit_crop(resolved_sign_hooks()[0]-8,-arm_width/2-sign_hook_drop-8,0,16,arm_width+sign_hook_drop+16,7);}
}
module fit_lantern_hole(){
    // Actual arm-end lantern suspension hole.
    translate([-hang_position+8,-cy(hang_position)+10,0])
        fit_assembled_arm_window(hang_position-8,cy(hang_position)-10,0,16,20,7);
}
module fit_reflector_soldering(){
    // Crop the production arm at the mount-side reflector bore; retain full Y/Z geometry.
    if(use_wiring() && has_lighting("billboard")) {
        x=billboard_entry_x(-1);
        translate([15-x,-cy(x)+arm_width/2,0])
            intersection(){
                render_part("arm");
                fit_crop(x-15,-1000,0,30,2000,1000);
            }
    } else echo("reflector_soldering requires electronics_box mounting, wiring and billboard lighting");
}
module fit_coupon(name){
    if(name=="arm_cover") fit_arm_cover();
    else if(name=="dupont") fit_dupont();
    else if(name=="arm_box") fit_arm_box();
    else if(name=="pole_hood") fit_pole_hood();
    else if(name=="billboard_arm") fit_billboard_arm();
    else if(name=="reflector_cover") fit_reflector_cover();
    else if(name=="led_reflector") fit_led_reflector();
    else if(name=="led_hood") fit_led_hood();
    else if(name=="14awg_reflector") fit_14awg_reflector();
    else if(name=="sign_hook_hole") fit_sign_hook_hole();
    else if(name=="lantern_hole") fit_lantern_hole();
    else if(name=="square_mount") fit_square_mount();
    else if(name=="thumbwheel") fit_thumbwheel();
    else if(name=="elec_box_slide") fit_elec_box_slide();
    else if(name=="power_connector") fit_power_connector();
    else if(name=="reflector_soldering") fit_reflector_soldering();
}
module fit_square_mount(){
    // Same 2x2 tongue and female geometry as actual attachments.
    linear_extrude(mount_square_size) union(){square([8,8],center=true);translate([0,4+mount_tongue_length/2]) square([mount_square_size,mount_tongue_length],center=true);}
    translate([17,0,0]) let(adapter_size=mount_square_size,adapter_type="square") universal_adapter();
}
module fit_thumbwheel(){
    integrated_electronics_box("fit_thumbwheel");
}
// Print two small coupons cut from the ACTUAL box socket and blade.
// The blade coupon includes its entire male rail and 3 mm of blade below it.
// Assemble by sliding the male rail upward from the bottom of the socket.
module fit_elec_box_slide(){
    if(friction_length<=0) echo("elec_box_slide fit test requires friction_length > 0");
    else if(mounting_style=="electronics_box") {
        coupon_y=friction_from_front-friction_width/2-3;
        coupon_span=friction_width+6;
        // Production box wall + outward male dovetail, including its top.
        translate([-(box_w-3),-coupon_y,0])
            intersection(){
                integrated_electronics_box("box");
                fit_crop(box_w-3,coupon_y,box_h-friction_slide_height-1,
                         3+friction_v_depth+0.3,coupon_span,friction_slide_height+1);
            }
        // Production female blade mounting block and its transition.
        translate([14-box_w,-coupon_y,friction_slide_height+12-box_h])
            intersection(){
                integrated_electronics_box("friction_blade");
                fit_crop(box_w-0.2,coupon_y,box_h-friction_slide_height-12,
                         friction_v_depth+friction_thickness+1.5,coupon_span,
                         friction_slide_height+12);
            }
    } else echo("elec_box_slide coupon requires electronics_box mounting style");
}
// Real arm tongue and box receiver, cropped for a quick electrical fit test.
// Two separate pieces, printed flat; uses production geometry.
module fit_power_connector(){
    if(use_wiring() && box_power_connector){
        // First 39 mm of the tongue, including female cavity and slack pocket.
        translate([plain_length+mounting_tongue_length+2,15,0])
            intersection(){
                render_part("arm");
                fit_crop(-plain_length-mounting_tongue_length-0.1,
                         -mounting_tongue_width, -0.1,
                         39,2*mounting_tongue_width,box_mount_thick+6);
            }
        // Full socket depth, divider and header pocket, cropped from the actual box.
        translate([32-(box_mount_x+1.2-box_mount_shell), 8, -box_mount_floor_z+box_mount_shell])
            intersection(){
                integrated_electronics_box("box");
                fit_crop((box_mount_x+1.2-box_mount_shell)-1,-0.1,
                         box_mount_floor_z-box_mount_shell-1,
                         box_mount_thick+2*box_mount_clearance+2*box_mount_shell+2,
                         box_socket_depth+box_power_pin_barrier+box_power_header_depth+box_power_header_wall+1,
                         mounting_tongue_width+2*box_mount_clearance+2*box_mount_shell+2);
            }
    } else echo("power_connector fit test requires electronics_box mount and arm_connection_type=dupont");
}
module render_fit_tests(){
    for(i=[0:len(fit_test_names)-1]) if(fit_selected(fit_test_names[i])) {
        n=fit_selected_before(i);
        translate([(n%2)*fit_cell_x+8,floor(n/2)*fit_cell_y+8,0])
            fit_coupon(fit_test_names[i]);
    }
}
// V11.159: Global preview-only measurement grid in world coordinates.
module measurement_grid_2d(){
    e=debug_grid_extent;
    minor=debug_grid_step;
    major=debug_grid_major;
    assert(e>0 && minor>0 && major>0,"Debug grid dimensions must be positive");
    for(i=[-floor(e/minor):floor(e/minor)]) if(i!=0){
        color([0.55,0.55,0.55,0.30]){
            translate([i*minor-0.025,-e,0]) cube([0.05,2*e,0.03]);
            translate([-e,i*minor-0.025,0]) cube([2*e,0.05,0.03]);
        }
    }
    for(i=[-floor(e/major):floor(e/major)]) if(i!=0){
        v=i*major;
        color([0.35,0.35,0.35,0.75]){
            translate([v-0.075,-e,0.04]) cube([0.15,2*e,0.04]);
            translate([-e,v-0.075,0.04]) cube([2*e,0.15,0.04]);
            translate([v+0.3,0.6,0.09]) linear_extrude(0.05) text(str(v),size=1.7);
            translate([0.6,v+0.3,0.09]) linear_extrude(0.05) text(str(v),size=1.7);
        }
    }
    color(debug_grid_plane=="YZ" ? "green" : "red")
        translate([-e,-0.13,0.10]) cube([2*e,0.26,0.05]);
    color(debug_grid_plane=="XY" ? "green" : "blue")
        translate([-0.13,-e,0.10]) cube([0.26,2*e,0.05]);
    color("black") translate([0.6,0.6,0.10]) linear_extrude(0.05) text("0",size=1.7);
}
module measurement_grid(){
    if(debug_grid_plane=="XY") translate([0,0,debug_grid_offset]) measurement_grid_2d();
    else if(debug_grid_plane=="XZ") translate([0,debug_grid_offset,0]) rotate([90,0,0]) measurement_grid_2d();
    else if(debug_grid_plane=="YZ") translate([debug_grid_offset,0,0]) rotate([90,0,90]) measurement_grid_2d();
}
if($preview && debug_grid) %measurement_grid();

validate_configuration();
if(output_part=="assembly") render_assembly();
else render_part(output_part);

// ================================================================
// Integrated electronics box V9. Box and lid use the SAME geometry
// as the standalone V9 file. Box-specific user settings are global; calculated values remain local.
// Output "elec_box" (when mounting_style="electronics_box") or "elec_box_lid".
// ================================================================
module integrated_electronics_box(which="box") {
// V9: calibrated 4.5 mm tongue, 0.40 mm per-side clearance, corrected tapered ribs.
// V8: corrected PCB length, box_wall detent, lid pull tab, and tongue friction ribs.
// V7: Actual recessed V-grooves in both box side walls, with matching
// captured sliding-lid edges. Rear entry, front stop, and lid path preview.
// USB-C alignment and real-world print fit still need testing.
// Bookshelf lamp electronics enclosure V7 — raised solid PCB platform and measured tongue fit
// Matching arm: bookshelf_lamp_arm_v10, mounting_tongue_width=12, arm tongue box_socket_depth=48,
// assembled tongue thickness = 3.5 + 1.0 = 4.5 mm.
// Units mm. Model can be mirrored in slicer for opposite handedness.
// Select "box", "lid", or "layout". Layout is a non-printing fit preview.

// The containing module selects the box or lid

// Overall geometry (X left/right, Y front/back, Z upward)

// Divider is flush with the OUTER right-hand box_wall and drops below box floor
// Width is its extent along the side (Y direction), capped to box length.

// Arm tongue: 90-degree rotation about insertion axis (Y).
// 4.5 mm thickness across X, 12 mm width vertically along Z.

// Battery measured 25.25 x 42 x 10.25

// Charging PCB measured 14.14 x 17.81 x 4.30

// USB-C cutout intentionally adjustable after checking actual connector location


// Lid: slides from rear, 45-degree edge shoulders (first-fit tolerances)
// V7 lid is captured by triangular grooves CUT INTO the side walls.
// Cross-section is a hexagon: widest at mid-height, narrower at both faces.
// Both side faces of the lid enter their respective V grooves from the rear.
lid_mid_z=box_lid_z+box_lid_t/2;
lid_wall=box_wall+box_lid_rail_extra;
vertical_mount=box_location=="front";
slide_x=box_wall+21.3+box_slide_edge+box_slide_back;
slide_max_width=box_w-lid_wall-box_slide_edge-box_slide_back-slide_x;
slide_width=box_slide_width>0 ? min(box_slide_width,slide_max_width) : slide_max_width;
slide_top=box_lid_z-box_slide_lid_gap;
slide_z=box_floor_t;
slide_depth=box_wall+box_slide_edge;
assert(lid_wall-box_lid_groove_depth>=1.2,"Keep at least 1.2 mm behind lid groove");
// The groove starts inside the cavity, so its mouth remains open at the wall face.
// Its apex must stay inside the outer wall; the rear entry must clear the full lip.
lid_groove_mouth_inset=max(0.40,box_lid_clearance+0.20);
lid_groove_z_slack=max(0.12,box_lid_clearance*0.60);
lid_entry_side_slack=max(0.06,box_lid_clearance*0.50);
assert(box_lid_t>0 && box_lid_z>=box_floor_t && box_lid_z+box_lid_t<=box_h,
       "Lid must fit vertically inside the enclosure");
assert(box_lid_groove_depth>box_lid_lip_depth && box_lid_lip_depth>=0,
       "Groove depth must exceed lid lip depth");
assert(box_lid_groove_depth<lid_wall-1.19,
       "Groove cuts through the outer wall (keep at least 0.15 mm)");
assert(box_lid_clearance>=0 && box_lid_slide_gap>=0,
       "Lid clearances must be nonnegative");
assert(box_lid_t>2*lid_groove_z_slack/3,
       "Lid too thin relative to groove vertical clearance");
// The tongue must fit below the lid. The old tunnel was clipped, but its
// opening and friction ribs were not; large values could destroy the groove.
// Anchor the tongue opening at its original location; changing shell thickness
// grows/shrinks the walls around it rather than translating the opening.
mount_tunnel_inner_x=box_mount_x+1.2;
mount_tunnel_outer_x=mount_tunnel_inner_x-box_mount_shell;
mount_tunnel_h=mounting_tongue_width+2*box_mount_clearance;
mount_tunnel_top=box_mount_floor_z+mount_tunnel_h+box_mount_shell;
assert(vertical_mount || (box_mount_floor_z>=box_mount_shell && box_mount_floor_z-box_mount_shell>=0),
       "Mount tunnel shell extends through box floor; reduce floor_z or shell");
assert(vertical_mount || (mount_tunnel_top<=box_lid_z-0.05),
       "Mount tongue + clearance + shell collides with lid/groove: reduce width, clearance, or floor_z; or raise box/lid");
assert(vertical_mount || (box_mount_shell>0 && mount_tunnel_outer_x>=box_wall &&
       mount_tunnel_inner_x+box_mount_thick+2*box_mount_clearance+box_mount_shell<=box_w-box_wall),
       "Mount tunnel exceeds available box width");
assert(vertical_mount || (box_socket_depth>0), "Socket depth must be positive");
assert(vertical_mount || (box_mount_rib_count>=1 && box_mount_rib_ramp>0 && box_mount_rib_width>0),
       "Mount ribs require positive dimensions and at least one station");

// Gap from underside of lid to socket roof (tongue tunnel ends at box_lid_z-0.3)
// Wall-mounted snap bump and cover hole, as on electronics_base V21.
entry_bump_y=box_l-box_wall/2; // original rear box_wall, at fully closed position

// Detachable exterior friction blade: print with output_part="friction_blade".
// Vertical slide in the outside +X wall, with an integral closed top.
// One broad, vertically sliding dovetail. Female socket is cut INTO the
// enclosure's +X wall. The undercut is wider than the entry throat.
// Bottom is open for insertion; the solid material above the cut is the stop.
// V11.100: male dovetail is integral to the OUTSIDE of the box wall.
// Its top is flush with the box top. Wider at the outer end to lock
// into the female undercut in the removable blade mounting block.
module box_friction_socket(){
  if(friction_length>0)
    translate([0,0,box_h-friction_slide_height])
      linear_extrude(height=friction_slide_height)
        polygon([
          [box_w-0.04,friction_from_front-friction_rail_width/2+0.6],
          [box_w+friction_v_depth,friction_from_front-friction_rail_width/2],
          [box_w+friction_v_depth,friction_from_front+friction_rail_width/2],
          [box_w-0.04,friction_from_front+friction_rail_width/2-0.6]
        ]);
}
// Blade has a thicker female mounting block; all extra thickness is
// outside the box, below the common upper reference plane. A sloping
// underside blends the mount into the original thin flexible blade.
module box_friction_blade(){
  if(friction_length>0){
    fit=friction_v_clearance;
    x0=box_w+0.04;
    block_t=friction_v_depth+friction_thickness+0.9;
    z0=box_h-friction_slide_height;
    transition_h=min(10,friction_length/3);
    difference(){
      union(){
        // Flexible blade: same thickness as V93, extending below box.
        translate([x0,friction_from_front-friction_width/2,-friction_length])
          cube([friction_thickness,friction_width,friction_length+z0]);
        // Female mounting block, top flush with box top.
        translate([x0,friction_from_front-friction_width/2,z0])
          cube([block_t,friction_width,friction_slide_height]);
        // Extra material tapers away on the OUTER face only.
        hull(){
          translate([x0,friction_from_front-friction_width/2,z0-0.05])
            cube([block_t,friction_width,0.05]);
          translate([x0,friction_from_front-friction_width/2,z0-transition_h])
            cube([friction_thickness,friction_width,0.05]);
        }
      }
      // Matching female undercut. Cut through the top and bottom of
      // the mounting block for a vertical sliding engagement.
      translate([0,0,z0-0.1])
        linear_extrude(height=friction_slide_height+0.2)
          polygon([
            [box_w-0.3,friction_from_front-friction_rail_width/2+0.6-fit],
            [box_w+friction_v_depth+fit,friction_from_front-friction_rail_width/2-fit],
            [box_w+friction_v_depth+fit,friction_from_front+friction_rail_width/2+fit],
            [box_w-0.3,friction_from_front+friction_rail_width/2-0.6+fit]
          ]);
    }
  }
}
// Two optional dividers on the floor, each with two semicircular wire channels.
module interior_dividers(){
  if(divider_x>0)
    difference(){
      translate([divider_x-divider_thickness/2,box_wall,box_floor_t])
        cube([divider_thickness,box_l-2*box_wall,box_lid_z-box_floor_t-0.4]);
      for(t=[0.25,0.75])
        translate([divider_x,box_wall+(box_l-2*box_wall)*t,box_floor_t])
          rotate([0,90,0]) cylinder(d=divider_wire_d,h=divider_thickness+0.2,center=true,$fn=32);
    }
  if(divider_y>0)
    difference(){
      translate([box_wall,divider_y-divider_thickness/2,box_floor_t])
        cube([box_w-2*box_wall,divider_thickness,box_lid_z-box_floor_t-0.4]);
      for(t=[0.25,0.75])
        translate([box_wall+(box_w-2*box_wall)*t,divider_y,box_floor_t])
          rotate([90,0,0]) cylinder(d=divider_wire_d,h=divider_thickness+0.2,center=true,$fn=32);
    }
}

// Solid tongue tunnel is deliberately isolated from battery compartment.
// Its horizontal roof may need bridging/support depending on printer.
// V9: tapered contact ribs. Projection is measured from the tunnel box_wall,
// NOT from the nominal tongue surface. 0.20 mm ribs with 0.40 mm
// clearance leave 0.20 mm nominal gap per side.
module tunnel_friction_ribs(){
  eps=0.06;
  tw=box_mount_thick+2*box_mount_clearance;
  th=mounting_tongue_width+2*box_mount_clearance;
  length=2*box_mount_rib_ramp+box_mount_rib_width;
  // Each rib is a pair of ramp hulls and a constant-height plateau.
  module x_rib(xwall, direction, yy){
    z0=box_mount_floor_z+1;
    zh=th-2;
    module section(y, depth){
      translate([direction>0 ? xwall-eps : xwall-depth, y, z0])
        cube([depth+eps,0.06,zh]);
    }
    hull(){ section(yy,eps); section(yy+box_mount_rib_ramp,box_mount_rib_projection); }
    section(yy+box_mount_rib_ramp,box_mount_rib_projection);
    hull(){ section(yy+box_mount_rib_ramp+box_mount_rib_width-0.06,box_mount_rib_projection);
            section(yy+length-0.06,eps); }
    translate([direction>0 ? xwall-eps : xwall-box_mount_rib_projection,
               yy+box_mount_rib_ramp, z0])
      cube([box_mount_rib_projection+eps,box_mount_rib_width,zh]);
  }
  module z_rib(zwall,direction,yy){
    x0=mount_tunnel_inner_x+0.6;
    xw=tw-1.2;
    module section(y,depth){
      translate([x0,y,direction>0 ? zwall-eps : zwall-depth])
        cube([xw,0.06,depth+eps]);
    }
    hull(){section(yy,eps);section(yy+box_mount_rib_ramp,box_mount_rib_projection);}
    hull(){section(yy+box_mount_rib_ramp+box_mount_rib_width-0.06,box_mount_rib_projection);
           section(yy+length-0.06,eps);}
    translate([x0,yy+box_mount_rib_ramp,
               direction>0 ? zwall-eps : zwall-box_mount_rib_projection])
      cube([xw,box_mount_rib_width,box_mount_rib_projection+eps]);
  }
  // Rear station only: front remains a loose guide.
  // For short sockets, omit ribs if there is not room for their ramps.
  if(box_socket_depth >= length+0.3) {
    yy=box_socket_depth-length-0.2;
    x_rib(mount_tunnel_inner_x, 1, yy);
    x_rib(mount_tunnel_inner_x+tw, -1, yy);
    z_rib(box_mount_floor_z, 1, yy);
    z_rib(box_mount_floor_z+th, -1, yy);
  }
}
module entry_wall_bump(){
  // A clipped spherical cap rises from the EXISTING lower rear entry lip.
  // It is flush with the box_wall's front/back faces, no floating support blocks.
  intersection(){
    translate([box_w/2,entry_bump_y,box_lid_z-box_entry_bump_d/2+box_entry_bump_depth])
      sphere(d=box_entry_bump_d);
    translate([box_w/2-box_entry_bump_d,box_l-box_wall,box_lid_z-0.4])
      cube([2*box_entry_bump_d,box_wall,box_entry_bump_d]);
  }
}
// Header spacer enters from INSIDE the box, behind a 2 mm divider.
// Only the metal pins extend into the arm socket (8 mm exposed).
module box_power_header_holder(){
  cx=mount_tunnel_inner_x+(box_mount_thick+2*box_mount_clearance)/2;
  cz=box_mount_floor_z+(mounting_tongue_width+2*box_mount_clearance)/2;
  w=box_power_header_thick+2*box_power_header_fit;
  h=box_power_header_width+2*box_power_header_fit;
  d=box_power_header_depth+box_power_header_fit;
  wall=box_power_header_wall;
  barrier_y=box_socket_depth;
  cavity_y=barrier_y+box_power_pin_barrier;
  difference(){
    translate([cx-w/2-wall,barrier_y,cz-h/2-wall])
      cube([w+2*wall,box_power_pin_barrier+d+wall,h+2*wall]);
    // Full header-spacer pocket behind the divider.
    translate([cx-w/2,cavity_y,cz-h/2])
      cube([w,d+wall+0.10,h]);
    // Two holes through the divider, 2.54 mm center spacing.
    for (dz=[-box_power_pin_pitch/2,box_power_pin_pitch/2])
      translate([cx,barrier_y-0.10,cz+dz])
        rotate([-90,0,0])
          cylinder(d=box_power_pin_hole_d,h=box_power_pin_barrier+0.20,$fn=24);
  }
}

// Keep full insertion depth, but only enclose the first and last 5 mm.
// At 10 mm or less the shell is continuous.
module tongue_tunnel(){
  tunnel_w=box_mount_thick+2*box_mount_clearance;
  tunnel_h=mounting_tongue_width+2*box_mount_clearance;
  contact=min(5,box_socket_depth/2);
  module shell_segment(y0,len){
    difference(){
      translate([mount_tunnel_outer_x,y0,box_mount_floor_z-box_mount_shell])
        cube([tunnel_w+2*box_mount_shell,len,tunnel_h+2*box_mount_shell]);
      translate([mount_tunnel_inner_x,y0-0.1,box_mount_floor_z])
        cube([tunnel_w,len+0.2,tunnel_h]);
      // Wiring exit only at the rear of the socket.
      translate([mount_tunnel_inner_x+tunnel_w/2-2,box_socket_depth-0.1,
                 box_mount_floor_z+0.4])
        cube([4,2.5,tunnel_h-0.8]);
    }
  }
  if(box_socket_depth<=10)
    shell_segment(0,box_socket_depth+2);
  else {
    shell_segment(0,contact);
    shell_segment(box_socket_depth-contact,contact+2);
  }
}

// The shared cradle supplies the USB/pot mounting and keeper geometry.
// Extrude an X-Z polygon along +Y (rotate the extrusion axis).
module xz_along_y(points, y_start, length){
  translate([0,y_start,0]) rotate([-90,0,0])
    linear_extrude(height=length)
      polygon(points=[for (p=points) [p[0],-p[1]]]);
}

// Female V pockets: triangular cut, from rear to just behind front box_wall.
// Opening is wider vertically than the mating lid profile to leave clearance.
module side_grooves(){
  for(left=[true,false]){
    x=left ? lid_wall : box_w-lid_wall;
    dir=left ? -1 : 1;
    xz_along_y([
      [x-dir*lid_groove_mouth_inset,box_lid_z-lid_groove_z_slack],
      [x+dir*box_lid_groove_depth,lid_mid_z],
      [x-dir*lid_groove_mouth_inset,box_lid_z+box_lid_t+lid_groove_z_slack]
    ],box_wall,box_l-box_wall+0.1);
  }
}

// Lid cross-section: narrow at faces, wider at its center to lock into grooves.
// The lid is a single solid extruded along the Y sliding direction.
module lid_plate(){
  xl=lid_wall+box_lid_clearance;
  xr=box_w-lid_wall-box_lid_clearance;
  xz_along_y([
    [xl,box_lid_z],
    [xr,box_lid_z],
    [box_w-lid_wall+box_lid_lip_depth,lid_mid_z],
    [xr,box_lid_z+box_lid_t],
    [xl,box_lid_z+box_lid_t],
    [lid_wall-box_lid_lip_depth,lid_mid_z]
  ],box_wall+box_lid_slide_gap,box_l-box_wall-box_lid_slide_gap);
}


module lid_in_box(){
  // Full-width sliding lid now reaches the box's rear outer face (Y=box_l).
  // Previously only a narrow detent bridge reached that face, leaving the
  // visible lid plate short of the box by the rear wall thickness.
  difference(){
    lid_plate();
    // Rear-wall retaining bump; retain its existing position and diameter.
    translate([box_w/2,entry_bump_y,box_lid_z-0.05])
      cylinder(d=box_entry_hole_d,h=box_lid_t+0.1,$fn=32);
    // Flat-head screwdriver pry slot near the opposite (front) end, through the lid.
    translate([box_w/2-box_lid_driver_slot_l/2,
               box_wall+3.5-box_lid_driver_slot_w/2,box_lid_z-0.05])
      cube([box_lid_driver_slot_l,box_lid_driver_slot_w,box_lid_t+0.1]);
  }
}

// Front configuration: the USB/rear wall becomes the upper face after rotation.
// Reuse the production receiver, ribs and electrical barrier at a new 90-degree
// mounting station on the opposite (-X) side, near the bottom of the vertical box.
// The receiver is additionally rotated 90 degrees about X.
module front_socket_station(){
  // Socket axis points inward from the X=0 wall. In the upright box,
  // this is directly below the USB/thumbwheel cradle, not outside the box.
  // Position the receiver outer shell flush against the inside of the
  // original Y=0 end wall (the bottom wall in front orientation).
  // After these rotations, local +Z maps to original -Y.
  // Include the full local Z envelope so the shell reaches Y=box_wall.
  translate([0.0,box_wall+box_mount_floor_z+mounting_tongue_width+2*box_mount_clearance+box_mount_shell,box_floor_t+box_mount_thick+2*box_mount_clearance+box_mount_shell])
    rotate([90,0,0]) rotate([0,0,-90])
      translate([-mount_tunnel_inner_x,0,0]) children();
}
module front_socket_mouth(){
  front_socket_station()
    translate([mount_tunnel_inner_x,-0.2,box_mount_floor_z])
      cube([box_mount_thick+2*box_mount_clearance,box_wall+0.4,
            mounting_tongue_width+2*box_mount_clearance]);
}
module front_socket_parts(){
  front_socket_station(){
    tongue_tunnel();
    tunnel_friction_ribs();
    if(box_power_connector){
      // Retain production pin barrier and header pocket at the new socket.
      difference(){
        translate([mount_tunnel_outer_x,box_socket_depth,box_mount_floor_z-box_mount_shell])
          cube([box_mount_thick+2*box_mount_clearance+2*box_mount_shell,
                box_power_pin_barrier,
                mounting_tongue_width+2*box_mount_clearance+2*box_mount_shell]);
        for(dz=[-box_power_pin_pitch/2,box_power_pin_pitch/2])
          translate([mount_tunnel_inner_x+(box_mount_thick+2*box_mount_clearance)/2,
                     box_socket_depth-0.1,
                     box_mount_floor_z+(mounting_tongue_width+2*box_mount_clearance)/2+dz])
            rotate([-90,0,0]) cylinder(d=box_power_pin_hole_d,h=box_power_pin_barrier+0.2,$fn=24);
      }
      box_power_header_holder();
    }
  }
}
// Reverse only the front electronics box about its own mid-height.
// Keep the same world-space vertical extent so the unmodified friction
// blade's female catch remains at its original height and position.
module front_orientation_transform(){
  if(front_box_orientation=="usb_down")
    translate([0,0,2*front_shelf_drop+box_l]) mirror([0,0,1]) children();
  else children();
}
// The box stands vertically; the USB end points upward, lid toward the books.
module front_box_body(){
  translate([0,box_h,front_shelf_drop]) rotate([90,0,0]) box_body();
  front_bottom_male();
}
module front_box_lid(){
  // The production lid remains unchanged in section; orient for vertical box.
  translate([0,box_h,front_shelf_drop]) rotate([90,0,0]) lid_in_box();
}
// Dovetail on underside of the vertical box, with rearward widening.
// Slides into the thicker female block at the top of the L support.
module front_bottom_male(){
  // Horizontally centered on the external back wall. In USB-down mode
  // place the rail at the *original* bottom, so rotating the box brings
  // it to the same world-space top catch position as USB-up.
  if(front_blade_enabled)
    translate([box_w/2,box_h+friction_v_depth/2-0.3,
               front_shelf_drop +
               (front_box_orientation=="usb_down" ? 0 : box_l-front_dovetail_catch_height)])
      linear_extrude(height=front_dovetail_catch_height)
        polygon([[-front_dovetail_width/2,-friction_v_depth/2],
                 [front_dovetail_width/2,-friction_v_depth/2],
                 [front_dovetail_width/2+0.6,friction_v_depth/2],
                 [-front_dovetail_width/2-0.6,friction_v_depth/2]]);
}
// Rectangular support, with its X edge aligned to X=0 of the box.
// The female dovetail stays at the original box-relative X/Y/Z position.
// No foot, decorative cutout, or separately raised mounting boss.
// Scale to usable blade width only, preserving the SVG aspect ratio.
// Rotate first, then size by width only; never auto-fit height to the visible
// region. The user controls scale; SVG aspect ratio is preserved.
module front_blade_svg_2d(w,h){
  assert(blade_svg_scale>0 && blade_svg_scale<=100, "blade_svg_scale must be between 0 and 100");
  assert(blade_svg_rotation==0 || blade_svg_rotation==90 || blade_svg_rotation==180 || blade_svg_rotation==-90,
         "SVG rotation must be 0, 90, 180 or -90");
  translate([blade_svg_horizontal_offset,blade_svg_vertical_offset])
  offset(delta=blade_svg_line_adjustment)
    resize([w*blade_svg_scale/100,0],auto=true)
      if(blade_svg_flip_horizontal)
        mirror([1,0,0])
          rotate(blade_svg_rotation)
            offset(delta=blade_svg_cleanup)
              import(blade_svg_file,center=true);
      else
        rotate(blade_svg_rotation)
          offset(delta=blade_svg_cleanup)
            import(blade_svg_file,center=true);
}

// A convex outer envelope of the actual artwork, not the whole blade rectangle.
// Shrink it slightly so retained outer strokes overlap the full-thickness frame.
module front_blade_svg_window_2d(w,h){
  offset(delta=-blade_svg_frame_overlap)
    hull()
      front_blade_svg_2d(w,h);
}

// Window boundary is independent of SVG scale in rectangle mode.
// The rectangle spans the usable exposed blade area, with a slight overlap
// into its frame. The original convex-hull contour remains the default.
function svg_opening_override() = svg_opening_width>0 && svg_opening_height>0;
module front_blade_window_2d(w,h){
  assert(blade_svg_window_shape=="contour" || blade_svg_window_shape=="rectangle",
         "blade_svg_window_shape must be contour or rectangle");
  if(svg_opening_override()){
    k=min(1,w/svg_opening_width,h/svg_opening_height);
    echo(svg_opening_actual=[svg_opening_width*k,svg_opening_height*k]);
    square([svg_opening_width*k,svg_opening_height*k],center=true);
  } else if(blade_svg_window_shape=="rectangle")
    square([w-2*blade_svg_frame_overlap,h-2*blade_svg_frame_overlap],center=true);
  else
    front_blade_svg_window_2d(w,h);
}

// Put 2D SVG shapes on the blade's X/Z face.
module front_blade_svg_window_solid(cx,cy,cz,w,h,thick,plate_bottom){
  intersection(){
    translate([cx,cy,cz]) rotate([90,0,0])
      linear_extrude(height=thick)
        front_blade_window_2d(w,h);
    // The decoration must not reach above the box bottom or below the shelf.
    translate([blade_svg_margin,cy-thick-0.01,blade_visible_bottom(plate_bottom)])
      cube([box_w-2*blade_svg_margin,thick+0.02,blade_visible_height(plate_bottom)]);
  }
}

// The SVG lives in the X/Z plane. Extrusion is directed into the plate
// from its outer (+Y) face, so thinner ornament shares the back face.
module front_blade_svg_solid(cx,cy,cz,w,h,thick,plate_bottom){
  intersection(){
    translate([cx,cy,cz]) rotate([90,0,0])
      linear_extrude(height=thick)
        front_blade_svg_2d(w,h);
    translate([blade_svg_margin,cy-thick-0.01,blade_visible_bottom(plate_bottom)])
      cube([box_w-2*blade_svg_margin,thick+0.02,blade_visible_height(plate_bottom)]);
  }
}

// Shared decoration boundaries for SVG and text. The blade extends below
// Z=0; use its actual bottom, not the shelf plane, as the lower boundary.
// Keep vertical clearance independent of horizontal margins.
function blade_visible_bottom(plate_bottom) = plate_bottom+blade_vertical_clearance;
function blade_visible_top() = front_shelf_drop-blade_vertical_clearance;
function blade_visible_height(plate_bottom) = blade_visible_top()-blade_visible_bottom(plate_bottom);
function blade_visible_center(plate_bottom) = (blade_visible_top()+blade_visible_bottom(plate_bottom))/2;

// DEBUG ONLY: translucent OpenSCAD background geometry, not part of any STL.
// Coordinates are in physical millimeters, origin at lower-left of the
// usable rectangle, matching the planned manual-bridge coordinate system.
// Grid is on the outward (+Y) face of the blade.  Labels every 10 mm.
module front_blade_debug_grid(plate_bottom,base_y){
  w=box_w-2*blade_svg_margin;
  h=blade_visible_height(plate_bottom);
  step=blade_svg_grid_step;
  assert(step>0,"blade_svg_grid_step must be positive");
  if($preview && blade_svg_debug_grid && blade_decoration=="svg")
    %translate([blade_svg_margin,base_y+front_blade_thickness+0.5,
                blade_visible_bottom(plate_bottom)])
      rotate([90,0,0])
        linear_extrude(height=0.12)
          union(){
            // A thin boundary identifies the exact usable rectangle.
            difference(){
              square([w,h]);
              translate([0.25,0.25]) square([w-0.5,h-0.5]);
            }
            for(x=[0:step:w]){
              translate([x-0.055,0]) square([0.11,h]);
              if(x>0 && x<w && (x%10)<0.01)
                translate([x+0.4,1]) text(str(x),size=1.7);
            }
            for(z=[0:step:h]){
              translate([0,z-0.055]) square([w,0.11]);
              if(z>0 && z<h && (z%10)<0.01)
                translate([0.6,z+0.35]) text(str(z),size=1.7);
            }
          }
}

// Manual retained-material bridges. Coordinates match the debug grid:
// x from the usable rectangle's left edge, z from its bottom edge, in mm.
// Each bridge is a rounded capsule extruded in the blade's X/Z plane.
module front_blade_manual_bridges(plate_bottom,base_y){
  usable_w=box_w-2*blade_svg_margin;
  usable_h=blade_visible_height(plate_bottom);
  if(blade_svg_mode=="keep_lines" && len(blade_svg_bridges)>0)
    intersection(){
      translate([blade_svg_margin,base_y+blade_svg_ornament_thickness,
                 blade_visible_bottom(plate_bottom)])
        rotate([90,0,0])
          linear_extrude(height=blade_svg_ornament_thickness)
            intersection(){
              square([usable_w,usable_h]);
              union(){
                for(b=blade_svg_bridges){
                  assert(len(b)==5,"Bridge requires [x1,z1,x2,z2,width]");
                  assert(b[4]>0,"Bridge width must be positive");
                  hull(){
                    translate([b[0],b[1]]) circle(d=b[4],$fn=20);
                    translate([b[2],b[3]]) circle(d=b[4],$fn=20);
                  }
                }
              }
            }
      translate([0,base_y-0.01,plate_bottom])
        cube([front_blade_depth,front_blade_thickness+0.02,front_shelf_drop+box_l-plate_bottom]);
    }
}

// Decoration section: from the actual blade bottom to the box underside.
// The blade outside the SVG convex envelope remains full thickness.
module front_blade_decorated_plate(plate_bottom,base_y,catch_bottom){
  exposed_h=blade_visible_height(plate_bottom);
  usable_w=box_w-2*blade_svg_margin;
  usable_h=exposed_h;
  cx=box_w/2;
  cz=blade_visible_center(plate_bottom);
  assert(blade_vertical_clearance>=0 && blade_svg_margin>=0 && usable_w>0 && usable_h>0,
         "SVG margin leaves no exposed blade area");
  assert(blade_svg_ornament_thickness>0 && blade_svg_ornament_thickness<=front_blade_thickness,
         "SVG ornament thickness must be within plate thickness");
  assert(blade_svg_frame_overlap>=0 && 2*blade_svg_frame_overlap<min(usable_w,usable_h),
         "SVG frame overlap is too large");
  front_blade_debug_grid(plate_bottom,base_y);
  if(svg_opening_override()){
    difference(){
      translate([0,base_y,plate_bottom])
        cube([front_blade_depth,front_blade_thickness,front_shelf_drop+box_l-plate_bottom]);
      front_blade_svg_window_solid(cx,base_y+front_blade_thickness+0.1,cz,
                                  usable_w,usable_h,front_blade_thickness+0.2,plate_bottom);
    }
  } else if(blade_svg_mode=="cut_lines") {
    difference(){
      translate([0,base_y,plate_bottom])
        cube([front_blade_depth,front_blade_thickness,front_shelf_drop+box_l-plate_bottom]);
      // Cut right through the plate, without touching the reinforced zone.
      front_blade_svg_solid(cx,base_y+front_blade_thickness+0.1,cz,
                            usable_w,usable_h,front_blade_thickness+0.2,plate_bottom);
    }
  } else if(blade_svg_mode=="keep_lines") {
    union(){
      difference(){
        translate([0,base_y,plate_bottom])
          cube([front_blade_depth,front_blade_thickness,front_shelf_drop+box_l-plate_bottom]);
        // Cut either the fitted contour or a fixed rectangle (user selection).
        front_blade_svg_window_solid(cx,base_y+front_blade_thickness+0.1,cz,
                                     usable_w,usable_h,front_blade_thickness+0.2,plate_bottom);
      }
      front_blade_manual_bridges(plate_bottom,base_y);
      // Slightly larger artwork permits an overlap at its extrema. This
      // cannot connect SVG components which are intrinsically isolated.
      intersection(){
        front_blade_svg_solid(cx,base_y+blade_svg_ornament_thickness,cz,
                              usable_w,
                              usable_h,
                              blade_svg_ornament_thickness,plate_bottom);
        translate([0,base_y-0.01,plate_bottom])
          cube([front_blade_depth,front_blade_thickness+0.02,front_shelf_drop+box_l-plate_bottom]);
      }
    }
  } else {
    assert(false,"blade_svg_mode must be keep_lines or cut_lines");
  }
}

// Text cutouts use the same visible zone as SVG, but are independent.
// A 90/-90 degree rotation turns each entry into a vertical column.
// Zero degrees stacks entries as horizontal lines.
module front_blade_text_2d(usable_w,usable_h){
  n=len(blade_text_lines);
  assert(n>0,"blade_text_lines must contain at least one string");
  assert(blade_text_rotation==0 || blade_text_rotation==90 || blade_text_rotation==-90,
         "blade_text_rotation must be 0, 90, or -90");
  assert(blade_text_size>0 && blade_text_spacing>=0,"Invalid blade text sizing");
  assert(usable_w>0 && usable_h>0,"Blade text margins leave no room");
  vertical=blade_text_rotation!=0;
  cross=vertical ? usable_w : usable_h;
  step=cross/n;
  assert(step>blade_text_spacing,"Not enough room for blade text lines");
  // Each entry gets its own lane and is uniformly fitted to both bounds.
  // Users adjust blade_text_size if a line is too long.
  for(i=[0:n-1])
    if(len(blade_text_lines[i])>0)
      translate(vertical ? [-cross/2+(i+0.5)*step,0]
                         : [0,cross/2-(i+0.5)*step])
        // Keep the font size under user control; do not stretch or fit text.
        rotate(blade_text_rotation)
          text(blade_text_lines[i],size=blade_text_size,
               font=blade_text_font,halign="center",valign="center");
}

module front_blade_text_cutouts(plate_bottom,base_y,catch_bottom){
  usable_w=box_w-2*blade_text_margin;
  usable_h=blade_visible_height(plate_bottom);
  cx=box_w/2;
  cz=blade_visible_center(plate_bottom);
  difference(){
    translate([0,base_y,plate_bottom])
      cube([front_blade_depth,front_blade_thickness,front_shelf_drop+box_l-plate_bottom]);
    intersection(){
      translate([cx,base_y+front_blade_thickness+0.1,cz])
        rotate([90,0,0])
          linear_extrude(height=front_blade_thickness+0.2)
            front_blade_text_2d(usable_w,usable_h);
      translate([blade_text_margin,base_y-0.11,blade_visible_bottom(plate_bottom)])
        cube([box_w-2*blade_text_margin,front_blade_thickness+0.22,blade_visible_height(plate_bottom)]);
    }
  }
}

module front_l_support(){
  if(front_blade_enabled){
    fit=friction_v_clearance;
    plate_top=front_shelf_drop+box_l;
    plate_bottom=42+box_l-front_blade_height; // fixed shelf-relative bottom; 42 is original nominal drop
    catch_bottom=plate_top-front_dovetail_catch_height;
    // The front edge stays at X=0. The rear edge is user-controlled.
    // Plate is thin in Y; the extra thickness for the female catch is
    // added only behind the mounting region and tapered downward.
    base_y=box_h-0.1;
    mount_extra=max(0,friction_v_depth+2*fit+0.9-front_blade_thickness);
    reinforced_depth=box_w; // stop at rear edge of box; rest stays flexible
    assert(front_blade_thickness>0 && front_blade_taper>=0 && front_dovetail_width>0 && front_dovetail_width+1.2+2*fit<box_w, "Invalid front blade thickness, taper or rail width");
    assert(front_blade_depth>=box_w,
           "front_blade_depth must be at least box_w");
    assert(plate_top-plate_bottom>=front_dovetail_catch_height+(mount_extra>0?front_blade_taper:0),
           "front_blade_height is too short for the dovetail and taper");
    difference(){
      union(){
        assert(blade_decoration=="none" || blade_decoration=="svg" || blade_decoration=="text",
               "blade_decoration must be none, svg, or text");
        if(blade_decoration=="text")
          front_blade_text_cutouts(plate_bottom,base_y,catch_bottom);
        else if(blade_decoration=="svg" || svg_opening_override())
          front_blade_decorated_plate(plate_bottom,base_y,catch_bottom);
        else
          translate([0,base_y,plate_bottom])
            cube([front_blade_depth,front_blade_thickness,front_shelf_drop+box_l-plate_bottom]);
        // Reinforcement ends at the rear edge of the box (X=box_w).
        if(mount_extra>0) translate([0,base_y+front_blade_thickness,catch_bottom])
          cube([reinforced_depth,mount_extra,front_dovetail_catch_height]);
        // Gentle transition from thick catch to flexible plate.
        if(mount_extra>0 && front_blade_taper>0) hull(){
          translate([0,base_y+front_blade_thickness,
                     catch_bottom-front_blade_taper])
            cube([reinforced_depth,0.01,0.01]);
          translate([0,base_y+front_blade_thickness,catch_bottom])
            cube([reinforced_depth,mount_extra,0.01]);
        }
      }
      // Keep female groove at the original absolute box-relative location.
      translate([box_w/2,box_h-0.3-fit,catch_bottom-0.1])
        linear_extrude(height=front_dovetail_catch_height+0.2)
          polygon([[-front_dovetail_width/2-fit,0],
                   [front_dovetail_width/2+fit,0],
                   [front_dovetail_width/2+0.6+fit,friction_v_depth+2*fit],
                   [-front_dovetail_width/2-0.6-fit,friction_v_depth+2*fit]]);
    }
  }
}
// V172: Base V128 DP cradle, rotated to the installed top face.
dp_x=2.5; dp_z=5.24; dp_clearance=0.4; dp_female_depth=11.5; dp_divider=2; dp_wall=1.8; dp_floor=1.8; dp_roof=1.8;
dp_cavity=dp_female_depth;
dp_inner_x=dp_x+2*dp_clearance;
dp_inner_z=dp_z+2*dp_clearance;
dp_outer_x=dp_inner_x+2*dp_wall;
dp_outer_z=dp_inner_z+dp_floor+dp_roof;
dp_header_w=2.50+2*0.20;
dp_header_h=5.10+2*0.20;
dp_header_d=2.50+0.20;
dp_header_wall=0.80;
dp_length=dp_cavity+dp_divider+dp_header_d+dp_header_wall;
module dp_cradle(){
    cx=dp_outer_x/2;
    cz=dp_floor+dp_inner_z/2;
    difference(){
        union(){
            cube([dp_outer_x,dp_cavity+dp_divider,dp_outer_z]);
            translate([cx-dp_header_w/2-dp_header_wall,dp_cavity+dp_divider-0.01,cz-dp_header_h/2-dp_header_wall])
                cube([dp_header_w+2*dp_header_wall,dp_header_d+dp_header_wall+0.01,dp_header_h+2*dp_header_wall]);
        }
        translate([dp_wall,-0.01,dp_floor]) cube([dp_inner_x,dp_cavity+0.01,dp_inner_z]);
        translate([cx-dp_header_w/2,dp_cavity+dp_divider,cz-dp_header_h/2])
            cube([dp_header_w,dp_header_d+dp_header_wall+0.1,dp_header_h]);
        for(dz=[-1.27,1.27]) translate([cx,dp_cavity-0.1,cz+dz])
            rotate([-90,0,0]) cylinder(d=0.8,h=dp_divider+0.2,$fn=24);
    }
}


module vertical_station(){
  if(front_box_orientation=="usb_down") children();
  else translate([0,box_l,0]) mirror([0,1,0]) children();
}
// Modular Base V137 top interface: 5 mm tongue, 0.20 mm clearance per side,
// 11 mm insertion, 11 mm outer block, adjacent DP cradle with zero gap.
// Local Y is insertion direction. Local +X points toward the books.
hitch_outer=11;
hitch_open=5.4;
hitch_depth=11;
hitch_floor=3;
hitch_cx=box_mount_x+1.2+hitch_open/2; // preserve the original opening-edge reference
hitch_cz=box_h/2;
hitch_dp_x=hitch_cx+hitch_outer/2;
module vertical_socket(){
  assert(hitch_cx-hitch_outer/2>=box_wall && hitch_dp_x+dp_outer_x<=box_w-box_wall,
    str("Front modular hitch/connector outside usable box width: box_mount_x=",box_mount_x," mm, box_w=",box_w," mm. Allowed box_mount_x range: ",box_wall+hitch_outer/2-1.2-hitch_open/2," to ",box_w-box_wall-dp_outer_x-hitch_outer/2-1.2-hitch_open/2," mm. Adjust box_mount_x or increase box_w."));
  assert(hitch_cz-max(hitch_outer,dp_outer_z)/2>=box_floor_t && hitch_cz+max(hitch_outer,dp_outer_z)/2<=box_lid_z-0.05,
    str("Front modular hitch/connector collide with floor or lid at box_h=",box_h," mm. Increase box_h or reduce lid/floor thickness."));
  assert(box_l>max(hitch_depth+hitch_floor,dp_length)+box_wall,
    str("Front modular hitch/connector exceed box_l=",box_l," mm. Increase box_l to accommodate the 11 mm hitch and ",dp_length," mm connector cradle."));
  assert(front_box_orientation!="usb_up" || hitch_cx-hitch_outer/2>=box_wall+21.3,
    str("USB-up front box: square hitch overlaps the USB/thumbwheel cradle at box_mount_x=",box_mount_x," mm. Set box_mount_x to at least ",box_wall+21.3+hitch_outer/2-1.2-hitch_open/2," mm, increase box_w if necessary, or select front_box_orientation=usb_down."));
  assert(front_box_orientation!="usb_up" || !box_slide_enabled || hitch_dp_x+dp_outer_x<=slide_x-box_slide_edge-box_slide_back || hitch_cx-hitch_outer/2>=slide_x+slide_width+box_slide_edge+box_slide_back,
    "USB-up front box: modular hitch/connector overlaps the removable switch/slider panel. Move box_mount_x clear of the slider, disable box_slide_enabled or select front_box_orientation=usb_down.");
  vertical_station(){
    difference(){
      cube_origin=[hitch_cx-hitch_outer/2,0,hitch_cz-hitch_outer/2];
      translate(cube_origin) cube([hitch_outer,hitch_depth+hitch_floor,hitch_outer]);
      translate([hitch_cx-hitch_open/2,-0.1,hitch_cz-hitch_open/2]) cube([hitch_open,hitch_depth+0.1,hitch_open]);
      translate([hitch_cx,hitch_depth-2.5,hitch_cz]) rotate([0,-90,0]) cylinder(d=2.1,h=hitch_outer/2+0.1,$fn=24);
    }
    translate([hitch_dp_x,0,hitch_cz-dp_outer_z/2]) dp_cradle();
  }
}
module vertical_mouth(){
  vertical_station(){
    translate([hitch_cx-hitch_open/2,-0.1,hitch_cz-hitch_open/2]) cube([hitch_open,hitch_depth+0.1,hitch_open]);
    translate([hitch_dp_x+dp_wall,-0.1,hitch_cz-dp_outer_z/2+dp_floor]) cube([dp_inner_x,dp_cavity+0.1,dp_inner_z]);
  }
}
// Captured module beside USB/thumbwheel, on original +Y wall.
module slide_profile(clear=0,cut=false){
  h=(cut ? box_h+0.1 : slide_top)-slide_z;
  translate([slide_x-clear,box_l-box_wall-clear,slide_z])
    cube([slide_width+2*clear,box_wall+clear+0.25,h]);
  translate([slide_x-box_slide_edge-clear,box_l-slide_depth-clear,slide_z])
    cube([slide_width+2*box_slide_edge+2*clear,slide_depth-box_wall+2*clear+0.45,h]);
}
module slide_shoulders(){
  for(x=[slide_x-box_slide_edge-box_slide_back,slide_x+slide_width])
    translate([x,box_l-slide_depth-box_slide_back,slide_z-0.05])
      cube([box_slide_edge+box_slide_back,slide_depth+box_slide_back,slide_top-slide_z+0.05]);
}
// Switch-local axes: X across panel, Y inward from exterior, Z up.
// PCB version inserts from rear into two tab slots; keeper closes rear path.
sw_pcb=box_slide_module=="switch_pcb";
sw_c=box_switch_fit;
sw_w=box_switch_w;
sw_h=box_switch_h;
sw_d=box_switch_depth;
sw_f=box_switch_face;
sw_p=box_switch_peg;
sw_e=sw_pcb ? box_switch_tab_extension : 0;
sw_half=sw_w/2+sw_e+sw_c;
sw_rail=1.2;
sw_peg_y=sw_f+sw_d+sw_c;
sw_peg_z=sw_pcb ? box_switch_tab_offset : sw_h/2-sw_p/2;
module switch_frame(){
  difference(){
    union(){
      for(side=[-1,1]) scale([side,1,1])
        translate([sw_w/2+sw_c,-0.01,-sw_h/2-sw_c])
          cube([sw_e+sw_rail,sw_peg_y+sw_p+sw_c+sw_rail,sw_h+2*sw_c]);
      if(!sw_pcb) for(z=[-sw_h/2-sw_c-sw_rail,sw_h/2+sw_c])
        translate([-sw_half-sw_rail,0,z]) cube([2*(sw_half+sw_rail),sw_f+sw_d,sw_rail]);
    }
    if(sw_pcb) for(side=[-1,1]) scale([side,1,1])
      translate([sw_w/2-sw_c,sw_f,box_switch_tab_offset-box_switch_tab_t/2-sw_c])
        cube([sw_e+2*sw_c,sw_peg_y+sw_p+sw_rail+1,box_switch_tab_t+2*sw_c]);
    translate([-sw_half-sw_rail-1,sw_peg_y-sw_c,sw_peg_z-sw_p/2-sw_c])
      cube([2*(sw_half+sw_rail)+2,sw_p+2*sw_c,sw_p+2*sw_c]);
  }
}
module switch_peg(){
  cube([2*(sw_half+sw_rail)+0.2,sw_p,sw_p]);
  translate([-1.2,0,0]) cube([1.2,sw_p,sw_p+1]);
}
module slide_module(){
  difference(){
    union(){
      intersection(){ slide_profile(-box_slide_clearance); cube([box_w,box_l,box_h]); }
      if(box_slide_module!="blank") switch_position() switch_frame();
    }
    if(box_slide_module!="blank") switch_position(){
      translate([-sw_w/2-sw_c,sw_f,-sw_h/2-sw_c]) cube([sw_w+2*sw_c,slide_depth+sw_d+1,sw_h+2*sw_c]);
      translate([-box_switch_slot_w/2,-1,-box_switch_slot_h/2]) cube([box_switch_slot_w,sw_f+2,box_switch_slot_h]);
    }
  }
}
module switch_position(){
  translate([slide_x+slide_width/2,box_l,(slide_z+slide_top)/2]) mirror([0,1,0]) children();
}

module box_body(){
  // Shared cradle sits directly against the inside X=0 wall, opposite the battery.
  // Keep BOTH side walls intact to retain the peg holes in the cradle.
  cradle_x=box_wall;
  cradle_w=21.3;
  cradle_l=26.45;
  // Reserve the entire USB/thumbwheel cradle envelope, including its wiring end.
  if(box_location=="top") {
    tunnel_w=box_mount_thick+2*box_mount_clearance;
    header_w=box_power_header_thick+2*box_power_header_fit+2*box_power_header_wall;
    receiver_w=max(tunnel_w+2*box_mount_shell,box_power_connector ? header_w : 0);
    receiver_cx=mount_tunnel_inner_x+tunnel_w/2;
    receiver_end=box_socket_depth+max(2,box_power_connector ? box_power_pin_barrier+box_power_header_depth+box_power_header_fit+box_power_header_wall : 0);
    assert(receiver_cx+receiver_w/2<=cradle_x || receiver_cx-receiver_w/2>=cradle_x+cradle_w || receiver_end<=box_l-cradle_l,
      str("Arm receiver interferes with USB/thumbwheel cradle: maximum box_socket_depth at this X position is ",box_l-cradle_l-(receiver_end-box_socket_depth)," mm. Reduce socket depth or move box_mount_x."));
  }
  difference(){
  union(){
    difference(){
      cube([box_w,box_l,box_h]);
      // Open top; leave walls and bottom
      translate([box_wall,box_wall,box_floor_t])
        cube([box_w-2*box_wall,box_l-2*box_wall,box_h]);
      // Remove rear-box_wall material along the ENTIRE lid cross-section,
      // so the dovetailed plate can enter from behind, not from above.
      // Clear the *widest* part of the lid at the rear entry, not just its faces.
      // The groove cuts the rest of the side-wall profile along the slide path.
      translate([lid_wall-box_lid_lip_depth-lid_entry_side_slack,
                 box_l-box_wall-0.01,
                 box_lid_z-lid_groove_z_slack])
        cube([box_w-2*lid_wall+2*(box_lid_lip_depth+lid_entry_side_slack),
              box_wall+0.02,
              box_h-box_lid_z+lid_groove_z_slack+0.02]);
      side_grooves();
  
      if(vertical_mount) vertical_mouth();
      // Replace the shell's rear wall across the cradle footprint. The shared
      // cradle front wall occupies this space and supplies BOTH port cutouts.
      translate([cradle_x-0.01,box_l-box_wall-0.01,box_floor_t-0.01])
        cube([cradle_w+0.02,box_wall+0.02,box_lid_z-box_floor_t-0.3+0.02]);
      // Front opening for mounting tongue, formed by subtracting the slot
      if(box_location=="top") translate([mount_tunnel_inner_x,-0.1,box_mount_floor_z])
        cube([box_mount_thick+2*box_mount_clearance,box_wall+0.2,
              mounting_tongue_width+2*box_mount_clearance]);
    }
    for(x=[box_wall-0.01,box_w-lid_wall]) translate([x,box_wall,box_lid_z-2]) cube([box_lid_rail_extra+0.01,box_l-box_wall,box_h-box_lid_z+2]);
    if(box_slide_enabled) slide_shoulders();
    interior_dividers();
    if(box_location=="top") box_friction_socket();
    if(box_location=="top") tongue_tunnel();

    if(vertical_mount) vertical_socket();
    if(box_power_connector && box_location=="top") {
      // Bridge the 2 mm divider to the full receiver walls; no unsupported
      // isolated holder and no open perimeter around the pin barrier.
      difference(){
        translate([mount_tunnel_outer_x,box_socket_depth,
                   box_mount_floor_z-box_mount_shell])
          cube([box_mount_thick+2*box_mount_clearance+2*box_mount_shell,
                box_power_pin_barrier,
                mounting_tongue_width+2*box_mount_clearance+2*box_mount_shell]);
        // Preserve the two individual pin passages through the divider.
        for(dz=[-box_power_pin_pitch/2,box_power_pin_pitch/2])
          translate([mount_tunnel_inner_x+
                     (box_mount_thick+2*box_mount_clearance)/2,
                     box_socket_depth-0.1,
                     box_mount_floor_z+
                     (mounting_tongue_width+2*box_mount_clearance)/2+dz])
            rotate([-90,0,0])
              cylinder(d=box_power_pin_hole_d,
                       h=box_power_pin_barrier+0.2,$fn=24);
      }
      box_power_header_holder();
    }
    if(box_location=="top") tunnel_friction_ribs();
    if(!box_slide_enabled) entry_wall_bump();
    // Battery lies freely on floor; no perimeter cradle.
    // Shared tested Step 7 module: USB opening faces the rear wall.
    translate([cradle_x+cradle_w,box_l,box_floor_t])
        rotate([0,0,180]) shared_electronics_cradle(thumbwheel_enabled, box_lid_z-box_floor_t-0.3);

  }
  if(box_slide_enabled) slide_profile(box_slide_clearance,true);
  if(vertical_mount) vertical_mouth();
  // Keep the sliding-lid groove clear of the cradle where it approaches the lid.
  side_grooves();
  }
}

// In part="lid", translate to build-plate height. No supports required.
module lid_print(){
  translate([0,0,-box_lid_z]) lid_in_box();
}

// Small representative cross-section to check lid/groove fit before full print.



if(which=="friction_blade") { if(box_location=="front") front_l_support(); else box_friction_blade(); }
else if(which=="pot_plate") shared_electronics_parts(true,"pot_plate");
else if(which=="pot_keeper") shared_electronics_parts(true,"pot_keeper");
else if(which=="usb_keeper") shared_electronics_parts(true,"usb_keeper");
else if(which=="box") { if(box_location=="front") front_orientation_transform() front_box_body(); else box_body(); }
else if(which=="switch_peg") switch_peg();
else if(which=="slide_module") rotate([90,0,0]) translate([-slide_x+box_slide_edge,-box_l,-slide_z]) slide_module();
else if(which=="assembly_lid") { if(box_location=="front") front_orientation_transform() front_box_lid(); else lid_in_box(); }
else if(which=="lid") { if(box_location=="front") front_orientation_transform() front_box_lid(); else lid_print(); }
else if(which=="fit_thumbwheel") {
    // Crop follows the installed cradle, not the obsolete PCB location.
    intersection(){
        let(thumbwheel_enabled=true) box_body();
        translate([box_wall-0.2,box_l-32,0]) cube([21.3+0.4,33,box_h]);
    }
    translate([box_wall+25,0,0]) shared_electronics_parts(true,"pot_plate");
    translate([box_wall+25,27,0]) shared_electronics_parts(true,"pot_keeper");
    translate([box_wall+25,33,0]) shared_electronics_parts(true,"usb_keeper");
}
else if(which=="fit_socket") {
    // Extract full-depth tongue tunnel, including both rib stations,
    // from the finished enclosure. Divider omitted by cropping.
    intersection(){
        box_body();
        translate([mount_tunnel_outer_x-0.15,-0.01,box_mount_floor_z-box_mount_shell-0.1])
            cube([box_mount_thick+2*box_mount_clearance+2*box_mount_shell+0.3,
                  box_socket_depth+2.2,
                  mounting_tongue_width+2*box_mount_clearance+2*box_mount_shell+0.3]);
    }
}
}
// Shared Step 7 USB + optional thumbwheel module. Source: physically fitted standalone Step 7.
// Local coordinates: X across module, Y from USB port to wiring exit, Z upward.
// Only the tested cradle and removable parts are defined here; no preview PCBs.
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
