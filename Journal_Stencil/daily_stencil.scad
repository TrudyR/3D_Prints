// A5 journal single-page 2x2 planner stencil
// Dimensions are editable. Intended for tracing/ruling, not a writing template.
page_w = 136; // stencil width, mm
page_h = 201; // stencil height, mm
thickness = 1.2; // stencil thickness, mm
frame = 3; // outer frame width, mm
rib = 3; // centre divider width, mm
corner_r = 3; // outer corner radius, mm
opening_r = 2; // internal opening corner radius, mm

$fn = 32;

module rounded_rect(w,h,r) {
  offset(r=r) offset(delta=-r) square([w,h]);
}

module stencil_2x2() {
  inner_w = page_w - 2*frame;
  inner_h = page_h - 2*frame;
  col_w = (inner_w-rib)/2;
  row_h = (inner_h-rib)/2;
  translate([0,0,0]) linear_extrude(height=thickness) difference() {
    rounded_rect(page_w,page_h,corner_r);
    // Four clear writing windows
    translate([frame, frame]) rounded_rect(col_w,row_h,opening_r);
    translate([frame+col_w+rib, frame]) rounded_rect(col_w,row_h,opening_r);
    translate([frame, frame+row_h+rib]) rounded_rect(col_w,row_h,opening_r);
    translate([frame+col_w+rib, frame+row_h+rib]) rounded_rect(col_w,row_h,opening_r);
  }
}

stencil_2x2();
