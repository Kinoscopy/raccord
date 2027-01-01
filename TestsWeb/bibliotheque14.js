/* node TestsWeb/bibliotheque14.js — n’ouvre que les exemples de Raccord.
 * Les chemins déclarés par les projets sont des chaînes de caractères fictives. */
'use strict';
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const {File} = require('node:buffer');
if (!globalThis.crypto) globalThis.crypto = require('node:crypto').webcrypto;
require('../PC/moteur.js');
require('../PC/empreintes.js');
require('../PC/bibliotheque.js');
const {scan, projectFolder} = globalThis.RaccordLibrary;
let checks = 0;
function eq(actual, expected) {
  assert.deepStrictEqual(actual, expected);
  checks++;
}
async function refuse(input, error, options) {
  await assert.rejects(() => scan(input, options), error);
  checks++;
}
function file(relative, content) {
  const name = relative.split('/').pop();
  const result = new File([content], name, {lastModified: 0});
  Object.defineProperty(result, 'webkitRelativePath', {value: relative.includes('/') ? relative : ''});
  return result;
}
const kit = path.resolve(__dirname, '../Exemples/Bibliotheque');
function example(relative) {
  const source = path.join(kit, relative);
  assert.ok(fs.realpathSync(source).startsWith(fs.realpathSync(kit) + path.sep));
  return file(relative, fs.readFileSync(source));
}
function entries(folder) {
  const root = path.join(kit, folder);
  const files = [];
  function walk(dir) {
    for (const entry of fs.readdirSync(dir, {withFileTypes: true})) {
      const current = path.join(dir, entry.name);
      if (entry.isDirectory()) walk(current);
      else if (entry.isFile() && entry.name.endsWith('.wav')) {
        files.push(example(path.relative(kit, current).split(path.sep).join('/')));
      }
    }
  }
  assert.ok(fs.realpathSync(root).startsWith(fs.realpathSync(kit) + path.sep));
  walk(root);
  return files;
}
const rowsFor = result => Object.fromEntries(result.rows.filter(x => x.path).map(x => [x.path, x]));
const source = entries('Originaux'), backup = entries('Sauvegarde');
const sound = source.find(f => f.name === 'Pluie.wav');
const sea = source.find(f => f.name === 'Mer.wav');
const labelled = source.find(f => f.name === 'Mer annotee.wav');
const montage = example('Projets/Montage.rpp');

async function fixtures() {
  const projects = [montage, file('References.txt', '/Volumes/Fictif/Commun/Pluie.wav\n/Manquant/Loin.wav')];
  const r = await scan({projects, originals: source, backup});
  eq([r.nSource, r.nBackup, r.nAudio, r.hasSource, r.hasBackup], [9, 8, 9, true, true]);
  eq(r.volume, source.reduce((n, f) => n + f.size, 0));
  eq(r.tally, {intact: 6, moved: 1, missing: 1, changed: 1});
  eq([r.issues, r.excluded, r.reliable], [[], 0, false]);
  eq([r.refs, r.links.length, r.shared, r.unparsed], [6, 5, 1, 0]);
  eq(r.projects.map(x => x.count), [4, 2]);
  const byName = name => r.links.find(x => x.name === name);
  eq(byName('Pluie.wav').users, [0, 1]);
  eq(byName('Pluie.wav').status, 'unique');
  eq(byName('Entretien.wav').candidates[0].copy, 'moved');
  eq(byName('Pas.wav').candidates[0].copy, 'missing');
  eq(byName('Loin.wav').status, 'missing');
  eq(byName('Vent.wav').candidates.map(x => x.path), ['A/Vent.wav', 'B/Vent.wav']);
  eq(byName('Vent.wav').status, 'check');
  eq(byName('Vent.wav').suggestion, undefined);
  const rows = rowsFor(r);
  eq(rows['Voix/Entretien.wav'].copy, 'Voix/Entretien copie.wav');
  eq(rows['Sons/Porte.wav'].status, 'changed');
  eq(rows['Effets/Pas.wav'].status, 'missing');
  eq(r.dup.length, 3);
  const duplicates = Object.fromEntries(r.dup.map(g => [g.mode, g]));
  eq(duplicates.bytes.paths, ['Commun/Pluie.wav', 'Copie/Pluie double.wav']);
  eq(duplicates.pcm.paths, ['Ambiances/Mer.wav', 'Etiquettes/Mer annotee.wav']);
  eq(duplicates.names.paths, ['A/Vent.wav', 'B/Vent.wav']);
  eq([duplicates.bytes.excess, duplicates.pcm.excess, duplicates.names.excess], [sound.size, 0, 0]);
  const meta = await scan({originals: [file('A/V.wav', sea)], backup: [file('B/V.wav', labelled)]});
  eq(meta.tally, {changed: 1});
  eq(meta.rows[0].note.includes('PCM'), true);
  eq(meta.reliable, false);
}

