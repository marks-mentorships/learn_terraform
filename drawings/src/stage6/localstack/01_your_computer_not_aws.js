// size: 2000x1000
// out: images/stage6/localstack/01_your_computer_not_aws.png
// Reader gets: the provider sends every call to a container on your computer, and nothing reaches real AWS.

// your computer
rect(60,90,1260,820,{strokeWidth:2.4,stroke:GREY});
text('your computer',90,150,44,'start',GREY);

highlight(110,568,590,60);
let y=frame(100,250,610,500,'editor','main.tf');
lines(['provider "aws" {','  access_key = "test"','  secret_key = "test"','  endpoints {','    s3 = "http://localhost:4566"','  }','}'],120,y+65,36,56);

y=frame(880,250,400,500,'terminal');
text('a Docker container',1080,810,42);
text('LocalStack',1080,y+80,52);
text(':4566',1080,y+145,48);
cyl(975,y+190,210,170);
text('homestay-demo',1080,y+405,36);

arrow([[720,480],[790,470],[868,478]],{stroke:BLUE,strokeWidth:5});
text('plan,',795,386,40,'middle',BLUE);
text('apply',795,434,40,'middle',BLUE);

// real AWS, never reached
ell(1700,480,460,240);
ell(1600,410,220,160);ell(1780,400,240,180);
rect(1520,400,360,160,{stroke:'none',fill:'#fff',fillStyle:'solid'});
text('real AWS',1700,500,56);
curve([[720,700],[900,830],[1200,860],[1450,760],[1540,620]],{strokeWidth:2.6,stroke:GREY});
line(1345,790,1425,870,{strokeWidth:7});line(1425,790,1345,870,{strokeWidth:7});
text('no call goes here',1640,880,42);
signature();
