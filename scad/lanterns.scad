/* BOOK DIVIDER LANTERNS
================================================================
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
   Select a style and part below. Dimensions are in mm.
   Customize individual designs in their corresponding SCAD files.
   Shared mounting and header dimensions are in lantern_mount_parameters.scad
   and lantern_header_parameters.scad.

   AVAILABLE PARTS (upper / lower aliases shown in parentheses)
   industrial  : shade (upper/lower)
   christmas   : roof (upper), body (lower), diffuser, pole, spiral,
                 christmas_lock_test
   hurricane   : cap (upper), body (lower), diffuser
   globe       : upper, diffuser (lower; decorative globe/paper shell)
   cage        : upper, lower, diffuser, clips, plate
   gothic3     : roof (upper), body (lower), insert, crowns,
                 crowns_assembled, fit_test, cross_fit_test
   bookshelf   : roof (upper), body (lower), insert, fit_test,
                 section, section_body, section_roof, section_insert
   eso_domed   : roof (upper), cage (lower), diffuser, fit_test
   lighthouse  : roof (upper), base (lower), fit_test
   skyrim_iron : roof (upper), cage (lower), diffuser, fit_test
   diffuser    : diffuser (generic cylindrical insert; outside dimensions)

   VIEWS (all styles)
   assembly     : assembled preview
   all_parts    : separated components; may include fit tests
   print_layout : separated print layout
   exploded     : separated inspection view (not necessarily print-ready)
   Single-piece styles return the same geometry for all four views.
   Legacy aliases: assembled = assembly; layout = print_layout.

   SHARED COMPONENTS / TESTS
   upper_connector, suspension_tube, connector_fit_test,
   header_fit_test, lantern_socket_test
   Cage and Christmas use their own connector settings where applicable.

   Export individual parts for printing, or use all_parts and separate
   components in your slicer. Section views are for inspection only.
*/
/* [Selection] */
// Lantern design
lantern_style="industrial"; // [industrial,christmas,hurricane,globe,cage,gothic3,bookshelf,eso_domed,lighthouse,skyrim_iron,diffuser]
// Part or view (see supported combinations above)
part="print_layout"; // [assembly,all_parts,print_layout,exploded,upper,lower,shade,roof,body,cap,base,cage,diffuser,insert,pole,spiral,clips,plate,crowns,crowns_assembled,fit_test,cross_fit_test,christmas_lock_test,section,section_body,section_roof,section_insert,upper_connector,suspension_tube,connector_fit_test,header_fit_test,lantern_socket_test]

/* [Hidden] */
use <lantern_industrial.scad>;
use <lantern_christmas.scad>;
use <lantern_hurricane.scad>;
use <lantern_globe.scad>;
use <lantern_cage.scad>;
use <gothic3.scad>;
use <bookshelf.scad>;
use <eso_domed.scad>;
use <lighthouse.scad>;
use <skyrim_iron.scad>;
use <lantern_shared.scad>;

use <lantern_diffuser.scad>;

$fn=72;

// Dedicated views: route legacy lanterns to their native layout/exploded
// implementations; give modular lanterns explicit separated-part views.
module lantern_special_view(style, view) {
    if(style=="gothic3") gothic3_build(view);
    else if(style=="bookshelf") bookshelf_build(view);
    else if(style=="eso_domed") {
        if(view=="print_layout") eso_domed_build("layout");
        else {
            eso_domed_build("cage");
            translate([0,0,12]) eso_domed_build("roof");
            translate([0,0,-12]) eso_domed_build("diffuser");
        }
    }
    else if(style=="lighthouse") {
        if(view=="print_layout") lighthouse_build("layout");
        else {
            lighthouse_build("base");
            translate([0,0,12]) lighthouse_build("roof");
        }
    }
    else if(style=="skyrim_iron") {
        if(view=="print_layout") skyrim_iron_build("layout");
        else {
            skyrim_iron_build("cage");
            translate([0,0,12]) skyrim_iron_build("roof");
            translate([0,0,-12]) skyrim_iron_build("diffuser");
        }
    }
    else if(view=="print_layout") {
        // Existing independent-part layouts for the five modular lanterns.
        if(style=="industrial") industrial_build("all_parts");
        else if(style=="christmas") christmas_build("all_parts");
        else if(style=="hurricane") hurricane_build("all_parts");
        else if(style=="globe") globe_build("all_parts");
        else if(style=="cage") cage_build("all_parts");
    }
    else if(style=="industrial") industrial_build("assembly"); // one-piece shade
    else if(style=="christmas") {
        christmas_build("body");
        translate([0,0,12]) christmas_build("roof");
        translate([0,0,-12]) christmas_build("diffuser");
        translate([0,0,85]) christmas_build("pole");
        translate([0,0,85]) christmas_build("spiral");
    }
    else if(style=="hurricane") {
        hurricane_build("body");
        translate([0,0,20]) hurricane_build("cap");
        translate([0,0,-12]) hurricane_build("diffuser");
    }
    else if(style=="globe") {
        globe_build("diffuser");
        translate([0,0,60]) globe_build("upper");
    }
    else if(style=="cage") {
        cage_build("lower");
        translate([0,0,40]) cage_build("upper");
        translate([0,0,20]) cage_build("diffuser");
    }
}

