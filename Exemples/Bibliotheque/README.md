# Raccord 1.4.0 · Essai de la bibliothèque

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
