// Scénario hors écran, fichiers fictifs et aucune ouverture du sélecteur système.
const by=id=>document.getElementById(id),click=id=>by(id).click(),rows=()=>[...by('lbRows').querySelectorAll('details')];
const txt=id=>by(id).textContent, tick=()=>new Promise(r=>setTimeout(r,25));
let checks=0;
function check(v,label){if(!v)throw Error('Bibliothèque · '+label+' • '+txt('lbError'));checks++}
async function wait(){for(let i=0;i<320&&by('lbBack').disabled;i++)await tick();check(!by('lbBack').disabled,'temps dépassé')}
const tab=t=>by('lbTabs').querySelector('[data-view="'+t+'"]').click();
const input=(id,value,event='change')=>{by(id).value=value;by(id).dispatchEvent(new Event(event))};
const pick=(id,files)=>{const n=by(id);Object.defineProperty(n,'files',{value:files,configurable:true});n.dispatchEvent(new Event('change'));delete n.files};
function fake(path,contents){
 const f=new File([contents],path.split('/').pop());
 if(path.includes('/'))Object.defineProperty(f,'webkitRelativePath',{value:path});
 return f;
}
// Le nouveau démarrage présente le jeu prêt. Accélérer seulement les pauses des exemples.
const timer=window.setTimeout.bind(window);
window.setTimeout=(f,ms,...a)=>timer(f,ms===420?0:ms,...a);
click('lampPower');await wait();
check(!by('library').hidden&&!by('lbResults').hidden,'démarrage');
check(!by('lbBanner').hidden,'démo explicite');
check(txt('lbStats').includes('6 / 9')&&txt('lbStats').includes('7 références'),'kit');
check(rows().length===9,'neuf chemins');
check(['Absent','Modifié','Déplacé ou renommé'].every((t,i)=>rows()[i].querySelector('.lb-label').textContent===t),'écarts');
input('lbKind','diff');check(rows().length===3,'filtre écarts');
rows()[2].open=true;await tick();check(txt('lbRows').includes('Voix/Entretien copie.wav'),'renommé');
by('lbStats').children[1].click();check(rows().length===1&&txt('lbRows').includes('Pluie.wav'),'partage');
rows()[0].open=true;await tick();check(['Session.als','Montage.rpp'].every(t=>txt('lbRows').includes(t)),'noms des projets');
tab('links');check(rows().length===6,'chemins uniques');
input('lbProject','0');check(rows().length===4&&txt('lbAnalysis').includes('4 chemins'),'filtre REAPER');
input('lbProject','1');check(rows().length===3&&txt('lbAnalysis').includes('3 chemins'),'filtre Live');
input('lbProject','');input('lbSearch','vEnt','input');
check(rows().length===1&&txt('lbRows').includes('À départager'),'recherche');
tab('dup');check(rows().length===3,'doublons et homonymes');
input('lbKind','pcm');check(rows().length===1&&txt('lbRows').includes('PCM'),'PCM');
input('lbSearch','ANNOTÉE','input');check(rows().length===1,'accents');
tab('issues');check(!rows().length,'aucune alerte');
click('lbExport');check(by('lbReport').open&&!/Pluie|Montage|\.wav|\.als|Volumes/.test(txt('lbPreview')),'anonymisation');
click('lbPersonal');check(txt('lbPreview').includes('Montage.rpp')&&txt('lbPreview').includes('Pluie.wav'),'export détaillé');
by('lbReport').close();await tick();check(!txt('lbPreview')&&!by('lbPersonal').checked,'purge');
click('lbBack');check(by('library').hidden,'projet unique');
click('openLibrary');check(!by('library').hidden&&txt('lbStats').includes('6 / 9'),'retour');
click('lbNew');check(by('lbResults').hidden&&by('lbRun').disabled&&!txt('lbStats'),'nouvelle analyse');
pick('lbDocs',[fake('liste.txt','/ancien/Mer.aiff')]);click('lbRun');await wait();
check(txt('lbRows').includes('Non recherché')&&by('lbBanner').hidden,'projet seul');
pick('lbBatch',[fake('P/casse.als','abc')]);click('lbRun');await wait();
check(txt('lbRows').includes('Projet non lu'),'analyse partielle');
by('lbDocNames').lastChild.querySelector('button').click();check(by('lbResults').hidden&&!txt('lbDocNames').includes('casse.als'),'retirer projet');
pick('lbSrc',[fake('S/<img>.aiff','abc'),fake('S/Mer.aiff','abc'),fake('S/disque.pdf','a')]);
pick('lbDst',[fake('S/Mer.aiff','abc')]);check(by('lbRun').disabled&&!by('lbDistinctLabel').hidden,'mêmes noms');
click('lbDistinct');click('lbRun');await wait();check(txt('lbStats').includes('1 / 2'),'une copie ne couvre pas deux originaux');
check(!by('lbRows').querySelector('img')&&txt('lbRows').includes('<img>'),'affichage comme texte');
click('lbAll');click('lbRun');await wait();check(txt('lbStats').includes('1 / 3'),'extension au PDF');
click('lbRemoveDst');click('lbRun');click('lbStop');await wait();check(txt('lbError').includes('annulée')&&!by('lbRun').disabled,'annulation');
click('lbClear');pick('lbSrc',Array.from({length:31},(_,i)=>fake('X/'+i+'.mp3','contenu '+i)));
pick('lbDst',[fake('Y/0.mp3','contenu 0')]);click('lbRun');await wait();
check(rows().length===30&&!by('lbNext').disabled,'pagination');click('lbNext');check(rows().length===1&&by('lbNext').disabled,'page 2');
click('lbClear');check(!txt('lbRows')&&!txt('lbStats')&&!txt('lbDocNames')&&!by('lbAll').checked,'effacement');
click('lbDemo');click('lampPower');await wait();check(txt('lbStats').includes('6 / 9'),'relance');
check(document.documentElement.scrollWidth<=window.innerWidth+1,'largeur');
window.setTimeout=timer;
return 'Bibliothèque · '+checks+' contrôles réussis, interface '+(window.RaccordLocal?'PC':'autonome');
