// size: 2000x950
// out: images/stage2/what_is_state/01_state_ties.png
// Reader gets: the state ties an address in the code to a real thing with an id.
text('your code',330,90,56);
text('the state',1000,90,56);
text('the real world',1680,90,56);

let y=frame(40,170,600,420,'editor','main.tf');
lines(['resource "local_file" "todo" {','  filename = "out/todo.txt"','  content  = "stay\\n"','}'],62,y+80,36,70,'start');

highlight(752,318,500,62);
y=frame(700,170,600,420,'editor','terraform.tfstate');
text('local_file.todo',1000,y+125,44);
arrow([[1000,y+150],[1000,y+215]]);
text('id c6f32a79...',1000,y+275,44);

y=frame(1420,170,520,420,'editor','todo.txt');
text('stay',1680,y+180,56);

arrow([[645,360],[670,352],[694,355]],{stroke:BLUE});
arrow([[1305,455],[1360,445],[1414,450]],{stroke:BLUE});

text('what you want',330,680,44,'middle',GREY);
text('address and id, side by side',1000,680,44,'middle',GREY);
text('out/todo.txt, on disk',1680,680,44,'middle',GREY);
text('without the middle column, Terraform cannot tell that this file is its own',1000,820,48);
signature();
