// size: 2000x1200
// out: images/stage4/docker_provider/01_what_stays.png
// Reader gets: containers get replaced often; the volume holds the data and stays.
rect(690,60,620,120);text('Terraform  (main.tf)',1000,138,54);
arrow([[760,190],[560,290],[470,390]]);
arrow([[690,120],[270,160],[80,420],[90,720],[310,850]]);
arrow([[1240,190],[1440,290],[1530,390]]);
const dash={strokeLineDash:[18,14]};
rect(170,400,600,230,dash);
text('docker_container.warehouse',470,475,42);text('tf-warehouse',470,540,44);
text('replaced often',470,600,40,'middle',GREY);
rect(1230,400,600,230,dash);
text('docker_container.loader',1530,475,42);text('tf-net-loader',1530,540,44);
text('runs once, then stops',1530,600,40,'middle',GREY);
arrow([[1220,515],[1000,515],[785,515]],{stroke:BLUE});
text('psql -h tf-warehouse',1005,490,38,'middle',BLUE);
text('docker_network',1002,580,36,'middle',GREY);text('found by name',1002,630,36,'middle',GREY);
highlight(330,1035,290,58);
line(470,640,470,745);
cyl(330,750,280,260);
text('tf-warehouse-data',470,895,30);
text('stays',475,1080,54);
text('docker_volume.data',660,860,42,'start');
text('/var/lib/postgresql',660,925,40,'start',GREY);
signature();
