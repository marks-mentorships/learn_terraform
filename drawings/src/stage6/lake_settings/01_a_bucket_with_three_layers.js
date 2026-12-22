// size: 2000x1200
// out: images/stage6/lake_settings/01_a_bucket_with_three_layers.png
// Reader gets: one bucket holds three layers, public access is locked, and versioning keeps the older copy of a file.
text('bucket homestay-lake',760,80,56);
rect(160,130,1200,930,{strokeWidth:4.5});
line(160,480,1360,480);line(160,720,1360,720);

// lock on the door
rect(1500,230,150,120,{strokeWidth:4});
curve([[1530,230],[1532,160],[1575,135],[1618,160],[1620,230]],{strokeWidth:4});
ell(1575,285,26,32,{fill:INK,fillStyle:'solid'});
text('public access block',1575,420,44);
text('four switches, all on',1575,475,40,'middle',GREY);
arrow([[1485,290],[1430,300],[1375,310]]);

text('bronze/',200,200,48,'start');
text('as it arrived',1320,200,40,'end',GREY);
// older version behind the current file
highlight(332,232,706,52);
rect(330,230,710,130,{stroke:GREY});
text('older version of bookings_2020-03.csv',685,270,34,'middle',GREY);
rect(270,290,690,130,{fill:'#fff',fillStyle:'solid'});
text('bronze/bookings/bookings_2020-03.csv',615,350,36);
text('current version',615,398,34,'middle',GREY);
arrow([[1110,405],[1085,330],[1050,290]],{stroke:BLUE});
text('versioning',1230,405,44,'middle',BLUE);
text('keeps it',1230,455,44,'middle',BLUE);

text('silver/',200,560,48,'start');
text('cleaned',1320,560,40,'end',GREY);
rect(270,590,620,90);text('silver/bookings_clean.csv',580,647,36);
text('gold/',200,800,48,'start');
text('ready for reports',1320,800,40,'end',GREY);
rect(270,850,620,90);text('gold/daily.csv',580,907,36);
text('the layers are only the start of each key',760,1130,44);
signature();
