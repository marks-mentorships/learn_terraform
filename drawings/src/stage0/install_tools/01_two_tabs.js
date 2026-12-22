// size: 2000x1150
// out: images/stage0/install_tools/01_two_tabs.png
// Reader gets: tab 1 runs the course, tab 2 runs Terraform, and every exercise folder shares one provider cache.
text('tab 1: the course',490,90,52);
text('tab 2: you work here',1500,90,52);
let y=frame(90,140,800,520,'terminal','terraform-learn');
lines(['$ terraform-learn','','l   read the lesson','v   check your work','n   next item'],130,y+70,42,76,'start');
y=frame(1100,140,800,520,'terminal','playground/first_file');
lines(['$ source ~/learn_terraform/env.sh','$ terraform init','$ terraform plan','$ terraform apply'],1135,y+90,38,90,'start');
highlight(820,940,360,60);
cyl(840,800,320,240);
text('.providers',1000,990,48);
text('one copy of each provider, shared',1000,1100,42);
arrow([[490,690],[560,860],[820,920]],{stroke:BLUE});
arrow([[1500,690],[1430,860],[1180,920]],{stroke:BLUE});
text('uses',440,930,42,'middle',BLUE);
text('uses',1560,930,42,'middle',BLUE);
signature();
