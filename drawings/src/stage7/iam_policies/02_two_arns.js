// size: 2000x1000
// out: images/stage7/iam_policies/02_two_arns.png
// Reader gets: listing is a right on the bucket ARN, reading a file is a right on the object ARN.

text('one bucket, two kinds of ARN',1000,85,56);

// the bucket with objects inside
cyl(760,170,480,700);
text('homestay-lake',1000,330,46);
['bronze/bookings.csv','silver/bookings.csv'].forEach((s,i)=>{rect(800,400+i*120,400,80);text(s,1000,452+i*120,36);});
highlight(805,645,390,70);
rect(800,640,400,80);text('gold/daily.csv',1000,692,36);

// left: the bucket itself
text('the bucket',340,250,52);
text('arn:aws:s3:::homestay-lake',370,330,38);
text('s3:ListBucket',370,420,46);
text('shows the names of all files',370,480,36,'middle',GREY);
arrow([[640,320],[700,290],[765,270]]);

// right: objects under gold/
text('the objects under gold/',1630,560,48);
text('arn:aws:s3:::homestay-lake/gold/*',1630,640,38);
text('s3:GetObject',1630,730,46);
text('reads what is in a file',1630,790,36,'middle',GREY);
arrow([[1340,665],[1275,680],[1210,680]],{stroke:BLUE});

text('the /gold/* at the end is what makes the difference',1000,945,40);
signature();
