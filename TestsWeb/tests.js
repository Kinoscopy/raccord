/* Banc d’essai local. Aucune lecture de fichier existant, aucun accès réseau. */
globalThis.testMoteur = async function testMoteur() {
  'use strict';
  const core = globalThis.RaccordCore;
  let checks = 0;
  function verify(result, name) {
    if (!result) throw new Error('Contrôle échoué : ' + name);
    checks++;
  }
  function same(actual, expected, name) {
    verify(JSON.stringify(actual) === JSON.stringify(expected), name);
  }
  async function reject(fn, name) {
    try { await fn(); } catch (e) {
      verify(e instanceof Error && !e.message.includes('SENTINEL'), name);
      return;
    }
    throw new Error('Rejet attendu : ' + name);
  }
  const read = (part, ext = 'txt') => core.read(new File([part], 'essai.' + ext));
  const {references, files} = core.demo();
  const rows = core.match(references, files);
  same(rows.length, 8, 'démo');
  same(rows.filter(r => r.state === 'check').length, 2, 'homonymes');
  same(rows.filter(r => r.state === 'missing').length, 1, 'absent');
  same(rows.filter(r => r.state === 'unique').length, 5, 'noms uniques');
  same(rows[5].candidates, ['Voix/Interview 02.wav','Mix/Interview 02.wav'], 'affinité de dossier');
  // Les dix cas de la bêta 1.2, puis des cas limites. Le signe négatif signifie « déjà pris ».
  const cases = [
    [[3, 0], 0, 'priority'], [[0, 3], 1, 'priority'],
    [[2, 1], 0, 'priority'], [[1, 2], 1, 'priority'],
    [[-3, 2, 1], 1, 'priority'], [[-3, 1, 2], 2, 'priority'],
    [[2, 2], null, 'tie'], [[0, 0], null, 'none'],
    [[-3, 1, 1], null, 'tie'], [[-2, 0], null, 'none'],
    [[-4,-2], null, 'unavailable'], [[2, 2, 3], 2, 'priority'],
    [[2, 1, 2], null, 'tie'], [[-3, 3], 1, 'priority'],
    [[1, 2, -2, 1], 1, 'priority'], [[-2, 1, 0], 1, 'priority'],
    [[...Array(24).fill(0), 32], 24, 'priority']
  ];
  for (const [scores, index, reason] of cases) {
    const clues = scores.map(v => Object.freeze({same:Math.abs(v), taken:v<0}));
    const result = core.priority(Object.freeze(clues));
    same([result.index,result.reason], [index,reason], 'priorité '+scores.join(','));
  }
  same(core.warning('priority'),'Les dossiers concordent, mais le contenu du média reste à vérifier.','avertissement en cas de priorité');
  same(core.warning('tie'),'Les dossiers ne permettent pas de départager ces médias.','avertissement en cas d’égalité');
  same(core.warning('none'),'Le nom du fichier seul ne permet pas de reconnaître le média.','avertissement sans indice');
  same(core.warning('unavailable'),'Aucun fichier n’est disponible. Vérifie les associations déjà retenues.','avertissement si toutes les pistes sont retenues');
  same(core.warning('inconnu'),'','aucun texte emprunté à un motif inconnu');
  same(core.priority([]),null,'aucune piste');
  same(core.priority([{same:2,taken:false}]),null,'piste unique');
  same(core.priority(core.clues(rows[1])).reason,'none','démo sans indice');
  same(core.priority(core.clues(rows[5])).index,0,'démo avec priorité');
  const inputRow = {original:'C:\\Ancien\\Été\\Prise\\a.wav',
    candidates:['Dossier/E\u0301té/Prise/a.wav','E\u0301té/prise/a.wav','E\u0301té/Sons/Prise/a.wav']};
  const indices = core.clues(inputRow,[true,false,false]);
  same(indices,[{same:2,taken:true},{same:0,taken:false},{same:1,taken:false}], 'indices minimaux, NFC, casse, suffixe');
  same(core.priority(indices),{index:2,reason:'priority',same:1,available:2,tied:1}, 'exclusion et numérotation');
  same(core.priority(core.clues(inputRow)).index,0,'recalcul après libération');
  for (const segment of ['.','..']) {
    const original = 'Mix/'+segment+'/A/x.wav';
    same(core.clues({original,candidates:[original]})[0].same,1,'arrêt au segment '+segment);
  }
  const deep = 'A/'.repeat(40)+'x.wav';
  same(core.clues({original:deep,candidates:[deep]})[0].same,32,'plafond des dossiers');
  for (const bad of [{same:-1,taken:false},{same:33,taken:false},{same:1.5,taken:false},{same:1,taken:'true'}]) {
    await reject(() => core.priority([bad,{same:1,taken:false}]),'indice invalide');
  }
  const more = core.match(['X:\\A\\Voix.wav', 'B/Voix.wav', 'voix.wav', '/Été.mov'], ['C/Voix.wav','E\u0301té.mov']);
  same(more.map(r=>r.state), ['check','check','missing','unique'], 'doublons, casse et NFC');
  same(core.match(['a/Voix.wav'],['D/Voix.wav','A/Voix.wav','a/Voix.wav'])[0].candidates,
       ['a/Voix.wav','A/Voix.wav','D/Voix.wav'], 'départage stable');
  await reject(() => core.match(Array(1000).fill('X.wav'), Array.from({length:300},(_,i)=> i + '/X.wav')), 'volume des paires');
  const metadata = webkitRelativePath => ({webkitRelativePath, get arrayBuffer() { throw new Error('Lecture interdite'); }});
  same(core.inventory(['Racine/Son/Y.wav', 'Racine/X.wav', 'Racine/.d/Y.wav', 'Racine/A.app/f.wav',
                       'Racine/A.lnk', 'Racine/../X', 'Racine/Son/Y.wav','Racine/.DS_Store'].map(metadata)),
       ['Son/Y.wav','X.wav'], 'métadonnées et exclusions');
  await reject(() => core.inventory([metadata('Racine/' + 'a/'.repeat(33) + 'X')]), 'profondeur inventaire');
  await reject(() => core.inventory({length:50001}), 'taille inventaire');
  same(await read('\uFEFF/Piste A.mov\r\n"Essai.wav"\r/Piste A.mov\n../Autre.avi','TXT'),
    ['/Piste A.mov','Essai.wav','../Autre.avi'],'liste');
  same(await read('C:\\Sons\\Piano.wav\nD:/Voix.wav\nfile:///C:/Essai%201.wav'),
    ['C:\\Sons\\Piano.wav','D:/Voix.wav','C:/Essai 1.wav'], 'chemins Windows');
  same(await read('file://localhost/Mix/%C3%89t%C3%A9%20%231.wav\nfile:///A%2520B.mov'),
    ['/Mix/Été #1.wav','/A%20B.mov'], 'décodage unique');
  same(await read('https://example.invalid/x\nfile://machine/x\n\\\\Serveur\\Essai.wav\n//nas/f\nson.wav\nfile:////remote/x\nfile:///x%0aB.wav\na\tb.wav'),
    ['son.wav'], 'références locales uniquement');
  same(await read('<REAPER_PROJECT\n<TRACK\nFILE ignore.wav\n<ITEM\n<SOURCE WAVE\nFILE "Prises/Essai 1.wav" 1\nFILE test.aiff 2\n>\n>\n>\n>','rpp'),
    ['Prises/Essai 1.wav','test.aiff'], 'REAPER');
  await reject(() => read('<SOURCE WAVE\nFILE "x.wav"','rpp'), 'bloc incomplet');
  await reject(() => read('FILE SENTINEL.wav','rpp'), 'hors bloc');
  await reject(() => read('file://host/SENTINEL.mov'), 'serveur');
  await reject(() => read(new Uint8Array([0xff,0xff])), 'UTF-8');
  await reject(() => read('x.wav','mp3'), 'type inconnu');
  await reject(() => core.read({name:'x.txt',size:8388609}), '8 Mio');
  const long = Array.from({length:5000}, (_,i) => i+'.wav').join('\n');
  same((await read(long + '\n0.wav')).length,5000,'dédoublonnage');
  await reject(() => read(long + '\n5000.wav'), 'limite 5 000');
  if (typeof DOMParser === 'undefined') return {checks, xml:'à tester dans le navigateur'};
  const fcp = body => '<fcpxml><resources>'+body+'</resources></fcpxml>';
  same(await read('<!DOCTYPE fcpxml>'+fcp('<asset src="file:///Extrait%20A.mov"/><asset><media-rep kind="proxy-media" src="file:///p.mov"/><media-rep kind="original-media" src="file:///Prise%20B%20&amp;%20C.mov"/></asset>'),'fcpxml'),
      ['/Extrait A.mov','/Prise B & C.mov'], 'FCPXML');
  for (const xml of [
    '<!DOCTYPE fcpxml SYSTEM "file:///SENTINEL">'+fcp('<asset src="A"/>'),
    '<!DOCTYPE fcpxml [<!ENTITY x "SENTINEL">]>'+fcp('<asset src="&x;"/>'),
    '<?xml version="1.0" encoding="UTF-16"?>'+fcp('<asset src="X"/>'),
    '<fcpxml><asset src="SENTINEL"/>', '<foo><asset src="SENTINEL"/></foo>',
    fcp('<asset src="https://example.invalid/SENTINEL"/>')
  ]) await reject(() => read(xml,'fcpxml'), 'XML invalide');
  const ref = (a,b='') => '<SampleRef><FileRef><RelativePath Value="'+b+'"/><Path Value="'+a+'"/></FileRef></SampleRef>';
  const als = body => '<Ableton><LiveSet><Tracks>'+body+'</Tracks></LiveSet></Ableton>';
  const input = als(ref('/Disque/Été &amp; mix.WAV','Samples/a.wav') + ref('C:\\Video\\Test.mov') +
      ref('', '../Samples/Voix.aif') + ref('/Disque/Été &amp; mix.WAV') + ref('file:///Musique/Prise%201.flac') +
      '<PluginDevice>'+ref('/Ignore.wav')+'</PluginDevice><LastPresetRef>'+ref('/Ignore.wav')+'</LastPresetRef>' +
      ref('/Photo.png') + ref('smb://nas/A.wav','Audio/B.wav'));
  const expected = ['/Disque/Été & mix.WAV','C:\\Video\\Test.mov','../Samples/Voix.aif','/Musique/Prise 1.flac','Audio/B.wav'];
  same(await read(input,'als'),expected,'ALS brut');
  await reject(() => read(als(ref('//host/SENTINEL.wav')),'als'), 'ALS en réseau');
  await reject(() => read(als('<x>'.repeat(130) + ref('/x.wav') + '</x>'.repeat(130)),'als'), 'XML imbriqué');
  await reject(() => read('<!DOCTYPE Ableton>'+input,'als'), 'DTD Ableton');
  await reject(() => read(new Uint8Array([31,139,8]),'als'), 'gzip incomplet');
  if (!globalThis.CompressionStream || !globalThis.DecompressionStream) return {checks,gzip:'navigateur non compatible'};
  const stream = new Blob([input]).stream().pipeThrough(new CompressionStream('gzip'));
  const gz = new Uint8Array(await new Response(stream).arrayBuffer());
  same(await read(gz,'als'),expected,'ALS gzip');
  await reject(() => read(new Blob([gz,gz]),'als'), 'membres multiples');
  await reject(() => read(gz.slice(0,-1),'als'), 'troncature');
  const forged = gz.slice();
  forged[forged.length-1] = 5;
  await reject(() => read(forged,'als'), 'borne décompression');
  gz[gz.length-8] ^= 0xff;
  await reject(() => read(gz,'als'), 'CRC');
  return {checks,xml:true,gzip:true};
};

return JSON.stringify(await globalThis.testMoteur());
