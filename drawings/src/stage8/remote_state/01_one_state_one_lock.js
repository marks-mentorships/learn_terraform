// size: 2000x1100
// out: images/stage8/remote_state/01_one_state_one_lock.png
// Reader gets: one shared state in a bucket; An holds the lock, so Linh waits.
highlight(690,742,620,70);
text('one state for two people',1000,95,54);
text('bucket homestay-lesson8-state',1000,250,40);
cyl(660,290,680,620);
text('terraform.tfstate',1000,560,44);
text('terraform.tfstate.tflock',1000,790,44);
text('Who: an@an-laptop',1000,860,38,'middle',GREY);

person(230,930,{s:0.7,pose:'think',look:1});
text('Linh waits',230,1010,44);
frame(40,170,540,200,'terminal','Linh');
text('terraform plan',310,275,40);
text('Error acquiring the state lock',310,335,34);
arrow([[420,600],[540,720],[650,770]]);

person(1770,930,{s:0.7,pose:'rest',look:-1});
text('An holds the lock',1770,1010,44);
frame(1420,170,540,200,'terminal','An');
text('terraform apply',1690,275,40);
text('Enter a value:',1690,335,36);
arrow([[1580,600],[1480,720],[1350,780]],{stroke:BLUE,strokeWidth:4});
signature();
