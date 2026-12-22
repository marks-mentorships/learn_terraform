// size: 2000x1200
// out: images/stage3/for_each/01_names_or_numbers.png
// Reader gets: for_each names each copy by its key; count numbers them, so removing the middle one shifts the later ones.
text('for_each: copies have names',520,80,52);
text('count: copies have numbers',1500,80,52);
line(1030,40,1030,1140,{strokeWidth:2,stroke:GREY});

let y=frame(80,130,880,240,'editor','one resource block');
text('for_each = toset(["bronze", "silver", "gold"])',520,y+70,36);
text('a set of 3 strings',520,y+135,36,'middle',GREY);
highlight(195,555,730,80);
line(130,375,130,970,{stroke:BLUE,strokeWidth:3});
['bronze','silver','gold'].forEach((n,i)=>{const cy=610+i*180;
  arrow([[130,cy-15],[160,cy-17],[190,cy-15]],{stroke:BLUE});
  text('local_file.layer["'+n+'"]',560,cy,42);text('lake/'+n+'/README.md',560,cy+55,36,'middle',GREY);});

text('before',1270,180,44);
text('remove "Hue"',1750,180,44);
const rows=[['[0] Hanoi','[0] Hanoi','no change'],['[1] Hue','[1] Da Nang','replaced'],['[2] Da Nang','(gone)','destroyed']];
rows.forEach(([a,b,c],i)=>{const cy=260+i*200;
  rect(1100,cy,330,100);text(a,1265,cy+65,42);
  if(i<2){rect(1580,cy,330,100);text(b,1745,cy+65,42);} else text(b,1745,cy+65,42,'middle',GREY);
  arrow([[1445,cy+50],[1505,cy+44],[1565,cy+50]]);
  text(c,1745,cy+145,36,'middle',GREY);});
text('one city removed,',1500,940,42);
text('two copies are touched',1500,1000,42);
signature();
