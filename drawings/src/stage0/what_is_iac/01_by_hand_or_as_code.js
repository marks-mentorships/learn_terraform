// size: 2000x1200
// out: images/stage0/what_is_iac/01_by_hand_or_as_code.png
// Reader gets: clicking leaves no record of how the bucket was made; one file makes the same bucket again for dev and prod.
text('by hand',430,80,56);
text('as code',1400,80,56);
line(850,50,850,1080,{strokeWidth:2,stroke:GREY});

// left: a person clicks a bucket together in a web console
let y=frame(330,150,470,400,'browser','web console');
text('Create bucket',565,y+70,42);
rect(380,y+100,370,64,{strokeWidth:2.2});text('homestay-lake',565,y+145,38);
rect(440,y+210,250,76);text('Create',565,y+262,42);
person(170,1010,{s:0.95,pose:'point',to:[430,y+265],look:1,mood:'unsure'});
arrow([[565,560],[600,640],[610,715]]);
cyl(500,730,220,200);
text('?',610,880,110);
text('homestay-lake',610,985,40);
text('made in 2019. how? nobody remembers',430,1080,40,'middle',GREY);

// right: one file, two buckets
highlight(905,232,600,56);
y=frame(890,150,630,330,'editor','main.tf');
lines(['resource "aws_s3_bucket" "lake" {','  bucket = "homestay-${var.env}"','}'],915,y+55,36,64);
text('you write what must exist',1205,560,42);
text('Terraform works out the steps',1205,625,42);
arrow([[1530,290],[1590,275],[1650,270]],{stroke:BLUE});
arrow([[1530,400],[1600,540],[1660,640]],{stroke:BLUE});
text('plan, apply',1700,500,44,'middle',BLUE);
cyl(1670,170,220,200);text('dev',1780,300,52);
text('homestay-dev',1780,425,40);
cyl(1670,590,220,200);text('prod',1780,720,52);
text('homestay-prod',1780,845,40);
text('the same bucket, made twice from one file',1400,1010,44);
signature();