async function projectsAndNames() {
  const list = [file('P/notices/A.txt', 'x'), file('P/audio.aiff', 'x'), file('P/.cache/S.als', 'x'),
    file('P/a.RPP-BAK', 'x'), file('P/b.als', 'x'), file('P/c.fcpxml', 'x'), file('P/d.rpp', 'x')];
  eq(projectFolder(list).map(f => f.name), ['a.RPP-BAK', 'b.als', 'c.fcpxml', 'd.rpp']);
  assert.throws(() => projectFolder(list.slice(0, 3)), /Aucun projet/); checks++;
  const one = file('Session.txt', 'Prises/X.wav\nPrises/X.wav\nC:\\Témoin\\Écho.wav');
  const two = file('Session.txt', 'Prises/X.wav\nC:/Te\u0301moin/E\u0301cho.wav');
  const batch = await scan({projects: [one, two]});
  eq(batch.projects.map(p => p.label), ['Session.txt', 'Session.txt (2)']);
  eq([batch.refs, batch.shared, batch.hasSource, batch.reliable], [4, 1, false, false]);
  eq(batch.links.filter(l => !l.absolute).map(l => l.users), [[0], [1]]);
  eq(batch.links.find(l => l.absolute).users, [0, 1]);
  eq(batch.links.every(l => l.status === 'unsearched'), true);
  const candidates = [file('Disque/Repli/X.wav', sea), file('Disque/Prises/X.wav', sound)];
  const linked = await scan({projects: [one, two], originals: candidates});
  eq(linked.links.filter(l => l.name === 'X.wav').map(l => l.status), ['check', 'check']);
  eq(linked.links[0].suggestion, 'Prises/X.wav');
  eq(linked.links[0].candidates.map(c => c.same), [1, 0]);
  eq(linked.hasBackup, false);
  eq(linked.rows, []);
  const alias = file('Disque/Lien.wav', sound);
  Object.defineProperty(alias, 'isSymbolicLink', {value:true});
  const inventory = [...candidates, alias, file('Disque/.cache/X.wav', sound),
    file('Disque/Ancien.app/Y.wav', sound), file('Disque/image.png', 'image'),
    file('Disque/Documents.lnk', 'raccourci'), file('Disque/Journal.txt', 'liste')];
  const filtered = await scan({originals: inventory});
  eq([filtered.nSource, filtered.nAudio, filtered.excluded], [3, 2, 5]);
  const all = await scan({originals: inventory, all: true});
  eq([all.nSource, all.nAudio, all.excluded], [4, 2, 4]);
  eq(all.dup.map(g => g.mode), ['names']);
}

