// size: 2000x1100
// out: images/stage0/hcl_syntax/01_parts_of_a_block.png
// Reader gets: a block is a type, two labels and arguments, and the two labels make the address.
highlight(720,82,570,70);
text('local_file.readme',1000,135,68);
text('the address of this resource',1000,225,46);

text('block type',290,420,46);
text('resource type',680,420,46);
text('your name',1220,420,46);
arrow([[680,370],[700,270],[800,245]],{stroke:BLUE});
arrow([[1220,370],[1200,270],[1130,245]],{stroke:BLUE});

let y=frame(120,550,1340,330,'editor','main.tf');
text('resource',170,y+85,54,'start');
text('"local_file"',620,y+85,54,'start');
text('"readme"',1070,y+85,54,'start');
text('{',1330,y+85,54,'start');
text('filename = "lake/README.md"',250,y+170,50,'start');
text('}',170,y+245,54,'start');
arrow([[290,445],[290,520],[290,y+30]]);
arrow([[680,445],[682,520],[680,y+30]]);
arrow([[1220,445],[1215,520],[1200,y+30]]);

text('argument: name = value',1740,y+180,42);
arrow([[1485,y+166],[1250,y+150],[1010,y+160]]);
signature();
