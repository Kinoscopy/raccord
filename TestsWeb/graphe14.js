/* node TestsWeb/graphe14.js — chaînes fictives, aucune lecture de projet. */
'use strict';
const assert = require('node:assert/strict');
require('../PC/graphe.js');
const {build} = globalThis.RaccordGraphe;
let checks = 0;
function eq(actual, expected) { assert.deepEqual(actual, expected); checks++; }
function refuse(docs, pattern) { assert.throws(() => build(docs), pattern); checks++; }
const doc = (path,...refs) => ({path,refs});
const shared = (path,kind='absolute') => ({path,kind});

eq(build([]), {edges:[],groups:[],isolated:[],unreadable:[],nodes:[]});
const session = [
  doc('Album/A.als','/Fictif/Commune.wav','/Fictif/Commune.wav','/Autre/Vent.wav'),
  doc('Album/Prises/B.als','/Fictif/Commune.wav','../Audio/Pluie.wav','..\\Audio\\Pluie.wav'),
  doc('Album/C.als','Audio/./Pluie.wav','/Fictif/Vent.wav'),
  doc('Album/D.als','/Autre/Commune.wav'), doc('Album/E.als'),
  {path:'Album/F.als',error:'Lecture impossible',refs:['/Fictif/Commune.wav']},
  {path:'Album/G.als'},null
];
const old = JSON.stringify(session);
const graph = build(session);
eq(JSON.stringify(session),old);
eq(graph.groups,[[0,1,2]]);
eq(graph.edges,[
  {a:0,b:1,shared:[shared('/Fictif/Commune.wav')]},
  {a:1,b:2,shared:[shared('Album/Audio/Pluie.wav','relative')]}
]);
eq(graph.isolated,[3,4]);
eq(graph.unreadable,[5,6,7]);
eq(graph.nodes.map(n => n.id), [0,1,2,3,4,5,6,7]);
eq(graph.nodes.map(n => n.degree),[1,2,1,0,0,0,0,0]);
eq(graph.nodes.map(n => n.count),[2,2,2,1,0,0,0,0]);

const win = build([
  doc('Lot\\Vue A.als','C:\\Audio\\E\u0301cho.wav','C:/Audio/Écho.wav','D:/Audio/Vent.wav'),
  doc('Lot/Vue B.als','D:\\Audio\\Vent.wav','C:/Audio/Écho.wav'),
  doc('Lot/Vue C.als','c:/Audio/Écho.wav','C:/audio/Écho.wav'),
  doc('Lot/Vue D.als','Sons/Te\u0301moin.wav'),
  doc('Lot/Vue E.als','Sons/Témoin.wav')
]);
eq(win.groups,[[0,1],[3,4]]);
eq(win.isolated,[2]);
eq(win.edges[0].shared,[shared('C:/Audio/Écho.wav'),shared('D:/Audio/Vent.wav')]);
eq(win.nodes[0],{id:0,degree:1,count:2});
eq(win.edges[1].shared,[shared('Lot/Sons/Témoin.wav','relative')]);

function disjoint(p,q,a='Lot/A.als',b='Lot/B.als') {
  const x = build([doc(a,p),doc(b,q)]);
  eq([x.edges,x.groups,x.isolated],[[],[],[0,1]]);
}
disjoint('/A/Voix.wav','/B/Voix.wav');
disjoint('Voix.wav','Voix.wav');
disjoint('Audio/Voix.wav','/Lot/Audio/Voix.wav');
disjoint('Samples/P.wav','Samples/P.wav','A.als','B.als');
disjoint('Samples/P.wav','Samples/P.wav','Lot/A.als','Lot/A.als');
disjoint('Samples/P.wav','Samples/P.wav','Lot/X/A.als','Lot/Y/B.als');
disjoint('Samples/P.wav','Samples/P.wav','Lot/A.als','Autre/B.als');
disjoint('../Lot/Voix.wav','./Voix.wav');
disjoint('../../Lot/Voix.wav','./Voix.wav','Lot/X/A.als');
for (const name of ['',null,12,'../Hors/Voix.wav','./','A/..','A//Voix.wav',
  '//serveur/Voix.wav','\\Audio\\Voix.wav','C:Audio/Voix.wav','file:///Lot/Voix.wav',
  '/Lot/../Voix.wav','https://exemple.invalid/a.wav','~/Audio/V.wav','A/\u202eV.wav']) {
  disjoint(name,name);
}
eq(build([doc('A.als','/Audio/Extrait.wav'),doc('B.als','/Audio/Extrait.wav')]).groups,[[0,1]]);
const cycle = build([doc('A.als','/1','/3'),doc('B.als','/2','/1'),doc('C.als','/3','/2')]);
eq(cycle.groups,[[0,1,2]]);
eq(cycle.nodes.map(n => n.degree),[2,2,2]);

