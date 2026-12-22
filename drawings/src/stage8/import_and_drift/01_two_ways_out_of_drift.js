// size: 2000x1150
// out: images/stage8/import_and_drift/01_two_ways_out_of_drift.png
// Reader gets: after drift you choose: apply if the code is right, edit the code if reality is right.
highlight(700,212,600,62);
text('the plan shows drift',1000,90,52);
rect(600,130,800,160);
lines(['code:   purpose = "reports"','real:   purpose = "scratch"'],720,190,40,60);
arrow([[800,300],[560,380],[500,470]]);
arrow([[1200,300],[1440,380],[1500,470]]);
text('the code is right',470,540,46);
text('reality is right',1530,540,46);
rect(160,580,620,180);
text('terraform apply',470,655,44);
text('the real tag goes back',470,720,36,'middle',GREY);
rect(1220,580,620,180);
text('edit the code',1530,655,44);
text('purpose = "scratch"',1530,720,38,'middle',GREY);
arrow([[470,770],[560,880],[760,950]]);
arrow([[1530,770],[1440,880],[1240,950]]);
rect(780,900,440,130,{stroke:BLUE,strokeWidth:4});
text('No changes',1000,985,50,'middle',BLUE);
signature();
