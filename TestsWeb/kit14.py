"""Crée ou vérifie un exemple autonome et déterministe pour la bibliothèque de Raccord."""

import argparse
import gzip
import io
import struct
import wave
import xml.etree.ElementTree as ET
from pathlib import Path


BASE = Path(__file__).resolve().parents[1] / "Exemples" / "Bibliotheque"
PREFIXE = "/Volumes/Fictif/"
REAPER = ("Commun/Pluie.wav", "Voix/Entretien.wav", "Effets/Pas.wav", "Ancien/Vent.wav")
LIVE = ("Commun/Pluie.wav", "Ambiances/Mer.wav", "Sons/Porte.wav")
FREQUENCE, TAILLE = 48000, 4800

NOTICE = """# Raccord 1.4.0 · Essai de la bibliothèque

Utilise uniquement ces fichiers fictifs. Les deux projets sont des extraits de test pour le lecteur de Raccord. Ils ne sont pas destinés à être ouverts dans REAPER ou Live. Les WAV contiennent chacun un dixième de seconde de bruit de test à faible niveau, en mono, 16 bits et 48 kHz. Les noms ne décrivent pas leur contenu sonore.

## Essai

1. Dans la bibliothèque, choisis ensemble les deux fichiers de « Projets ». Le fichier Session.als contient du XML synthétique compressé.
2. Choisis « Originaux » comme dossier de médias et « Sauvegarde » comme copie à contrôler. Ne sélectionne pas leur dossier parent.
3. Lance l’analyse. Compare les résultats aux repères ci-dessous. Ne supprime et ne remplace aucun fichier.

## Plusieurs projets

Montage.rpp contient quatre références et Session.als en contient trois. Les deux citent « Commun/Pluie.wav ». Cela donne six chemins distincts en tout.

L’ancien chemin « Ancien/Vent.wav » peut mener à deux homonymes, « A/Vent.wav » et « B/Vent.wav ». Ils ont la même taille et le même nom, mais leurs échantillons diffèrent. Le dossier parent ne correspond dans aucun des deux cas. Il faut une vérification humaine.

## Doublons dans Originaux

- « Commun/Pluie.wav » et « Copie/Pluie double.wav » sont identiques octet par octet malgré leurs noms différents.
- « Ambiances/Mer.wav » et « Etiquettes/Mer annotee.wav » ont les mêmes échantillons PCM et le même format. Seul le second contient une étiquette de titre. Une copie de l’un ne remplace donc pas une sauvegarde intégrale de l’autre.

## Sauvegarde

Les neuf WAV de « Originaux » donnent huit fichiers dans « Sauvegarde ».

| Situation | Résultat attendu |
| --- | --- |
| Six chemins conservés | La pluie et sa copie, la mer et sa variante annotée, les deux vents. Contenu inchangé dans chaque cas. |
| Un fichier renommé | « Voix/Entretien.wav » devient « Voix/Entretien copie.wav » sans modification des octets. |
| Un original absent | « Effets/Pas.wav » ne figure pas dans la copie, même sous un autre nom. |
| Une copie modifiée | « Sons/Porte.wav » garde son chemin et sa taille mais un échantillon a changé. |

Une vérification par le nom et la taille seuls laisserait passer la dernière erreur. Les deux fichiers de projet servent d’entrées à l’analyse. Cet essai de sauvegarde porte sur les médias.
"""


def bloc(code, contenu):
    return code + struct.pack("<I", len(contenu)) + contenu + bytes(len(contenu) % 2)


def bruit(graine):
    """Petit signal de test non musical, reproductible sans dépendance."""
    etat = graine
    pcm = bytearray()
    for _ in range(TAILLE):
        etat = (1664525 * etat + 1013904223) & 0xFFFFFFFF
        pcm += struct.pack("<h", (etat >> 24) - 128)
    return bytes(pcm)


def wav(pcm, titre=False):
    fmt = struct.pack("<HHIIHH", 1, 1, FREQUENCE, 2 * FREQUENCE, 2, 16)
    info = bloc(b"LIST", b"INFO" + bloc(b"INAM", b"Mer - essai\x00")) if titre else b""
    return bloc(b"RIFF", b"WAVE" + bloc(b"fmt ", fmt) + info + bloc(b"data", pcm))


def exemple_reaper():
    lignes = ['<REAPER_PROJECT 0.1 "7.0/win64" 1700000000', "  RIPPLE 0"]
    for chemin in REAPER:
        lignes.extend([
            "  <TRACK", f'    NAME "{Path(chemin).stem}"', "    <ITEM",
            "      POSITION 0", "      LENGTH 0.1", "      <SOURCE WAVE",
            f'        FILE "{PREFIXE}{chemin}"', "      >", "    >", "  >",
        ])
    return ("\n".join(lignes) + "\n>\n").encode()


