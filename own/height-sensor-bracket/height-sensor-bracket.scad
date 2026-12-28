// Renault Megane II - front-left body height (xenon levelling) sensor bracket, OEM 8200242702
// Based on the drawing + photo from driver.top/exp/703450
// Drawing coordinates are as seen from the BOLT-HEAD side (like the photo of the steel part):
// bolt hole at origin, ear to the right, arm down-left.
// z=0 is the face that touches the suspension lever, plate is below (z<0),
// bent flaps (ear, end lip, small tab) stand up (z>0), same side as the bolt thread.

$fn = 64;

// ---- parameters (mm)
T     = 3.0;   // plate thickness (steel ~2)
TE    = 3.0;   // ear thickness
TL    = 3.0;   // end lip thickness
TT    = 3.0;   // small tab thickness
HOLE  = 6.4;   // M6 clearance
HEX   = 0;     // M6 bolt head across flats for a pocket underneath (e.g. 10.3), 0 = no pocket
HEX_D = 1.5;
TAB   = true;  // small anti-rotation tab along the slot (false = no tab, slot only)

// ---- ear (sensor link): 24 wide, 30 from bend, hole 12 from end
yTop = 4.4; yBot = yTop - 24;
xBend = 39.4;                     // outer face of the ear
earHoleZ = 16; earR = 12; earHoleY = yTop - 12;

// ---- arm: 15 wide, 24 to the bend, 10 lip
d  = [-0.84, -0.545] / norm([-0.84, -0.545]);   // arm direction (down-left)
n  = [d[1], -d[0]];                              // toward the bolt lobe
P0 = [16.3, -16.9];                              // arm lower edge / tab root corner
function at(u, v) = P0 + u * d + v * n;
armW = 15; lipOut = 24; lipH = 9;

// ---- slot + tab: the ear's lower edge continues diagonally up-left (toward the bolt) into a
// 4 wide slot with a rounded end. Under the slot is a finger whose edge along the slot is bent up 7.
E1 = [xBend, yBot];                       // ear lower corner
g  = [0.89, -0.455] / norm([0.89, -0.455]);   // slot direction, from its rounded end toward the ear
q  = [g[1], -g[0]];                        // across the slot, toward the arm side
slotW = 4; slotL = 7;                      // slot width / length (from rounded end to mouth)
edgeL = 16;                                // ear corner -> slot end along the diagonal edge
C  = E1 - edgeL * g + slotW / 2 * q;       // slot rounded-end centre
function S(s, t) = C + s * g + t * q;
fingerW = 4;                               // plate under the slot (finger) width
tabL = 7; tabH = 7;                        // bent-up tab: length along the slot, height

module plate2d() {
    difference() {
        union() {
            // bolt lobe + neck
            hull() { circle(r = 12); polygon([[0, yTop], [18, yTop], [12, -9], [0, -12]]); }
            // body: lobe -> ear -> diagonal lower edge -> finger -> arm corner
            polygon([[5, yTop], [xBend, yTop], E1, S(slotL, -slotW / 2),
                     S(slotL, slotW / 2 + fingerW), P0, at(0, armW)]);
            // arm
            polygon([at(0, 0), at(lipOut, 0), at(lipOut, armW), at(0, armW)]);
        }
        // slot with rounded end
        hull() {
            translate(C) circle(d = slotW);
            polygon([S(0, -slotW / 2), S(slotL + 1, -slotW / 2), S(slotL + 1, slotW / 2), S(0, slotW / 2)]);
        }
    }
}

module ear() {
    // profile in (y, z), extruded along +x
    translate([xBend - TE, 0, 0]) rotate([90, 0, 90]) linear_extrude(TE) difference() {
        union() {
            translate([yBot, -T]) square([yTop - yBot, earHoleZ + T]);
            translate([earHoleY, earHoleZ]) circle(r = earR);
        }
        translate([earHoleY, earHoleZ]) circle(d = HOLE, $fn = 32);
    }
}

module bracket() {
    difference() {
        union() {
            translate([0, 0, -T]) linear_extrude(T) plate2d();
            ear();
            // end lip of the arm
            translate([0, 0, -T]) linear_extrude(lipH + T)
                polygon([at(lipOut - TL, 0), at(lipOut, 0), at(lipOut, armW), at(lipOut - TL, armW)]);
            // small tab standing up along the slot
            if (TAB)
            translate([0, 0, -T]) linear_extrude(tabH + T)
                polygon([S(slotL - tabL, slotW / 2), S(slotL, slotW / 2), S(slotL, slotW / 2 + TT), S(slotL - tabL, slotW / 2 + TT)]);
        }
        cylinder(d = HOLE, h = 40, center = true, $fn = 48);
        if (HEX > 0) translate([0, 0, -T - 0.01]) cylinder(r = HEX / sqrt(3), h = HEX_D + 0.01, $fn = 6);
    }
}

// Print orientation: plate on the bed, flaps up. Seen from above in the slicer this is the
// lever side, i.e. the mirror image of the photo (which shows the bolt-head side).
translate([0, 0, T]) mirror([1, 0, 0]) bracket();
