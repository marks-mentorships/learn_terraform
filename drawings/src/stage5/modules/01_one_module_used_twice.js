// size: 2000x1150
// out: images/stage5/modules/01_one_module_used_twice.png
// Reader gets: one module folder is used twice; other values go in, and only the output comes out.
highlight(640,62,720,64);
text('one folder: modules/dataset',1000,108,50);
text('root module: the folder where you run Terraform',1000,190,38,'middle',GREY);
rect(40,220,1920,830,{strokeWidth:2.2,stroke:GREY});
text('values go in',300,285,44);
text('only the output comes out',1650,285,44);

const machine=(y,label,inputs,path)=>{
  rect(720,y,560,290);
  text('module "'+label+'"',1000,y+60,42);
  line(720,y+85,1280,y+85,{strokeWidth:2});
  text('local_file.readme',1000,y+170,40);
  text('(inside, hidden)',1000,y+230,34,'middle',GREY);
  inputs.forEach(([s,c],i)=>{const yy=y+65+i*85;
    text(s,90,yy+12,38,'start',c||INK);
    arrow([[610,yy],[660,yy],[716,yy]]);});
  arrow([[1280,y+150],[1340,y+150],[1400,y+150]],{stroke:BLUE,strokeWidth:4});
  text('output "path"',1420,y+125,36,'start',BLUE);
  text(path,1420,y+190,40,'start');
};
machine(340,'bookings',[['name = "bookings"'],['owner = "An"'],['layer: "bronze" (default)',GREY]],'lake/bronze/bookings');
machine(700,'daily_revenue',[['name = "daily_revenue"'],['owner = "Tuan"'],['layer = "gold"']],'lake/gold/daily_revenue');
signature();
