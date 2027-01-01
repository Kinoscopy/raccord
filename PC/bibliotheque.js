/* Raccord 1.4.0 · Vérification locale. Les chemins lus dans un projet ne sont jamais ouverts. */
(()=>{
'use strict';
const core=globalThis.RaccordCore;
const nfc=x=>x.normalize('NFC');
const projectPattern=/\.(als|rpp|rpp-bak|fcpxml|txt)$/i;
const blank=()=>({items:[],root:'',omitted:0});
function stop(opts){
 if(opts.cancelled?.())throw Object.assign(new Error('Analyse annulée.'),{name:'AbortError'});
}
function warning(error){if(error?.name==='AbortError')throw error}
// Les bornes pondèrent les opérations, jamais le temps écoulé. Une étape absente
// laisse sa plage à la suivante. Seul un résultat entièrement construit vaut 100 %.
function monitor(opts){
 const clock=()=>globalThis.performance?.now?.()??Date.now();
 let turn=clock(),fraction=0;
 async function pause(){
  stop(opts);
  if(clock()-turn<40)return;
  await new Promise(resolve=>setTimeout(resolve,0));
  stop(opts);
  turn=clock();
 }
 function phase(stage,label,total,end){
  const start=fraction;
  let last=-Infinity,previous=-1;
  function update(n,force=false,partial=0){
   stop(opts);
   const now=clock();
   if(!force&&now-last<50)return;
   const next=n===total?end:Math.max(fraction,Math.min(end,start+(end-start)*((n+partial)/total)));
   if(n===previous&&next===fraction)return;
   last=now;previous=n;fraction=next;
   opts.status?.(label,n,total,{fraction,phase:stage});
   stop(opts);
  }
  update(0,true);
  return update;
 }
 function done(){
  stop(opts);
  opts.status?.('Analyse terminée',1,1,{fraction:1,phase:'done'});
 }
 return {phase,pause,done};
}
function inventory(files,all,projectsOnly=false){
 if(!files)return blank();
 const names=core.inventory(files), valid=new Set(names), unique=new Set();
 const root=files[0].webkitRelativePath.split('/')[0], items=[];
 for(const file of files){
  const [base,...parts]=file.webkitRelativePath.split('/');
  if(root!==base)throw Error('Choisis un seul dossier à la fois.');
  const path=parts.join('/');
  if(!valid.has(path))continue;
  const audio=globalThis.RaccordAudio.isAudio(path);
  const project=projectPattern.test(path);
  if(projectsOnly?(!project||/\.txt$/i.test(path)):(!all&&!audio&&!project))continue;
  if(unique.has(path))throw Error('Deux fichiers ont le même chemin relatif. Sépare les dossiers.');
  unique.add(path);
  items.push({path,file,audio,size:file.size});
 }
 items.sort((a,b)=>a.path<b.path?-1:a.path>b.path?1:0);
 return {items,root,omitted:files.length-items.length};
}
function projectFolder(files){
 const list=inventory(files,false,true).items;
 if(!list.length)throw Error('Aucun projet ALS, RPP, RPP-BAK ou FCPXML trouvé.');
 return list.map(r=>r.file);
}
async function loadProjects(files,opts,meter,hasSource){
 if(files.length>100)throw Error('Limite de 100 projets par analyse.');
 const projects=[],links=new Map(),seen=new Map();
 const progress=files.length?meter.phase('projects','Lecture des projets',files.length,hasSource?0.10:0.99):null;
 let refs=0,chars=0;
 for(const [id,file] of Array.from(files).entries()){
  stop(opts);
  const fileLabel=file.webkitRelativePath||file.name;
  const num=1+(seen.get(fileLabel)||0);seen.set(fileLabel,num);
  const label=fileLabel+(num>1?' ('+num+')':'');
  const project={id,label,count:0};projects.push(project);
  let doc;
  try{doc=await core.readProject(file)}catch(e){
   warning(e);project.error=e.message||'Projet illisible.';
   progress(id+1,id+1===files.length);
   await meter.pause();
   continue;
  }
  stop(opts);project.count=doc.paths.length;
  if(doc.usage?.size){
   project.trackHints=new Map();
   for(const [key,hint] of doc.usage)project.trackHints.set(nfc(key.replace(/\\/g,'/')),hint);
  }
  refs+=project.count;
  if(refs>50000)throw Error('Limite de 50 000 références sur tout le lot.');
  for(const [i,path] of doc.paths.entries()){
   if((i&255)===255)await meter.pause();
   chars+=path.length;
   if(chars>16*1024*1024)throw Error('Trop de chemins dans ce lot. Réduis le nombre de projets.');
   // Un chemin relatif peut désigner des prises distinctes dans deux sessions.
   const absolute=/^(?:[a-z]:[\\/]|\/|\\\\)/i.test(path);
   const canonical=nfc(/^(?:[a-z]:|\\\\)/i.test(path)?path.replace(/\\/g,'/'):path);
   const key=absolute?'abs:'+canonical:'rel:'+id+':'+canonical;
   if(!links.has(key))links.set(key,{original:path,users:[],absolute});
   const users=links.get(key).users;
   if(users.at(-1)!==id)users.push(id);
  }
  progress(id+1,id+1===files.length);
  await meter.pause();
 }
 return {projects,links:[...links.values()],refs};
}
async function linkProjects(links,library,hasFolder,meter){
 if(!links.length)return;
 const progress=hasFolder?meter.phase('search','Recherche des médias',links.length,0.16):null;
 // Indexer une fois par nom afin que plusieurs projets ne multiplient pas les lectures.
 const byName=new Map(),counts=new Map();
 for(const [i,item] of library.entries()){
  if((i&255)===255)await meter.pause();
  const name=nfc(item.path.split('/').pop());
  if(!byName.has(name))byName.set(name,[]);
  byName.get(name).push(item.path);
 }
 let pairs=0;
 for(const [i,link] of links.entries()){
  if((i&255)===255)await meter.pause();
  link.name=nfc(link.original.split(/[\\/]/).pop());
  counts.set(link.name,1+(counts.get(link.name)||0));
  pairs+=(byName.get(link.name)||[]).length;
  if(pairs>250000)throw Error('Trop de fichiers homonymes dans le lot. Réduis le dossier ou la liste des projets.');
 }
 for(const [i,link] of links.entries()){
  const paths=byName.get(link.name)||[];
  // Un seul nom peut avoir des milliers de candidats. Garder leur ordre.
  const hints=[];
  for(let offset=0;offset<paths.length;offset+=512){
   const candidates=paths.length<=512?paths:paths.slice(offset,offset+512);
   hints.push(...core.clues({original:link.original,candidates}));
   if(paths.length>512){
    progress?.(i,false,(offset+candidates.length)/paths.length);
    await meter.pause();
   }
  }
  const best=core.priority(hints);
  link.candidates=paths.map((path,i)=>({path,same:hints[i].same})).sort((a,b)=>b.same-a.same);
  link.status=!hasFolder?'unsearched':!paths.length?'missing':paths.length===1&&counts.get(link.name)===1?'unique':'check';
  if(best?.index!=null)link.suggestion=paths[best.index];
  progress?.(i+1,i+1===links.length);
  if((i&127)===127||paths.length>128)await meter.pause();
 }
}
async function classify(items,opts,issues,meter,hasBackup){
 if(!items.length)return;
 if(!globalThis.crypto?.subtle?.digest)throw Error('Empreintes indisponibles. Ouvre le fichier HTML décompressé dans un navigateur récent ou lance Raccord sur PC.');
 const audio=globalThis.RaccordAudio;
 const buckets={bytes:new Map(),pcm:new Map()};
 let bytes=0;
 const total=items.reduce((s,f)=>s+f.size,0);
 const reading=meter.phase('read',total?'Lecture du contenu':'Contrôle des fichiers',total||items.length,0.73);
 const progress=n=>{bytes+=n;reading(bytes)};
 for(let i=0;i<items.length;i++){
  stop(opts);
  const item=items[i];
  if(opts.beforeFile){await opts.beforeFile();stop(opts)}
  try {
   const sig=await audio.inspect(item.file,{cancelled:opts.cancelled,progress});
   stop(opts);
   if(!sig.hash)throw Error();
   for(const [mode,key] of [['bytes',item.size+'-'+sig.hash],['pcm',sig.audioHash]]){
    if(!key)continue;
    const table=buckets[mode];
    if(!table.has(key))table.set(key,[]);
    const group=table.get(key);
    group.push(item);
   }
   if(sig.warning)issues.push({path:item.path,side:item.side,message:sig.warning,level:'warning'});
  }catch(e){
   warning(e);
   issues.push({path:item.path,side:item.side,message:item.size?'Lecture impossible. Fichier non vérifié.':'Fichier vide. Contenu non vérifiable.',level:'error'});
  }
  // Un fichier inaccessible ne doit pas compter comme autant d’octets lus.
  reading(total?bytes:i+1,i+1===items.length);
  await meter.pause();
 }
 let checked=0,work=0;
 for(const table of Object.values(buckets))for(const group of table.values())work+=group.length;
 if(!work)return;
 const comparing=meter.phase('compare','Comparaison des fichiers',work,hasBackup?0.94:0.99);
 for(const [mode,table] of Object.entries(buckets)){
  for(const group of table.values()){
   const examples=[];
   for(const f of group){
    stop(opts);
    // Le condensat est un indice. Seule la relecture des deux contenus confirme.
    try{
     let representative;
     for(const other of examples){
      // Pour les grands fichiers, faire avancer la fraction à chaque paire
      // de blocs relus. Le compteur entier attend le verdict de la comparaison.
      let read=0;
      const pair=f.size+other.size;
      const progress=n=>{read+=n;if(read<pair)comparing(checked,false,read/pair)};
      if(await audio.identical(f.file,other.file,mode,{cancelled:opts.cancelled,progress})){representative=other;break}
     }
     if(!representative){examples.push(f);representative=f}
     f[mode]=representative.index;
    }catch(e){
     warning(e);
     // Si le témoin n’est plus lisible, ne certifier aucun membre du groupe.
     for(const other of group)delete other[mode];
     issues.push({path:f.path,side:f.side,message:'Comparaison interrompue. Le groupe de copies reste à vérifier.',level:'error'});
     break;
    }
    comparing(++checked);
    if((checked&255)===255||group.length>1)await meter.pause();
   }
  }
 }
 comparing(checked,true);
}
async function groups(items,field,meter){
 const map=new Map();
 for(const [i,f] of items.entries()){
  if((i&511)===511)await meter.pause();
  const k=field(f);
  if(k==null)continue;
  if(!map.has(k))map.set(k,[]);
  map.get(k).push(f);
 }
 return map;
}
async function duplicates(items,meter){
 const audio=items.filter(f=>f.audio&&f.bytes!=null);
 const result=[];
 for(const [mode,key] of [['bytes',f=>f.bytes],['pcm',f=>f.pcm],['names',f=>nfc(f.path.split('/').pop())]]){
  let i=0;
  const sets=await groups(audio,key,meter);
  for(const members of sets.values()){
   if((++i&511)===0)await meter.pause();
   if(members.length<2)continue;
   if(mode!=='bytes'&&new Set(members.map(f=>f.bytes)).size<2)continue;
   if(mode==='names'&&members.every(f=>f.pcm!=null&&f.pcm===members[0].pcm))continue;
   result.push({mode,paths:members.map(f=>f.path),size:members[0].size,excess:mode==='bytes'?(members.length-1)*members[0].size:0});
  }
 }
 return result;
}
async function compare(src,dst,incomplete,meter){
 const total=src.length+dst.length;
 const progress=meter.phase('backup','Vérification de la copie',total,0.99);
 const paths=new Map(dst.map(f=>[f.path,f]));
 const used=new Set(),rows=[];
 const same=await groups(dst,f=>f.bytes,meter), count=new Map();
 // Réserver d'abord les exemplaires intacts. Une seule copie ne peut pas couvrir deux originaux.
 for(const [i,item] of src.entries()){
  if((i&511)===511)await meter.pause();
  const other=paths.get(item.path);
  const row={path:item.path,size:item.size,status:'pending'};
  rows.push(row);
  if(other){
   used.add(other);
   row.copy=other.path;
   row.status=other.bytes==null||item.bytes==null?'unknown':item.bytes===other.bytes?'intact':'changed';
   if(row.status==='changed'&&item.pcm!=null&&item.pcm===other.pcm)row.note='Échantillons PCM identiques, fichier différent.';
  }else if(item.bytes==null)row.status='unknown';
 }
 const available=await groups(dst.filter(f=>!used.has(f)),f=>f.bytes,meter);
 for(const [i,row] of rows.entries()){
  const f=src[i];
  if(row.status==='changed'&&same.has(f.bytes))row.alternative=same.get(f.bytes)[0].path;
  if((i&255)===255){progress(i);await meter.pause()}
  if(row.status!=='pending')continue;
  const copies=available.get(f.bytes)||[],idx=count.get(f.bytes)||0,other=copies[idx];
  if(other){
   row.status='moved';row.copy=other.path;used.add(other);
   count.set(f.bytes,idx+1);
  }else{
   row.status=incomplete?'unknown':'missing';
   if(same.has(f.bytes)){row.note='Une copie identique existe déjà à un autre emplacement, affecté à un autre chemin.';row.alternative=same.get(f.bytes)[0].path}
  }
 }
 for(const [i,item] of dst.entries()){
  if(!used.has(item))rows.push({status:'extra',copy:item.path,size:item.size});
  if((i&255)===255){progress(src.length+i+1);await meter.pause()}
 }
 progress(total,true);
 return rows;
}
async function scan(input,opts={}){
 const {projects=[],originals,backup,all=false,distinct=false}=input;
 if(!projects.length&&!originals)throw Error('Choisis des projets ou un dossier de référence.');
 if(backup&&!originals)throw Error('Choisis aussi le dossier de référence.');
 if((originals?.length||0)+(backup?.length||0)>100000)throw Error('Limite de 50 000 fichiers par dossier.');
 stop(opts);
 const meter=monitor(opts);
 const source=inventory(originals,all);
 await meter.pause();
 const copy=inventory(backup,all);
 await meter.pause();
 if(originals&&!source.items.length)throw Error('Aucun fichier retenu dans le dossier de référence. Vérifie le périmètre.');
 if(backup&&originals===backup)throw Error('Choisis deux dossiers distincts.');
 if(backup&&nfc(source.root)===nfc(copy.root)&&!distinct)throw Error('Les dossiers portent le même nom. Confirme qu’ils sont distincts.');
 const data=await loadProjects(projects,opts,meter,Boolean(originals));
 await linkProjects(data.links,source.items,Boolean(originals),meter);
 const issues=[];
 source.items.forEach(f=>f.side='source');copy.items.forEach(f=>f.side='backup');
 const items=[...source.items,...copy.items];
 items.forEach((f,i)=>f.index=i);
 await classify(items,opts,issues,meter,Boolean(backup));
 await meter.pause();
 const dup=await duplicates(source.items,meter);
 const rows=backup?await compare(source.items,copy.items,copy.items.some(f=>f.bytes==null),meter):[];
 const tally={};
 for(const r of rows)tally[r.status]=(tally[r.status]||0)+1;
 const coverage=new Map(rows.filter(r=>r.path).map(r=>[r.path,r.status]));
 let covered=0;
 for(const link of data.links){
  for(const c of link.candidates){
   c.copy=coverage.get(c.path);
   if((++covered&511)===0)await meter.pause();
  }
 }
 const excluded=source.omitted+copy.omitted;
 const reliable=!!backup&&source.items.length>0&&tally.intact===source.items.length&&!issues.some(i=>i.level==='error');
 const result={...data,issues,dup,rows,tally,reliable,excluded,all,hasBackup:!!backup,hasSource:!!originals,
  nSource:source.items.length,nBackup:copy.items.length,nAudio:source.items.filter(f=>f.audio).length,
  volume:source.items.reduce((s,f)=>s+f.size,0),shared:data.links.filter(l=>l.users.length>1).length,
  unparsed:data.projects.filter(p=>p.error).length};
 await meter.pause();
 meter.done();
 return result;
}
globalThis.RaccordLibrary=Object.freeze({scan,projectFolder});
})();