// Resolve aliases before dispatching; reject unsupported combinations explicitly.
function canonical_part(style, p) =
    p=="assembled" ? "assembly" : p=="layout" ? "print_layout" :
    style=="industrial" && (p=="upper" || p=="lower") ? "shade" :
    p=="upper" && style=="hurricane" ? "cap" :
    p=="upper" && contains(["christmas","gothic3","bookshelf","eso_domed","lighthouse","skyrim_iron"],style) ? "roof" :
    p=="lower" && contains(["christmas","hurricane","gothic3","bookshelf"],style) ? "body" :
    p=="lower" && style=="globe" ? "diffuser" :
    p=="lower" && style=="lighthouse" ? "base" :
    p=="lower" && contains(["eso_domed","skyrim_iron"],style) ? "cage" : p;
function contains(a,v) = len([for(x=a) if(x==v) 1])>0;
function style_parts(s) =
    s=="industrial" ? ["shade"] :
    s=="christmas" ? ["roof","body","diffuser","pole","spiral","christmas_lock_test"] :
    s=="hurricane" ? ["cap","body","diffuser"] :
    s=="globe" ? ["upper","diffuser"] :
    s=="cage" ? ["upper","lower","diffuser","clips","plate"] :
    s=="gothic3" ? ["roof","body","insert","crowns","crowns_assembled","fit_test","cross_fit_test"] :
    s=="bookshelf" ? ["roof","body","insert","fit_test","section","section_body","section_roof","section_insert"] :
    s=="eso_domed" || s=="skyrim_iron" ? ["roof","cage","diffuser","fit_test"] :
    s=="lighthouse" ? ["roof","base","fit_test"] :
    s=="diffuser" ? ["diffuser"] : [];
shared_parts=["upper_connector","suspension_tube","connector_fit_test","header_fit_test","lantern_socket_test"];
module dispatch(part) {
assert(len(style_parts(lantern_style))>0, str("Unknown lantern style: ",lantern_style));
assert(contains(concat(style_parts(lantern_style),shared_parts,["assembly","all_parts","print_layout","exploded"]),part),str("Unsupported part for ",lantern_style,": ",part));
if(lantern_style=="diffuser" && !contains(shared_parts,part)) lantern_diffuser();
else if(part=="print_layout" || part=="exploded") lantern_special_view(lantern_style,part);
else if(part=="header_fit_test" || part=="lantern_socket_test" || part=="connector_fit_test" || part=="upper_connector" || part=="suspension_tube") {
    if(part=="header_fit_test") shared_build(part);
    else if(lantern_style=="cage") cage_build(part);
    else if(lantern_style=="christmas") christmas_build(part);
    else shared_build(part);
}
else if(lantern_style=="industrial") industrial_build(part);
else if(lantern_style=="christmas") christmas_build(part);
else if(lantern_style=="hurricane") hurricane_build(part);
else if(lantern_style=="globe") globe_build(part);
else if(lantern_style=="cage") cage_build(part);
else if(lantern_style=="gothic3") {
    gothic3_build(part=="assembly" ? "assembled" : part);
    if(part=="all_parts") { translate([130,0,0]) shared_build("lantern_socket_test"); translate([170,0,0]) shared_build("connector_fit_test"); }
}
else if(lantern_style=="bookshelf") {
    bookshelf_build(part=="assembly" ? "assembled" : part);
    if(part=="all_parts") { translate([130,0,0]) shared_build("lantern_socket_test"); translate([170,0,0]) shared_build("connector_fit_test"); }
}
else if(lantern_style=="eso_domed") {
    eso_domed_build(part=="assembly" ? "assembled" : part);
    if(part=="all_parts") { translate([130,0,0]) shared_build("lantern_socket_test"); translate([170,0,0]) shared_build("connector_fit_test"); }
}
else if(lantern_style=="lighthouse") {
    lighthouse_build(part=="assembly" ? "assembled" : part);
    if(part=="all_parts") { translate([130,0,0]) shared_build("lantern_socket_test"); translate([170,0,0]) shared_build("connector_fit_test"); }
}
else if(lantern_style=="skyrim_iron") {
    skyrim_iron_build(part=="assembly" ? "assembled" : part);
    if(part=="all_parts") { translate([130,0,0]) shared_build("lantern_socket_test"); translate([170,0,0]) shared_build("connector_fit_test"); }
}

}
dispatch(canonical_part(lantern_style,part));
