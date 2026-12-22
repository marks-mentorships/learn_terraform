// size: 2000x1100
// out: images/stage0/hcl_syntax/01_parts_of_a_block.png
// Reader gets: a block is a type, two labels and arguments, and the two labels make the address.
let y=frame(120,300,1340,330,'editor','main.tf');
text('resource',170,y+85,54,'start');
text('"local_file"',490,y+85,54,'start');
text('"readme"',940,y+85,54,'start');
text('{',1250,y+85,54,'start');
text('filename = "lake/README.md"',250,y+170,50,'start');
text('}',170,y+245,54,'start');

text('block type',210,150,46);
arrow([[220,180],[260,300],[280,y+30]]);
text('resource type',640,150,46);
arrow([[650,180],[660,290],[660,y+30]]);
text('your name',1090,150,46);
arrow([[1090,180],[1070,290],[1050,y+30]]);
text('argument: name = value',1740,y+180,42);
arrow([[1520,y+168],[1250,y+150],[1010,y+160]]);

highlight(510,832,570,70);
text('local_file.readme',790,885,68);
arrow([[650,y+110],[550,720],[610,820]],{stroke:BLUE});
arrow([[1060,y+110],[1120,720],[970,820]],{stroke:BLUE});
text('the address of this resource',790,990,46);
signature();
