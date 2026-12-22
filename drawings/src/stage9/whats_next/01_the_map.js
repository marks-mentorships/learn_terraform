// size: 2000x1100
// out: images/stage9/whats_next/01_the_map.png
// Reader gets: the basics lead to the tool courses, where you are at Terraform, and the capstone comes after.
text('where you are',1000,90,56);
text('the basics',300,190,46);
['terminal','git','SQL','Python','Docker'].forEach((n,i)=>{rect(140,230+i*140,320,100);text(n,300,295+i*140,44);});
text('tool courses',1000,190,46);
highlight(790,372,420,100);
['Snowflake','Terraform','ingestion','CI/CD'].forEach((n,i)=>{rect(800,230+i*140,400,100);text(n,1000,295+i*140,44);});
text('you are here',1500,438,48,'middle',BLUE);
arrow([[1335,424],[1280,420],[1215,422]],{stroke:BLUE});
arrow([[500,560],[650,560],[760,560]]);
arrow([[1240,720],[1400,740],[1500,740]]);
rect(1520,680,380,130);text('capstone',1710,760,52);
text('one stack, end to end',1710,870,40,'middle',GREY);
signature();
