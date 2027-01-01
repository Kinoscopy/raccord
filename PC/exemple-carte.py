"""Génère les cinq témoins de la carte Raccord, sans créer ni ouvrir de média."""

from gzip import GzipFile
from io import BytesIO
from pathlib import Path, PurePosixPath
from xml.etree import ElementTree as ET


DESTINATION = Path(__file__).parent.parent / "Exemples" / "Carte" / "Projets"
ALBUMS = PurePosixPath("/Volumes/Fictif/Albums")
PROJETS = {
    "Sillage/Aube.als": ("Mer.wav",),
    "Sillage/Nord.rpp": ("Mer.wav", "Pluie.wav"),
    "Sillage/Rive.als": ("Pluie.wav",),
    "Traverse/Solo.rpp": ("Pluie.wav",),
    "Traverse/Clair.rpp-bak": ("Copie de pluie.wav",),
}


def live(chemins):
    racine = ET.Element("Ableton")
    pistes = ET.SubElement(ET.SubElement(racine, "LiveSet"), "Tracks")
    for chemin in chemins:
        piste = ET.SubElement(pistes, "AudioTrack")
        source = ET.SubElement(ET.SubElement(piste, "SampleRef"), "FileRef")
        ET.SubElement(source, "Path", Value=str(chemin))

    # Ni nom de fichier d’origine ni horodatage variable dans l’en-tête gzip.
    sortie = BytesIO()
    with GzipFile(filename="", mode="wb", fileobj=sortie, mtime=0, compresslevel=9) as flux:
        ET.ElementTree(racine).write(flux, encoding="utf-8", xml_declaration=True)
    return sortie.getvalue()


def reaper(chemins):
    lignes = ['<REAPER_PROJECT 0.1 "7.0" 0']
    for chemin in chemins:
        lignes.extend([
            "  <TRACK",
            f'    NAME "{chemin.stem}"',
            "    <ITEM",
            "      POSITION 0",
            "      LENGTH 1",
            "      <SOURCE WAVE",
            f'        FILE "{chemin}"',
            "      >",
            "    >",
            "  >",
        ])
    lignes.append(">")
    return ("\n".join(lignes) + "\n").encode("utf-8")


def generer():
    for nom, medias in PROJETS.items():
        cible = DESTINATION / nom
        chemins = [ALBUMS / cible.parent.name / media for media in medias]
        contenu = live(chemins) if cible.suffix == ".als" else reaper(chemins)
        courant = Path(__file__).parent.parent
        for partie in cible.relative_to(courant).parts[:-1]:
            courant = courant / partie
            if courant.is_symlink() or (courant.exists() and not courant.is_dir()):
                raise SystemExit("Dossier incompatible dans le kit.")
            courant.mkdir(exist_ok=True)
        if cible.is_symlink():
            raise SystemExit("Lien symbolique refusé dans le kit.")
        if not cible.exists():
            with cible.open("xb") as fichier:
                fichier.write(contenu)
        if not cible.is_file() or cible.read_bytes() != contenu:
            raise SystemExit("Fichier différent, aucun remplacement autorisé.")


if __name__ == "__main__":
    generer()
