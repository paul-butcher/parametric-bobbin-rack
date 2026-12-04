/*
Bobbin Rack for embroidery floss

A bobbin looks like this:
(--------)
  |    |
  |    |
  |    |
  |    |
(--------)

Thread is wound on the flat section
(--------)
  \\\\\\
  \\\\\\
  \\\\\\
  \\\\\\
(--------)

A bobbin can be loaded into the rack either way round.  Simply choose which dimension is 
width (across the rack) and which is height (into the rack)

If you want to load it in the orientation shown above, it is a good idea to ensure both tabs on each side can slide into the slots (rackDepth), although this is less important if the rack is flat.

If you want to load it this way round, that is less important, depending on the rigidity of your bobbin, you may want to
    set rackDepth to about half the length of the bobbin.
^     ^
|     |
|-----|
|     |
|     |
|-----|
|     |
v     v
*/ 


/* [Bobbin Shape] */
/*Width of bobbin measured from edge to edge,
 using the edges that will slide into the slots
 */
bobbinWidth=41;

// Thickness of the bobbin itself (with a bit of space). 1.5 works well for my card bobbins.
bobbinThickness=1.5;

/* How much the thread on a fully-loaded bobbin bulges out on each side. 
This is half of the minimum space required between each slot in order for the thread not to touch
*/
bulge = 6;

// a little bit of extra around that minimum to guarantee no fouling of adjacent threads
extraSpace = 0.5;

/*
The thickness of the bobbin spacer, at its widest part, is * the bobbin itself,
    * the bit of extra space on either side
    * the bulge on either side
*/
totalBobbinThickness=bobbinThickness+extraSpace*2 + bulge*2;

/* Slot Depth must be less than the 
 distance between the edge of the tab
 and the thread.
 */
slotDepth=3;
/* For smooth insertion, add a bit to the slot depth
 on top of the space required to fit the bobbin in 
 perfectly.
 Die-cut cards from different batches might be slightly different in size, so if you happened to have measured one of the smaller
 bobbins, you might find that some of the others don't 
 fit.
 */
slotExtraDepth=0.1;

slotTotalDepth = slotDepth+slotExtraDepth;

/*[Rack Shape]*/

//How far in you want to slide the bobbin from front to back
rackDepth=15; //[10:45]

// Total space the rack can occupy
//(my embroidery box is 230x180)
// Width is tab-to-tab
rackWidth=212; // max bed size is on an Ender 3 is 220,  
// Height is bulge to bulge
rackHeight=179;
/*
Minimum thickness of a wall
- If this is a standalone rack, you may want to thicken it up.
- If (as in my case) it's an organiser in an existing box, it can be quite thin.
- On a larger rack, even in a box, 0.75 can be a bit wobbly
*/
wallThickness=0.75;

/* Whether the bobbin slides into cutouts in the wall (False)
 or the grips protrude from the wall (True)
 */
sparse=true;
// Hide following assignments from Customizer.
module __Customizer_Limit__ () {}  

// Take off the minimum wall thicknesses from each edge of the exterior dimensions
// to define the space we have available to store bobbins.
innerRackHeight = rackHeight-wallThickness*2;
innerRackWidth = rackWidth-wallThickness*2;

minimumCentreSpacing=totalBobbinThickness-bobbinThickness/2;


// Now we know the total space an individual bobbin needs,
// divide the available space by that needed space.
// This gives us the maximum number of bobbins we can fit in a column.
verticalBobbinCount=floor(innerRackHeight/totalBobbinThickness);


echo("Bobbins vertical: ", verticalBobbinCount);
assert(verticalBobbinCount>0, "rack not tall enough");

// The width occupied by a bobbin is the bobbin itself
// plus the little extra space to cope with slight
// irregularities in their manufacture.
totalBobbinSpaceWidth = bobbinWidth+(slotExtraDepth*2);

horizontalBobbinCount = floor(
innerRackWidth/(totalBobbinSpaceWidth+wallThickness));

assert(horizontalBobbinCount>0, "rack not wide enough");

echo("Bobbins horizontal: ",  horizontalBobbinCount)
echo("total Bobbins: ", (horizontalBobbinCount*verticalBobbinCount));


// Now that we know the number of bobbins we can fit in 
// a column, divide the available space by the count
// to give us evenly spaced bobbins over the whole space.
// Spare space between the bobbins is taken up by fresh air
verticalStep=innerRackHeight/verticalBobbinCount;
echo("v", verticalStep);
echo("i", innerRackHeight);

// distribute the bobbins evenly over the vertical space
// I think this is only needed if you have one bobbin, 
// so I'm not going to bother. 
firstVerticalStep = (
0
);

// Having counted the number of bobbins we can fit across the width, evenly space them across the available width
// This is the step from left edge of the bobbin slot to the left edge of the next bobbin slot.
horizontalStep = innerRackWidth/horizontalBobbinCount;

//Were we simply to leave it at that, the leftmost wall would
// be $wallThickness at its thinnest (bottom of the slots)
// and the rightmost wall would have whatever is left over
// after fitting in all the bobbins.
// So now we have to find the spare space and divide 
// it between the two walls, in order to create a pleasing symmetry
horizontalExteriorWall = (
//take the total inner space avaliable
innerRackWidth - 
    (
    // Step is the distance from left(n) to left(n+1)
    // So this is the width taken up by (n-1) bobbins 
    // and their interposing walls 
        horizontalStep * (
            horizontalBobbinCount-1    
        )
    ) - 
    // The last bobbin takes the space of left(n) to right(n)
    // i.e. not including the interposing wall between it and
    // its non-existent right-hand neighbour, so gets subtracted separately
    bobbinWidth
)/2;

echo(horizontalExteriorWall);
module bobbinCutout(){
    
    translate([slotExtraDepth/2,totalBobbinThickness/2,-1])
    {
    // the bobbin itself 
        //buffer slotExtraDepth depth on each side in the slots
cube([bobbinWidth+(2*slotExtraDepth), bobbinThickness, rackDepth+3]);
    //the thread wound around the bobbin
translate([slotTotalDepth,(bulge+extraSpace)*-1,-1])
cube([bobbinWidth-slotTotalDepth*2, totalBobbinThickness, rackDepth+3]); 
     if(sparse){
       
  translate([1,bobbinThickness+wallThickness, -1])
cube([bobbinWidth, verticalStep/2, rackDepth+3]); 
                    translate([1,(totalBobbinThickness/2 + wallThickness)*-1, -1])
cube([bobbinWidth, totalBobbinThickness/2, rackDepth+3]);

        }}
}

module column(){
    for(i=[0:verticalBobbinCount-1]){
        translate([0,i*verticalStep, 0])
bobbinCutout();
    }
    
    // an extra cutout for the main body of the column
    // this ensures that there's no extra lines between 
    // the bobbins
    translate([slotDepth,wallThickness,-1])
    cube([bobbinWidth-slotTotalDepth*2,innerRackHeight,  rackDepth+2]);
}

module rack() {
difference() {
    cube([rackWidth, rackHeight, rackDepth]);
    for(i=[0:horizontalBobbinCount-1]){
        translate([horizontalExteriorWall + (i*horizontalStep),0,0])
        column();
    }
}  
if(sparse){
    cube([rackWidth, wallThickness, rackDepth]);
translate([0,rackHeight-wallThickness,0])
    cube([rackWidth, wallThickness, rackDepth]);
}
}
rack();
//color("green")
//bobbinCutout(true);

// The Horizontal bobbin calculation is slightly different
// Horizontally, we *must* make the distance between the
// deepest parts of the slots match the width of the 
// bobbin.