refuse(null,/Sélection/);
refuse(Array(101),/100 projets/);
eq(build([{refs:Array(50000).fill('/X.wav')}]).nodes[0].count,1);
refuse([{refs:Array(50001)}],/50 000/);
// 50 × C(100,2) + C(71,2) + C(6,2) = 250 000 partages distincts.
const common = Array.from({length:50},(_,i) => '/S/'+i+'.wav');
const batch = Array.from({length:100},(_,i) =>
  doc('Lot/'+i+'.als',...common,...(i<71?['/S/a.wav']:[]),...(i<6?['/S/b.wav']:[])));
const full = build(batch);
eq(full.edges.length,4950);
eq(full.edges.reduce((n,e) => n + e.shared.length,0),250000);
eq(full.groups.length,1);
eq(full.nodes.every(n => n.degree===99),true);
for (const entry of batch.slice(0,2)) entry.refs.push('/S/de-trop.wav');
refuse(batch,/250 000/);
const {impact}=globalThis.RaccordGraphe;
const sim=build([
  doc('Lot/a.als','/Volumes/Un/Sons/Pluie.wav','/Volumes/Un/Sons/Mer.wav','Solo.wav'),
  doc('Lot/b.als','/Volumes/Un/Sons/Pluie.wav','/Volumes/Un/Sons 2/Mer.wav'),
  doc('Lot/c.als','/Volumes/Un-2/Sons/Pluie.wav','Audio/Essai.wav'),
  {path:'Lot/d.als',error:'lecture'}
],true);
eq(sim.skipped,1);
eq(sim.media.length,5);
eq(sim.media[0].owners,[0,1]);
eq(impact(sim,'/Volumes/Un/Sons/','absolute'),{paths:2,owners:[[0,2],[1,1]]});
eq(impact(sim,'/Volumes/Un/','absolute'),{paths:3,owners:[[0,2],[1,2]]});
eq(impact(sim,'Lot/','relative'),{paths:1,owners:[[2,1]]});
eq(impact(sim,'Lot/','absolute'),{paths:0,owners:[]});
eq(impact(sim,'/Volumes/Un/','relative'),{paths:0,owners:[]});
assert.throws(()=>impact(sim,'/Volumes/Un','absolute'),/dossier/);checks++;
// Croisement Live, REAPER et sauvegardes. Une occurrence par chemin et par projet.
const inScope = (scope, path, ...refs) => ({scope, path, refs});
const mix = build([
  inScope(0,'Groupe/Maquette.ALS', 'Samples/Mer.wav', 'C:/Stock/Prise.wav','Mer.wav'),
  inScope(0,'Groupe/Mix/Son.RPP', '..\\Samples\\Mer.wav', 'C:\\Stock\\Prise.wav','Ambiance.wav'),
  inScope(0,'Groupe/Mix/Son.RpP-BaK', 'Ambiance.wav', './Ambiance.wav', 'Ambiance.wav'),
  inScope(0,'Groupe/Autre/Son.rpp', 'Ambiance.wav'),
  inScope(0,'Groupe/Mix/Set.als', 'Ambiance.wav')
],true);
eq(mix.groups,[[0,1,2]]);
eq(mix.isolated,[3,4]);
eq(mix.skipped,2);
eq(mix.edges,[
  {a:0,b:1,shared:[shared('C:/Stock/Prise.wav'),shared('Groupe/Samples/Mer.wav','relative')]},
  {a:1,b:2,shared:[shared('Groupe/Mix/Ambiance.wav','relative')]}
]);
eq(mix.nodes.map(n => n.count),[2,3,1,1,0]);
eq(mix.nodes.map(n => n.degree),[1,2,1,0,0]);
eq(impact(mix,'Groupe/Mix/','relative'),{paths:1,owners:[[1,1],[2,1]]});
eq(impact(mix,'Groupe/','relative'),{paths:3,owners:[[1,2],[0,1],[2,1],[3,1]]});
eq(impact(mix,'C:/Stock/','absolute'),{paths:1,owners:[[0,1],[1,1]]});
eq(impact(mix,'Groupe/','absolute'),{paths:0,owners:[]});
disjoint('Ambiance.wav','Ambiance.wav','Groupe/X.rpp','Groupe/Y.als');
disjoint('Ambiance.wav','Ambiance.wav','Groupe/X.rpp','Groupe/Y/M.rpp');
disjoint('Ambiance.wav','Ambiance.wav','X.rpp','Y.rpp-bak');
disjoint('Ambiance.wav','Ambiance.wav','','');
disjoint('Ambiance.wav','Ambiance.wav','Groupe/X.rpp','Groupe/X.rpp');
disjoint('Ambiance.wav','/Groupe/Ambiance.wav','Groupe/X.rpp','Groupe/Y.rpp-bak');
disjoint('Ambiance.wav','ambiance.wav','Groupe/X.rpp','Groupe/Y.rpp-bak');
disjoint('../Groupe/Test.wav','Test.wav','Groupe/X.rpp','Groupe/Y.rpp-bak');
disjoint('C:Test.wav','C:Test.wav','Groupe/X.rpp','Groupe/Y.rpp-bak');
disjoint('Test.wav','Test.wav','Groupe/X.txt','Groupe/Y.rpp');
const unicode = build([
  inScope(32,'E\u0301tude\\Me\u0301dias\\X.RPP','E\u0301cho.wav'),
  inScope(32,'Étude/Médias/Y.rpp-bak','Écho.wav')
],true);
eq(unicode.media,[{path:'Étude/Médias/Écho.wav',kind:'relative',owners:[0,1]}]);

