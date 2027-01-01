/* Carte Live et REAPER. Ce module exploite le résultat déjà lu par la bibliothèque. */
(()=>{
'use strict';
const $=id=>document.getElementById('cm'+id);
const safe=s=>String(s).replace(/[\p{Cf}\p{Cc}\u2028\u2029]/gu,'�');
const fold=s=>s.normalize('NFD').replace(/\p{M}/gu,'').toLowerCase();
const count=(n,s,p=s+'s')=>n.toLocaleString('fr-FR')+' '+(n>1?p:s);
function el(tag,text,cl){const e=document.createElement(tag);if(text!=null)e.textContent=safe(text);if(cl)e.className=cl;return e}
const put=(key,text)=>{$(key).textContent=safe(text)};
const accepts=f=>/\.(?:als|rpp(?:-bak)?)$/i.test(f.name);
const kind=f=>/\.als$/i.test(f.name)?'Ableton Live':/\.rpp-bak$/i.test(f.name)?'REAPER · copie':'REAPER';
const short=s=>s.split('/').pop();
function build(data,files,scopes){
 const docs=[],byId=new Map();
 for(const p of data.projects){
  const f=files[p.id];if(!accepts(f))continue;
  const d={id:p.id,name:f.name,path:f.webkitRelativePath||'',scope:scopes.get(f),label:p.label,
   format:kind(f),refs:[],error:p.error,usage:p.trackHints||new Map()};
  byId.set(p.id,d);docs.push(d);
 }
 if(!docs.length)return null;
 for(const link of data.links)for(const id of link.users)byId.get(id)?.refs.push(link.original);
 const labels=new Map();
 for(const d of docs)labels.set(d.name,(labels.get(d.name)||0)+1);
 for(const d of docs)d.caption=(labels.get(d.name)>1?'#'+(d.id+1)+' · ':'')+d.name;
 try{return {docs,other:files.length-docs.length,...RaccordGraphe.build(docs,true)}}
 catch(e){return {docs,problem:safe(e.message)}}
}
function describe(g){
 if(!g)return '';
 if(g.problem)return 'Carte indisponible · '+g.problem;
 return 'Carte Live et REAPER · '+count(g.docs.length,'projet')+' · '+count(g.groups.length,'groupe')+
  ' · '+count(g.edges.length,'paire reliée','paires reliées')+' · Sans lien détecté '+g.isolated.length+' · Non lus '+g.unreadable.length+' · Références écartées '+g.skipped;
}
function detail(g,add){
 if(!g||g.problem)return;
 const ids=owners=>owners.map(i=>g.docs[i].id+1).join(', ');
 add('');add('CARTE LIVE ET REAPER','Numéros de la liste des projets');
 g.groups.forEach((v,i)=>add('Groupe '+(i+1),ids(v)));
 if(g.isolated.length)add('Sans lien détecté',ids(g.isolated));
 if(g.unreadable.length)add('Non lus',ids(g.unreadable));
 for(const m of g.media)add(m.kind==='absolute'?'Chemin enregistré':'Indice relatif',m.path,'Projets '+ids(m.owners));
 add('Les groupes incluent les liens indirects. Vérifier les chemins dans le logiciel avant de déplacer quoi que ce soit.');
}
let net=null,focus=0,filter='shared',page=0,arcs=[],scope=null;
const buttons=Array.from($('Filter').children),batch=16;
const label=i=>safe(net.docs[i].caption);
const locationLabel=i=>safe(net.docs[i].label);
function forgetRisk(){
 scope=null;$('Impact').hidden=true;
 for(const k of ['Folder','Loss','People'])$(k).replaceChildren();
}
function reset(){
 if($('Dialog').open)$('Dialog').close();
 $('Example').onclick=null;
 net=null;arcs=[];focus=page=0;filter='shared';
 forgetRisk();$('Query').value='';$('Paths').open=false;
 for(const id of ['Focus','Graph','Edges','List','Info','Media','Count','Summary','PathTitle','Context'])$(id).replaceChildren();
}
function choose(i){
 if(!net.nodes[i].degree&&filter==='shared'&&!$('Query').value.trim())filter='here';
 focus=i;render();$('Dialog').scrollTop=0;$('Focus').focus({preventScroll:true});
}
function target(i,subtitle){
 const b=el('button',label(i));b.type='button';b.title=locationLabel(i);
 b.setAttribute('aria-label','Recentrer sur '+locationLabel(i)+(subtitle?' · '+subtitle:''));
 b.setAttribute('aria-pressed',String(i===focus));b.onclick=()=>choose(i);
 if(subtitle)b.append(el('small',subtitle));
 return b;
}
function draw(){
 if(!net||!$('Dialog').open||$('Body').hidden)return;
 const graph=$('Graph'),svg=$('Lines');if(!svg)return;
 svg.replaceChildren();graph.querySelectorAll('.cm-tag').forEach(t=>t.remove());
 const box=graph.getBoundingClientRect();
 const single=arcs.length<=2;
 for(const [a,b,edge,distant] of arcs){
  const left=$('Node'+a).getBoundingClientRect(),right=$('Node'+b).getBoundingClientRect();
  const x=left.right-box.left,y=left.top+left.height/2-box.top,X=right.left-box.left,Y=right.top+right.height/2-box.top;
  if(X<=x)continue;
  const mid=(x+X)/2;
  const p=document.createElementNS(svg.namespaceURI,'path');
  p.setAttribute('d','M'+x+' '+y+' C'+mid+' '+y+' '+mid+' '+Y+' '+X+' '+Y);
  p.setAttribute('stroke',distant?'#9fb5a7':'#86d8b0');p.setAttribute('stroke-width','2');
  if(distant)p.setAttribute('stroke-dasharray','5 4');svg.append(p);
  if(single&&Math.abs(Y-y)<6){
   const tag=el('span',edge.shared.length===1?short(edge.shared[0].path):count(edge.shared.length,'chemin'),'cm-tag');
   tag.title=safe(edge.shared[0].path);tag.style.left=mid+'px';tag.style.top=(y-14)+'px';graph.append(tag);
  }
 }
}
new ResizeObserver(draw).observe($('Graph'));
function render(){
 const {docs,edges,unreadable,isolated}=net;
 $('Focus').value=String(focus);
 const adj=docs.map(()=>[]);
 for(const e of edges){adj[e.a].push({i:e.b,edge:e});adj[e.b].push({i:e.a,edge:e})}
 const queue=[focus],level=new Map([[focus,0]]),via=new Map();
 for(let k=0;k<queue.length;k++)for(const {i,edge} of adj[queue[k]])if(!level.has(i)){
  level.set(i,level.get(queue[k])+1);via.set(i,{from:queue[k],edge});queue.push(i);
 }
 const unread=unreadable.includes(focus),n=adj[focus].length,more=queue.length-1-n;
 const cols=[0,1,2].map(()=>el('div',null,'cm-col'));
 const svg=document.createElementNS('http://www.w3.org/2000/svg','svg');
 svg.id='cmLines';svg.setAttribute('aria-hidden','true');
 $('Graph').replaceChildren(svg,...cols);arcs=[];
 const shown=new Set();
 for(const i of queue){
  const dist=level.get(i),v=via.get(i);
  if(dist>2||cols[dist].childElementCount>=5||v&&!shown.has(v.from))continue;
  const b=target(i);
  b.id='cmNode'+i;
  const subtitle=dist===0?(unread?'Liens inconnus':count(net.nodes[i].count,'chemin')+' · '+count(n,'voisin')):
    dist===1?count(v.edge.shared.length,'chemin partagé','chemins partagés'):'Via '+label(v.from);
  b.replaceChildren(el('em',docs[i].format),el('strong',label(i)),el('small',subtitle));
  if(dist===2)b.classList.add('cm-distant');
  cols[dist].append(b);shown.add(i);
  if(dist)arcs.push([v.from,i,v.edge,dist===2]);
 }
 if(!n)cols[1].append(el('div',unread?'Projet non lu. Impossible de conclure.':'Aucun lien détecté dans ce lot.','cm-empty'));
 if(n&&!more)cols[2].append(el('div','Aucun autre projet relié indirectement.','cm-empty'));
 let status=unread?docs[focus].error:label(focus)+' · '+count(n,'voisin direct','voisins directs')+' · '+count(more,'voisin indirect','voisins indirects')+'.';
 if(queue.length>shown.size)status+=' Aperçu sur deux niveaux et cinq voisins par niveau. Utilise le menu pour les autres projets.';
 if(!unread&&!net.nodes[focus].count)status+=' Aucune référence exploitable sur la carte. Vérifie le dossier parent.';
 put('Summary',status);
 const group=edges.filter(e=>level.has(e.a)&&level.has(e.b)).sort((a,b)=>Number(b.a===focus||b.b===focus)-Number(a.a===focus||a.b===focus));
 $('Paths').hidden=!group.length;$('Edges').replaceChildren();
 put('PathTitle','Liens du groupe · '+count(group.length,'paire de projets','paires de projets'));
 for(const e of group.slice(0,120)){
  const d=el('details');d.append(el('summary',label(e.a)+' ↔ '+label(e.b)+' · '+count(e.shared.length,'chemin')));
  d.ontoggle=()=>{
   if(!d.open){while(d.children.length>1)d.lastElementChild.remove();return}
   if(d.children.length>1)return;
   d.append(el('small',locationLabel(e.a)+' ↔ '+locationLabel(e.b)));
   for(const s of e.shared.slice(0,100))d.append(el('span',(s.kind==='absolute'?'Chemin commun · ':'Indice relatif · ')+s.path));
   if(e.shared.length>100)d.append(el('small','Aperçu de 100 chemins. Le bilan détaillé contient les références de la carte.'));
  };
  $('Edges').append(d);
 }
 if(group.length>120)$('Edges').append(el('small','120 paires affichées. Choisis un projet pour voir ses liens en priorité.'));
 $('List').replaceChildren();
 for(const i of docs.keys())if(!level.has(i)){
  const b=target(i);
  b.textContent=label(i)+' · '+(unreadable.includes(i)?'non lu':isolated.includes(i)?'sans lien détecté':'autre groupe');
  $('List').append(b);
 }
 $('Others').hidden=!$('List').childElementCount;
 page=0;lookup();draw();
}
function risk(){
 const {paths,owners}=RaccordGraphe.impact(net,$('Folder').value,scope);
 put('Loss',(scope==='relative'?'Indices relatifs · ':'')+count(owners.length,'projet')+' à vérifier pour '+count(paths,'chemin')+'.');
 $('People').replaceChildren();
 for(const [id,n] of owners){
  const b=target(id);b.textContent=locationLabel(id)+' · '+count(n,'chemin');$('People').append(b);
 }
}
function simulate(m){
 forgetRisk();scope=m.kind;
 let i=m.path.lastIndexOf('/');
 while(i>0&&$('Folder').length<64){
  const p=m.path.slice(0,i+1);if(p==='/Volumes/')break;
  const o=el('option',p);o.value=p;$('Folder').append(o);
  i=m.path.lastIndexOf('/',i-1);
 }
 if(!$('Folder').length)return;
 $('Impact').hidden=false;risk();
 $('Impact').scrollIntoView({block:'nearest'});$('Folder').focus({preventScroll:true});
}
function lookup(){
 const q=fold($('Query').value.trim());
 for(const b of buttons)b.setAttribute('aria-pressed',String(filter===b.value));
 const rows=net.media.filter(m=>(filter==='all'||(filter==='here'?m.owners.includes(focus):m.owners.length>1))&&(!q||fold(m.path).includes(q)));
 const start=page*batch;
 put('Count',rows.length>batch?(start+1)+'–'+Math.min(start+batch,rows.length)+' sur '+rows.length:count(rows.length,'chemin'));
 $('Media').replaceChildren();$('Pages').hidden=rows.length<=batch;
 $('Prev').disabled=!page;$('Next').disabled=start+batch>=rows.length;
 if(!rows.length)$('Media').append(el('small',filter==='here'&&net.unreadable.includes(focus)?'Projet non lu. Les références restent inconnues.':'Aucun chemin reconnu pour ce filtre.'));
 for(const m of rows.slice(start,start+batch)){
  const row=el('div'),id=el('div'),owners=el('div',null,'cm-owners');
  const folder=m.path.slice(0,m.path.lastIndexOf('/')+1);
  id.append(el('b',short(m.path)),el('small',(m.kind==='relative'?'Indice relatif · ':'')+folder));
  for(const i of m.owners){
   const hint=m.kind==='absolute'?net.docs[i].usage.get(m.path):'';
   owners.append(target(i,hint));
  }
  row.append(id,owners);
  if(folder&&folder!=='/'&&folder!=='/Volumes/'){
   const b=el('button','Simuler l’absence du dossier','cm-try');
   b.setAttribute('aria-label','Simuler l’absence de '+safe(folder));b.onclick=()=>simulate(m);
   row.append(b);
  }
  $('Media').append(row);
 }
}
function refresh(){forgetRisk();page=0;lookup()}
for(const b of buttons)b.onclick=()=>{filter=b.value;refresh()};
$('Query').oninput=()=>{if(filter!=='here')filter=$('Query').value.trim()?'all':'shared';refresh()};
$('Focus').onchange=()=>choose(Number($('Focus').value));
$('Dismiss').onclick=()=>{forgetRisk();$('Query').focus({preventScroll:true})};
$('Folder').onchange=risk;
function flip(by){page+=by;forgetRisk();lookup();$('Finder').scrollIntoView({block:'start'})}
$('Prev').onclick=()=>flip(-1);$('Next').onclick=()=>flip(1);
function open(g,context,example){
 reset();net=g;put('Context',context);
 $('Example').hidden=!example;$('Example').onclick=example||null;
 $('Body').hidden=!g||!!g.problem;
 if(!g||g.problem)put('Info',g?.problem||'Ajoute des projets Live (.als) ou REAPER (.rpp, .rpp-bak) dans Mes fichiers pour construire une carte.');
 else{
  const {docs,unreadable,isolated,groups,edges}=g;
  const metric=(value,text)=>{const a=el('span',null,'cm-metric');a.append(el('b',value),document.createTextNode(text));$('Info').append(a)};
  metric((docs.length-unreadable.length)+' / '+docs.length,docs.length>1?'projets lus':'projet lu');
  metric(edges.length,edges.length>1?'liens directs':'lien direct');
  metric(groups.length,groups.length>1?'groupes':'groupe');
  metric(isolated.length,'sans lien détecté');metric(unreadable.length,unreadable.length>1?'non lus':'non lu');
  if(g.other)$('Info').append(el('small',count(g.other,'document hors carte','documents hors carte')));
  if(g.skipped)$('Info').append(el('div',count(g.skipped,'référence écartée','références écartées')+' faute de chemin fiable. Pour les chemins relatifs, sélectionne le dossier parent commun en une seule fois.','cm-notice'));
  for(const [i,d] of docs.entries()){
   const o=el('option',d.label+(unreadable.includes(i)?' · non lu':''));o.value=String(i);$('Focus').append(o);
  }
  focus=groups[0]?.[0]??g.nodes.find(n=>!unreadable.includes(n.id))?.id??0;
  if(!edges.length)filter='all';
 }
 $('Dialog').showModal();$('Dialog').scrollTop=0;
 if(!$('Body').hidden)render();
}
$('Dialog').addEventListener('close',()=>{if(!$('Dialog').open)reset()});
globalThis.RaccordCarte=Object.freeze({accepts,build,open,reset,describe,detail});
})();
