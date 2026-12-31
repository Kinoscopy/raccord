'use strict';

// Node.js 22+. Run node TestsWeb/reaper13.js in the extracted Raccord 1.3 source archive.
// Only synthetic text and inventory metadata, no audio or REAPER installation.
async function reaper() {
  require('../PC/moteur.js');
  const core = globalThis.RaccordCore;
  const check = value => { if (!value) throw Error(); };
  const same = (left, right) => check(JSON.stringify(left) === JSON.stringify(right));
  const read = text => core.read(new File([text], 'Fixture.RPP'));
  const reject = async text => {
    try { await read(text); } catch { return; }
    throw Error();
  };
  const project = String.raw`<REAPER_PROJECT 0.1 "7.0/win64" 1700000000
  RIPPLE 0
  TEMPO 120 4 4
  <TRACK
    NAME "Entretien"
    FILE "outside-source.wav"
    <ITEM
      POSITION 0
      LENGTH 3
      <SOURCE WAVE
        FILE "D:\Film\Prises\Voix\Été 01.wav" 1
      >
    >
    <ITEM
      POSITION 3
      LENGTH 2
      <SOURCE SECTION
        STARTPOS 1
        LENGTH 2
        <SOURCE WAVE
          FILE "D:\Film\Prises\Voix\Été 01.wav" 1
        >
      >
    >
    <ITEM
      POSITION 5
      LENGTH 4
      <SOURCE WAVE
        FILE "../Prises/Voix/Été 01.wav"
      >
    >
  >
  <TRACK
    NAME "Ambiances"
    <ITEM
      POSITION 0
      LENGTH 9
      <SOURCE WAVE
        FILE 'Médias/Ambiances/Rue calme.wav'
      >
    >
    <ITEM
      <SOURCE WAVE
        FILE "Son/Pluie.wav"
      >
    >
    <ITEM
      <SOURCE WAVE
        FILE Disparu.wav
      >
    >
    <ITEM
      <SOURCE WAVE
        FILE "FX/Signal.wav"
      >
    >
  >
>`;
  const refs = await read('\ufeff'+project.replaceAll('\n', '\r\n'));
  same(refs,[String.raw`D:\Film\Prises\Voix\Été 01.wav`, '../Prises/Voix/Été 01.wav',
    'Médias/Ambiances/Rue calme.wav','Son/Pluie.wav','Disparu.wav','FX/Signal.wav']);
  same(await read(project), refs);
  const files = ['A/Prises/Voix/Été 01.wav','B/Voix/Été 01.wav','C/Été 01.wav',
    'A/Ambiances/Rue calme.wav','B/Ambiances/Rue calme.wav',
    'A/Pluie.wav','B/Pluie.wav','FX/Signal.wav'];
  const metadata = path => ({
    webkitRelativePath:'Disque/'+path,
    get arrayBuffer() { throw Error(); }
  });
  const inventory = core.inventory([...files, files[0], '.cache/Disparu.wav',
    'C/../Disparu.wav', 'FX/Signal.wav.lnk'].map(metadata));
  same(inventory,[...files].sort());
  const rows = core.match(refs, inventory);
  same(rows.map(r=>r.state), ['check','check','check','check','missing','unique']);
  same(rows[0].candidates, files.slice(0,3));
  same(rows[1].candidates, rows[0].candidates);
  check(core.priority(core.clues(rows[4]))===null && core.priority(core.clues(rows[5]))===null);

  // Simulate confirming the first destination for the first reference only.
  const occupied = new Set();
  const cases = [];
  function scenario(id, row, values, reason, expected) {
    const clues = core.clues(row,row.candidates.map(path=>occupied.has(path)));
    same(clues,values.map(v=>({same:Math.abs(v),taken:v<0})));
    const decision = core.priority(clues);
    check(decision.reason===reason);
    check((decision.index===null?'I':'P'+(decision.index+1))===expected);
    cases.push({id,clues,expected});
  }
  scenario('RPP-WIN', rows[0], [2,1,0], 'priority', 'P1');
  occupied.add(rows[0].candidates[0]);
  scenario('RPP-TAKEN', rows[1], [-2,1,0], 'priority', 'P2');
  scenario('RPP-TIE', rows[2], [1,1], 'tie', 'I');
  scenario('RPP-NONE', rows[3], [0,0], 'none', 'I');
  const full = core.priority(core.clues(rows[1],[true,true,true]));
  check(full.reason==='unavailable' && full.index===null);
  check(core.priority(core.clues(rows[1])).index===0);

  // Deliberately malformed or non-local source records.
  await reject(project.slice(0,-1));
  await reject(project+'\n>');
  await reject('<REAPER_PROJECT 0.1\n<TRACK\nFILE outside.wav\n>\n>');
  await reject('<SOURCE WAVE\nFILE "missing-quote.wav\n>');
  await reject('<SOURCE WAVE\nFILE "https://example.invalid/sound.wav"\nFILE "//nas/mix.wav"\n>');
  return cases;
}

reaper().then(cases=>process.stdout.write(JSON.stringify(cases))).catch(()=>{process.exitCode=1;});