def exemple_live():
    racine = ET.Element("Ableton", MajorVersion="5", MinorVersion="12.0_12402")
    racine.append(ET.Comment(" Extrait synthetique pour le lecteur de Raccord. "))
    pistes = ET.SubElement(ET.SubElement(racine, "LiveSet"), "Tracks")
    for numero, chemin in enumerate(LIVE):
        noeud = ET.SubElement(pistes, "AudioTrack", Id=str(numero))
        for balise in ("DeviceChain", "MainSequencer", "Sample", "ArrangerAutomation", "Events"):
            noeud = ET.SubElement(noeud, balise)
        clip = ET.SubElement(noeud, "AudioClip", Id=str(numero + 3), Time="0")
        sample = ET.SubElement(clip, "SampleRef")
        reference = ET.SubElement(sample, "FileRef")
        ET.SubElement(reference, "RelativePathType", Value="3")
        ET.SubElement(reference, "RelativePath", Value=chemin)
        ET.SubElement(reference, "Path", Value=PREFIXE + chemin)
        ET.SubElement(sample, "DefaultDuration", Value=str(TAILLE))
        ET.SubElement(sample, "DefaultSampleRate", Value=str(FREQUENCE))
    xml = ET.tostring(racine, encoding="utf-8", xml_declaration=True)
    memoire = io.BytesIO()
    with gzip.GzipFile(filename="", mode="wb", fileobj=memoire, mtime=0) as archive:
        archive.write(xml)
    return memoire.getvalue()


def lire_pcm(contenu):
    with wave.open(io.BytesIO(contenu), "rb") as fichier:
        assert fichier.getparams()[:4] == (1, 2, FREQUENCE, TAILLE)
        return fichier.readframes(TAILLE)


def fichiers():
    pluie, mer, porte = bruit(1), bruit(2), bruit(3)
    originaux = {
        "Commun/Pluie.wav": wav(pluie),
        "Copie/Pluie double.wav": wav(pluie),
        "Ambiances/Mer.wav": wav(mer),
        "Etiquettes/Mer annotee.wav": wav(mer, titre=True),
        "Sons/Porte.wav": wav(porte),
        "Voix/Entretien.wav": wav(bruit(4)),
        "Effets/Pas.wav": wav(bruit(5)),
        "A/Vent.wav": wav(bruit(6)),
        "B/Vent.wav": wav(bruit(7)),
    }
    sauvegarde = dict(originaux)
    sauvegarde["Voix/Entretien copie.wav"] = sauvegarde.pop("Voix/Entretien.wav")
    del sauvegarde["Effets/Pas.wav"]
    sauvegarde["Sons/Porte.wav"] = wav(porte[:-2] + bytes([porte[-2] ^ 1, porte[-1]]))
    assert len(set(originaux.values())) == 8
    assert len(set(map(lire_pcm, originaux.values()))) == 7
    assert len(set(map(lire_pcm, sauvegarde.values()))) == 6
    assert sum(sauvegarde.get(k) == v for k, v in originaux.items()) == 6
    assert sum(v in sauvegarde.values() for v in originaux.values()) == 7
    assert set(REAPER).intersection(LIVE) == {"Commun/Pluie.wav"}
    xml = exemple_live()
    chemins = ET.fromstring(gzip.decompress(xml)).findall(".//SampleRef/FileRef/Path")
    assert [n.get("Value") for n in chemins] == [PREFIXE + nom for nom in LIVE]
    return {
        "README.md": NOTICE.encode(),
        "Projets/Montage.rpp": exemple_reaper(),
        "Projets/Session.als": xml,
        **{"Originaux/" + k: v for k, v in originaux.items()},
        **{"Sauvegarde/" + k: v for k, v in sauvegarde.items()},
    }


def generer(lecture_seule):
    for relatif, donnees in fichiers().items():
        cible = BASE / relatif
        dossier = BASE.parent.parent
        for partie in cible.relative_to(dossier).parts[:-1]:
            dossier = dossier / partie
            if dossier.is_symlink() or (dossier.exists() and not dossier.is_dir()):
                raise SystemExit("Dossier incompatible dans le kit.")
            if not lecture_seule:
                dossier.mkdir(exist_ok=True)
        if cible.is_symlink():
            raise SystemExit("Lien symbolique refusé dans le kit.")
        if not lecture_seule and not cible.exists():
            with cible.open("xb") as fichier:
                fichier.write(donnees)
        if not cible.is_file() or cible.stat().st_size != len(donnees) or cible.read_bytes() != donnees:
            raise SystemExit(f"Fichier absent ou différent, aucun remplacement autorisé. {relatif}")
    print("Kit vérifié • 2 projets • 9 originaux • 8 fichiers de sauvegarde • 1 notice")


if __name__ == "__main__":
    cli = argparse.ArgumentParser(description=__doc__)
    cli.add_argument("--check", action="store_true", help="Vérifier sans rien écrire.")
    generer(cli.parse_args().check)
