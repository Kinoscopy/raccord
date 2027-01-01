/* Raccord • Bibliothèque. Lecture locale des seuls fichiers sélectionnés.
 * Ces empreintes sont des clés de regroupement internes, sans promesse de
 * compatibilité avec sha256sum. La confirmation relit directement les octets. */
(() => {
  'use strict';
  const BLOCK = 2 * 1024 * 1024;
  const audio = /\.(?:wav|wave|bwf|aif|aiff|aifc|flac|ogg|mp3|m4a|aac|opus|oga|caf|wma|alac|w64|wv|au|mp2|m4b|ac3|dsf)$/i;
  const wav = /\.(?:wav|wave|bwf)$/i;
  const isAudio = path => typeof path === 'string' && audio.test(path);
  const unreadable = 'Lecture impossible ou interrompue. Vérifie que le fichier est encore accessible.';
  function check(opts) {
    if (opts.cancelled?.()) {
      const error = new Error('Analyse annulée.');
      error.name = 'AbortError';
      throw error;
    }
  }
  function validate(file) {
    if (!file || !Number.isSafeInteger(file.size) || file.size < 0 || typeof file.slice !== 'function') {
      throw new Error(unreadable);
    }
    if (!file.size) throw new Error('Fichier vide. Aucun contenu à comparer.');
  }
  async function bytes(file, at, n, opts) {
    check(opts);
    let b;
    try {
      b = new Uint8Array(await file.slice(at, at + n).arrayBuffer());
    } catch (error) {
      check(opts);
      if (error?.name === 'AbortError') throw error;
      throw new Error(unreadable);
    }
    check(opts);
    if (b.length !== n) throw new Error(unreadable);
    return b;
  }
  function equal(a, b) {
    if (a.length !== b.length) return false;
    for (let i = 0; i < a.length; i++) if (a[i] !== b[i]) return false;
    return true;
  }
  function report(opts, n) {
    opts.progress?.(n);
    check(opts);
  }

  // RIFF/WAVE PCM simple uniquement. Un seul fmt, un seul bloc data non vide.
  // Une structure ambiguë conserve sa comparaison binaire, sans équivalence PCM.
  async function pcm(file, opts) {
    if (!wav.test(file.name || '') || file.size < 44 || file.size > 0xffffffff + 8) return null;
    let cache, start;
    async function read(pos, len) {
      if (!cache || pos < start || pos + len > start + cache.byteLength) {
        cache = await bytes(file, pos, Math.min(4096, file.size - pos), opts);
        start = pos;
      }
      return new DataView(cache.buffer, pos - start, len);
    }
    const header = await read(0, 12);
    if (header.getUint32(0) !== 0x52494646 || header.getUint32(8) !== 0x57415645 ||
        header.getUint32(4, true) + 8 !== file.size) return null;
    let fmt, align, data, frames;
    let at = 12;
    for (let chunks = 0; at < file.size; chunks++) {
      if (chunks >= 1024 || file.size - at < 8) return null;
      const h = await read(at, 8);
      const tag = String.fromCharCode(h.getUint8(0), h.getUint8(1), h.getUint8(2), h.getUint8(3));
      const len = h.getUint32(4, true);
      const body = at + 8;
      at = body + len + (len % 2);
      if (at > file.size) return null;
      if (tag === 'fmt ') {
        if (fmt || (len !== 16 && len !== 18)) return null;
        const f = await read(body, len);
        const channels = f.getUint16(2, true), rate = f.getUint32(4, true), bits = f.getUint16(14, true);
        align = f.getUint16(12, true);
        if (f.getUint16(0, true) !== 1 || (len === 18 && f.getUint16(16, true) !== 0) ||
            ![1, 2].includes(channels) || ![8, 16, 24, 32].includes(bits) || !rate ||
            align !== channels * bits / 8 || f.getUint32(8, true) !== align * rate) return null;
        fmt = new Uint8Array(f.buffer, f.byteOffset, 16).slice();
      } else if (tag === 'data') {
        if (!fmt || data || !len || len % align) return null;
        data = {offset: body, size: len, fmt};
      } else if (tag === 'fact') {
        if (len !== 4 || frames !== undefined) return null;
        frames = (await read(body, 4)).getUint32(0, true);
      } else if (tag === 'LIST') {
        if (len < 4 || (await read(body, 4)).getUint32(0) !== 0x494e464f) return null; // INFO
      } else if (!['JUNK','PAD ','bext','iXML','axml','id3 ','ID3 ','_PMX','cart','DISP','cue ','smpl','FLLR'].includes(tag)) {
        return null;
      }
    }
    if (!data || (frames !== undefined && frames !== data.size / align)) return null;
    return data;
  }

  // SHA-256 WebCrypto sur des blocs fixes. Réduire les groupes de 1024
  // empreintes limite aussi la mémoire pour les très gros fichiers.
  async function digest(b, opts) {
    check(opts);
    const d = await globalThis.crypto.subtle.digest('SHA-256', b);
    check(opts);
    return new Uint8Array(d);
  }
  function key(size, fmt, opts) {
    const prefix = new TextEncoder().encode('Raccord-1/' + (fmt ? 'pcm/' : 'file/') + size + '/');
    const parts = [];
    function concat() {
      const b = new Uint8Array(prefix.length + (fmt?.length || 0) + parts.length * 32);
      b.set(prefix);
      if (fmt) b.set(fmt, prefix.length);
      let offset = prefix.length + (fmt?.length || 0);
      for (const p of parts) { b.set(p, offset); offset += p.length; }
      return b;
    }
    return {
      async add(block) {
        parts.push(await digest(block, opts));
        if (parts.length === 1024) {
          const group = await digest(concat(), opts);
          parts.length = 0;
          parts.push(group);
        }
      },
      async finish() {
        return Array.from(await digest(concat(), opts), b => b.toString(16).padStart(2, '0')).join('');
      }
    };
  }

  async function inspect(file, opts = {}) {
    check(opts);
    validate(file);
    if (!globalThis.crypto?.subtle?.digest) {
      throw new Error('Empreintes indisponibles. Ouvre Raccord dans un navigateur récent en local.');
    }
    const wave = await pcm(file, opts);
    const full = key(file.size, null, opts);
    const samples = wave ? key(wave.size, wave.fmt, opts) : null;
    // Le même passage alimente les deux empreintes. L'origine des blocs PCM
    // est le premier échantillon, quelle que soit la taille des métadonnées.
    const buffer = wave ? new Uint8Array(Math.min(wave.size, BLOCK)) : null;
    let used = 0;
    for (let at = 0; at < file.size; at += BLOCK) {
      const block = await bytes(file, at, Math.min(BLOCK, file.size - at), opts);
      await full.add(block);
      if (wave) {
        const end = Math.min(block.length, wave.offset + wave.size - at);
        for (let i = Math.max(0, wave.offset - at); i < end;) {
          const n = Math.min(buffer.length - used, end - i);
          buffer.set(block.subarray(i, i + n), used);
          i += n;
          used += n;
          if (used === buffer.length) {
            await samples.add(buffer);
            used = 0;
          }
        }
      }
      report(opts, block.length);
    }
    if (used) await samples.add(buffer.subarray(0, used));
    return {
      hash: await full.finish(),
      audioHash: samples ? await samples.finish() : null,
      warning: !wave && wav.test(file.name || '')
        ? 'WAV atypique ou incomplet. Comparaison binaire uniquement.' : null
    };
  }

  async function identical(fileA, fileB, mode = 'bytes', opts = {}) {
    check(opts);
    validate(fileA);
    validate(fileB);
    if (mode !== 'bytes' && mode !== 'pcm') throw new Error('Mode de comparaison inconnu.');
    const a = mode === 'pcm' ? await pcm(fileA, opts) : {offset: 0, size: fileA.size};
    const b = mode === 'pcm' ? await pcm(fileB, opts) : {offset: 0, size: fileB.size};
    if (!a || !b || a.size !== b.size || (mode === 'pcm' && !equal(a.fmt, b.fmt))) return false;
    for (let at = 0; at < a.size; at += BLOCK) {
      const n = Math.min(BLOCK, a.size - at);
      const left = await bytes(fileA, a.offset + at, n, opts);
      const right = await bytes(fileB, b.offset + at, n, opts);
      report(opts, n * 2);
      if (!equal(left, right)) return false;
    }
    return true;
  }
  globalThis.RaccordAudio = Object.freeze({inspect, identical, isAudio});
})();
