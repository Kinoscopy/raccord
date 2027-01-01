/* Raccord 1.4.0 — lecteur local. Analyse des chemins. Les lectures de contenu de la bibliothèque sont séparées. */
(() => {
  'use strict';
  const MiB = 1024 * 1024;
  const utf8 = new TextEncoder();
  const invalid = 'Le projet est incomplet ou sa structure est incompatible.';
  const large = 'Le document est trop complexe. Essaie un extrait plus court.';
  const tooMany = 'Le document dépasse 5 000 références distinctes.';
  const noFiles = 'Aucune référence locale reconnue dans le document.';
  const tooManyFiles = 'Limite de 50 000 fichiers. Sélectionne un sous-dossier plus précis.';
  const unsafe = /[\p{Cc}\p{Cf}\u2028\u2029]/u;
  const drive = /^[a-z]:[\\/]/i;
  const media = /\.(?:wav|wave|aif|aiff|aifc|flac|ogg|mp3|m4a|aac|mov|mp4|m4v|avi|mpg|mpeg|dv)$/i;
  const fail = message => { throw new Error(message); };
  const nfc = text => text.normalize('NFC');
  const components = text => nfc(text).split(/[\\/]+/).filter(Boolean);
  function demo() {
    return {
      references: [
        'Samples/Recorded/Voix 01.wav', 'Sons/Port au matin.wav', 'Samples/Imported/Clavier.aif',
        'Musique/Thème piano.aif', 'Samples/Imported/Respiration.wav', 'Voix/Interview 02.wav',
        'Samples/Recorded/Grain.wav', 'Musique/Version courte.wav'
      ].map(p => '/Volumes/Ancien/' + p),
      files: [
        'Samples/Recorded/Voix 01.wav', 'Son direct/Port au matin.wav', 'Archives/Port au matin.wav',
        'Samples/Imported/Clavier.aif', 'Mix/Thème piano.aif', 'Voix/Interview 02.wav',
        'Mix/Interview 02.wav', 'Textures/Grain.wav', 'Mix/Version courte.wav'
      ]
    };
  }

  // Les chemins sont des indices à comparer. Ils ne sont jamais résolus ni ouverts.
  function pathValue(raw, absolute) {
    if (!raw || raw.length > 8192 || unsafe.test(raw) || utf8.encode(raw).length > 8192) return null;
    let path = raw;
    if (/^file:/i.test(raw)) {
      const match = /^file:(?:\/\/(?:localhost)?)?(\/[^?#\\]*)$/i.exec(raw);
      if (!match) return null;
      try { path = decodeURIComponent(match[1]); } catch { return null; }
      if (path.startsWith('/') && drive.test(path.slice(1))) path = path.slice(1);
    }
    const p = path.replaceAll('\\', '/');
    if (!p || unsafe.test(p) || p.startsWith('//') || p.includes('://') ||
        (!drive.test(p) && p.split('/', 1)[0].includes(':'))) return null;
    const name = p.slice(p.lastIndexOf('/') + 1);
    if (!name || name === '.' || name === '..') return null;
    if (absolute !== undefined && (absolute !== (drive.test(p) || p.startsWith('/')) ||
        name.lastIndexOf('.') <= 0 || !media.test(name))) return null;
    return path;
  }

  function unquote(s, first) {
    if (!s) return null;
    if (!['"', "'", String.fromCharCode(96)].includes(s[0])) return first ? s.split(/[ \t]/, 1)[0] : s;
    const end = s.indexOf(s[0], 1);
    if (end < 0 || (end + 1 < s.length && (!first || !/[ \t]/.test(s[end + 1])))) return null;
    return s.slice(1, end);
  }

  function readLines(text, reaper, add) {
    const stack = [], names = new Map(), uses = new Map();
    let lines = 0, rootSeen = false, track = 0;
    if (reaper && text.includes('\0')) fail(invalid);
    for (const [line] of text.matchAll(/[^\r\n]+/g)) {
      if (++lines > 500000) fail(large);
      if (!reaper) {
        if (line.length <= 8200) add(pathValue(unquote(line.replace(/^ +| +$/g, ''), false)));
        continue;
      }
      const s = line.trim();
      if (!s) continue;
      const parent = stack.at(-1);
      if (s.startsWith('<')) {
        if (stack.length === 128) fail(large);
        const tag = s.split(/[ \t]/, 1)[0];
        let block = 'other';
        if (tag === '<REAPER_PROJECT') {
          if (rootSeen || stack.length) fail(invalid);
          rootSeen = true;
          block = 'project';
        } else if (!parent) fail(invalid);
        else if (parent === 'project' && tag === '<TRACK') { track++; block = 'track'; }
        else if (parent === 'track' && tag === '<ITEM') block = 'item';
        else if (parent === 'item' && tag === '<TAKE') block = 'take';
        else if (['item','take','source'].includes(parent) && tag === '<SOURCE') block = 'source';
        stack.push(block);
      } else if (s === '>') {
        if (!stack.length) fail(invalid);
        stack.pop();
      } else if (!stack.length) fail(invalid);
      else if (parent === 'track' && /^NAME[ \t]/.test(s)) {
        const name = unquote(s.slice(4).trim(), true);
        if (name && name.length <= 512 && !unsafe.test(name) && utf8.encode(name).length <= 512) {
          const chars = Array.from(name);
          names.set(track, chars.length > 48 ? chars.slice(0, 47).join('') + '…' : name);
        }
      } else if (parent === 'source' && /^FILE[ \t]/.test(s)) {
        const key = add(pathValue(unquote(s.slice(4).trim(), true)));
        if (!key) continue;
        if (!uses.has(key)) uses.set(key, {track, count:0});
        uses.get(key).count++;
      }
    }
    if (stack.length) fail(invalid);
    const usage = new Map();
    for (const [key, ref] of uses) {
      const label = names.has(ref.track) ? ' · ' + names.get(ref.track) : '';
      usage.set(key, 'Piste ' + ref.track + label + ' · ' + ref.count + ' utilisation' + (ref.count > 1 ? 's' : ''));
    }
    return usage;
  }

  async function expand(bytes) {
    const error = 'Le Live Set est incomplet ou sa compression gzip est invalide.';
    const limit = 'Le Live Set dépasse 64 Mio après décompression.';
    if (!globalThis.DecompressionStream) fail('Ouvre Raccord dans une version récente du navigateur pour lire les fichiers ALS compressés.');
    if (bytes.length < 18) fail(error);
    const size = new DataView(bytes.buffer, bytes.byteOffset, bytes.length).getUint32(bytes.length - 4, true);
    if (size > 64 * MiB) fail(limit);
    // Alimenter le décompresseur par petits blocs, même si la taille annoncée est erronée.
    let pos = 0;
    const source = new ReadableStream({
      pull(controller) {
        if (pos >= bytes.length) return controller.close();
        controller.enqueue(bytes.subarray(pos, pos + 4096));
        pos += 4096;
      }
    });
    const reader = source.pipeThrough(new DecompressionStream('gzip')).getReader();
    const out = new Uint8Array(size);
    let used = 0;
    try {
      for (;;) {
        const {done, value} = await reader.read();
        if (done) break;
        if (used + value.length > size) fail(error);
        out.set(value, used);
        used += value.length;
      }
    } catch {
      await reader.cancel().catch(() => {});
      fail(error);
    } finally { reader.releaseLock(); }
    if (used !== size) fail(error);
    return out;
  }

  function readXML(text, live, add) {
    const forbidden = 'Les déclarations XML externes et les entités personnalisées sont refusées.';
    if (!live) text = text.replace('<!DOCTYPE fcpxml>', '');
    if (text.includes('\0') || /<!DOCTYPE|<!ENTITY/i.test(text)) fail(forbidden);
    if (text.startsWith('<?xml')) {
      const end = text.indexOf('?>');
      if (end < 0 || end > 512) fail(invalid);
      const head = text.slice(0, end);
      if (/encoding/i.test(head) && !/encoding\s*=\s*['"]utf-8['"]/i.test(head)) fail('Un document XML en UTF-8 est requis.');
    }
    let count = 0;
    for (let i = text.indexOf('<'); i !== -1; i = text.indexOf('<', i + 1)) {
      if (++count > 1500000) fail(large);
    }
    const doc = new DOMParser().parseFromString(text, 'application/xml');
    const root = doc.documentElement;
    if (!root || doc.doctype || doc.getElementsByTagName('parsererror').length ||
        root.nodeName !== (live ? 'Ableton' : 'fcpxml')) fail(invalid);
    let nodes = 0, sets = 0;
    function walk(node, depth, isSet, skip) {
      if (depth > 128 || ++nodes > 1000000) fail(large);
      const tag = node.nodeName;
      const parent = node.parentElement?.nodeName;
      if (live) {
        if (depth === 2 && tag === 'LiveSet') {
          if (++sets > 1) fail(invalid);
          isSet = true;
        }
        if (/preset|plugin|^sourcecontext$/i.test(tag)) skip = true;
        if (isSet && !skip && tag === 'FileRef' && parent === 'SampleRef') {
          let primary, secondary;
          for (let c = node.firstElementChild; c; c = c.nextElementSibling) {
            if (c.nodeName === 'Path') primary ??= pathValue(c.getAttribute('Value'), true);
            if (c.nodeName === 'RelativePath') secondary ??= pathValue(c.getAttribute('Value'), false);
          }
          add(primary || secondary);
          skip = true;
        }
      } else if (tag === 'asset' || (tag === 'media-rep' && parent === 'asset' && node.getAttribute('kind') === 'original-media')) {
        add(pathValue(node.getAttribute('src')));
      }
      for (let c = node.firstElementChild; c; c = c.nextElementSibling) walk(c, depth + 1, isSet, skip);
    }
    walk(root, 1, false, false);
    if (live && sets !== 1) fail(invalid);
  }

  async function read(file) { return (await readProject(file)).paths; }

  function reaperDemo() {
    const project = "<REAPER_PROJECT 0.1 \"7.0/win64\" 1700000000\n  RIPPLE 0\n  TEMPO 120 4 4\n  <TRACK\n    NAME \"Signal\"\n    <ITEM\n      POSITION 0\n      LENGTH 0.1\n      <SOURCE WAVE\n        FILE \"Samples/Imported/Signal & témoin.wav\"\n      >\n    >\n  >\n  <TRACK\n    NAME \"Ambiance\"\n    <ITEM\n      POSITION 0\n      LENGTH 0.1\n      <SOURCE WAVE\n        FILE \"D:\\Film\\Prise A\\Ambiance.wav\"\n      >\n    >\n  >\n  <TRACK\n    NAME \"Voix\"\n    <ITEM\n      POSITION 0\n      LENGTH 0.1\n      <SOURCE WAVE\n        FILE \"Dialogues/Voix absente.wav\"\n      >\n    >\n  >\n>";
    return {...parseProject(project, 'rpp'),
      files:['Samples/Imported/Signal & témoin.wav', 'Prise A/Ambiance.wav', 'Prise B/Ambiance.wav']};
  }

  async function readProject(file) {
    const ext = /\.(txt|rpp|rpp-bak|fcpxml|als)$/i.exec(file?.name || '')?.[1].toLowerCase();
    if (!ext) fail('Choisis un fichier ALS, RPP, RPP-BAK, FCPXML ou TXT.');
    if (file.size > 8 * MiB) fail('Le fichier dépasse la limite de 8 Mio.');
    let bytes;
    try { bytes = new Uint8Array(await file.arrayBuffer()); }
    catch { fail('Impossible de lire ce document local. Sélectionne une autre copie.'); }
    if (bytes.length > 8 * MiB) fail('Le fichier dépasse la limite de 8 Mio.');
    if (ext === 'als' && bytes[0] === 31 && bytes[1] === 139) bytes = await expand(bytes);
    let text;
    try { text = new TextDecoder('utf-8', { fatal: true }).decode(bytes); }
    catch { fail('Le fichier doit être encodé en UTF-8.'); }
    return parseProject(text, ext);
  }

  function parseProject(text, ext) {
    const paths = new Map();
    function add(path) {
      if (!path) return;
      const key = nfc(path);
      if (paths.has(key)) return paths.get(key);
      if (paths.size >= 5000) fail(tooMany);
      paths.set(key, path);
      return path;
    }
    let usage = new Map();
    if (ext === 'als' || ext === 'fcpxml') readXML(text, ext === 'als', add);
    else usage = readLines(text, ext === 'rpp' || ext === 'rpp-bak', add);
    if (!paths.size) fail(noFiles);
    return {paths:Array.from(paths.values()), usage};
  }

  // Le navigateur fournit des noms relatifs et n’expose pas toutes les métadonnées du système.
  function inventory(fileList) {
    if (fileList.length > 50000) fail(tooManyFiles);
    const paths = new Set();
    let chars = 0;
    for (const file of fileList) {
      const p = file.webkitRelativePath;
      if (!p || p.length > 8192 || unsafe.test(p) || /[\\:]/.test(p) ||
          /\.(?:lnk|url|webloc|alias|desktop)$/i.test(p) || file.isSymbolicLink === true) continue;
      const parts = p.split('/');
      if (parts.length < 2 || parts.some(s => !s || s.startsWith('.')) ||
          parts.slice(0, -1).some(s => /\.(?:app|bundle|pkg|framework|photoslibrary|xpc|fcpbundle|logicx|band)$/i.test(s))) continue;
      if (parts.length > 34) fail('Le dossier dépasse 32 niveaux. Essaie un sous-dossier.');
      if ((chars += p.length) > 16 * MiB) fail('Les chemins sont trop nombreux ou trop longs. Choisis un sous-dossier.');
      paths.add(parts.slice(1).join('/'));
    }
    if (!paths.size) fail('Aucun fichier visible avec un chemin relatif. Sélectionne un dossier de médias.');
    return [...paths].sort();
  }

  // Départ au dossier parent, jamais au fichier. Ne pas franchir un segment relatif.
  function sameFolders(left, right) {
    const limit = Math.min(32, left.length - 1, right.length - 1);
    let same = 0;
    while (same < limit) {
      const part = left[left.length - same - 2];
      if (part === '.' || part === '..' || part !== right[right.length - same - 2]) break;
      same++;
    }
    return same;
  }

  function clues(row, used = []) {
    const left = components(row.original);
    return row.candidates.map((path, i) => ({
      same: sameFolders(left, components(path)), taken: Boolean(used[i])
    }));
  }

  // Les indices suivent la numérotation complète. Aucun tri, aucun choix utilisateur.
  function priority(clues) {
    if (clues.length < 2) return null;
    let index = null, available = 0, same = 0, tied = 0;
    for (const [i, clue] of clues.entries()) {
      if (!Number.isInteger(clue.same) || clue.same < 0 || clue.same > 32 || typeof clue.taken !== 'boolean') {
        fail('Indices de comparaison invalides.');
      }
      if (clue.taken) continue;
      available++;
      if (clue.same > same) {
        same = clue.same;
        tied = 1;
        index = i;
      } else if (clue.same === same) {
        tied++;
        index = null;
      }
    }
    const reason = !available ? 'unavailable' : !same ? 'none' : tied > 1 ? 'tie' : 'priority';
    return {index, reason, same, available, tied};
  }

  // Les mises en garde restent disponibles hors ligne, même sans modèle.
  function warning(reason) {
    switch (reason) {
      case 'priority': return 'Les dossiers concordent, mais le contenu du média reste à vérifier.';
      case 'tie': return 'Les dossiers ne permettent pas de départager ces médias.';
      case 'none': return 'Le nom du fichier seul ne permet pas de reconnaître le média.';
      case 'unavailable': return 'Aucun fichier n’est disponible. Vérifie les associations déjà retenues.';
      default: return '';
    }
  }

  function match(references, files) {
    if (references.length > 5000) fail(tooMany);
    if (files.length > 50000) fail(tooManyFiles);
    const index = new Map(), counts = new Map();
    const rows = references.map((original, id) => {
      const parts = components(original);
      const name = parts.at(-1) || '';
      counts.set(name, (counts.get(name) || 0) + 1);
      return {id, original, name, parts};
    });
    for (const path of [...new Set(files)].sort()) {
      const parts = components(path);
      const name = parts.at(-1);
      if (!counts.has(name)) continue;
      if (!index.has(name)) index.set(name, []);
      index.get(name).push({path, parts});
    }
    // Borner les paires avant de matérialiser les classements de chaque référence.
    let pairs = 0;
    for (const [name, count] of counts) pairs += count * (index.get(name)?.length || 0);
    if (pairs > 250000) fail('Trop de fichiers homonymes à départager. Réduis le dossier ou la liste de références.');
    return rows.map(({id, original, name, parts}) => {
      const items = index.get(name) || [];
      const candidates = items.map(item => ({path: item.path, score: sameFolders(parts, item.parts)}))
        .sort((a,b) => b.score - a.score).map(item => item.path);
      const state = !items.length ? 'missing' : items.length === 1 && counts.get(name) === 1 ? 'unique' : 'check';
      return {id, original, name, candidates, state};
    });
  }
  globalThis.RaccordCore = Object.freeze({demo, reaperDemo, read, readProject, inventory, match, clues, priority, warning});
})();
