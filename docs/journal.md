# Journal des décisions

Les entrées les plus récentes en haut. Chaque entrée indique la date, la décision ou la proposition, et la raison.
Statut : **décidé**, **proposé** (en attente de validation) ou **abandonné**.

---

## 2026-12-01 : icône retenue, Deux-points

- **Décidé** (choix de l'utilisateur) : l'icône est le « : » d'Archivo (900, chasse 62 %), crème sur vermillon ; sombre : vermillon clair sur quasi-noir ; teintée : blanc sur noir.
- **Réalisé** : catalogue `Resources/Assets.xcassets/AppIcon.appiconset` (iPhone 1024 en trois apparences, Mac de 16 à 1024), généré depuis le contour vectoriel du glyphe. Sources SVG et marche à suivre pour Icon Composer dans `design/icone/`.

## 2026-12-01 : pistes d'icônes

- **Proposé** (`design/maquettes/icones.html`) : huit pistes typographiques, chacune avec ses quatre apparences iOS 26 / macOS 26 (claire, sombre, teintée, transparente) et à taille réelle : Deux-points, H didone, Manifeste, J−, Débord, Contour, Défonce, Italique.
- **À faire après le choix** : dessiner l'icône retenue dans Icon Composer (fichier `.icon` en couches) et l'ajouter au projet.

## 2026-12-01 : cinq styles plein cadre dans l'app

- **Décidé** (choix de l'utilisateur) : Manifeste, Contour, Défonce, Débord et Mot à mot entrent dans l'app ; Litanie est écartée. Ils viennent en tête de la liste des styles.
- **Réalisation** : chaque ligne est mesurée avec Core Text ; avec Archivo, la chasse (62 à 125 %) varie pour toucher les deux bords (`FillLines`, avec cache). Contour : huit copies décalées tracent le trait. Défonce : deux couches (encre, puis couleur de fond masquée par la devise), sans mode de fusion, donc exact avec toutes les palettes. Débord : le nombre déborde des marges du widget (`widgetContentMargins`).
- **Règle** : dans ces styles, l'accent colore le compte (et non la devise). La couleur ton sur ton dérive de la palette (fond tiré de 16 % vers le texte).
- **Nouveau dans le cœur** : `TextLayout` (lignes d'une devise, nombres en toutes lettres en français et en anglais), testé.

## 2026-12-01 : troisième planche, la typographie plein cadre

- **Demande** : une devise qui remplit tout le widget (EVERY / SECOND / COUNTS), le compte par-dessus dans une couleur qui se détache ; et d'autres pistes ambitieuses.
- **Proposé** (`design/maquettes/propositions-3.html`) : Manifeste (devise ton sur ton, Archivo dont la chasse varie par ligne pour toucher les deux bords), Contour (lettres évidées), Défonce (nombre en mode de fusion « différence »), Litanie (devise répétée en texture), Débord (nombre plus large que le widget, coupé par le bas), Mot à mot (le nombre de jours écrit en lettres, plein cadre).
- **Exception assumée, à la demande de l'utilisateur** : dans ces pistes, la devise n'est plus discrète et il y a deux couleurs de texte. Débord renonce aux marges.
- **Faisabilité** : le remplissage ligne à ligne demande de mesurer chaque mot (Core Text) pour choisir la chasse d'Archivo ; le contour se simule par superposition ; la fusion « différence » est à vérifier sur appareil avec le minuteur qui défile.

## 2026-12-01 : trois nouveaux styles et couleurs au choix

- **Décidé** (choix de l'utilisateur) : Affiche, Signalétique et Large rejoignent les quatre premiers styles, qui restent disponibles. Les nouveaux viennent en tête de liste.
- **Décidé** : les couleurs sont séparées des styles. Une bibliothèque de quatorze palettes (chacune en clair et en sombre) est disponible pour tous les styles ; chaque style a la sienne par défaut. L'utilisateur peut aussi choisir des couleurs libres (fond, texte, accent), qui ne dépendent pas du ton.
- **Décidé** : le widget peut imposer sa propre palette par appui long (« Couleurs »), comme le style et le ton.
- **Décidé** : toute palette fournie garantit un contraste texte/fond d'au moins 4,5:1 (test automatique). Le vermillon de la maquette (3,9:1) est assombri en #C4361A. Pour les couleurs libres, l'atelier avertit sous 4,5:1 sans bloquer.
- **Modèle** : `Countdown` gagne `paletteID` et trois couleurs libres optionnelles (compatible CloudKit, sans migration manuelle).

## 2026-12-01 : deuxième planche de styles

- **Proposé** : huit nouveaux styles, plus francs, dans `design/maquettes/propositions-2.html` : Affiche (Archivo extra-condensé, vermillon), Signalétique (Bebas Neue, jaune de signalisation), Nocturne (Jost hairline, bleu nuit), Phosphore (VT323, ambre), Lapidaire (Cinzel, jours en chiffres romains), En toutes lettres (Cormorant Garamond italique, jours et heures en mots, sans secondes), Large (Unbounded, sauge), Gazette (Old Standard, une de journal).
- **Vérifié** : chaque police qui porte le minuteur a des chiffres tabulaires (tnum ou chasse fixe d'origine). Écartées faute de chiffres tabulaires : Anton, Big Shoulders (et Stencil), Oswald, DM Serif Display, Libre Caslon Display, Josefin Sans, Silkscreen, Six Caps, Pinyon Script, Fraunces.
- **Assouplissement proposé** : les fonds de couleur pleine (vermillon, jaune, aubergine, sauge) restent des fonds unis, mais vont au-delà de « pas de couleurs criardes » pour deux d'entre eux. À valider.

## 2026-12-01 : le widget n'apparaît pas dans la galerie

- **Constat** : sur l'iPhone, Hora est absent de la liste des widgets.
- **Corrigé** : l'enregistrement des polices s'arrêtait net (`assertionFailure`) si un fichier manquait dans l'extension. En version de développement, un plantage de l'extension la retire de la galerie. Remplacé par un message dans le journal système ; Core Text prend alors une police de secours.
- **Ajouté** : un schéma Xcode `HoraWidgets` qui lance le widget directement, pour voir les erreurs de l'extension.
- **Corrigé** : plantage « Formatted text for `AppIntentRecommendation` is not supported ». Les propositions de configuration (`recommendations()`) construisaient leur libellé par interpolation. Elles ne servent que sur l'Apple Watch : supprimées.

## 2026-12-01 : vagues 1 à 3 écrites

- **Décidé** : le widget ne lit plus le magasin SwiftData. L'app publie un instantané JSON de tous les compteurs dans le conteneur du groupe d'app (`SnapshotStore`) ; le widget, Siri et la configuration des widgets lisent ce fichier. C'est plus simple et plus sûr que d'ouvrir le même magasin dans deux processus. Le widget ne synchronise toujours pas.
- **Décidé** : un seul type de widget couvre toutes les tailles (écran d'accueil, écran verrouillé, StandBy, Mac). Toucher un widget ouvre la pendule de son compteur.
- **Décidé** : un compteur « Depuis » réglé sur une date future compte d'abord à rebours jusqu'à son départ.
- **Décidé** : l'affiche ne garde par défaut que les jours (une image est figée) ; une option ajoute les heures, minutes et secondes.
- **Décidé** : les épreuves de l'atelier montrent le format du widget (`4:12:57`) ; la liste, la pendule et l'affiche celui de l'app (`04 : 12 : 57`).
- **Décidé** : libellés des faces en français, en anglais si l'appareil est en anglais (« days », « T−127 »). Interface de l'app en français.
- **Décidé** : le projet Xcode est décrit par `project.yml` (XcodeGen), le `.xcodeproj` n'est pas versionné. La logique pure vit dans le paquet `Packages/HoraCore`, testé sous Linux (30 tests).
- **Constat** : le code SwiftUI, WidgetKit, SwiftData et App Intents n'a pas pu être compilé dans la session cloud (pas de Mac ni de Xcode) ; seule sa syntaxe a été vérifiée. Première compilation à faire dans Xcode.

## 2026-12-01 : dépôt en ligne

- **Fait** : dépôt privé `Terra-IncognitaAPPS/hora` créé à la main, historique local poussé sur `main`.

## 2026-12-01 : choix laissés à Claude

- **Décidé** : Éditorial en **EB Garamond** (elzéviriens tabulaires, petites capitales, vraie italique) ; Didone en **Bodoni Moda** ; Grotesque en **Inter Tight** ; Machine en **IBM Plex Mono**, compte écrit « J−127 » (« J+43 » pour Depuis, « J » à l'arrivée).
- **Décidé** : identifiants dérivés du domaine de l'éditeur : app `io.terra-incognita.hora`, extension `io.terra-incognita.hora.widgets`, groupe d'app `group.io.terra-incognita.hora`, conteneur iCloud `iCloud.io.terra-incognita.hora`.
- **Décidé** : le widget Mac accepte un léger retard quand l'app Mac est fermée (vague 1 et 2) ; on mesurera sur appareil avant d'envisager un agent de connexion.
- **Bloqué** : la session cloud ne peut pas créer de dépôt GitHub (accès limité aux dépôts déjà configurés). Le dépôt `Terra-IncognitaAPPS/Hora` doit être créé à la main, vide, puis attaché.

## 2026-12-01 : premiers arbitrages

- **Décidé** : dans l'app (atelier, liste, pendule, affiche), le minuteur s'écrit **`04 : 12 : 57`** : heure sur deux chiffres, espaces fines autour des deux-points. Dans les widgets avec secondes, le système impose `4:12:57` : ce format y reste, par nécessité. Les widgets de précision *jours et heures* peuvent utiliser le format de l'app (entrées horaires).
- **Décidé** : les jours sont comptés en **blocs de 24 h** (86 400 s). Le compte reste continu au passage à l'heure d'été : pas d'heure qui disparaît ou se répète dans le minuteur. Contrepartie acceptée : après un changement d'heure, le jour bascule une heure plus tôt ou plus tard à l'horloge murale.
- **Décidé** : versions minimales **iOS 26 et macOS 26**.

## 2026-12-01 : démarrage

- **Décidé** : le projet commence par des documents et des maquettes. Aucun code Swift avant validation des styles et de l'approche (consigne du brief).
- **Décidé** : les maquettes embarquent les fichiers de polices (`design/maquettes/fonts/`). Le service Google Fonts retire certaines fonctions OpenType : les chiffres elzéviriens d'EB Garamond s'affichaient en chiffres alignés.
- **Proposé → décidé plus haut** : Éditorial passe de Fraunces / Instrument Serif à **EB Garamond**. Fraunces et Instrument Serif n'ont ni `tnum` ni `onum` (vérifié avec fontTools, dans la version Google et dans la version d'origine de Fraunces). Ils enfreindraient la règle des chiffres fixes. L'alternative est Source Serif 4.
- **Proposé → décidé plus haut** : Didone retient **Bodoni Moda** seule. Playfair Display n'a pas de `tnum`.
- **Proposé → décidé plus haut** : Machine retient **IBM Plex Mono**, avec le compte écrit « J−127 » (« J+43 » pour un compteur Depuis, et « J » à l'arrivée).
- **Constat** : dans un widget, le minuteur s'écrit `4:12:57`. Le format `04 : 12 : 57` est impossible pour des secondes en direct. Détails dans `docs/faisabilite-widgets.md`.
- **Proposé** : les jours sont fournis par la chronologie, un par jour ; le reste de la journée par `Text(timerInterval:)`. `SystemFormatStyle.offset`, qui affiche les jours en direct, est écarté : sa formulation est imposée par le système.
- **Proposé** : le widget lit le magasin SwiftData en lecture seule, sans synchroniser. Seule l'app synchronise avec CloudKit.
- **Bloqué** : la création du dépôt GitHub privé est impossible depuis la session cloud (pas de jeton GitHub valide). Le dépôt est initialisé en local ; à créer côté utilisateur.
