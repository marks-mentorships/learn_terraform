// size: 2000x1100
// out: images/stage1/dependencies/01_order.png
// Reader gets: the reference sets the order; destroy runs it backwards.
const row=(y,label,first,second)=>{
  text(label,90,y+110,56,'start');
  rect(420,y,620,200);text('listings.csv',730,y+90,46);text('id,city  2,Hanoi',730,y+155,36,'middle',GREY);
  rect(1320,y,600,200);text('listings.sha256',1620,y+90,46);text('its checksum',1620,y+155,36,'middle',GREY);
  ell(440,y,90,90,{fill:'#fff',fillStyle:'solid'});text(first,440,y+18,52);
  ell(1340,y,90,90,{fill:'#fff',fillStyle:'solid'});text(second,1340,y+18,52);
  arrow([[1310,y+100],[1180,y+100],[1055,y+100]],{stroke:BLUE});
  text('refers to',1180,y+75,38,'middle',BLUE);
};
highlight(80,160,300,70);
row(100,'create','1','2');
line(80,450,1920,450,{strokeWidth:2,stroke:GREY});
row(580,'destroy','2','1');
text('the same arrow, followed backwards',1000,930,46);
signature();
