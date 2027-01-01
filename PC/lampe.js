/* Raccord 1.4.0 · Indicateur local. Les opérations du moteur pilotent le tube. */
(()=>{
'use strict';
const instances=new WeakMap();
let fixed=false;
function mount(root){
 if(instances.has(root))return instances.get(root);
 const $=q=>root.querySelector(q);
 let tube=$('.rv-valve');
 if(!tube){
  tube=document.createElement('canvas');
  tube.className='rv-valve';tube.setAttribute('aria-hidden','true');
  tube.style.cssText='display:block;width:100%;height:100%;position:absolute;inset:0;pointer-events:none';
  root.append(tube);
 }
 const gauge=$('.rv-dial canvas');
const TAU=Math.PI*2, sin=Math.sin, cos=Math.cos, pow=Math.pow;
let seed=413;
const rnd=()=>{seed=(Math.imul(seed,1664525)+1013904223)>>>0;return seed/4294967296};
const config={couleur:'ambre',intensite:90,calme:false};
const reduced=matchMedia('(prefers-reduced-motion: reduce)');
let c,planes=[],live=false,goal=0,needle=0,speed=0,lit=0,activity=0,frameId=0,tickAt=0,seconds=0;
const still=()=>fixed||reduced.matches;
const palettes={
 ambre:['255,87,10','255,157,31','255,237,157'],
 cuivre:['255,47,10','255,114,50','255,223,159'],
 or:['247,130,9','255,192,50','255,248,184']
};
const glow=(i,a)=>'rgba('+palettes[config.couleur][i]+','+Math.max(0,Math.min(1,a))+')';
const grain=document.createElement('canvas');grain.width=180;grain.height=144;
const g=grain.getContext('2d'),noise=g.createImageData(180,144);
for(let i=0;i<noise.data.length;i+=4){const k=255*rnd();noise.data[i]=noise.data[i+1]=noise.data[i+2]=k;noise.data[i+3]=255}
g.putImageData(noise,0,0);
root.style.setProperty('--rv-grain','url('+grain.toDataURL()+')');
function colors(z,s){s.forEach((v,i)=>Array.isArray(v)?z.addColorStop(v[0],v[1]):z.addColorStop(i/(s.length-1),v));return z}
function vert(a,b,...s){return colors(c.createLinearGradient(0,a,0,b),s)}
function hori(a,b,...s){return colors(c.createLinearGradient(a,0,b,0),s)}
function paint(fill,edge,width){if(fill){c.fillStyle=fill;c.fill()}if(edge){c.strokeStyle=edge;c.lineWidth=width;c.stroke()}}
function box(x,y,w,h,r,fill,edge,width=1){c.beginPath();c.roundRect(x,y,w,h,r);paint(fill,edge,width)}
function oval(x,y,rx,ry,fill,edge,width=1){c.beginPath();c.ellipse(x,y,rx,ry,0,0,TAU);paint(fill,edge,width)}
function path(d,fill,stroke,width=1){let p=new Path2D(d);if(fill){c.fillStyle=fill;c.fill(p)}if(stroke){c.strokeStyle=stroke;c.lineWidth=width;c.stroke(p)}}
function ray(x,y,x2,y2,stroke,w=1){c.beginPath();c.moveTo(x,y);c.lineTo(x2,y2);paint(null,stroke,w)}
function haze(x,y,rx,ry,a,b){
 c.save();c.translate(x,y);c.scale(rx,ry);
 const z=colors(c.createRadialGradient(0,0,0,0,0,1),[a,[.42,b],'rgba(70,12,1,0)']);
 c.fillStyle=z;c.fillRect(-1,-1,2,2);c.restore();
}
function reflect(fn){for(let i=0;i<2;++i){c.save();if(i){c.translate(1000,0);c.scale(-1,1)}fn();c.restore()}}
function cylinder(x,w,y,material,r=3,stroke='#140e08',sw=1.5){
 const h=130-y;
 box(x,y,w,2*h,r,vert(y,260-y,...material),stroke,sw);
 ray(x+1.5,y+5,x+1.5,255-y,'#fffac84a',1.8);
 ray(x+w-1,y+4,x+w-1,256-y,'#120a0ab0',2);
}
const black=['#161512','#736555','#282821','#393834','#171916','#0b0c0b','#27271f','#050704'];
const brass=['#2d1907','#bc883d','#fff3bd','#ba9057','#734723','#b67d33','#46250e','#2b1d13','#886230','#211307'];
const copper=['#2a0a03','#914111','#f7a543','#592c14','#b1490b','#55230c','#230b04','#ad541c','#1c0c06'];
const silver=['#1b140c','#656054','#d9d3be','#746d5e','#484238','#514941','#191613','#3c3930','#645d49','#231c16'];
const bottle='M53 130 Q53 46 112 44 C148 44 156 26 215 26 L785 26 C844 26 852 44 888 44 Q947 46 947 130 Q947 214 888 216 C852 216 844 234 785 234 L215 234 C156 234 148 216 112 216 Q53 214 53 130 Z';
function interior(){
 c.lineCap='round';
 box(12,21,976,223,78,vert(21,244,'#0b0c0b','#10100e','#3d382f','#15100a','#8e7c58'), '#110f0d',2.4);
 box(14,26,972,213,74,vert(26,239,'#010403','#0b0b07','#0b0806','#1b1109','#080805'));
 for(let i=0;i<3;i++)box(9+i*3,45+i,982-i*6,174-i*2,35,null,'#0006',3);
 path(bottle,vert(27,234,'#191a16','#353129','#141713','#080907','#0f0b06','#17100b','#252219','#504332','#251c10'),'#8f7149',3);
 haze(500,145,440,108,glow(0,.27),glow(0,.18));
 reflect(()=>{
   cylinder(26,90,54,black,9);
   for(let j=0;j<4;j++)cylinder(94,103,64+j*17,['#311903','#ffc277','#361003'],3);
   for(const y of [71,189]){
    ray(119,y,303,y,vert(y-3,y+3,'#201910','#c27c37','#60360b','#170c07'),6);
    ray(303,y,337,y+(y<130?12:-12),'#77532f',3);
    oval(305,y,5,7,'#cb8f49','#291708',1.5);
   }
   for(const y of [97,163]){
    ray(90,y,240,y,'#b87837',4);
    ray(176,y,230,y,'#f8bc6f',1.1);
   }
   cylinder(111,39,81,brass);
   cylinder(146,46,74,black);
   cylinder(165,18,59,silver);
   cylinder(178,9,54,copper);
   oval(186,130,9,73,vert(60,200,...black),'#be8b58',2);
   cylinder(186,58,87,copper);
   for(let i=0;i<7;i++){
    cylinder(192+i*7,4,82+(i%2)*2,i%3===0?brass:copper,1,'#150903',1);
   }
   cylinder(232,17,83,silver);
   cylinder(247,10,90,brass);
   cylinder(252,29,113,copper);
   cylinder(263,12,104,black);
   cylinder(271,8,105,brass);
   cylinder(277,20,121,brass);
   for(let j=0;j<6;j++)ray(147+j*24,180,158+j*24,170,'#b3925e55',1.5);
   for(let i=0;i<42;i++){
    const x=136+168*rnd(),y=53+150*rnd();oval(x,y,rnd()+.2,rnd()+.3,'#ffb25550');
   }
 });
 for(let i=0;i<2;i++){
  const y=95+70*i;
  ray(243,y,757,y,'#3f2a13',3);
  ray(255,y-1,745,y-1,'#c389464f',1);
 }
 for(let i=0;i<17;i++){
  const x=310+i*23.75;
  oval(x,130,8.5,47,null,vert(80,180,'#9167365e','#74411a5c','#6a431940','#96643270'),1.8);
 }
}
function glass(){
 c.lineJoin='round';c.lineCap='round';
 path(bottle,vert(26,234,[0,'#ffeeb359'],[.065,'#fff6dc37'],[.13,'#c9d2c808'],[.24,'#77715b09'],[.43,'#67544504'],[.68,'#82634c04'],[.88,'#f0ab3725'],[.95,'#ffd78945'],[1,'#27140a33']),'#f8c68591',2.8);
 path('M130 53 Q179 30 221 30 L779 30 Q825 30 870 53',null,hori(130,870,'#ffffff00','#fff9e893','#ffefd797','#fff6dc88','#ffffff00'),2);
 path('M143 62 Q181 37 248 38 L734 38 Q819 38 857 62 Q771 47 668 48 L324 48 Q203 48 143 62',hori(143,857,'#ecfbfc31','#fdf8ee9a','#fbfffe44','#f6fff976','#f2ecdc66'));
 path('M205 50 C283 45 342 52 542 49 L501 51 C348 52 291 50 205 54Z','#fffefc95');
 path('M240 57 L623 53 L582 63 L260 65Z',hori(240,650,'#ffffff24','#fffeea09','#fffeea04'));
 path('M169 202 Q247 220 348 212 L719 212 Q810 211 836 199 Q791 227 729 225 L280 225 Q190 223 169 202',vert(199,226,'#ffec9d08','#ffd09830','#f6ead10c'));
 path('M196 224 Q236 231 371 229 L715 228 Q776 229 823 220',null,'#f8d49a77',2);
 reflect(()=>{
  path('M132 206 C96 183 94 78 132 55 L145 51 C114 83 116 186 150 213Z',hori(105,153,'#f1dea477','#dee0d314','#fffbd3a1','#b5b69d17'));
  path('M153 56 Q185 42 204 44 Q179 56 174 87 L141 95 Q143 72 153 56Z',vert(53,96,'#ffffff78','#fffcf409'));
  path('M162 187 C139 146 149 81 173 57',null,'#ffffff47',2);
  path('M116 130 Q113 203 174 221',null,'#fff0c966',4);
  path('M179 210 Q204 220 274 221',null,'#ffdc8c61',3);
  path('M246 46 L306 45 L289 61 L232 63 Z','#ffffff16');
  cylinder(16,54,54,black,9,'#040404',3);
  for(let i=0;i<5;i++)cylinder(26+i*7,5,57,black,1,'#0a0b07',1);
  cylinder(58,17,47,brass,5);
  cylinder(72,21,39,black,5);
  cylinder(88,19,37,brass,4);
  cylinder(103,9,41,black,2);
  cylinder(111,9,45,silver,2);
  ray(96,42,96,217,'#ffe6b132',1.8);
  ray(66,54,66,201,'#28130756',2);
  for(let i=0;i<55;i++){
   let x=65+41*rnd(),y=49+161*rnd();ray(x,y,x+rnd()*3,y+1,'#f4dea62d');
  }
  path('M202 40 Q182 42 160 55',null,'#fff6e6ba',2.5);
 });
}
const flecks=Array.from({length:62},()=>[rnd(),rnd(),rnd(),rnd()]);
function lumens(t,p){
 const k=(.82+.24*p)*config.intensite/100;
 c.save();c.globalCompositeOperation='lighter';
 c.lineCap='round';c.lineJoin='round';
 c.globalAlpha=k;
 haze(500,134,385,95,glow(0,.28+.13*p),glow(0,.11+.14*p));
 reflect(()=>{
  haze(260,131,145,94,glow(0,.37+.23*p),glow(0,.19+.09*p));
  haze(304,130,80,54,glow(1,.54+.2*p),glow(0,.22+.18*p));
  haze(297,130,24,24,glow(2,.9),glow(1,.49));
  ray(270,131,306,131,glow(1,.84),4);
  for(let q=0;q<7;q++){
   const h=q*6+5;
   oval(192+q*7,130,3,44-q*.3,null,glow(0,.27+.24*p+.12*sin(h)),2.7);
  }
  ray(184,75,184,184,glow(0,.22+.21*p),2);
 });
 const opacity=(.87+.10*p)*k;
 for(let j=0;j<7;j++){
  const trail=new Path2D();
  const g=j*2.39+swing(t,j);
  const amplitude=(j<2?8+j*4:14+j*3)*(.60+1.12*p);
  for(let i=0;i<=152;i++){
   const u=i/152,v=pow(Math.max(sin(u*Math.PI),0),.63),x=294+u*412;
   const shift=u*18+g+t*(j%2?-1:1)*1.8;
   const broad=sin(u*(7+.33*j)+g+.86*sin(shift*.43))*.7+.38*sin(shift*.94-g*.4)+.14*sin(u*37+g*1.7-t*1.85);
   const tremor=p*(.73*sin(127*u-g*3+t*3)+.33*sin(301*u+g*5)+.22*sin(453*u-2*t)+.85*sin(62*u+g+t*.9));
   const wobble=j===0?.88:2.55;
   const y=130+v*(amplitude*broad+tremor*wobble);
   if(i===0)trail.moveTo(x,y);else trail.lineTo(x,y);
  }
  const stroke=(w,col)=>{c.lineWidth=w;c.strokeStyle=col;c.stroke(trail)};
  c.globalAlpha=opacity*(j===0?1:j===1?.65:.27+.22*p);
  stroke(24,glow(0,.08));stroke(12,glow(0,.22));stroke(6,glow(0,.6));stroke(2.6,glow(1,.88));stroke(j===0?1.9:1,glow(2,.96));
 }
 c.globalAlpha=k;
 for(let j=0;j<17;j++){
  const u=j/16, x=310+u*380;
  const intensity=.22+.12*cos(16*u-t*4)+.12*p;
  oval(x,130,7.8,46,null,vert(83,177,glow(1,.04),glow(0,intensity),glow(1,.025)),1.6);
 }
 for(const [a,b,d,f] of flecks){
  const u=(a+t*(.15+.46*f))%1,x=293+414*u;
  const y=130+(b-.5)*122*sin(Math.PI*u)+6*sin(d*TAU+t*5);
  c.globalAlpha=k*(.15+p*.75)*sin(Math.PI*u)*(.4+.56*pow(cos(5*t+40*f),2));
  ray(x,y,x+(1+f*5)*p+.3,y+.1,glow(d>.6?2:1,1),.7+1.9*d);
 }
 if(p>.01){
  const u=(t*.54)%1;
  c.globalAlpha=k*p;
  haze(290+420*u,129+7*sin(11*u),66,40,glow(1,.39),glow(0,.19));
  haze(720-440*u,134+18*cos(15*u),48,38,glow(1,.21),glow(0,.18));
 }
 c.restore();
}
function swing(t,j){return .67*t+sin(t*1.43+j)*.5+sin(1.7*j+t*.66)*.75}
function meter(ratio){
 if(!gauge)return;
 c=gauge.getContext('2d');
 c.setTransform(gauge.width/300,0,0,gauge.height/190,0,0);
 c.clearRect(0,0,300,190);c.lineCap='butt';
 const pt=(a,r)=>[150+Math.sin(a)*r,215-Math.cos(a)*r];
 for(let i=0;i<=40;i++){
  const a=-.8+1.6*i/40,p=pt(a,156),q=pt(a,i%10===0?134:i%2===0?142:147);
  ray(p[0],p[1],q[0],q[1],i<32?'#312112':'#ac3b13',i%10===0?3.5:1.75);
  if(i%10===0){const t=pt(a*.89,181);c.font='bold 23px Georgia, serif';c.textAlign='center';c.fillStyle=i<32?'#251d15':'#993312';c.fillText(String(i*2.5),t[0]-(i===40?3:0),t[1]+6)}
 }
 for(const [first,last,col] of [[-.8,.48,'#493522'],[.48,.8,'#b03313']]){
  c.beginPath();c.arc(150,215,158,first-Math.PI/2,last-Math.PI/2);paint(null,col,3)
 }
 c.textAlign='center';c.font='bold 36px Georgia, serif';c.fillStyle='#3b2b1b';c.fillText('%',150,134);
 const end=pt(-.8+ratio*1.6,170);
 ray(154,215,end[0]+4,end[1]+4,'#6536164f',5);
 ray(150,215,end[0],end[1],'#54170d',4);
 ray(150,215,end[0]-1.2,end[1],'#c34114',1.9);
 oval(150,215,54,55,vert(160,187,'#967249','#28231d','#15110d'),'#141308',2);
 oval(150,215,45,48,vert(163,200,'#585142','#100d09'));
}
// Une seule décharge à la fois, enveloppe douce. Aucun tirage au repos.
let arcDue=Infinity,arc=null;
function blueArc(t){
 if(t<arcDue)return;
 if(!arc){
  arc={start:t,duration:1.04+Math.random()*.56,phi:TAU*Math.random(),side:Math.random()<.5?-1:1,split:.32+.32*Math.random()};
 }
 const u=(t-arc.start)/arc.duration;
 if(u>=1){arcDue=t+2.25+3.45*Math.random();arc=null;return}
 const p=arc.phi, drift=sin(5*u+p),side=arc.side;
 const power=pow(sin(Math.PI*u),1.25);
 const bolt=new Path2D(),branch=new Path2D();
 const channel=x=>130+side*pow(Math.max(0,sin(Math.PI*x)),.63)*(35+14*sin(x*11+p+drift)+7*sin(x*27+p+u*4)+3.3*sin(x*69+5*u)+2.5*sin(128*x+p-7*u)+1.2*sin(349*x+p+16*u));
 for(let k=0;k<=180;k++){
  const x=k/180,y=channel(x);
  if(!k)bolt.moveTo(294,y);else bolt.lineTo(294+x*412,y);
  const a=arc.split+x*.29, by=(1-x)*channel(arc.split)+x*125+sin(x*Math.PI)*(side*11*sin(8*x+2*u)+2*sin(87*x+u*6));
  if(!k)branch.moveTo(294+a*412,by);else branch.lineTo(294+a*412,by);
 }
 c.save();c.lineJoin='round';c.lineCap='round';
 c.globalCompositeOperation='lighter';
 const line=(trace,w,color,a)=>{c.strokeStyle=color;c.globalAlpha=power*a;c.lineWidth=w;c.stroke(trace)};
 line(bolt,36,'#073bff',.12);line(bolt,21,'#105bff',.24);line(bolt,12,'#1174ff',.45);
 c.globalCompositeOperation='source-over';
 line(bolt,7.4,'#154bff',.85);line(bolt,4.7,'#249cff',1);line(bolt,2.1,'#c7f7ff',1);
 c.globalCompositeOperation='lighter';
 line(branch,7,'#0858ff',.28);line(branch,3,'#25aaff',.75);line(branch,1.3,'#adfaff',.9);
 c.globalAlpha=power*.81;
 for(const x of [295,705])haze(x,130,54,49,'#cef7ff','#1373ff');
 c.restore();
}
function draw(){
 if(!planes.length||tube.width<2||tube.height<2)return;
 c=tube.getContext('2d');
 c.setTransform(tube.width/1000,0,0,tube.height/260,0,0);c.clearRect(0,0,1000,260);
 c.drawImage(planes[0],0,0,1000,260);
 lumens(seconds,Math.min(1,lit+activity*.27));
 if(live&&!still()&&!document.hidden)blueArc(seconds);
 c.drawImage(planes[1],0,0,1000,260);
 meter(needle);
}
function rebuild(){
 const d=Math.min(3,Math.max(2,window.devicePixelRatio||1));
 for(const canvas of [tube,gauge].filter(Boolean)){
  const bounds=canvas.getBoundingClientRect();canvas.width=Math.max(1,Math.round(bounds.width*d));canvas.height=Math.max(1,Math.round(bounds.height*d));
 }
 planes=[interior,glass].map(fn=>{
  const a=document.createElement('canvas');a.width=tube.width;a.height=tube.height;
  c=a.getContext('2d');c.scale(a.width/1000,a.height/260);fn();return a;
 });
 draw();
}
function animate(now){
 frameId=0;
 if(document.hidden)return;
 const dt=Math.min(.05,(now-tickAt)/1000||.02);
 if(dt<.023&&!still()){frameId=requestAnimationFrame(animate);return}
 tickAt=now;
 if(still()){
  needle=goal;speed=0;lit=live?1:0;activity=0;draw();return;
 }
 if(live||lit>.02)seconds+=dt*(1.15+.95*activity);
 lit+=((live ? .86 : 0)-lit)*(1-Math.exp(-dt*(live?6:4.7)));
 activity*=Math.exp(-dt*5);
 speed+=(goal-needle)*110*dt;
 speed*=Math.exp(-dt*11);
 needle=Math.min(1.01,Math.max(0,needle+speed*dt));
 const moving=live||lit>.006||activity>.01||Math.abs(needle-goal)>.0005||Math.abs(speed)>.002;
 if(!moving){needle=goal;lit=activity=speed=0;seconds=0}
 draw();
 if(moving)frameId=requestAnimationFrame(animate);
}
function wake(){
 if(document.hidden||still()){
  if(frameId)cancelAnimationFrame(frameId);
  frameId=0;needle=goal;lit=live?1:0;activity=speed=0;seconds=0;
  if(!document.hidden)draw();
 }else if(!frameId)frameId=requestAnimationFrame(animate);
}
const obs=new ResizeObserver(rebuild);obs.observe(tube);if(gauge)obs.observe(gauge);
document.addEventListener('visibilitychange',()=>{tickAt=performance.now();wake()});
reduced.addEventListener('change',wake);
rebuild();

 const api=Object.freeze({
  start(){
   live=true;seconds=0;needle=goal=speed=0;
   arcDue=.46+Math.random()*1.7;arc=null;activity=1;lit=.38;
   root.toggleAttribute('data-live',true);tickAt=performance.now();wake();
  },
  progress(v){
   if(!live||!Number.isFinite(v))return;
   const next=Math.max(0,Math.min(1,v));
   if(next-goal>.005)activity=Math.min(1,activity+.32);
   goal=Math.max(goal,next);
   if(!frameId)wake();
  },
  end(success=true){
   const work=live;live=false;arc=null;arcDue=Infinity;goal=success?1:0;
   if(!work){lit=activity=speed=0;needle=goal;seconds=0}
   if(still())lit=0;
   root.removeAttribute('data-live');wake();
  }
 });
 root.addEventListener('raccordMotion',wake);
 instances.set(root,api);
 return api;
}
globalThis.RaccordValve=Object.freeze({mount,freeze(value){
 fixed=Boolean(value);
 for(const n of document.querySelectorAll('#raccord-valve,#singleTube'))if(instances.has(n))n.dispatchEvent(new Event('raccordMotion'));
}});
})();