async function allocation() {
  const originals = [file('A/a.wav', sound), file('A/b.wav', sound)];
  const intact = await scan({originals, backup: [file('B/a.wav', sound), file('B/b.wav', sound)]});
  eq(intact.tally, {intact: 2});
  eq(intact.reliable, true);
  const one = await scan({originals, backup: [file('B/b.wav', sound)]});
  eq(one.tally, {missing: 1, intact: 1});
  eq(rowsFor(one)['a.wav'].alternative, 'b.wav');
  eq(one.reliable, false);
  const newPath = await scan({originals, backup: [file('B/nouveau.wav', sound)]});
  eq(newPath.tally, {moved: 1, missing: 1});
  eq(newPath.rows.filter(r => r.copy === 'nouveau.wav').length, 1);
  const two = await scan({originals, backup: [file('B/bis.wav', sound), file('B/ter.wav', sound),
    file('B/Autre.wav', sea)]});
  eq(two.tally, {moved: 2, extra: 1});
  eq(new Set(two.rows.map(r => r.copy)).size, 3);
  eq(two.rows.find(r => r.status === 'extra').copy, 'Autre.wav');
  const changed = await scan({originals: [originals[0]], backup: [file('B/a.wav', sea), file('B/x.wav', sound)]});
  eq(rowsFor(changed)['a.wav'].status, 'changed');
  eq(rowsFor(changed)['a.wav'].alternative, 'x.wav');
  eq(changed.reliable, false);
}

async function errorsAndCancellation() {
  const bad = file('Projet.txt', 'Son.mp3');
  bad.arrayBuffer = async () => { throw Error('Ne pas publier le détail de lecture'); };
  const broken = await scan({projects: [bad, file('Incomplet.rpp', '<REAPER_PROJECT\n<TRACK'), montage]});
  eq(broken.unparsed, 2);
  eq(broken.projects.map(p => p.count), [0, 0, 4]);
  eq(broken.projects[0].error.includes('détail'), false);
  function unreadable(relative) {
    const f = file(relative, sound);
    f.slice = () => { throw Error('Détail confidentiel'); };
    return f;
  }
  const badSource = await scan({originals: [unreadable('A/x.wav'), file('A/vide.wav', '')],
    backup: [file('B/x.wav', sound)]});
  eq(badSource.tally, {unknown: 2});
  eq(badSource.issues.every(i => i.side === 'source' && i.level === 'error'), true);
  eq(badSource.issues.length, 2);
  eq(JSON.stringify(badSource).includes('confidentiel'), false);
  eq(badSource.reliable, false);
  const badCopy = await scan({originals: [file('A/x.wav', sound)], backup: [unreadable('B/x.wav')]});
  eq(badCopy.tally, {unknown: 1});
  eq(badCopy.issues[0].side, 'backup');
  const noProof = await scan({originals: [file('A/x.wav', sound)], backup: [unreadable('B/y.wav')]});
  eq(rowsFor(noProof)['x.wav'].status, 'unknown');
  let interrupted = false;
  const unstable = file('B/a.wav', sound);
  unstable.slice = (...args) => {
    if (interrupted) throw Error('Lecture interrompue');
    return Blob.prototype.slice.call(unstable, ...args);
  };
  const reread = await scan({originals: [file('A/a.wav', sound)], backup:[unstable]}, {
    status(stage) { if (stage === 'Comparaison des fichiers') interrupted = true; }
  });
  eq(reread.tally, {unknown: 1});
  eq(reread.reliable, false);
  eq(reread.issues.some(i => i.level === 'error'), true);
  await refuse({originals: source}, {name:'AbortError'}, {cancelled:() => true});
  for (const step of ['Lecture des projets', 'Lecture du contenu', 'Comparaison des fichiers']) {
    let cancel = false;
    await refuse({projects: [montage], originals: source, backup}, {name:'AbortError'}, {
      status(stage, n) { if (step === stage && (n > 0 || step === 'Lecture des projets')) cancel = true; },
      cancelled: () => cancel
    });
  }
}

function trace() {
  const events = [];
  return {
    events,
    status(label, n, total, detail) { events.push({label, n, total, ...detail}); }
  };
}

