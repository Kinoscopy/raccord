// Ce petit client est réservé au binaire PC. Un seul service est joignable, sur la boucle locale.
(() => {
 'use strict';
 const base = location.origin + location.pathname;
 let done = false;
 const post = async (route, payload = {}) => {
   if (done) throw Error('Session fermée. Relance Raccord.');
   let response;
   try {
     response = await fetch(base + route, {
       method:'POST', cache:'no-store', credentials:'omit', mode:'same-origin', redirect:'error',
       headers:{'Content-Type':'application/json','X-Raccord':'1'},
       body:JSON.stringify(payload), referrerPolicy:'no-referrer'
     });
   } catch {throw Error('Session interrompue. Relance Raccord pour accéder au modèle.');}
   if (response.status === 204) return;
   if (!response.ok) throw Error(response.status === 429 ? 'Une demande est déjà en cours.' : 'La demande a été refusée.');
   const v = await response.json();
   if (v.error) throw Error(v.error);
   return v.data;
 };
 const interval = setInterval(()=>post('ping').catch(()=>{}),25000);
 window.RaccordLocal = Object.freeze({
   async models(provider){ return (await post('models',{provider})) || []; },
   async advise(provider,model,row,used=[]){
     if (!Array.isArray(row.candidates) || row.candidates.length<2 || row.candidates.length>24) throw Error('Compare de 2 à 24 fichiers.');
     const clues = RaccordCore.clues(row, used);
     return await post('advise',{provider,model,clues});
   },
   async quit(){
     clearInterval(interval);
     await post('quit');
     done=true;

   }
 });
})();
