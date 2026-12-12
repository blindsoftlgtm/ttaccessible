---
title: Installer et créer des extensions
description: Installer une extension TeamTalk, écrire un outil Python et publier une version.
keywords: extensions, ttx, SDK, Python, GitHub, Apple Intelligence
anchor: extensions
---

## Installer une extension

Dans le menu de l’application TTAccessible, choisissez **Installer une extension**.

- **Depuis un fichier** ouvre un fichier .ttx local.
- **Depuis un lien** télécharge un fichier par HTTPS. Pour GitHub, utilisez le lien direct de la pièce jointe de la version.
- **Depuis une source** propose [TTAccessible Extensions](https://github.com/blindsoftlgtm/TTAccessible-Extensions) par défaut. Choisissez Télécharger ou saisissez l’adresse d’un autre dépôt GitHub public. Sélectionnez le fichier et la version, puis choisissez Examiner. La liste reste vide si aucune version admissible ne contient de fichier compatible.

Vérifiez les actions avant l’installation. Remplacer l’extension écrase celle du même nom. Dans **Extensions**, sélectionnez le nom pour lancer un outil ou supprimer l’extension. Les outils du serveur respectent vos droits. Les outils Apple Intelligence traitent le texte saisi sur un Mac compatible sous macOS 26 ou ultérieur avec Apple Intelligence activée. Vérifiez le résultat avant de le partager.

## Créer un outil en Python

Cet exemple transforme vos notes en liste de tâches. Téléchargez [ttx.py](https://github.com/blindsoftlgtm/TTAccessible-Extensions/blob/main/ttx.py) avec le bouton de téléchargement du fichier brut. Enregistrez le code suivant dans checklist.py à côté de ttx.py. Utilisez Python 3.8 ou ultérieur et uniquement du code de confiance.

```python
from ttx import Extension

tool = Extension("Checklist")
tool.intelligence("Create checklist", "Convert my notes into a checklist. Include only tasks explicitly mentioned. Keep deadlines unchanged.")
tool.build("Checklist.ttx")
```

Dans Terminal, exécutez `python3 checklist.py` dans ce dossier. Installez Checklist.ttx depuis un fichier. Choisissez Extensions → Checklist → Create checklist, saisissez vos notes puis choisissez Exécuter sur ce Mac. TTAccessible lit le fichier sans exécuter Python.

## Publier depuis votre propre dépôt

Sur la page Releases de votre dépôt public, créez une version avec une étiquette, joignez Checklist.ttx et publiez la version. Partagez l’adresse du dépôt. Les brouillons, préversions, archives de code et fichiers ajoutés à une branche ne figurent pas dans Depuis une source.