function checkProgress(events, expected) {
  const phases = [...new Set(events.map(e => e.phase))];
  eq(phases, [...expected, 'done']);
  eq(events[0].fraction, 0);
  eq(events.at(-1), {label:'Analyse terminée', n:1, total:1, phase:'done', fraction:1});
  eq(events.slice(0, -1).every(e => e.phase !== 'done' && e.fraction < 1), true);
  eq(events.every((e, i) => Number.isFinite(e.fraction) && e.fraction >= 0 &&
    (!i || e.fraction >= events[i-1].fraction)), true);
  eq(events.every((e, i) => Number.isInteger(e.n) && e.n >= 0 && e.n <= e.total && e.total > 0 &&
    (!i || e.phase !== events[i-1].phase || e.n >= events[i-1].n)), true);
  eq(events.every(e => !/[\\/]|\.(wav|rpp|txt)/i.test(e.label)), true);
}

async function progression() {
  const full = trace();
  const projects = [montage, file('Prive.txt', '/Commun/Mer.wav')];
  let files = 0;
  const r = await scan({projects, originals:source, backup}, {
    status:full.status, beforeFile:async () => { files++; }
  });
  const phases = ['projects','search','read','compare','backup'];
  checkProgress(full.events, phases);
  eq(files, source.length + backup.length);
  const last = phase => full.events.filter(e => e.phase === phase).at(-1);
  eq(phases.map(p => last(p).fraction), [0.10, 0.16, 0.73, 0.94, 0.99]);
  eq(phases.map(p => last(p).n === last(p).total), [true,true,true,true,true]);
  eq([last('projects').n, last('search').n, last('backup').n], [2, r.links.length, 17]);
  eq(last('read').n, [...source, ...backup].reduce((n,f) => n + f.size, 0));
  eq(r.tally, {intact:6, moved:1, missing:1, changed:1});

  const docs = trace(), audio = trace(), empty = trace(), rejected = trace();
  await scan({projects}, docs);
  checkProgress(docs.events, ['projects']);
  await scan({originals:[sound]}, audio);
  checkProgress(audio.events, ['read','compare']);
  const zero = await scan({originals:[file('A/vide.wav', '')], backup:[file('B/vide.wav', '')]}, empty);
  checkProgress(empty.events, ['read','backup']);
  const zeroReads = empty.events.filter(e => e.phase === 'read');
  eq([zeroReads[0],zeroReads.at(-1)].map(e => [e.n,e.total]), [[0,2],[2,2]]);
  eq([zero.volume,zero.tally,zero.issues.length], [0,{unknown:1},2]);
  const missing = file('A/secret.wav', sound);
  missing.slice = () => { throw Error('Lecture impossible'); };
  const failed = await scan({originals:[missing]}, rejected);
  checkProgress(rejected.events, ['read']);
  eq(rejected.events.filter(e => e.phase === 'read').every(e => e.n === 0), true);
  eq(failed.issues.length, 1);

  const invalid = trace();
  await refuse({projects:Array(101).fill(montage)}, /100 projets/, invalid);
  eq(invalid.events.some(e => e.fraction === 1), false);
  for (const phase of phases) {
    const log = trace();
    let cancelled = false;
    await refuse({projects, originals:source, backup}, {name:'AbortError'}, {
      cancelled:() => cancelled,
      status(...args) {
        log.status(...args);
        const e = log.events.at(-1);
        if (e.phase === phase && e.n > 0) cancelled = true;
      }
    });
    eq(log.events.at(-1).phase, phase);
    eq(log.events.every(e => e.fraction < 1), true);
  }

  // L’annulation pendant le rappel de démonstration précède toute lecture.
  let cancelled = false, slices = 0;
  const waiting = file('A/attente.mp3', 'abc');
  waiting.slice = () => { slices++; throw Error('Lecture prématurée'); };
  await refuse({originals:[waiting]}, {name:'AbortError'}, {
    cancelled:() => cancelled,
    beforeFile:async () => { cancelled = true; }
  });
  eq(slices, 0);
}

