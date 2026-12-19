## TTAccessible 2.0 bêta 4 (version 70)

### Mixeur des sources diffusées

- Pendant une diffusion audio en direct, appuyez sur **Commande + Option + A** puis choisissez **Mixeur des sources diffusées** ou utilisez le bouton au-dessus du mixeur du canal.
- Choisissez une entrée et réglez le volume de 0 à 200 % et le panoramique de gauche à droite. Les changements sont immédiats. Utilisez une écoute stéréo pour entendre la séparation.
- Les applications sélectionnées ensemble disposent de réglages indépendants. Les nouvelles sources démarrent à 100 % au centre sans modifier les autres réglages.
- Le centre conserve la stéréo. Aux extrémités, les deux canaux sont réunis du côté choisi. Le son de tout le Mac dispose aussi de ces réglages et bloque toujours l’ajout de sources.
- **Réinitialiser cette source** ne modifie que la source choisie. **Terminé** conserve les réglages jusqu’à la fin de la diffusion. Ces réglages ne concernent pas les fichiers et les adresses.

### Son de tout le Mac

- Le mixeur garde 120 ms de son en mémoire pour absorber les irrégularités de capture du son de tout le Mac. Cela ajoute un léger délai. Les autres mixages conservent leur temporisation.
- Avec la capture Core Audio par tap, le limiteur réduit les crêtes avant la conversion en nombres entiers. À l’arrêt, le journal indique la réduction appliquée sans enregistrer le son.
- Les essais ont simulé des retards et des crêtes stéréo. Un essai en direct reste nécessaire.

Nécessite macOS 13 ou ultérieur. Mise à jour signée pour Sparkle. L’application utilise une signature ad hoc sans notarisation Apple. macOS peut bloquer le lancement manuel.

## TTAccessible 2.0 bêta 3 (version 69)

### Options de diffusion

- Appuyez sur **Commande + Option + A** pour diffuser du son. Pendant une diffusion, le même raccourci ouvre les **Options de diffusion** sans interrompre le son.
- Choisissez **Ajouter une autre source** pour intégrer une autre application, VoiceOver ou une entrée audio au mixage en cours. Sélectionnez uniquement les nouvelles sources. Les réglages d’écoute et de sourdine sont conservés.
- **Arrêter la diffusion** coupe toutes les sources, y compris celles ajoutées ensuite. **Annuler** laisse la diffusion inchangée.
- Pendant la diffusion de tout le son du Mac, d’un fichier ou d’une adresse, seules les options d’arrêt et d’annulation sont proposées. Pour passer à tout le son du Mac, arrêtez la diffusion puis relancez-la.
- VoiceOver annonce les ajouts réussis. L’aide Mac présente les nouvelles commandes et le raccourci.

### Tests de la bêta

Le mixage des sources extensibles, même avec une seule entrée, peut ajouter une légère latence. Vérifiez les niveaux et la synchronisation avant une diffusion en direct. Cette version exige macOS 13 ou ultérieur. Elle est signée localement sans notarisation Apple.

## TTAccessible 2.0 bêta 2 (version 68) — 12 décembre 2026

