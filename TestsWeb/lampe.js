// Scénario WebKit hors écran. Horloge de rendu pilotée manuellement.
// Vraies lectures de File et comparaison de leurs octets par le moteur de production.
const by=id=>document.getElementById(id),one=s=>document.querySelector(s),go=()=>by('lampPower').click();
const face=by('raccord-valve'),tube=one('.rv-valve');
const status=()=>one('.rv-line output').textContent;
const pct=()=>Number(one('.rv-gauge').getAttribute('aria-valuenow'));
const open=()=>face.hasAttribute('data-live');
let count=0,t=performance.now(),frame=0,waiting=new Map(),paused,blueFrames=0;
function check(v,label){if(!v)throw Error(label+' '+status()+' • '+by('lbError').textContent);count++}
function step(n){
 while(n-->0){
  t+=42;const all=[...waiting.values()];waiting.clear();all.forEach(fn=>fn(t));
 }
}
const blue=()=>{
 const w=tube.width,h=tube.height;
 const arr=tube.getContext('2d').getImageData(.31*w,.24*h,.38*w,.53*h).data;
 for(let k=0;k<arr.length;k+=4)if(arr[k+2]>155&&arr[k+2]>arr[k]+55)return true;
 return false;
};
function pick(id,files){
 const el=by(id);Object.defineProperty(el,'files',{value:files,configurable:true});
 el.dispatchEvent(new Event('change'));delete el.files;
}
const file=(path,body)=>{
 const f=new File([body],path.split('/').pop());Object.defineProperty(f,'webkitRelativePath',{value:path});return f;
};
const wait=async cond=>{for(let k=0;k<200&&!cond();k++)await new Promise(r=>setTimeout(r,25));check(cond(),'Attente dépassée')};
Object.defineProperty(document,'hidden',{value:false,configurable:true});
window.requestAnimationFrame=cb=>{waiting.set(++frame,cb);return frame};
window.cancelAnimationFrame=id=>waiting.delete(id);
document.dispatchEvent(new Event('visibilitychange'));step(70);
check(tube.width>400&&tube.height>80,'tube');check(!blue()&&!open(),'veille');
check(by('lampMode').textContent==='DÉMO'&&!by('lbDetails').disabled===false,'prêt');
go();step(6);check(open()&&!by('lampPower').disabled,'lancement');go();await wait(()=>!open());step(60);
check(pct()===0&&!blue()&&status().includes('interrompue'),'annulation');
by('lbNew').click();check(by('lbSelection').open,'ouverture');
const size=2*1024*1024+53,data=new Uint8Array(size);
data[17]=1;const a=file('Sources/Essai.aif',data);
const b=file('Sauvegarde/Essai.aif',data),d=file('Sources/Essai-copie.aif',data);
let calls=0;
const original=a.slice.bind(a);
a.slice=(i,j)=>{
 const part=original(i,j);const read=part.arrayBuffer.bind(part);
 part.arrayBuffer=async()=>{
  calls++;
  if(calls===1||calls===3)await new Promise(ok=>{paused=()=>{paused=null;ok()}});
  return read();
 };
 return part;
};
pick('lbDocs',[file('Selection.txt','/Avant/Essai.aif')]);
pick('lbSrc',[a,d]);pick('lbDst',[b]);
by('lbRun').click();await wait(()=>!!paused);
check(open()&&status().includes('Lecture')&&pct()<73,'lecture réelle');
check(!by('lbSelection').open&&by('lampMode').textContent==='LOCAL','sources réelles');
let first=0,shape='';
for(let i=0;i<64;i++){step(1);if(blue()){first=i;break}}
check(first>0,'décharge bleue en cours de lecture');step(6);
check(blue(),'filament visible');
const current=tube.toDataURL();step(2);check(current!==tube.toDataURL(),'flux électrique');
by('lbCalm').click();step(2);check(!blue(),'extinction par demande');
const fixed=tube.toDataURL();step(10);check(tube.toDataURL()===fixed,'lumière fixe');
by('lbCalm').click();step(2);
paused();await wait(()=>!!paused||!open());
check(paused&&open()&&pct()>=73&&pct()<100&&status().includes('Comparaison'),'relecture comparative');
for(let i=0;i<170;i++){step(1);if(blue()){blueFrames++;break}}
check(blueFrames>0,'retour éclair après désactivation du mode fixe');
step(6);
if(globalThis.captureTube)return JSON.stringify({checks:count,phase:status(),fraction:pct(),azur:blue()});
paused();await wait(()=>!open());step(64);
check(!blue()&&!waiting.size&&pct()===100,'arrêt au bilan');
check(!by('lbExport').disabled&&!by('lbDetails').disabled,'bilan disponible');
check(by('lbStats').textContent.includes('1 / 2')&&by('lbRows').textContent.includes('Absent'),'réserve une copie');
by('lbDetails').click();check(by('lbResultPanel').open,'détail');
check(document.documentElement.scrollWidth<=document.documentElement.clientWidth,'largeur');
return JSON.stringify({checks:count,phase:status(),fraction:pct(),lectures:calls,first});
