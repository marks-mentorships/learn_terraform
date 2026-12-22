// size: 2000x1200
// out: images/stage4/lifecycle/01_two_rules.png
// Reader gets: prevent_destroy stops a plan that would destroy a volume; ignore_changes lets another person own one argument.
text('two volumes, one terraform destroy',1000,75,52);
cyl(250,190,280,280);text('logs',390,370,48);
cyl(900,190,280,280);text('prod data',1040,370,44);
// padlock
curve([[1180,300],[1190,230],[1240,230],[1250,300]],{strokeWidth:5});
rect(1160,300,110,90,{fill:'#fff',fillStyle:'solid'});ell(1215,340,18,18,{fill:INK,fillStyle:'solid'});
// eraser
rect(610,220,170,80);line(660,220,660,300);text('destroy',695,190,40);
arrow([[600,270],[560,290],[540,330]]);
arrow([[790,270],[850,280],[890,320]],{stroke:BLUE});
text('erased',390,540,44);
highlight(860,505,360,56);
text('prevent_destroy',1040,545,44);
text('Error: Instance cannot be destroyed',1040,610,38,'middle',GREY);
line(120,660,1880,660,{stroke:GREY,strokeWidth:2});
rect(300,760,640,300);
text('docker_container.warehouse',620,830,40);
text('name, image, env: yours',620,920,40);
rect(470,960,300,70);text('labels',620,1008,42);
person(1110,1120,{s:0.62,pose:'point',to:[790,995],look:-1,mood:'happy'});
text('ignore_changes = [labels]',1560,850,44);
text('somebody else owns this one',1560,915,36,'middle',GREY);
signature();