**macOS 13 Ventura ou ultérieur est requis sur Intel et Apple silicon.** Sous Monterey, conservez la [version 1.13.0](https://github.com/blindsoftlgtm/ttaccessible/releases/tag/v1.13.0).

### Installer des extensions TeamTalk

- Choisissez **TTAccessible → Installer une extension**, puis **Depuis un fichier** pour un fichier .ttx local ou **Depuis un lien** pour un téléchargement HTTPS direct.
- **Depuis une source** propose par défaut [TTAccessible Extensions](https://github.com/blindsoftlgtm/TTAccessible-Extensions) à chaque ouverture. Choisissez Télécharger ou saisissez l’adresse d’un autre dépôt GitHub public.
- Sélectionnez le fichier et la version. Seuls les fichiers .ttx joints aux versions publiées hors préversions apparaissent. Un message indique si aucune extension ne convient.
- Vérifiez les actions avant l’installation ou le remplacement d’une extension du même nom. Le menu **Extensions** permet de lancer un outil ou de le supprimer. Choisissez des auteurs de confiance.

### Fonctions disponibles

- Accédez aux comptes, aux bannissements et aux propriétés du serveur selon vos droits. Les résumés de conversation restent intégrés et accessibles avec Option–Maj–Commande–R.
- Les outils Apple Intelligence traitent le texte que vous saisissez et affichent le résultat dans leur fenêtre. Les extensions ne peuvent ni lire automatiquement les messages, le son du microphone ou les identifiants, ni publier de messages.
- Ces outils et les résumés nécessitent macOS 26 ou ultérieur, un Mac compatible et un modèle local disponible. Vérifiez le résultat avant de le partager.

### Créer et publier un outil

Le [guide du SDK Python](https://github.com/blindsoftlgtm/TTAccessible-Extensions#readme) et l’aide Mac proposent des exemples de code. Python sert à créer le fichier. L’application lit les données sans exécuter Python. Pour distribuer votre outil via Depuis une source, joignez le fichier .ttx à une version publiée dans votre dépôt GitHub public.

### Installation

L’application est signée localement sans notarisation Apple. macOS peut bloquer le lancement manuel ou redemander les autorisations du microphone et de la reconnaissance vocale.

## TTAccessible 2.0 bêta 1 (version 67) — 12 décembre 2026

**Fin de la prise en charge de macOS 12 Monterey. Cette bêta exige macOS 13 Ventura ou ultérieur.** Sur Monterey, conservez [TTAccessible 1.13.0](https://github.com/blindsoftlgtm/ttaccessible/releases/tag/v1.13.0). La mise à jour exclut Monterey. Si vous copiez l’application manuellement, macOS en bloque le lancement normal et affiche son avertissement de compatibilité.

Les résumés nécessitent macOS 26 ou ultérieur, un Mac compatible avec Apple Intelligence et son modèle local activé et disponible. Les fonctions vocales nécessitent aussi la reconnaissance locale pour la langue du Mac. Les commandes et annonces de cette bêta sont en anglais.

### Résumer une conversation

- Dans un canal, ouvrez Conversation Recaps avec Option + Maj + Commande + R. Choisissez les messages du canal, la voix ou les deux. Obtenez l’accord de toutes les personnes avant de commencer.
- Notify channel and start publie votre nom et les fonctions choisies. TTAccessible attend la confirmation du serveur. Une nouvelle arrivée suspend la collecte pendant l’envoi d’une nouvelle annonce. Sans confirmation, la collecte reste désactivée.
- Le texte remonte à votre arrivée dans le canal. La transcription commence après confirmation. Elle couvre les voix reçues et celle que vous transmettez. Elle exclut les messages privés, les flux multimédias et le retour du micro. Elle est désactivée dans les canaux interdisant l’enregistrement.
- Fermer la fenêtre ne suffit pas pour arrêter la collecte. Stop recaps l’arrête et envoie une annonce. Une déconnexion imprévue peut empêcher cette annonce. Le changement de canal efface la conversation en cours.

### Écoute, questions et partage

- Résumez toute la conversation ou cochez des extraits dans Conversation. Vérifiez les propos et les noms avant de partager le résultat. La transcription peut manquer des mots.
- Dans Ask about this recap, saisissez une question ou coupez le micro TeamTalk et arrêtez la diffusion avant de choisir Speak question. Dictez avec le micro par défaut pendant 30 secondes au maximum, puis choisissez Finish speaking. Relisez le texte et choisissez Ask.
- Choisissez une voix disponible dans macOS et utilisez Read aloud ou Stop reading. Certaines voix Siri restent indisponibles.
- Enregistrez le résumé et vos notes dans ce profil. Le menu View permet de retrouver, interroger ou supprimer ces résumés. Les enregistrements audio et transcriptions complètes ne sont pas conservés par cette fonction.
- Prepare channel post ouvre un aperçu modifiable. Seul le contenu confirmé est envoyé. Les notes et questions sont privées sauf si vous les ajoutez au message.

Activez les versions bêta ou téléchargez ttaccessible-2.0.0-beta.1-67.zip. La signature Sparkle protège l’archive. Cette application signée ad hoc ne bénéficie pas de la notarisation Apple. macOS peut bloquer le lancement ou redemander des autorisations.

## TTAccessible 1.13.0 (version 66) — 11 décembre 2026

Cette version stable du dépôt blindsoftlgtm fonctionne sur Mac Intel et Apple silicon à partir de macOS 12.

### Microphone et périphériques
- TTAccessible vérifie la décision de macOS avant de demander le micro. Les demandes simultanées partagent une seule boîte de dialogue. Répéter le raccourci pendant cette demande ne bascule plus le micro plusieurs fois. Un refus ou une révocation reste respecté.
- Cette version possède une signature ad hoc et ne bénéficie pas de la notarisation Apple. macOS peut redemander l’autorisation après une mise à jour. Consultez Réglages Système → Confidentialité et sécurité → Microphone.
- Activez le réseau de microphones intégré pour sélectionner l’entrée du Mac. Désactivez-le pour rétablir votre choix précédent, même après un redémarrage. Le MacBook Pro M5 fournit un signal mono combiné.
- Une interface multicanal permet de choisir une paire stéréo ou une sortie mono. Le changement de sortie utilise un fondu. Les choix sont conservés par périphérique, même après débranchement. Les sons suivent la sortie système.

### Suivi de la tête et mixage
- Sous macOS 14 ou ultérieur, choisissez un casque Bluetooth stéréo compatible, puis utilisez Commande + Maj + T. VoiceOver annonce l’état. Autorisez le mouvement, regardez devant vous et choisissez Recentrer les voix.
- Les voix reçues sont réparties horizontalement. Le délai et le niveau de chaque oreille suivent les rotations. Le panoramique manuel reste prioritaire. Les médias et votre retour micro ne changent pas. Le mixage habituel revient si les mouvements cessent.
- Dans le mélangeur, les flèches s’arrêtent dès leur relâchement. Le volume et le panoramique des invités peuvent être retrouvés par pseudonyme.

### Diffusion et fichiers
- Option + Commande + A ouvre la liste des sources ou arrête la diffusion. Recherchez et combinez applications et entrées, puis retrouvez les sources récemment utilisées. Les crêtes du mixage sont atténuées.
- Option + Commande + U accepte aussi les pages compatibles avec yt-dlp. Option + Commande + S choisit un fichier. Option + Commande + M suspend un fichier ou coupe temporairement le son des sources en direct.
- Les transferts adaptent leurs tampons réseau. Pour un envoi, le pseudonyme est annoncé si le compte est identifiable sans ambiguïté dans la liste complète. Sinon, le compte ou le nom du fichier est annoncé.
- Une suppression ne porte plus le nom de la personne qui a envoyé le fichier. Le serveur ne précise pas qui l’a supprimé. Vos propres suppressions réussies sont confirmées.

### Canaux, accessibilité et mises à jour
- Les opérateurs peuvent gérer les droits de parole, de messagerie, de vidéo, de partage de bureau et de diffusion. Les tours de parole successifs fonctionnent et la file est annoncée.
- Les réglages des canaux couvrent les salles de classe, les canaux cachés, les mots de passe opérateur et les durées de transmission. Le codec est conservé. La modification d’un compte préserve ses autres paramètres.
- VoiceOver lit plus clairement les sujets, titres, niveaux et messages saisis. Le russe rejoint le français, l’anglais et le turc.
- La mise à jour stable est proposée sans activer les versions bêta. Sparkle vérifie la signature de l’archive du dépôt blindsoftlgtm. Pour une installation manuelle, choisissez ttaccessible-1.13.0-66.zip.

## v1.13.0-rc (build 65) — 11/12/2026

Commande + Maj + T active ou désactive le suivi de la tête sous macOS 14 ou ultérieur. VoiceOver annonce son état. Les suppressions ne sont plus attribuées à la personne qui a envoyé le fichier. Vos suppressions sont confirmées séparément. Pour les comptes partagés ou incertains, seul le compte est annoncé.

## v1.13.0-beta.8 (build 64) — 11/12/2026

Sous macOS 14 ou version ultérieure, sélectionnez un casque stéréo Bluetooth et activez **Suivi de la tête pour les voix** dans les préférences audio. Connectez-vous, autorisez le mouvement, regardez devant vous et choisissez **Recentrer les voix**. Le mixage habituel reprend si le suivi s’arrête. Les mises à jour signées proviennent de blindsoftlgtm/ttaccessible.

## v1.13.0-beta.7 (build 63) — 11/12/2026

Dans Réglages → Audio, activez **Utiliser le réseau de microphones intégré** pour sélectionner le signal que macOS produit à partir des trois microphones du MacBook Pro M5. Désactivez cette option pour retrouver votre entrée précédente, même après un redémarrage. Si le système utilise déjà ces microphones, le son peut rester identique.

## v1.13.0-beta.6 (build 62) — 18/10/2026

Une seule correction, pour les transferts de fichiers.

### Fichiers
- **L'envoi et le téléchargement de fichiers vont beaucoup plus vite.** Les transferts plafonnaient vers 500 Ko/s quelle que soit votre connexion, et plus le serveur était loin, plus ce plafond était bas. Le serveur n'y était pour rien. Sur mon serveur, un fichier de 740 Mo part maintenant à 30 Mo/s et se télécharge à 20 Mo/s. Le gain chez vous dépend de votre connexion et de celle du serveur.

### Téléchargement
[ttaccessible-1.13.0-beta.6-62.zip](https://github.com/math65/ttaccessible/releases/download/v1.13.0-beta.6/ttaccessible-1.13.0-beta.6-62.zip)

## v1.13.0-beta.5 (build 61) — 11/10/2026

Deux petites corrections, toutes deux signalées par Ron.

### Canaux
- **Les réglages du codec audio sont grisés quand quelqu'un se trouve dans le canal.** Un serveur refuse de changer le codec d'un canal tant que quelqu'un y est, vous compris, et le débit fait partie du codec. Jusqu'ici, vous ne l'appreniez qu'après avoir cliqué sur OK, par le message « Channel has active users ». Désormais, les réglages de la section Codec audio sont grisés dès l'ouverture de la fenêtre, et une ligne sous le titre en donne la raison, comme dans l'app TeamTalk officielle. Pour changer le codec, attendez que le canal soit vide.

### macOS 12 Monterey
- **« À propos de tt-Accessible » devrait maintenant apparaître en tête du menu de l'app.** C'était le dernier élément que macOS 12 oubliait encore. Je n'ai pu le vérifier que sur un macOS plus récent : si vous êtes sous Monterey, dites-moi s'il y est.

### Téléchargement
[ttaccessible-1.13.0-beta.5-61.zip](https://github.com/math65/ttaccessible/releases/download/v1.13.0-beta.5/ttaccessible-1.13.0-beta.5-61.zip)

## v1.13.0-beta.4 (build 60) — 08/10/2026

Cette bêta apporte le contrôle de la transmission : si vous gérez un canal, vous choisissez désormais qui peut y parler, y écrire ou y diffuser, comme dans l'app TeamTalk officielle.

### Choisir qui peut parler
- **Donner ou retirer la parole.** Sélectionnez une personne dans l'arbre des canaux, puis choisissez Utilisateur > Contrôle de la transmission, ou passez par son menu contextuel. Vous autorisez ou bloquez séparément les messages dans le canal, la voix, la vidéo, le partage d'écran et la diffusion de fichiers média. Une coche signifie que la personne en a le droit.
- **L'app confirme chaque changement**, par exemple « Camille peut maintenant parler » ou « Camille ne peut plus parler ».
- **Dans un canal ordinaire**, tout le monde a tous les droits tant que vous n'ôtez pas de coche. **Dans une salle de classe**, c'est l'inverse : personne ne parle tant que vous ne l'avez pas autorisé, opérateurs compris. Le sous-menu y propose aussi les cinq mêmes choix pour tout le monde d'un coup ; sélectionnez le canal lui-même pour n'afficher que ceux-là.
- Il faut être opérateur du canal, ou disposer d'un compte autorisé à modifier les canaux. Sinon, la commande reste grisée dans le menu Utilisateur et n'apparaît pas dans le menu contextuel.
- Dans la fenêtre du canal, la case « Salle de classe » vous indique désormais le Contrôle de la transmission, au lieu de vous renvoyer vers une autre app.
- La personne concernée n'est pas prévenue de ce que vous changez. L'app officielle ne la prévient pas non plus.

Merci à radio1975, qui l'avait demandé.

### Mises à jour
- **Les nouvelles versions vous sont proposées dès l'ouverture de l'app.** Jusqu'ici, la vérification attendait la fin du démarrage, puis quelques secondes de plus. Vous verrez la différence à partir de la prochaine mise à jour.

### Téléchargement
[ttaccessible-1.13.0-beta.4-60.zip](https://github.com/math65/ttaccessible/releases/download/v1.13.0-beta.4/ttaccessible-1.13.0-beta.4-60.zip)

## v1.13.0-beta.3 (build 59) — 02/10/2026

Cette bêta s'occupe des canaux où l'on parle chacun son tour, et de l'administration des serveurs. Dans ces canaux, vous ne pouviez parler qu'une fois : vous pouvez maintenant reprendre la parole à chaque tour, et l'app vous dit où vous en êtes dans la file d'attente.

### Parler chacun son tour
Sur certains serveurs, des canaux ne laissent entendre qu'une personne à la fois. Vous ouvrez votre micro, le serveur vous place dans une file d'attente et vous donne la parole quand votre tour arrive.

- **Vous pouvez parler plus d'une fois dans ces canaux.** Jusqu'ici, votre premier tour passait, puis tout ce que vous disiez ensuite se perdait, sans le moindre avertissement. C'était vrai dans tous les modes du micro, push-to-talk compris.
- **L'app vous prévient quand c'est votre tour.** Quand la parole vous revient, un son retentit et vous entendez « C'est à vous de parler ». À la fin de votre tour, un autre son, puis « Votre tour de parole est terminé ». Pendant l'attente, l'app vous donne votre place : « Vous êtes en position 3 dans la file d'attente ». L'app TeamTalk officielle joue les sons, mais ne vous dit pas votre place.
- Vous pouvez désactiver ces annonces dans Préférences > Annonces, avec « Tour de parole en file d'attente ».

### Créer et modifier un canal
- **La fenêtre du canal propose tout ce que propose l'app officielle.** En plus de ce qui existait déjà, vous pouvez désormais régler :
  - un canal « salle de classe », où seules les personnes autorisées peuvent parler ;
  - un canal où seuls les opérateurs entendent ce qui se dit ;
  - un canal masqué ;
  - un mot de passe opérateur, qui rend opérateur toute personne qui entre avec ;
  - le délai avant que la personne suivante de la file obtienne la parole ;
  - une durée maximale pour la voix et pour les médias.
- **Une chose que l'app ne sait pas encore faire** : donner ou retirer la parole dans une salle de classe. La case à cocher le précise, et vous pouvez gérer cette liste depuis un autre client.
- **Modifier un canal ne change plus son codec.** Un canal en Speex, ou sans codec du tout, passait en Opus dès que vous l'enregistriez. Changer le sujet d'un canal occupé échouait aussi, parce que le serveur refuse tout changement de codec tant qu'il y a du monde dedans.

### Administration du serveur
- **Modifier un compte n'efface plus ce que le formulaire n'affiche pas.** Enregistrer un compte effaçait ses autres réglages, dont les canaux où il devient opérateur automatiquement. Et si l'enregistrement échouait, le compte pouvait disparaître complètement, alors que l'app l'annonçait comme mis à jour.
- **Les erreurs s'affichent.** Quand le serveur refuse de créer, de modifier ou de supprimer un compte, vous savez maintenant pourquoi. « Compte mis à jour » et « Compte supprimé » ne sont plus annoncés que si l'opération a vraiment réussi.
- **Un compte qui ne s'est jamais connecté affiche « Jamais ».** Il affichait une date de 1970, que VoiceOver lisait comme une vraie date.

### Diffusion
- **Le son d'un périphérique ou d'une app que vous diffusez est encodé en meilleure qualité sur votre Mac avant de partir.** Cela ne consomme pas plus de bande passante. Merci à Rocco Fiorentino.

### À savoir
- Nous n'avons pas encore essayé un tour qui se termine pendant que vous diffusez depuis un périphérique. Si quelque chose sonne mal à ce moment-là, dites-le-nous.

### Téléchargement
[ttaccessible-1.13.0-beta.3-59.zip](https://github.com/math65/ttaccessible/releases/download/v1.13.0-beta.3/ttaccessible-1.13.0-beta.3-59.zip)
