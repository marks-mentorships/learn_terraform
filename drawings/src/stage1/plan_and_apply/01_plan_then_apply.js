// size: 2000x1100
// out: images/stage1/plan_and_apply/01_plan_then_apply.png
// Reader gets: plan compares code, state and reality and lists changes; only apply carries them out.
const box=(x,title,body)=>{rect(x,90,520,270);text(title,x+260,155,52);line(x+30,185,x+490,185,{strokeWidth:2,stroke:GREY});lines(body,x+40,255,36,56);};
box(90,'your code',['resource "local_file"','  "hello" { ... }']);
box(740,'the state',['what Terraform made','terraform.tfstate']);
box(1390,'the real world',['lake/hello.txt']);
arrow([[350,375],[500,470],[650,540]]);
arrow([[1000,375],[1000,450],[1000,520]]);
arrow([[1650,375],[1500,470],[1350,540]]);
highlight(640,590,720,70);
text('terraform plan',1000,645,56);
rect(620,540,760,360);
lines(['+    create','~    update in place','-    destroy','-/+  destroy, then create'],760,720,40,50);
text('changes nothing',1000,975,44,'middle',GREY);
arrow([[1390,800],[1660,720],[1700,400]],{stroke:BLUE});
text('terraform apply',1680,860,50,'middle',BLUE);
text('type yes: the list is done',1680,925,36,'middle',BLUE);
signature();
