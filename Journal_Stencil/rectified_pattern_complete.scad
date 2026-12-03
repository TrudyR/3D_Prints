// Rectified 2D pattern from img20261129_20583202_1.png
// Original canvas: 320 x 224 pixels. Coordinates below use the source
// image convention (origin top-left). The final geometry flips Y for CAD.
// Black = solid material; white = removed material / background.
// Adjustable depth extrusion. Set depth_mm to 0 for the original 2D profile.

/* [Depth] */
// Extrusion thickness in millimetres. Zero produces a 2D profile.
depth_mm = 3; // [0:0.1:100]

/* [Scale] */
// Physical size represented by the entire source canvas (including margins).
// Default 1 mm per source pixel; set actual dimensions here if known.
canvas_width_mm = 320;
canvas_height_mm = 224;

/* [Outer perimeter] */
outer_left = 2;
outer_top = 2;
outer_right = 315;
outer_bottom = 220;
outer_corner_radius = 7;

/* [Channels] */
channel_width = 1.5;
channel_top = 12;
channel_bottom = 212;
left_channel_x = 11;
left_channel_right = 151;
right_channel_x = 161;
right_channel_right = 303;

// Horizontal white branch through each half (end stops short of right side).
branch_y = 109;
left_branch_end = 133;
right_branch_end = 284;

// Two interruptions of the left-hand white channel in each half.
// Each pair is [start_y, end_y] in source-image coordinates.
left_upper_gap = [41,90];
left_lower_gap = [139,184];
right_upper_gap = [41,89];
right_lower_gap = [135,182];

/* [Hidden] */
source_width = 320;
source_height = 224;
$fn = 96;

// Rectangle defined by two corners, all edges orthogonal.
module rect(x0,y0,x1,y1) {
    assert(x1>x0 && y1>y0, "Rectangle dimensions must be positive");
    translate([x0,y0]) square([x1-x0,y1-y0]);
}

// Only this exterior perimeter has curved corners.
module outer_profile() {
    r = outer_corner_radius;
    w = outer_right-outer_left;
    h = outer_bottom-outer_top;
    assert(r>=0 && 2*r<min(w,h), "Invalid outer corner radius");
    if (r == 0)
        rect(outer_left,outer_top,outer_right,outer_bottom);
    else
        translate([outer_left+r,outer_top+r])
            offset(r=r) square([w-2*r,h-2*r]);
}

// The white track consists of top, right, bottom, and interrupted left
// segments, plus a horizontal branch pointing towards the right edge.
module channel(x0,x1,branch_end,gap1,gap2) {
    t = channel_width;
    assert(channel_top+t < gap1[0] && gap1[0]<gap1[1] &&
           gap1[1]<branch_y && branch_y+t<gap2[0] &&
           gap2[0]<gap2[1] && gap2[1]<channel_bottom-t,
           "Invalid interruption or branch position");
    assert(x0+t<branch_end && branch_end<x1-t,
           "Branch must stop short of right channel");
    union() {
        rect(x0,channel_top,x1,channel_top+t);
        rect(x1-t,channel_top,x1,channel_bottom);
        rect(x0,channel_bottom-t,x1,channel_bottom);
        rect(x0,channel_top,x0+t,gap1[0]);
        rect(x0,gap1[1],x0+t,gap2[0]);
        rect(x0,gap2[1],x0+t,channel_bottom);
        rect(x0,branch_y,branch_end,branch_y+t);
    }
}

module pattern() {
    difference() {
        outer_profile();
        channel(left_channel_x,left_channel_right,left_branch_end,
                left_upper_gap,left_lower_gap);
        channel(right_channel_x,right_channel_right,right_branch_end,
                right_upper_gap,right_lower_gap);
    }
}

// Preserve the source canvas coordinate system and aspect ratio by default.
// The white margin is empty space, not part of the exported solid.
module scaled_pattern() {
    scale([canvas_width_mm/source_width,canvas_height_mm/source_height])
        translate([0,source_height]) mirror([0,1,0]) pattern();
}

assert(depth_mm >= 0, "Depth must not be negative");
if (depth_mm == 0)
    scaled_pattern();
else
    linear_extrude(height=depth_mm, convexity=10)
        scaled_pattern();
