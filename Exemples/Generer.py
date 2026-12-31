"""Crée un extrait XML compressé et trois WAV silencieux, sans entrée externe."""
import gzip
import io
from pathlib import Path
import wave
from xml.etree import ElementTree as ET

BASE = Path(__file__).resolve().parent
NOMS = ("Signal & témoin.wav", "Ambiance.wav", "Voix absente.wav")
FREQUENCE = 48000
DUREE = 4800  # Échantillons par fichier, soit un dixième de seconde.


def silence():
    memoire = io.BytesIO()
    with wave.open(memoire, "wb") as wav:
        wav.setnchannels(1)
        wav.setsampwidth(2)
        wav.setframerate(FREQUENCE)
        wav.writeframes(bytes(DUREE * 2))
    return memoire.getvalue()


def extrait(taille):
    racine = ET.Element("Ableton", MajorVersion="5", MinorVersion="12.0_12402")
    racine.append(ET.Comment(" Raccord : fragment fictif pour lecture de chemins uniquement. "))
    pistes = ET.SubElement(ET.SubElement(racine, "LiveSet"), "Tracks")
    for numero, nom in enumerate(NOMS):
        noeud = ET.SubElement(pistes, "AudioTrack", Id=str(numero))
        for balise in ("DeviceChain", "MainSequencer", "Sample", "ArrangerAutomation", "Events"):
            noeud = ET.SubElement(noeud, balise)
        clip = ET.SubElement(noeud, "AudioClip", Id=str(numero + 3), Time="0")
        sample = ET.SubElement(clip, "SampleRef")
        reference = ET.SubElement(sample, "FileRef")
        relatif = "Samples/Imported/" + nom
        ET.SubElement(reference, "RelativePathType", Value="3")
        ET.SubElement(reference, "RelativePath", Value=relatif)
        ET.SubElement(reference, "Path", Value="/Volumes/Ancien/Demo Project/" + relatif)
        ET.SubElement(reference, "OriginalFileSize", Value=str(taille))
        ET.SubElement(sample, "DefaultDuration", Value=str(DUREE))
        ET.SubElement(sample, "DefaultSampleRate", Value=str(FREQUENCE))
    ET.indent(racine)
    xml = ET.tostring(racine, encoding="utf-8", xml_declaration=True)
    memoire = io.BytesIO()
    with gzip.GzipFile(filename="", mode="wb", fileobj=memoire, mtime=0) as archive:
        archive.write(xml)
    return memoire.getvalue()


def generer():
    wav = silence()
    jeu = {
        "Demonstration.als": extrait(len(wav)),
        "Medias/Samples/Imported/" + NOMS[0]: wav,
        "Medias/Prise A/" + NOMS[1]: wav,
        "Medias/Prise B/" + NOMS[1]: wav,
    }
    for chemin, contenu in jeu.items():
        cible = BASE
        for dossier in Path(chemin).parts[:-1]:
            cible = cible / dossier
            if cible.is_symlink():
                raise SystemExit("Lien symbolique refusé dans le dossier des exemples.")
            cible.mkdir(exist_ok=True)
        fichier = BASE / chemin
        if fichier.is_symlink():
            raise SystemExit("Lien symbolique refusé.")
        if fichier.exists():
            if not fichier.is_file() or fichier.stat().st_size != len(contenu) or fichier.read_bytes() != contenu:
                raise SystemExit("Fichier différent déjà présent. Aucun remplacement autorisé.")
        else:
            with fichier.open("xb") as sortie:
                sortie.write(contenu)
    print("Extrait ALS synthétique et trois WAV silencieux conformes.")


if __name__ == "__main__":
    generer()
