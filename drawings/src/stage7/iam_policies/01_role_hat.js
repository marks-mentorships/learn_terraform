// size: 2000x1150
// out: images/stage7/iam_policies/01_role_hat.png
// Reader gets: the trust policy decides who may put on the role; the policy on the role decides what that wearer may do.

// who
text('who',250,100,52);
person(250,900,{s:0.95,pose:'point',to:[470,560],look:1,mood:'happy'});
text('a Glue job',250,990,44);

// the doorman
text('trust policy',640,100,52);
rect(420,135,440,160);
text('who may take the role:',640,195,36);
text('glue.amazonaws.com',640,255,36);
person(640,900,{s:0.62,look:-1});
text('the doorman',640,990,44);
arrow([[345,545],[450,420],[640,355],[810,350],[910,330],[960,300]],{stroke:BLUE});

// the role as a hat
text('role',1100,100,52);
curve([[985,300],[1000,180],[1100,150],[1200,180],[1215,300]]);
line(985,300,1215,300);
ell(1100,310,360,60);
text('homestay-gold-reader',1100,390,40);

// the card: the policy
line(1100,410,1100,480,{strokeWidth:2.4});
highlight(855,605,490,130);
rect(840,480,520,300);
text('policy (the card)',1100,545,44);
line(860,575,1340,575,{strokeWidth:2,stroke:GREY});
text('Allow  s3:ListBucket',870,645,36,'start');
text('the bucket',970,685,34,'start',GREY);
text('Allow  s3:GetObject',870,735,36,'start');
text('gold/*',1240,735,36,'start');
text('nothing else is allowed',1100,850,40,'middle',GREY);

// the shelves
text('homestay-lake',1700,100,52);
rect(1470,160,470,750);
line(1470,410,1940,410); line(1470,660,1940,660);
text('gold/',1500,230,48,'start');
text('daily.csv',1705,320,40);
text('can read',1705,380,40);
text('silver/',1500,480,48,'start');
text('closed',1705,570,56);
text('bronze/',1500,730,48,'start');
text('closed',1705,820,56);
line(1490,875,1920,685,{stroke:GREY}); line(1490,625,1920,435,{stroke:GREY});
arrow([[1360,720],[1420,500],[1510,360],[1600,310]]);
signature();
