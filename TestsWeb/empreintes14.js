'use strict';
// node TestsWeb/empreintes14.js, Node 22+. Fichiers fictifs en mémoire uniquement.
const assert = require('node:assert/strict');
require('../PC/empreintes.js');
const {inspect, identical, isAudio} = globalThis.RaccordAudio;
const BLOCK = 2 * 1024 * 1024;
let count = 0;
const ok = value => { assert.ok(value); count++; };
const same = (left, right) => { assert.deepEqual(left, right); count++; };
async function rejects(promise, match) { await assert.rejects(promise, match); count++; }
function u16(n) { const b=Buffer.alloc(2); b.writeUInt16LE(n); return b; }
function u32(n) { const b=Buffer.alloc(4); b.writeUInt32LE(n); return b; }
const join = (...p) => Buffer.concat(p.map(x => typeof x === 'string' ? Buffer.from(x,'ascii') : x));
const part = (id,b) => join(id,u32(b.length),b,b.length%2 ? Buffer.from([0]) : Buffer.alloc(0));
function riff(...parts) {
  const b = join('WAVE', ...parts);
  return join('RIFF',u32(b.length),b);
}
function format({code=1,channels=1,rate=48000,bits=16,align=bits/8*channels,speed=rate*align,extra=''}={}) {
  return part('fmt ',join(u16(code),u16(channels),u32(rate),u32(speed),u16(align),u16(bits),extra));
}
function info(label) { return part('LIST',join('INFO',part('INAM',join(label,'\0')))); }
const filename = (b,name='Essai.wav') => new File([b],name);
const countProgress = () => {
  let total=0;
  return {progress(n){assert.ok(n>0);total+=n;},get total(){return total;}};
};
async function run() {
  ok(Object.isFrozen(globalThis.RaccordAudio));
  for (const ext of ['wav','wave','mp3','m4a','aac','aif','aifc','aiff','flac','ogg','bwf','opus']) {
    ok(isAudio('Prise/Canal.'+ext.toUpperCase()));
  }
  for (const name of ['',null,'file.wav.txt','voix.mp3/foo','midi.mid','film.mov','a.mp4']) ok(!isAudio(name));
  const b=Buffer.from([1,0,2,0,3,0,4,0]);
  const data=part('data',b);
  const old=filename(riff(format(),data),'Mer.wav');
  const copy=filename(riff(format(),data),'Renommé.WAVE');
  const meta=filename(riff(format(),info('essai'),data),'Mer annotée.wav');
  const refProgress=countProgress();
  const ref=await inspect(old,refProgress);
  same(refProgress.total, old.size);
  ok(/^[0-9a-f]{64}$/.test(ref.hash));
  ok(/^[0-9a-f]{64}$/.test(ref.audioHash));
  same(ref.warning,null);
  same(await inspect(copy),ref);
  same(await identical(copy,old),true);
  same(await identical(meta,old),false);
  const progress=countProgress();
  same(await identical(meta,old,'pcm',progress),true);
  same(progress.total,2*b.length);
  for (const other of [meta,filename(riff(part('JUNK',join('X')),format(),data)),
          filename(riff(format(),data,info('titre impair'))),
          filename(riff(format({extra:u16(0)}),part('fact',u32(4)),data))]) {
    const key=await inspect(other);
    ok(key.hash!==ref.hash);
    same(key.audioHash,ref.audioHash);
    same(await identical(old,other,'pcm'),true);
  }
  const changed=Buffer.from(b);changed[7]^=1;
  for (const other of [filename(riff(format({rate:44100}),data)),
         filename(riff(format({channels:2}),data)),filename(riff(format({bits:32}),data)),
         filename(riff(format({bits:8}),data)),filename(riff(format(),part('data',changed))),
         filename(riff(format(),part('data',b.subarray(0,6))))]) {
    const key=await inspect(other);
    ok(key.audioHash!==null && key.audioHash!==ref.audioHash);
    same(await identical(old,other,'pcm'),false);
    same(await identical(old,other),false);
  }
  const odd=filename(riff(format({bits:8}),part('data',Buffer.from([1,2,3]))));
  ok((await inspect(odd)).audioHash!==null);
  const padded24=filename(riff(format({bits:24}),part('data',Buffer.from([1,2,3]))));
  ok((await inspect(padded24)).audioHash!==null);

  const truncated=riff(format(),data).subarray(0,49);
  const badPad=riff(format({bits:8}),part('data',Buffer.from([1,2,3]))).subarray(0,47);
  badPad.writeUInt32LE(badPad.length-8,4);
  for (const raw of [truncated,badPad,join('RIFF'),join('not a wave'),riff(format(),format(),data),
      riff(data,format()),riff(format(),part('data',Buffer.alloc(0))),
      riff(format(),part('data',Buffer.alloc(3))),riff(format(),data,data),
      riff(format({code:3}),data),riff(format({channels:0}),data),riff(format({rate:0}),data),
      riff(format({speed:1}),data),riff(format({align:8}),data),riff(format({extra:u16(8)}),data),
      riff(format(),part('LIST',join('wavl')),data),riff(format(),part('fact',u32(3)),data),
      riff(format(),part('abcd',join('x')),data),riff(format(),data,join('x')),
      riff(format(),join('data',u32(0xffffffff),b)),riff(format(),...Array(1024).fill(part('JUNK',join(''))),data)]) {
    const fake=filename(raw);
    const key=await inspect(fake);
    ok(Boolean(key.hash && key.warning) && key.audioHash===null);
    same(await identical(fake,fake,'pcm'),false);
    same(await identical(fake,fake,'bytes'),true);
  }
  const binary=filename(b,'Demo.FLAC');
  const otherBinary=filename(b,'renommé.aiff');
  const plain=await inspect(binary);
  same(plain.audioHash,null);same(plain.warning,null);
  same((await inspect(otherBinary)).hash,plain.hash);
  same(await identical(binary,otherBinary),true);
  same(await identical(binary,otherBinary,'pcm'),false);
  same(await identical(binary,filename(changed,'app.flac')),false);
  same((await inspect(new Blob([b]))).hash,plain.hash);
  await rejects(identical(old,copy,'unknown'),/inconnu/);
  const empty=filename('');
  await rejects(inspect(empty),/vide/);
  await rejects(identical(empty,empty),/vide/);
  await rejects(inspect({name:'x.mp3',size:Number.MAX_SAFE_INTEGER+1}),/Lecture/);
  for (const broken of [
    {size:68,name:'x.wav',slice(){throw Error('chemin fictif privé');}},
    {size:68,name:'x.mp3',slice(){return new Blob(['a']);}},
    {size:68,name:'x.mp3',slice(){return {async arrayBuffer(){throw Error('privé');}};}}
  ]) {
    await rejects(inspect(broken),e=>/Lecture/.test(e.message) && !e.message.includes('privé'));
    await rejects(identical(broken,broken),/Lecture/);
  }

  // Des blocs PCM commencent et finissent à des positions différentes dans les deux fichiers.
  const large=Buffer.alloc(2*BLOCK+12);
  for(let i=0;i<large.length;i++)large[i]=(i*13+(i>>17))%251;
  let maxRead=0;
  const bound=file=>({size:file.size,name:file.name,slice(a,z){
    maxRead=Math.max(maxRead,z-a);
    assert.ok(a>=0 && z<=file.size && z-a<=BLOCK);
    return file.slice(a,z);
  }});
  const first=bound(filename(riff(format(),part('data',large))));
  const second=bound(filename(riff(format(),info('mer'),part('data',large),part('JUNK',Buffer.alloc(12)))));
  const meter=countProgress();
  const firstKey=await inspect(first,meter);
  same(meter.total,first.size);
  const secondKey=await inspect(second);
  same(firstKey.audioHash,secondKey.audioHash);
  ok(firstKey.hash!==secondKey.hash);
  same(await identical(first,second,'pcm'),true);
  same(maxRead,BLOCK);
  large[large.length-1]^=1;
  const finalByte=bound(filename(riff(format(),part('data',large))));
  const finalKey=await inspect(finalByte);
  ok(finalKey.hash!==firstKey.hash);
  ok(finalKey.audioHash!==firstKey.audioHash);
  same(await identical(first,finalByte),false);
  same(await identical(first,finalByte,'pcm'),false);
  const padded=bound(filename(riff(part('JUNK',Buffer.alloc(BLOCK+11)),format(),data)));
  same((await inspect(padded)).audioHash,ref.audioHash);
  same(await identical(padded,old,'pcm'),true);
  const cancelled={cancelled:()=>true};
  await rejects(inspect(old,cancelled),{name:'AbortError'});
  await rejects(identical(old,copy,'pcm',cancelled),{name:'AbortError'});
  let stop=false;
  const midway={cancelled:()=>stop,progress(){stop=true;}};
  await rejects(inspect(first,midway),{name:'AbortError'});
  stop=false;
  await rejects(identical(first,second,'pcm',midway),{name:'AbortError'});
  console.log(count+' contrôles des doublons et de la lecture par tranches réussis.');
}
run().catch(error=>{console.error(error);process.exitCode=1;});
