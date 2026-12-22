// size: 2000x1100
// out: images/stage3/variables_and_outputs/01_values_in_values_out.png
// Reader gets: four places can set a variable, -var on the command line wins, and an output hands a result back.
text('values in',330,90,56);
text('value out',1700,90,56);
text('weakest',330,160,38,'middle',GREY);
highlight(80,745,500,80);
const src=[['default = "Hanoi"',250],['TF_VAR_city=Dalat',430],['terraform.tfvars: "Hue"',610],["-var 'city=Da Nang'",800]];
src.forEach(([s,y])=>{text(s,330,y,40);arrow([[590,y-14],[680,y-14+(530-y)*0.15],[770,500+(y-530)*0.35]]);});
arrow([[50,240],[40,500],[50,780]],{stroke:GREY});
text('strongest: wins',330,880,38,'middle',GREY);
let y=frame(790,230,700,580,'editor','main.tf');
lines(['variable "city" {','  type = string','}','','resource "local_file" "report" {','  content = var.city','}','','output "report_file" {','  value = ...filename','}'],815,y+55,36,42);
arrow([[1500,520],[1550,505],[1600,520]],{stroke:BLUE,strokeWidth:4});
frame(1610,380,340,260,'terminal','');
text('terraform',1780,520,38);
text('output',1780,575,38);
text('out/da nang-bookings.txt',1700,720,34);
signature();
