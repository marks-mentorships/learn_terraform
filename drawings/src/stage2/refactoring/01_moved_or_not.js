// size: 2000x1150
// out: images/stage2/refactoring/01_moved_or_not.png
// Reader gets: a rename without moved destroys and creates; with moved only the label changes.
text('rename, no moved block',80,80,54,'start');
const box=(x,y,name,val)=>{rect(x,y,760,220);text(name,x+380,y+80,42);text(val,x+380,y+170,52);};
box(80,140,'random_integer.port','8028');
line(100,160,820,340,{strokeWidth:2.5,stroke:GREY});line(820,160,100,340,{strokeWidth:2.5,stroke:GREY});
box(1160,140,'random_integer.warehouse_port','(known after apply)');
text('1 to destroy',460,430,48);
text('1 to add',1540,430,48);

line(60,500,1940,500,{strokeWidth:2,stroke:GREY});

text('with a moved block',80,590,54,'start');
highlight(1420,780,240,66);
box(80,660,'random_integer.port','8028');
box(1160,660,'random_integer.warehouse_port','8028');
arrow([[855,770],[1000,755],[1145,770]],{stroke:BLUE});
text('has moved to',1000,725,40,'middle',BLUE);
text('same thing, new label:  0 to add, 0 to destroy',1000,990,50);
signature();
