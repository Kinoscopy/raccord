'use strict';

// Node.js 22+ · node TestsWeb/reaper132.js depuis Sources.
// Seul le texte du projet fictif est lu. Les médias du kit sont recensés par nom.
const { readFileSync, readdirSync } = require('node:fs');
const { join } = require('node:path');
const assert = require('node:assert/strict');

let checks = 0, stage = 'initialisation';
function same(actual, expected, label) {
  stage = label;
  assert.deepStrictEqual(actual, expected);
  checks++;
}
function namesOnly(base, prefix = '') {
  const paths = [];
  for (const entry of readdirSync(base, { withFileTypes: true })) {
    if (entry.name.startsWith('.')) continue;
    const relative = prefix + entry.name.normalize('NFC');
    if (entry.isDirectory()) paths.push(...namesOnly(join(base, entry.name), relative + '/'));
    if (entry.isFile()) paths.push(relative);
  }
  return paths;
}
const block = (name, ...lines) => ['<' + name, ...lines, '>'].join('\n');
const project = (...lines) => block('REAPER_PROJECT 0.1 "7.0/win64" 1700000000', ...lines);
const source = path => block('SOURCE WAVE', 'FILE "' + path + '" 1');
const item = path => block('ITEM', source(path));

async function test() {
  require('../PC/moteur.js');
  const core = globalThis.RaccordCore;
  const read = (text, ext = 'rpp') => core.readProject(new File([text], 'Essai.' + ext));
  async function reject(text, label) {
    stage = label;
    await assert.rejects(() => read(text));
    checks++;
  }

  stage = 'lecture du kit';
  const kit = join(__dirname, '..', 'Exemples');
  const raw = readFileSync(join(kit, 'Demo-REAPER.rpp'), 'utf8');
  const live = await read(raw, 'RPP');
  const demo = core.reaperDemo();
  const expected = new Map([
    ['Samples/Imported/Signal & témoin.wav', 'Piste 1 · Signal · 1 utilisation'],
    ['D:\\Film\\Prise A\\Ambiance.wav', 'Piste 2 · Ambiance · 1 utilisation'],
    ['Dialogues/Voix absente.wav', 'Piste 3 · Voix · 1 utilisation']
  ]);
  same(live.paths, [...expected.keys()], 'références originales du kit');
  same(live.usage, expected, 'contexte du kit');
  same(demo.paths, live.paths, 'chemins de la démonstration');
  same(demo.usage, live.usage, 'pistes de la démonstration');
  same([...demo.files].sort(), namesOnly(join(kit, 'Medias')).sort(), 'inventaire de la démonstration');
  const rows = core.match(demo.paths, demo.files);
  same(rows.map(r => r.state), ['unique', 'check', 'missing'], 'trois résultats de la démonstration');
  same(rows[1].candidates, ['Prise A/Ambiance.wav', 'Prise B/Ambiance.wav'], 'doublons du kit');
  same(core.priority(core.clues(rows[1])).index, 0, 'prise A prioritaire');

  stage = 'sauvegarde REAPER';
  const backup = await read('\ufeff' + raw.trim().split(/\r?\n/).join('\r\n'), 'RpP-BaK');
  same(backup.paths, live.paths, 'sauvegarde avec BOM et fins de ligne Windows');
  same(backup.usage, live.usage, 'contexte de la sauvegarde');

  stage = 'pistes et sources imbriquées';
  const a = 'Prises/Mer.wav', b = 'Prises/mer.wav';
  const text = project(
    block('TRACK', 'NAME "Silence"'),
    block('TRACK', 'NAME "Côte"', 'FILE "hors-source.wav"',
      block('FXCHAIN', source('effet.wav')),
      block('NOTES', source('note.wav')),
      block('ITEM', 'NAME "Nom de prise"', source(a)),
      block('ITEM', block('SOURCE SECTION', 'STARTPOS 1', source(a))),
      item(b)),
    block('TRACK', 'NAME "Reprise"', item(a))
  );
  const mixed = await read(text, 'RpP');
  same(mixed.paths, [a, b], 'casse conservée, effets et notes ignorés');
  same(mixed.usage.size, 2, 'deux références distinctes');
  same(mixed.usage.get(a), 'Piste 2 · Côte · 3 utilisations', 'première piste et trois occurrences');
  same(mixed.usage.get(b), 'Piste 2 · Côte · 1 utilisation', 'comptage indépendant de la casse voisine');

  stage = 'nouveau projet';
  const anonymous = await read(project(block('TRACK', item(a), item(a))));
  same(anonymous.usage.get(a), 'Piste 1 · 2 utilisations', 'piste sans nom et compteur réinitialisé');
  const unusual = await read(project(block('TRACK', 'NAME "Nom\u0007privé\u202e"', item(a))));
  same(unusual.usage.get(a), 'Piste 1 · 1 utilisation', 'nom de piste avec caractères de contrôle écarté');

  stage = 'sources réseau';
  const remote = ['https://example.invalid/a.wav', '//nas/partage/b.wav',
    '\\\\nas\\partage\\c.wav', 'file://nas/partage/d.wav'].map(item);
  const local = await read(project(block('TRACK', ...remote, item(a))));
  same(local.paths, [a], 'seul le fichier local est conservé');
  same(local.usage, new Map([[a, 'Piste 1 · 1 utilisation']]), 'aucune occurrence réseau');
  await reject(project(block('TRACK', ...remote)), 'aucune source locale');

  const valid = project(block('TRACK', item(a)));
  await reject(valid + '\n' + valid, 'projet double');
  await reject(valid.replace('<TRACK', '<TRACK\nNAME "invalide\0"'), 'NUL dans le document');
  await reject(valid.slice(0, -1), 'projet tronqué');
  await reject(block('TRACK', item(a)), 'source sans racine REAPER');
  await reject(valid + '\n' + source('hors-projet.wav'), 'source après fermeture de la racine');
  await reject(project(block('TRACK', item(a), '<SOURCE SECTION\n'.repeat(130) +
    source(b) + '\n>'.repeat(130))), 'profondeur excessive');
}

test().then(() => {
  console.log(JSON.stringify({ ok: true, checks }));
}).catch(() => {
  // Les journaux ne doivent contenir ni nom de piste, ni chemin, ni erreur brute.
  console.error(JSON.stringify({ ok: false, checks, stage }));
  process.exitCode = 1;
});
