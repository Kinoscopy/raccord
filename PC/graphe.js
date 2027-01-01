/* Carte des références Ableton Live et REAPER. Calcul en mémoire sur les chemins fournis uniquement. */
(() => {
  'use strict';
  const maxProjects = 100, maxRefs = 50000, maxPairs = 250000;
  const unsafe = /[\p{Cc}\p{Cf}\u2028\u2029]/u;
  const reaper = /\.rpp(?:-bak)?$/i;
  const dot = s => s === '.' || s === '..';

  function clean(value) {
    if (typeof value !== 'string' || !value || unsafe.test(value)) return null;
    // Un antislash initial ne donne ni lecteur ni racine locale certaine.
    if (value.startsWith('\\') || (value.startsWith('/') && value.includes('\\'))) return null;
    const path = value.normalize('NFC').replace(/\\/g, '/');
    if (path.includes('//') || path.endsWith('/') || path.startsWith('~/')) return null;
    return path;
  }

  function projectPath(value) {
    const path = clean(value);
    if (!path || path.startsWith('/') || path.includes(':') || !path.includes('/') ||
        (!/\.als$/i.test(path) && !reaper.test(path)) || path.split('/').some(dot)) return null;
    return path;
  }

  function reference(value, base, allowBare) {
    const path = clean(value);
    if (!path) return null;
    const drive = /^[A-Za-z]:\//.test(path);
    if (drive || path.startsWith('/')) {
      // Un chemin absolu reste littéral. Ne pas résoudre « .. » à travers un lien.
      const rest = path.slice(drive ? 3 : 1);
      if (rest.includes(':') || rest.split('/').some(dot)) return null;
      return {kind:'absolute', path};
    }
    // Dans un projet REAPER, un nom seul se résout au côté du .rpp ou .rpp-bak.
    // Même dans ce cas, seule la référence complète, avec sa racine, servira de clé.
    if (!base || (!allowBare && !path.includes('/')) || path.includes(':')) return null;
    const parts = path.split('/');
    if (dot(parts[parts.length-1])) return null;
    const resolved = base.slice();
    for (const part of parts) {
      if (part === '.') continue;
      if (part === '..') {
        if (resolved.length === 1) return null; // Ne jamais sortir de la racine choisie.
        resolved.pop();
      } else resolved.push(part);
    }
    return {kind:'relative', path:resolved.join('/')};
  }

  function build(documents, reverse=false) {
    if (!Array.isArray(documents)) throw Error('Sélection de projets Live ou REAPER attendue.');
    if (documents.length > maxProjects) throw Error('Limite de 100 projets par carte.');
    const paths = [], names = new Map(), scopes = new Map(), unreadable = [], nodes = [];
    let refs = 0;
    for (const [id, doc] of documents.entries()) {
      nodes.push({id, degree:0, count:0});
      const valid = Array.isArray(doc?.refs);
      refs += valid ? doc.refs.length : 0;
      if (refs > maxRefs) throw Error('Limite de 50 000 références par carte.');
      if (!valid || doc.error) unreadable.push(id);
      // Même illisible, un projet peut révéler une seconde racine de même nom.
      // Sans scope, les appels historiques représentent une sélection unique.
      const path = projectPath(doc?.path);
      if (path) {
        const root = path.slice(0, path.indexOf('/'));
        const scope = doc.scope;
        const validScope = scope === undefined || Number.isSafeInteger(scope);
        if (!validScope || (scopes.has(root) && scopes.get(root) !== scope))
          scopes.set(root, null);
        else scopes.set(root, scope);
        paths[id] = {path, root};
        names.set(path, (names.get(path) || 0) + 1);
      }
    }

    // Compter les associations par paire avant d’allouer les listes de partage.
    const rejected = new Set(unreadable);
    const index = {absolute:new Map(), relative:new Map()};
    let pairs = 0, chars = 0, skipped = 0;
    for (const [id, doc] of documents.entries()) {
      if (rejected.has(id)) continue;
      const project = paths[id];
      const trusted = project && scopes.get(project.root) !== null && names.get(project.path) === 1;
      const base = trusted ? project.path.split('/').slice(0,-1) : null;
      const allowBare = trusted && reaper.test(project.path);
      for (const raw of doc.refs) {
        const ref = reference(raw, base, allowBare);
        if (!ref) { skipped++; continue; }
        if ((chars+=ref.path.length)>16*1024*1024) throw Error('Trop de chemins pour la carte. Réduis le lot.');
        const table = index[ref.kind];
        if (!table.has(ref.path)) table.set(ref.path, []);
        const owners = table.get(ref.path);
        if (owners[owners.length-1] === id) continue;
        pairs += owners.length;
        if (pairs > maxPairs)
          throw Error('Limite de 250 000 partages entre paires de projets. Réduis la sélection.');
        owners.push(id);
        nodes[id].count++;
      }
    }

    const neighbours = nodes.map(() => []);
    const links = new Map();
    for (const [kind, table] of Object.entries(index)) {
      for (const [path, owners] of table) {
        for (let i=0; i<owners.length; i++) {
          const a = owners[i];
          for (let j=i+1; j<owners.length; j++) {
            const b = owners[j], key = a*maxProjects + b;
            let edge = links.get(key);
            if (!edge) {
              edge = {a, b, shared:[]};
              links.set(key, edge);
              neighbours[a].push(b);
              neighbours[b].push(a);
            }
            edge.shared.push({path,kind});
          }
        }
      }
    }

    const edges = Array.from(links.values()).sort((x,y) => x.a-y.a || x.b-y.b);
    const groups = [], isolated = [], visited = new Set();
    for (const node of nodes) {
      const id = node.id;
      node.degree = neighbours[id].length;
      if (rejected.has(id) || visited.has(id)) continue;
      if (!node.degree) { isolated.push(id); continue; }
      const group = [id];
      visited.add(id);
      for (let i=0; i<group.length; i++) {
        for (const next of neighbours[group[i]]) {
          if (!visited.has(next)) { visited.add(next); group.push(next); }
        }
      }
      groups.push(group.sort((a,b) => a-b));
    }
    const graph = {edges, groups, isolated, unreadable, nodes};
    if (reverse) {
      graph.skipped = skipped;
      graph.media = [];
      for (const [kind, table] of Object.entries(index))
        for (const [path, owners] of table) graph.media.push({path,kind,owners});
      graph.media.sort((a,b) => b.owners.length-a.owners.length || (a.path<b.path?-1:a.path>b.path?1:0));
    }
    return graph;
  }
  // Simulation sur les seules chaînes de la carte, sans accès à un volume.
  function impact(graph, folder, kind) {
    if (typeof folder !== 'string' || !['absolute','relative'].includes(kind) || !folder.endsWith('/'))
      throw Error('Choisis un dossier de la carte.');
    const owners = new Map();
    let paths = 0;
    for (const media of graph.media) {
      if (media.kind !== kind || !media.path.startsWith(folder)) continue;
      paths++;
      for (const id of media.owners) owners.set(id, (owners.get(id)||0)+1);
    }
    return {paths, owners:[...owners.entries()].sort((a,b)=>b[1]-a[1]||a[0]-b[0])};
  }
  globalThis.RaccordGraphe = Object.freeze({build,impact});
})();