async function cadence() {
  // Horloge contrôlée pour vérifier la fréquence sans attendre le temps réel.
  const native = Object.getOwnPropertyDescriptor(globalThis, 'performance');
  let now = 0;
  Object.defineProperty(globalThis, 'performance', {configurable:true, value:{now:() => now}});
  try {
    const log = trace();
    const originals = Array.from({length:12}, (_,i) => file('A/'+i+'.mp3', 'x'));
    await scan({originals}, {status:log.status, beforeFile:async () => { now += 10; }});
    eq(log.events.filter(e => e.phase === 'read').map(e => e.n), [0,5,10,12]);

    // Une paire de plus de deux Mio déclenche plusieurs lectures et relectures.
    const block = new Uint8Array(2*1024*1024+64);
    const pair = [file('A/1.mp3',block), file('A/2.mp3',block)];
    for (const f of pair) f.slice = (...args) => {
      now += 60;
      return Blob.prototype.slice.call(f, ...args);
    };
    const large = trace();
    const result = await scan({originals:pair}, large);
    checkProgress(large.events, ['read','compare']);
    eq(large.events.some(e => e.phase === 'read' && e.n === 2*1024*1024), true);
    eq(large.events.some(e => e.phase === 'compare' && e.n === 1 && e.fraction > 0.86 && e.fraction < 0.99), true);
    eq(result.dup[0].mode, 'bytes');

    // Vérifier qu’une interruption par la boucle d’événements passe durant la recherche.
    const many = Array.from({length:600}, (_,i) => file('A/'+i+'/X.wav',''));
    const project = file('Lot.txt','/599/X.wav');
    const linked = await scan({projects:[project], originals:many});
    eq([linked.links[0].candidates.length, linked.links[0].suggestion], [600,'599/X.wav']);
    let cancelled = false, last;
    await refuse({projects:[project], originals:many}, {name:'AbortError'}, {
      cancelled:() => cancelled,
      status(label,n,total,{phase}) {
        last = phase;
        if (phase === 'search' && !n) {
          now += 60;
          setTimeout(() => { cancelled = true; }, 0);
        }
      }
    });
    eq(last, 'search');
  } finally {
    Object.defineProperty(globalThis, 'performance', native);
  }
}

async function bounds() {
  await refuse({}, /projet|référence/);
  await refuse({projects:[montage], backup}, /référence/);
  await refuse({originals:source, backup:source}, /distincts/);
  const same = [file('Médias/A.wav', sound)], similar = [file('Me\u0301dias/A.wav', sound)];
  await refuse({originals:same, backup:similar}, /même nom/);
  eq((await scan({originals:same, backup:similar, distinct:true})).reliable, true);
  await refuse({originals:[file('A/x.wav', sound),file('B/x.wav', sea)]}, /seul dossier/);
  await refuse({originals:[sound,sound]}, /même chemin/);
  await refuse({originals:[file('A/fichier.png','x')]}, /Aucun fichier retenu/);
  await refuse({originals:[file('A/'+ 'd/'.repeat(33)+'B.wav',sound)]}, /32 niveaux/);
  await refuse({projects:Array(101).fill(montage)}, /100 projets/);
  await refuse({originals:Array(50001).fill(sound)}, /50 000/);
  const large = file('Références.txt', Array.from({length:5000}, (_,i) => i + '/A.wav').join('\n'));
  await refuse({projects:Array(11).fill(large)}, /50 000 références/);
  await refuse({projects:[large], originals:Array.from({length:51}, (_,i) => file('Disque/'+i+'/A.wav', sound))},
    /homonymes/);
}

(async () => {
  await fixtures();
  await projectsAndNames();
  await allocation();
  await errorsAndCancellation();
  await progression();
  await cadence();
  await bounds();
  console.log('Bibliothèque • '+checks+' contrôles réussis, deux projets simulés et kit de sauvegarde.');
})().catch(error => { console.error(error); process.exitCode = 1; });