// Une racine ambiguë est écartée pour tous ses projets, y compris au sein d’un même lot.
// Les références absolues restent utilisables. Une autre racine conserve ses propres liens.
const scoped = [
  inScope(1,'Été/A.als','Audio/X.wav','/Stock/X.wav'),
  inScope(1,'Été/B.rpp','Audio/X.wav'),
  inScope(2,'E\u0301te\u0301/C.RPP','Audio/X.wav','/Stock/X.wav'),
  inScope(2,'Été/D.rpp-bak','Audio/X.wav'),
  inScope(3,'Hiver/X.rpp','Y.wav'),
  inScope(3,'Hiver/Y.rpp-bak','Y.wav')
];
const ambiguous = build(scoped,true);
eq(ambiguous.groups,[[0,2],[4,5]]);
eq(ambiguous.skipped,4);
eq(ambiguous.isolated,[1,3]);
eq(ambiguous.media,[
  {path:'/Stock/X.wav',kind:'absolute',owners:[0,2]},
  {path:'Hiver/Y.wav',kind:'relative',owners:[4,5]}
]);
eq(impact(ambiguous,'Été/','relative'),{paths:0,owners:[]});
eq(impact(ambiguous,'/Stock/','absolute'),{paths:1,owners:[[0,1],[2,1]]});
const failed = build([scoped[0],scoped[1],{path:'Été/C.rpp',scope:2,error:'Lecture'}],true);
eq(failed.unreadable,[2]);
eq(failed.isolated,[0,1]);
eq(failed.skipped,2);
eq(build([scoped[0],scoped[1]],true).groups,[[0,1]]);
eq(build([scoped[0],{...scoped[1],scope:undefined}]).groups,[]);
eq(build([scoped[0],{...scoped[1],scope:'1'}]).groups,[]);
eq(build([inScope(1,'','/A.wav'),inScope(2,'','/A.wav')]).groups,[[0,1]]);
refuse([doc('Mix/A.rpp', ...Array(4096).fill('X'.repeat(4096)))], /Trop de chemins/);
console.log('Graphe Live et REAPER • '+checks+' contrôles réussis.');
