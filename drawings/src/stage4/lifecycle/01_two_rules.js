// size: 2000x1200
// out: images/stage4/lifecycle/01_two_rules.png
// Reader gets: prevent_destroy stops a plan that would destroy a volume; ignore_changes lets another person own one argument.
text('terraform destroy, in two different folders',1000,75,52);
cyl(250,190,280,280);text('logs',390,370,48);
cyl(900,190,280,280);text('prod data',1040,370,44);
// padlock
curve([[1180,300],[1190,230],[1240,230],[1250,300]],{strokeWidth:5});
rect(1160,300,110,90,{fill:'#fff',fillStyle:'solid'});ell(1215,340,18,18,{fill:INK,fillStyle:'solid'});
// eraser
rect(60,290,120,60);line(95,290,95,350);text('destroy',120,265,38);
rect(640,290,120,60);line(675,290,675,350);text('destroy',700,265,38);
arrow([[185,320],[212,318],[242,320]]);
arrow([[765,320],[825,315],[890,320]],{stroke:BLUE});
text('no rule: erased',390,545,44);line(560,110,560,620,{strokeWidth:2,stroke:GREY,strokeLineDash:[14,12]});
highlight(860,505,360,56);
text('prevent_destroy',1040,545,44);
text('Error: Instance cannot be destroyed',1040,610,38,'middle',GREY);
line(120,660,1880,660,{stroke:GREY,strokeWidth:2});
rect(300,760,640,300);
text('docker_container.warehouse',620,830,40);
text('name, image, env: yours',620,920,40);
rect(470,960,300,70);text('labels',620,1008,42);
person(1110,1120,{s:0.55,pose:'point',to:[745,995],look:-1,mood:'happy'});
text('ignore_changes = [labels]',1560,850,44);
text('somebody else owns this one',1560,915,36,'middle',GREY);
signature();
