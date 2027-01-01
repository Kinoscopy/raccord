/* Interface Bibliothèque. Toutes les valeurs importées sont affichées comme texte. */
(()=>{
'use strict';
const $=id=>document.getElementById(id);
const put=(id,t)=>{$(id).textContent=t};
const element=(tag,content,cl)=>{const n=document.createElement(tag);if(content!=null)n.textContent=content;if(cl)n.className=cl;return n};
const fmt=n=>n.toLocaleString('fr-FR');
const unit=(n,s,p=s+'s')=>fmt(n)+' '+(n>1?p:s);
function size(n){
 const i=Math.min(4,Math.max(0,Math.floor(Math.log(n||1)/Math.log(1024))));
 return (n/1024**i).toLocaleString('fr-FR',{maximumFractionDigits:1})+' '+['o','Kio','Mio','Gio','Tio'][i];
}
const safe=x=>String(x).replace(/[\p{Cc}\p{Cf}\u2028\u2029]/gu,'�');
const fold=x=>x.normalize('NFD').replace(/\p{M}/gu,'').toLowerCase();
const names={missing:'Absent',unknown:'Non vérifié',changed:'Modifié',intact:'Identique',moved:'Déplacé ou renommé',extra:'En plus',
 bytes:'Copies exactes',pcm:'Même son PCM',names:'Homonymes différents',unique:'Nom unique',check:'À départager',unsearched:'Non recherché',error:'Lecture impossible',warning:'WAV à contrôler',project:'Projet non lu'};
const tone=s=>['bytes','intact'].includes(s)?'ok':['pcm','moved','check','warning','names'].includes(s)?'care':['missing','changed','error','unknown','project'].includes(s)?'bad':'';
const lines={links:'Médias',dup:'Doublons audio',backup:'Sauvegarde',issues:'Alertes de lecture'};
const asset=__RACCORD_KIT__, mapKit=__RACCORD_CARTE__;
const carte=globalThis.RaccordCarte,scopes=new WeakMap();
let batchScope=0;
function mapFiles(){
 return mapKit.map(([path,b64])=>{
  const f=new File([Uint8Array.from(atob(b64),x=>x.charCodeAt(0))],path.split('/').pop(),{lastModified:1});
  Object.defineProperty(f,'webkitRelativePath',{value:path});scopes.set(f,0);return f;
 });
}
const perPage=30;
let input={},result=null,page=0,demo=false,active='links',task=null;
const icon=ref=>{
 const svg=document.createElementNS('http://www.w3.org/2000/svg','svg');
 const use=document.createElementNS(svg.namespaceURI,'use');
 use.setAttribute('href','#i-'+ref);svg.setAttribute('aria-hidden','true');svg.append(use);return svg;
};
function demoFiles(){
 const data={projects:[],originals:[],backup:[]};
 for(const [path,b64] of asset){
  const [kind,...parts]=path.split('/');
  const raw=atob(b64);
  const f=new File([Uint8Array.from(raw,x=>x.charCodeAt(0))],parts.at(-1),{lastModified:1});
  if(kind!=='Projets')Object.defineProperty(f,'webkitRelativePath',{value:path});
  data[kind==='Projets'?'projects':kind==='Originaux'?'originals':'backup'].push(f);
 }
 return data;
}
function announce(error=''){
 $('lbError').hidden=!error;put('lbError',error);$('lbSelectionError').hidden=!error;put('lbSelectionError',error);
}
function details(label,desc,badge,cls,makeItems){
 const row=element('details',null,'lb-row'),head=element('summary'),body=element('div');
 body.append(element('b',safe(label)),element('small',safe(desc)));
 head.append(body,element('span',badge,'lb-label '+cls));row.append(head);
 row.addEventListener('toggle',()=>{
  if(!row.open||row.children.length>1)return;
  const list=element('ul');
  const add=(name,value)=>{const li=element('li');li.append(element('span',name),element('bdi',safe(value)));list.append(li)};
  makeItems(add);row.append(list);
 });
 return row;
}
function rowFor(item){
 if(active==='links'){
  const users=item.users.map(id=>result.projects[id].label);
  const shared=users.length>1;
  const info=(shared?unit(users.length,'projet')+' en commun':users[0])+' · '+(item.suggestion?'Priorité à vérifier':item.status==='unsearched'?'Référence seule':unit(item.candidates.length,'candidat'));
  return details(item.name,info,names[item.status],tone(item.status),add=>{
   add('Ancien chemin'+(item.absolute?'':' relatif'),item.original);
   add('Projets',users.join('  ·  '));
   if(item.status==='check'&&!item.suggestion)add('Choix manuel','Aucune priorité certaine. Vérifie les prises dans ton logiciel.');
   if(item.status==='missing')add('Recherche','Aucun nom identique dans le périmètre choisi. Le fichier a pu être renommé.');
   for(const c of item.candidates)add((item.suggestion===c.path?'À vérifier en premier':'Candidat')+(c.copy?' · Sauvegarde · '+names[c.copy]:''),c.path);
  });
 }
 if(active==='dup'){
  const title=item.paths[0].split('/').pop();
  const desc=unit(item.paths.length,'fichier')+' · '+(item.mode==='bytes'?size(item.excess)+' en copies supplémentaires':item.mode==='pcm'?'Même format et mêmes échantillons, octets différents':'Même nom, contenu différent');
  return details(title,desc,names[item.mode],tone(item.mode),add=>{
   item.paths.forEach(p=>add('Originaux',p));
   add('Conseil',item.mode==='names'?'Ne les confonds pas. Compare le contenu avant de changer un lien.':'Une copie peut être nécessaire à un projet. Aucune suppression automatique.');
  });
 }
 if(active==='backup'){
  const p=item.path||item.copy;
  return details(p.split('/').pop(),p+' · '+size(item.size),names[item.status],tone(item.status),add=>{
   if(item.path)add('Original',item.path);
   if(item.copy)add('Dans la sauvegarde',item.copy);
   if(item.alternative)add('Contenu identique ailleurs',item.alternative);
   if(item.note)add('Précision',item.note);
   if(item.status==='missing')add('À vérifier','Aucune copie supplémentaire identique disponible dans le périmètre analysé.');
   if(item.status==='changed')add('À vérifier','Le fichier au même chemin est différent. Vérifie les deux versions avant toute restauration.');
   if(item.status==='unknown')add('Contrôle incomplet','Vérifie les erreurs de lecture. Ne présume pas que ce fichier est sauvegardé.');
  });
 }
 return details(item.path,item.side==='source'?'Originaux':item.side==='backup'?'Sauvegarde':'Documents sélectionnés',names[item.level],tone(item.level),add=>add('Détail',item.message));
}
const sumExcess=r=>r.dup.reduce((s,d)=>s+d.excess,0);
function metric(n,name,small,ref,cl,target,filter=''){
 const b=element('button',null,cl);b.append(element('b',n),icon(ref),element('span',name),element('small',small));
 b.onclick=()=>view(target,filter);return b;
}
function option(parent,value,title){const o=element('option',title);o.value=value;parent.append(o)}
function showStats(){
 const r=result,ok=r.tally.intact||0,exact=r.dup.filter(d=>d.mode==='bytes').length,pcm=r.dup.filter(d=>d.mode==='pcm').length;
 const count=r.projects.length-r.unparsed;
 $('lbMapLine').hidden=!r.map;put('lbMapText',carte.describe(r.map));
 $('lbResultMap').disabled=!!r.map?.problem;
 put('lbSubtitle',r.mapOnly?'Carte seule · Médias et sauvegarde non lus':fmt(r.nSource)+' originaux · '+size(r.volume)+' · '+(r.hasBackup?unit(r.nBackup,'fichier')+' dans la copie':'Sauvegarde non sélectionnée'));
 $('lbStats').replaceChildren(
  metric(fmt(count),'Projets lus',r.unparsed?unit(r.unparsed,'échec'):unit(r.refs,'référence'),'file','unique','links'),
  metric(fmt(r.shared),'Médias partagés',unit(r.links.length,'chemin')+' au total','check','mint','links','shared'),
  metric(fmt(exact),'Groupes identiques',pcm?unit(pcm,'groupe')+' PCM en plus':size(sumExcess(r))+' en copies','wave','check','dup'),
  metric(r.hasBackup?fmt(ok)+' / '+fmt(r.nSource):'—','Chemins intacts',r.hasBackup?(r.reliable?'Contenus identiques':'Contrôle à revoir'):'Copie non choisie','folder',r.hasBackup&&!r.reliable?'missing':'mint','backup'));
 const issueCount=r.issues.length+r.unparsed;
 const counts={links:r.links.length,dup:r.dup.length,backup:r.rows.length,issues:issueCount};
 for(const b of $('lbTabs').children){
  const id=b.dataset.view;
  b.replaceChildren(document.createTextNode(lines[id]),element('small',counts[id]));
  b.classList.toggle('missing',id==='issues'&&issueCount>0);
 }
 const scope=r.all?'Tous les fichiers visibles':'Audio, projets et listes TXT';
 put('lbFoot',r.mapOnly?'Carte seule · Seuls les documents Live et REAPER ont été lus. Lance une analyse complète pour comparer les dossiers choisis.':scope+' · '+unit(r.excluded,'entrée écartée','entrées écartées')+' dans les dossiers choisis. '+(r.hasBackup?'Seuls les fichiers des originaux retenus sont comparés à la copie. ':'')+(issueCount?'Consulte les alertes de lecture. ':'')+'Aucun fichier modifié.');
}
function entries(){
 const r=result;
 if(active==='links')return r.links;
 if(active==='dup')return r.dup;
 if(active==='backup')return r.rows;
 return [...r.projects.filter(p=>p.error).map(p=>({path:p.label,message:p.error,level:'project'})),...r.issues];
}
function view(id,filter=''){
 if(!result)return;
 active=id;page=0;
 const r=result, summary=$('lbAnalysis'),kind=$('lbKind'),project=$('lbProject');
 for(const b of $('lbTabs').children)b.setAttribute('aria-pressed',String(b.dataset.view===id));
 $('lbSearch').value='';kind.replaceChildren();project.replaceChildren();project.hidden=id!=='links'||!r.projects.length;
 summary.replaceChildren();
 const header=(a,b)=>{summary.append(element('h2',a),element('p',b))};
 let codes=[];
 if(id==='links'){
  header('Où ces médias sont-ils utilisés ?',r.hasSource?'Déplie un média pour voir les projets et les emplacements possibles. Un nom identique ne garantit pas la bonne prise.':'Les projets sont regroupés par chemin absolu. Ajoute les originaux pour retrouver les fichiers correspondants.');
  option(project,'','Tous les projets');
  r.projects.forEach(p=>option(project,String(p.id),safe(p.label)+(p.error?' · erreur':' · '+unit(p.count,'référence'))));
  summary.append(element('p','','lb-project-detail'));
  codes=['unique','check','missing','unsearched'];
 }else if(id==='dup'){
  header('Copies exactes et prises à distinguer',size(sumExcess(r))+' en copies exactes supplémentaires. Les équivalences PCM excluent les métadonnées. Des homonymes peuvent contenir des sons différents.');
  codes=['bytes','pcm','names'];
 }else if(id==='backup'){
  const t=r.tally,n=r.nSource-(t.intact||0);
  header(!r.hasBackup?'Aucune sauvegarde choisie':r.reliable?'Tous les originaux retenus sont identiques au même chemin':n?unit(n,'chemin')+' à vérifier':'Lectures incomplètes',
   !r.hasBackup?'Ajoute une copie et relance l’analyse pour comparer les dossiers.':
   ['intact','moved','changed','missing','unknown','extra'].map(code=>names[code]+' '+(t[code]||0)).join('  ·  '));
  if(r.hasBackup){
   const meter=element('div',null,'lb-meter');meter.setAttribute('aria-hidden','true');
   for(const [s,color] of [['intact','mint'],['moved','blue'],['changed','gold'],['missing','red'],['unknown','soft']]){
    if(t[s]){const n=element('span');n.style.flex=String(t[s]);n.style.background='var(--'+color+')';meter.append(n)}
   }
   summary.append(meter,element('p','Un fichier déplacé peut perdre son lien avec le projet. Ce contrôle ne garantit pas la restauration du projet.'));
  }
  codes=['missing','changed','moved','unknown','intact','extra'];
 }else{
  header('Limites du contrôle','Un fichier vide, inaccessible ou illisible ne peut pas être certifié. Les WAV atypiques restent comparables octet par octet.');
  codes=['error','warning','project'];
 }
 option(kind,'','Tous les résultats');
 if(id==='links')option(kind,'shared','Médias partagés ('+r.shared+')');
 if(id==='backup'&&r.hasBackup)option(kind,'diff','Écarts à vérifier');
 const counts=new Map();
 for(const x of entries()){const k=x.status||x.level||x.mode;counts.set(k,1+(counts.get(k)||0))}
 for(const c of codes)if(counts.has(c))option(kind,c,names[c]+' ('+counts.get(c)+')');
 kind.value=filter;draw();
}
function draw(){
 if(!result)return;
 const q=fold($('lbSearch').value.trim()),k=$('lbKind').value,p=$('lbProject').value;
 if(active==='links'){
  const detail=$('lbAnalysis').querySelector('.lb-project-detail');
  detail.hidden=!p;
  if(p){
   const links=result.links.filter(x=>x.users.includes(+p));
   const alerts=links.filter(x=>x.candidates.some(c=>c.copy&&c.copy!=='intact')).length;
   detail.textContent=result.projects[+p].error||[
    unit(links.length,'chemin'), 'Partagés '+links.filter(x=>x.users.length>1).length,
    ...(result.hasSource?['Noms absents '+links.filter(x=>x.status==='missing').length,'À départager '+links.filter(x=>x.status==='check').length]:[]),
    ...(result.hasBackup?['Références avec écart de sauvegarde possible '+alerts]:[])
   ].join(' · ');
  }
 }
 const all=entries().filter(x=>{
  if(p&&active==='links'&&!x.users.includes(+p))return false;
  const s=x.status||x.mode||x.level;
  if(k&&(k==='shared'?x.users.length<=1:k==='diff'?s==='intact':s!==k))return false;
  if(!q)return true;
  return [x.path,x.copy,x.original,x.alternative,x.message,...(x.paths||[])].some(t=>t&&fold(t).includes(q))||
    x.users?.some(i=>fold(result.projects[i].label).includes(q))||x.candidates?.some(c=>fold(c.path).includes(q));
 });
 const order=['missing','changed','unknown','moved','check','bytes','pcm','names','extra','intact','unique','unsearched'];
 all.sort((a,b)=>order.indexOf(a.status||a.mode)-order.indexOf(b.status||b.mode));
 const start=page*perPage,slice=all.slice(start,start+perPage);
 $('lbRows').replaceChildren(...slice.map(rowFor));
 if(!all.length)$('lbRows').append(element('p',q||p||k?'Aucun résultat pour ce filtre.':({links:'Aucune référence lue. Vérifie les projets sélectionnés.',dup:result.hasSource?'Aucune correspondance détectée parmi les fichiers audio lus.':'Choisis des originaux pour contrôler les doublons.',issues:'Aucun problème de lecture signalé.',backup:'Aucun contrôle de sauvegarde effectué.'})[active],'lb-empty'));
 put('lbCount',all.length?(start+1)+'–'+(start+slice.length)+' sur '+fmt(all.length):'0 résultat');
 $('lbPrev').disabled=!page;$('lbNext').disabled=start+slice.length>=all.length;
 $('lbPrev').parentElement.hidden=all.length<=perPage;
}
function report(r,personal){
 const t=['Raccord 1.4.0 · Bibliothèque'+(demo?' · Démonstration':''),
  'Lecture locale · '+(r.mapOnly?'Carte des projets':r.all?'Tous les fichiers visibles':'Audio, projets et listes TXT'),
  'Projets lus '+(r.projects.length-r.unparsed)+' / '+r.projects.length,
  'Références '+r.refs+' · Chemins distincts '+r.links.length+' · Partagés '+r.shared,
  'Originaux '+r.nSource+' · Audio '+r.nAudio+' · Taille '+size(r.volume),
  'Noms absents '+r.links.filter(l=>l.status==='missing').length+' · À départager '+r.links.filter(l=>l.status==='check').length,
  'Groupes audio · '+['bytes','pcm','names'].map(k=>names[k]+' '+r.dup.filter(d=>d.mode===k).length).join(' · '),
  'Copies exactes supplémentaires '+size(sumExcess(r)),
  r.hasBackup?'Sauvegarde · '+['intact','changed','missing','moved','unknown','extra'].map(s=>names[s]+' '+(r.tally[s]||0)).join(' · '):'Sauvegarde non contrôlée',
  'Alertes de lecture '+(r.issues.length+r.unparsed)+' · Entrées écartées '+r.excluded,
  'Le contrôle porte uniquement sur les fichiers retenus dans les dossiers choisis.',
  'Les liens des projets et la restauration dans le logiciel restent à contrôler.'];
 if(r.map)t.push(carte.describe(r.map));
 if(r.mapOnly)t.push('Carte seule · Projets Live et REAPER sélectionnés. Aucun dossier de médias ou de sauvegarde analysé.');
 if(!personal)return t.join('\n');
 let length=0;
 function add(...values){
  const line=values.map(safe).join('   |   ');
  if((length+=line.length+1)>16*1024*1024)throw Error('Détail trop volumineux. Réduis le lot ou enregistre seulement les totaux.');
  t.push(line);
 }
 add('');add('PROJETS');
 r.projects.forEach(p=>add(p.id+1,p.label,p.error||unit(p.count,'référence')));
 carte.detail(r.map,add);
 add('');add('MÉDIAS');
 for(const l of r.links){
  add(l.original,'Projet(s) '+l.users.map(i=>i+1).join(', '),names[l.status]);
  for(const a of l.candidates)add(l.suggestion===a.path?'Priorité à vérifier':'Candidat',a.path,a.copy?names[a.copy]:'');
 }
 add('');add('GROUPES AUDIO');
 r.dup.forEach((g,i)=>g.paths.forEach(p=>add(i+1,names[g.mode],p)));
 if(r.hasBackup){add('');add('SAUVEGARDE');r.rows.forEach(x=>add(names[x.status],x.path||'—',x.copy||'—',x.note||'',x.alternative||''))}
 for(const x of r.issues)add(x.side==='source'?'Originaux':'Sauvegarde',x.path,x.message);
 return t.join('\n');
}
function preview(){
 try{
  const t=report(result,$('lbPersonal').checked);
  if(native)put('lbPreview',t);else put('lbPreview',t.slice(0,20000)+(t.length>20000?'\nAperçu abrégé. Le fichier enregistré sera complet.':''));
  $('lbSave').disabled=false;
 }catch(e){put('lbPreview',e.message);$('lbSave').disabled=true}
}
$('lbExport').onclick=()=>{if(result){$('lbPersonal').checked=false;preview();$('lbReport').showModal()}};
$('lbPersonal').onchange=preview;
$('lbReport').onclose=()=>{put('lbPreview','');$('lbPersonal').checked=false};
$('lbSave').onclick=()=>{
 if(!result)return;
 const t=report(result,$('lbPersonal').checked);
 if(native){
  const range=document.createRange(),selection=getSelection();
  $('lbPreview').focus();range.selectNodeContents($('lbPreview'));
  selection.removeAllRanges();selection.addRange(range);
  return;
 }
 const href=URL.createObjectURL(new Blob(['\ufeff',t],{type:'text/plain;charset=utf-8'}));
 const a=element('a');a.download='Raccord-1.4.0-'+(demo?'Demo-':'')+($('lbPersonal').checked?'Bilan-prive':'Totaux')+'.txt';
 a.href=href;document.body.append(a);a.click();a.remove();setTimeout(()=>URL.revokeObjectURL(href),30000);
};
$('lbHelpBtn').onclick=()=>$('lbHelp').showModal();
document.querySelectorAll('.lb-dialog [data-dismiss]').forEach(n=>n.onclick=()=>n.closest('dialog').close());
const folderName=f=>f?.[0]?.webkitRelativePath?.split('/')[0]||'';
function update(){
 const {projects=[],originals,backup}=input;
 const busy=!!task;
 $('lbBanner').hidden=!demo;

 $('lbResults').hidden=!result||busy;$('lbExport').disabled=!result||busy;
 $('lbRunning').hidden=!busy;
 $('lbDocDetails').hidden=!projects.length;
 put('lbDocsLabel',projects.length?unit(projects.length,'projet')+' en sélection':'ALS, RPP, RPP-BAK, FCPXML, TXT');
 $('lbDocNames').replaceChildren();
 projects.forEach((f,i)=>{
  const div=element('div');
  div.append(element('bdi',safe(f.webkitRelativePath||f.name)));
  const b=element('button','Retirer');b.disabled=busy||demo;b.setAttribute('aria-label','Retirer '+safe(f.name));
  b.onclick=()=>{projects.splice(i,1);invalidate()};div.append(b);$('lbDocNames').append(div);
 });
 for(const [id,f,desc] of [['lbSrcLabel',originals,'Dossier des médias à examiner'],['lbDstLabel',backup,'Dossier de la copie à contrôler']]){
  put(id,f?safe(folderName(f))+' · '+unit(f.length,'entrée'):desc);
 }
 $('lbRemoveDst').hidden=!backup||demo;
 $('lbDistinctLabel').hidden=!backup||!originals||folderName(originals).normalize()!==folderName(backup).normalize();
 for(const b of document.querySelectorAll('.lb-side button,.lb-side input,#lbNew'))b.disabled=busy||(demo&&b.closest('#lbDocNames')!==null);
 $('lbDemo').hidden=demo;
 const canMap=projects.some(carte.accepts);
 $('lbMapOnly').disabled=busy||!canMap;
 $('lbMap').disabled=busy;
 $('lbMap').title=demo&&!result?'Explorer cinq projets fictifs':canMap?'Afficher les liens entre projets Live et REAPER':'Choisir des projets Live et REAPER';
 $('lbAll').disabled=busy||demo;
 $('lbRun').disabled=busy||(!projects.length&&!originals)||!!(backup&&!originals)||(!$('lbDistinctLabel').hidden&&!$('lbDistinct').checked);
 put('lbRun',demo?'Rejouer la démo':'Lancer l’analyse');
 put('lbExtent',backup&&!originals?'Ajoute les originaux pour comparer la sauvegarde.':$('lbAll').checked?'Tous les fichiers admissibles des deux dossiers seront lus sur cet appareil.':'Audio, projets et listes TXT. Les contenus seront lus localement.');
 refreshFace();
 if(!result)put('lbSubtitle',busy?'Analyse en cours…':'Sélectionne les fichiers et dossiers que tu autorises Raccord à lire.');
}
function invalidate(){
 result=null;page=0;mode='files';announce();carte.reset();
 $('lbMapLine').hidden=true;put('lbMapText','');
 for(const id of ['lbRows','lbStats','lbAnalysis','lbProject','lbKind','lbPreview'])$(id).replaceChildren();
 $('lbSearch').value='';$('lbPersonal').checked=false;
 update();
}
function reset(){
 if(task)return;
 input={};demo=false;
 $('lbAll').checked=false;$('lbDistinct').checked=false;
 $('lbDocDetails').open=false;
 invalidate();
}
function pick(id,kind){
 const el=$(id);
 el.onchange=()=>{
  const files=Array.from(el.files||[]);el.value='';
  if(!files.length||task)return;
  try{
   if(files.length>50000)throw Error('Choisis un dossier de 50 000 entrées au maximum.');
   if(kind==='projects'||kind==='batch'){
    const incoming=kind==='batch'?RaccordLibrary.projectFolder(files):files;
    const merged=[...(demo?[]:input.projects||[]),...incoming];
    if(merged.length>100)throw Error('Retire quelques fichiers pour rester sous 100 projets.');
    if(demo)reset();
    if(kind==='batch'){batchScope++;for(const f of incoming)scopes.set(f,batchScope)}
    input.projects=merged;
   }else{
    if(!files[0].webkitRelativePath)throw Error('Ce navigateur ne fournit pas les chemins relatifs. Choisis un dossier dans une version récente de Safari, Firefox, Chrome ou Edge.');
    if(demo)reset();
    input[kind]=files;$('lbDistinct').checked=false;
   }
   invalidate();
  }catch(e){announce(e.message+' La sélection précédente reste inchangée.')}
 };
}
for(const [id,kind] of [['Docs','projects'],['Batch','batch'],['Src','originals'],['Dst','backup']]){
 pick('lb'+id,kind);$('lbAdd'+id).onclick=()=>$('lb'+id).click();
}
$('lbRemoveDst').onclick=()=>{delete input.backup;$('lbDistinct').checked=false;invalidate()};
$('lbDistinct').onchange=$('lbAll').onchange=invalidate;
// La console reçoit exclusivement les résultats calculés dans la bibliothèque.
const face=$('raccord-valve'), q=selector=>face.querySelector(selector);
const native=globalThis.webkit?.messageHandlers?.projetNatif;
const lamp=globalThis.RaccordValve.mount(face);
const lens=$('lampPower'), keys=Array.from(face.querySelectorAll('button[data-tab]'));
let mode='files',lastStage='',changedMode=false;
const iconValve={
 file:'<path d="M5 2h9l5 5v15H5z M14 2v6h5 M9 13h6 M9 17h4"/>',
 wave:'<path d="M2 10v4m4-8v12m4-15v18m4-14v10m4-12v14m4-10v6"/>',
 folder:'<path d="M2 6a2 2 0 0 1 2-2h6l3 3h7a2 2 0 0 1 2 2v9a2 2 0 0 1-2 2H4a2 2 0 0 1-2-2z M2 10h20"/>',
 drive:'<rect x="2" y="12" width="20" height="8" rx="2"/><path d="m2 14 3-10h14l3 10M6 16h1m3 0h1"/>',
 pair:'<path d="M8 16H5a3 3 0 0 1-3-3v-8a3 3 0 0 1 3-3h8a3 3 0 0 1 3 3v3"/><rect x="8" y="8" width="14" height="14" rx="2"/>',
 ok:'<path d="m4 12 5 5L20 6"/>',warn:'<path d="M12 3 2 21h20L12 3Zm0 7v4m0 3v.2"/>',
 link:'<path d="m9 15 6-6m-4-2 2-2a5 5 0 0 1 7 7l-3 3M7 9l-3 3a5 5 0 0 0 7 7l2-2"/>'
};
const setText=(node,s)=>{if(node.textContent!==s)node.textContent=s};
function gauge(fraction){
 const v=Math.floor(Math.min(1,Math.max(0,fraction))*100);
 q('.rv-gauge').setAttribute('aria-valuenow',String(v));
 setText(q('.rv-pct'),String(v)+' %');
 $('lbProgress').value=fraction;
 if(task)lamp.progress(fraction);
}
function dialText(message){setText(q('output'),message)}
function fileKind(name){
 const ext=name.split('.').at(-1).toLowerCase();
 return ({als:'Ableton Live',rpp:'REAPER','rpp-bak':'REAPER',fcpxml:'Final Cut Pro',txt:'Liste de chemins'})[ext]||'Document';
}
function faceRows(){
 const {projects=[],originals,backup}=input;
 const r=result;
 if(mode==='files'){
  const docs=projects.slice(0,3).map(p=>[p.name.toLowerCase().endsWith('.als')?'wave':'file',p.name,fileKind(p.name)]);
  const d=docs.length>2?[docs[0],['file','Autres projets',fmt(projects.length-1)]]:docs;
  if(!docs.length)d.push(['file','Projets','Facultatifs']);
  if(d.length===1)d.push(r?['link','Chemins partagés',fmt(r.shared)]:['link','Références','—']);
  if(r?.mapOnly)return [...d,['link','Liens directs',r.map?.edges?fmt(r.map.edges.length):'—'],['folder','Médias et copie','Non lus']];
  return [...d,['folder',folderName(originals)||'Originaux',originals?unit(r?r.nSource:originals.length,r?'fichier':'entrée'):'Non choisis'],
   ['drive',folderName(backup)||'Sauvegarde',backup?unit(r?r.nBackup:backup.length,r?'fichier':'entrée'):'Non choisie']];
 }
 if(mode==='pairs'){
  const groups=m=>r?.hasSource?fmt(r.dup.filter(x=>x.mode===m).length):'—';
  return [['pair','Copies exactes',groups('bytes')],['wave','Même son PCM',groups('pcm')],['warn','Homonymes distincts',groups('names')],['folder','Volume dupliqué',r?.hasSource?size(sumExcess(r)):'—']];
 }
 const total=k=>r?.hasBackup?fmt(r.tally[k]||0):'—';
 return [['ok','Chemins intacts',r?.hasBackup?total('intact')+' / '+fmt(r.nSource):'—'],['warn','Absents',total('missing')],['warn','Modifiés',total('changed')],['file','Déplacés ou renommés',total('moved')]];
}
function panel(stage=''){
 const r=result;
 lastStage=stage;
 put('lampMode',demo?'DÉMO':'LOCAL');
 for(const b of keys)b.setAttribute('aria-pressed',String(b.dataset.tab===mode));
 setText(q('.rv-head b'),({files:'Bibliothèque',pairs:'Doublons audio',copies:'Sauvegarde'})[mode]);
 setText(q('.rv-head span'),task?'Analyse en cours':r?mode==='pairs'?'Groupes':mode==='copies'?'Fichiers':'Résultats':demo?'Fichiers fictifs':'Lecture seule');
 const list=q('.rv-list');
 list.replaceChildren(...faceRows().map(([symbol,label,value],idx)=>{
  const row=element('div',null,'rv-result');
  // Seul le pictogramme constant est du SVG. Les données utilisateur restent textuelles.
  row.innerHTML='<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">'+iconValve[symbol]+'</svg>';
  const main=element('span',safe(label)),detail=element('small',safe(value));main.title=main.textContent;row.append(main,detail);
  if(symbol==='warn'&&value!=='—'&&value!=='0')row.setAttribute('data-warn','');
  if(task&&mode==='files'&&((['projects','search'].includes(stage)&&idx<2)||(idx===2&&['read','compare'].includes(stage))||(idx===3&&stage==='backup')))row.setAttribute('data-active','');
  return row;
 }));
}
function refreshFace(){
 const busy=!!task;
 $('lbDetails').disabled=!result||busy;$('lbLocal').hidden=demo;
 $('lbDemo').disabled=$('lbBack').disabled=busy;
 $('lbHelpBtn').disabled=busy;
 lens.disabled=!!task?.cancelled;
 lens.setAttribute('aria-label',busy?'Arrêter l’analyse':$('lbRun').disabled?'Choisir les sources':demo?'Lancer la démonstration':'Lancer l’analyse');
 setText(q('.rv-power b'),busy?'Arrêt':'Lancer');
 panel();
 if(busy){dialText('Préparation…');return}
 if(!result){gauge(0);lamp.end(false);dialText($('lbError').textContent?'Analyse interrompue':$('lbRun').disabled?'Choisis les sources':'Prêt pour l’analyse');return}
 const r=result,errors=r.issues.length+r.unparsed;
 const diff=r.nSource-(r.tally.intact||0)+(r.tally.extra||0);
 const summary=errors?unit(errors,'alerte'):r.mapOnly&&r.map?.edges?unit(r.map.edges.length,'lien direct','liens directs'):r.hasBackup?unit(diff,'écart'):r.hasSource?unit(r.dup.filter(x=>x.mode==='bytes').length,'groupe identique','groupes identiques'):unit(r.shared,'chemin partagé','chemins partagés');
 dialText('Terminé · '+summary);gauge(1);
}
function prepare(){
 if(task)return;
 if(demo)reset();
 mode='files';panel();
 if(!$('lbSelection').open)$('lbSelection').showModal();
 $('lbAddDocs').focus();
}
function chooseMode(name){
 mode=name;changedMode=true;panel(lastStage);
 if(result)view(({files:'links',pairs:'dup',copies:'backup'})[name]);
}
for(const button of keys)button.onclick=()=>{
 const next=button.dataset.tab;
 if(mode==='files'&&next==='files'&&!task&&!result&&!demo){prepare();return}
 chooseMode(next);
};
$('lbDetails').onclick=()=>{if(result){$('lbResultPanel').showModal();$('lbResultPanel').scrollTop=0}};
$('lbCalm').onchange=()=>globalThis.RaccordValve.freeze($('lbCalm').checked);
$('lbClear').onclick=()=>{reset();$('lbAddDocs').focus()};
$('lbNew').onclick=prepare;
lens.onclick=()=>task?$('lbStop').click():$('lbRun').disabled?prepare():run();
function slowExample(state){
 return new Promise(resolve=>{
  let timer;
  const done=()=>{clearTimeout(timer);state.skip=null;resolve()};
  timer=setTimeout(done,420);state.skip=done;
 });
}
async function run(only=false){
 if(task||$(only?'lbMapOnly':'lbRun').disabled)return;
 const projects=only?(input.projects||[]).filter(carte.accepts):(input.projects||[]);
 const selected=only?{projects}:{...input,all:$('lbAll').checked,distinct:$('lbDistinct').checked};
 $('lbSelection').close();
 const state=task={cancelled:false,skip:null};
 mode='files';changedMode=false;
 $('lbStop').disabled=false;
 invalidate();gauge(0);lamp.start();
 const messages={projects:'Lecture des projets',search:'Recherche des médias',read:'Lecture des fichiers',compare:'Comparaison audio',backup:'Contrôle de la copie',done:'Finalisation'};
 try{
  const data=await RaccordLibrary.scan(selected,{
   cancelled:()=>state.cancelled,
   beforeFile:demo?()=>slowExample(state):undefined,
   status:(label,n,total,progress)=>{
    if(task!==state||state.cancelled)return;
    const {phase,fraction}=progress;
    if(lastStage!==phase){panel(phase);dialText(messages[phase]||label)}
    put('lbProgressLabel',label);gauge(Math.min(.999,fraction));
   }
  });
  if(state.cancelled)throw Object.assign(Error(),{name:'AbortError'});
  data.map=carte.build(data,projects,scopes);data.mapOnly=only;
  result=data;
  showStats();
  if(!changedMode)mode=data.hasBackup?'copies':data.hasSource?'pairs':'files';
  view(data.unparsed||data.issues.length?'issues':({copies:'backup',pairs:'dup',files:'links'})[mode]);
 }catch(e){
  result=null;
  announce(e.name==='AbortError'?'Analyse annulée. Les sélections sont conservées.':e.message||'Analyse interrompue. Vérifie les fichiers choisis.');
 }finally{task=null;lamp.end(!!result);update()}
 if(only&&result)openMap();
}
async function exampleMap(){
 if(task)return;
 carte.reset();announce();
 const state=task={cancelled:false,skip:null};
 $('lbStop').disabled=false;update();lamp.start();
 let graph;
 try{
  const files=mapFiles();
  const data=await RaccordLibrary.scan({projects:files},{
   cancelled:()=>state.cancelled,
   status:(label,n,total,progress)=>{dialText('Lecture des projets');gauge(progress.fraction)}
  });
  if(!state.cancelled)graph=carte.build(data,files,scopes);
 }catch(e){announce(e.name==='AbortError'?'Analyse annulée.':safe(e.message))}
 finally{task=null;lamp.end(!!graph);update()}
 if(graph)carte.open(graph,'Démonstration · Live et REAPER',null);
}
function openMap(){
 if(task)return;
 if(result?.map){
  carte.open(result.map,demo?'Démo de la bibliothèque · Live et REAPER':'Lecture locale · Live et REAPER',demo?exampleMap:null);
 }else if(demo)exampleMap();
 else if(input.projects?.some(carte.accepts))run(true);
 else{prepare();announce('Ajoute des projets Live ou REAPER pour ouvrir la carte.')}
}
$('lbRun').onclick=()=>run();
$('lbMap').onclick=$('lbResultMap').onclick=openMap;
$('lbMapOnly').onclick=()=>run(true);
$('lbStop').onclick=()=>{
 if(!task)return;
 task.cancelled=true;task.skip?.();lens.disabled=true;$('lbStop').disabled=true;
 dialText('Annulation…');put('lbProgressLabel','Annulation…');
};
function startDemo(){
 if(task)return;
 reset();demo=true;input=demoFiles();mode='files';invalidate();
}
$('lbDemo').onclick=()=>{
 if(!demo&&(input.projects?.length||input.originals||input.backup))$('lbConfirm').showModal();
 else startDemo();
};
$('lbConfirmDemo').onclick=()=>{$('lbConfirm').close();startDemo()};
for(const b of $('lbTabs').children)b.onclick=()=>view(b.dataset.view);
$('lbPrev').onclick=()=>{page--;draw()};
$('lbNext').onclick=()=>{page++;draw()};
$('lbSearch').oninput=$('lbKind').onchange=$('lbProject').onchange=()=>{page=0;draw()};
function openLibrary(){
 document.body.classList.add('shelfOpen');$('library').hidden=false;
 document.title='Raccord 1.4.0 · Bibliothèque';$('raccord-valve').focus();
 if(!result&&!task&&!input.projects&&!input.originals&&!input.backup)startDemo();
}
$('lbBack').onclick=()=>{
 if(task)return;
 if(native){native.postMessage('ouvrir');return}
 $('library').hidden=true;document.body.classList.remove('shelfOpen');
 document.title='Raccord 1.4.0 · Liens des médias';$('openLibrary').focus();
};
if(native){
 put('lbSave','Sélectionner le bilan');
 $('lbCopyNote').hidden=false;put('lbCopyNote','Clique sur Sélectionner le bilan, puis utilise ⌘C pour le copier. Les noms et les chemins sont privés.');
}
$('lbQuit').hidden=!globalThis.RaccordLocal;
$('lbQuit').onclick=()=>{$('quit').click()};
$('openLibrary').onclick=openLibrary;
if(document.body.dataset.bibliotheque==='1'||location.hash!=='#projet')openLibrary();
})();
