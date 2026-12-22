// size: 2000x1000
// out: images/stage9/team_workflow/01_the_belt.png
// Reader gets: a change passes checks, plan and review before apply, and the reviewed plan file is what gets applied.
text('how a change reaches production',1000,90,56);
const xs=[210,610,1010,1410,1795], names=['pull request','checks','plan','review','apply'];
names.forEach((n,i)=>text((i+1)+'. '+n,xs[i],200,48));
// 1 pull request
rect(80,260,260,240);lines(['main.tf','- "Bao"','+ "An"'],120,325,40,62);
// 2 checks
rect(450,260,320,240);lines(['fmt -check','validate','test'],490,325,40,62);
// 3 plan as a comment
rect(850,260,320,240);lines(['-/+ owners','Plan: 1 to add,','0 to change,','1 to destroy.'],880,315,36,50);
line(930,500,900,545);line(900,545,985,500);
// 4 person with a stamp
person(1360,568,{s:0.44,pose:'point',to:[1470,470],look:1});
rect(1440,460,90,40);line(1485,460,1485,415);ell(1485,405,60,34);
// 5 apply
cyl(1695,300,200,200);
// belt
line(60,690,1940,690);line(60,760,1940,760);
for(let x=110;x<1940;x+=115)ell(x,725,56,56,{strokeWidth:2.4});
// the plan file on the belt
highlight(920,575,850,100);
[1010,1410,1795].forEach(x=>{rect(x-85,585,170,90,{fill:'#fff',fillStyle:'solid'});text('tfplan',x,645,40);});
arrow([[1110,630],[1210,630],[1305,630]],{stroke:BLUE});arrow([[1510,630],[1600,630],[1690,630]],{stroke:BLUE});
text('the same plan file that was reviewed is the one applied',1000,850,48);
text('state changed since the plan? apply refuses: "Saved plan is stale"',1000,930,40,'middle',GREY);
signature();
