// Exécuter avec Node.js dans le dossier PC. Aucun accès réseau.
'use strict';
require('./moteur.js');
const { priority } = globalThis.RaccordCore;
let count = 0;
for (let n=2; n<=5; n++) {
  for (let code=0; code<8**n; code++) {
    const clues = Array.from({length:n}, (_, i) => {
      const v = code >> (3*i) & 7;
      return {same:v&3, taken:v>=4};
    });
    const sorted = clues.map((item,index)=>({...item,index})).filter(c=>!c.taken).sort((a,b)=>b.same-a.same);
    const reason = !sorted.length?'unavailable':!sorted[0].same?'none':
      sorted[0].same===sorted[1]?.same?'tie':'priority';
    const result = priority(clues);
    const id = reason==='priority'?sorted[0].index:null;
    if (result.reason!==reason||result.index!==id||result.available!==sorted.length||
        result.same!==(sorted[0]?.same||0)) throw new Error('Divergence '+n+' '+code);
    count++;
  }
}
if(count!==37440)throw new Error('Cas manquants');
console.log(count,'combinaisons conformes');
