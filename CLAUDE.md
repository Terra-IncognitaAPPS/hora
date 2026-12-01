# Hora

> Every second counts.

Application de comptes à rebours pour iPhone (prioritaire) et Mac, pensée d'abord pour ses widgets : une devise en haut, un compte à rebours en dessous, rien d'autre. Esthétique purement typographique.

Brief complet : [docs/brief.md](docs/brief.md). Historique des décisions : [docs/journal.md](docs/journal.md) (y consigner chaque décision, datée).

## Documents

- `docs/brief.md` : vision, fonctionnalités, vagues. La référence.
- `docs/faisabilite-widgets.md` : ce que WidgetKit permet pour les secondes en direct.
- `docs/architecture.md` : cibles, modèle de données, groupe d'app, widgets, App Intents.
- `design/maquettes/index.html` : planche d'épreuves des quatre styles, avec les polices embarquées.
- `README.md` : générer le projet Xcode (XcodeGen), tester, vérifier sur appareil.

## Stack

- SwiftUI, code partagé entre iOS et macOS ; WidgetKit ; App Intents pour la configuration des widgets et pour Siri.
- SwiftData avec synchronisation CloudKit (base privée). Groupe d'app partagé entre l'app et l'extension.
- Polices embarquées, toutes sous licence SIL OFL. Aucun service tiers, aucune donnée hors iCloud.

## Règles non négociables

1. **Chiffres à chasse fixe** : `tnum` ou `monospacedDigit()`. Les chiffres ne bougent jamais latéralement quand les secondes défilent. Toute police doit réellement avoir `tnum` : le vérifier dans le fichier, pas sur la foi de sa réputation.
2. **La devise est toujours plus petite et plus discrète que le nombre.**
3. **Une seule couleur de texte, un fond uni.** Au plus un accent discret, réglable (désactivé par défaut). L'utilisateur choisit librement ces couleurs.
4. **Marges généreuses** : un widget n'est jamais plein.
5. **Rien de décoratif** : ni icônes, ni barres de progression, ni animations décoratives, ni confettis.
6. **Hors périmètre** : notifications et rappels (rôle de Kronos), compte à rebours de la vie entière (rôle de Moira), partage social, comptes multiples.
7. **Une seule vue de rendu** (`CountdownFace`), partagée par les widgets, l'atelier, la pendule et l'affiche : l'aperçu est le widget.

## Contraintes techniques établies

- Les secondes en direct passent par `Text(timerInterval:countsDown:)`, au format **`4:12:57`**, imposé par le système dans les widgets.
- **Dans l'app, le minuteur s'écrit `04 : 12 : 57`** (décidé) : heure sur deux chiffres, espaces fines autour des deux-points.
- **Les jours sont des blocs de 24 h** (décidé) : le compte reste continu au passage à l'heure d'été.
- **Versions minimales : iOS 26 et macOS 26** (décidé).
- Les jours ne passent pas par le minuteur : une entrée de chronologie à chaque changement de jour. L'intervalle du minuteur reste toujours sous 24 h.
- Dans un widget, le texte minuterie s'étire sur toute la largeur : lui donner un cadre fixe et un `multilineTextAlignment`.
- Écran verrouillé : rendu monochrome imposé. Le widget en ligne utilise la police du système. En mode toujours allumé, les secondes sont masquées : afficher les jours seuls.
- Le widget ne synchronise pas et n'ouvre pas SwiftData : il lit l'instantané JSON publié par l'app dans le groupe d'app (`SnapshotStore`).

## Les styles (décidés)

| Style | Police | Palette par défaut |
|---|---|---|
| Affiche | Archivo extra-condensé (axe de chasse à 62 %), devise verticale | Vermillon |
| Signalétique | Bebas Neue, filet épais | Signal |
| Large | Unbounded 800/300, tout en bas de casse | Sauge |
| Didone | Bodoni Moda (axe optique) | Papier |
| Grotesque | Inter Tight | Craie |
| Machine | IBM Plex Mono, compte « J−127 » | Acier |
| Éditorial | EB Garamond, elzéviriens | Vélin |

Les couleurs sont indépendantes du style : quatorze palettes (clair et sombre) dans `PaletteLibrary`, ou des couleurs libres. Toute palette fournie garde un contraste d'au moins 4,5:1.

## État du projet

**Vagues 1, 2 et 3 écrites, pas encore compilées dans Xcode.** La session cloud n'a ni Mac ni Xcode : seul le cœur `HoraCore` a été compilé et testé (30 tests, sous Linux) ; le reste a passé une vérification de syntaxe.

Fait :
- [x] Conception : brief, faisabilité, maquettes, architecture, arbitrages (voir le journal)
- [x] Dépôt GitHub privé `Terra-IncognitaAPPS/hora`
- [x] `Packages/HoraCore` : calcul du temps (blocs de 24 h), formats, contenu des faces, instantanés ; tests
- [x] `Shared` : polices et styles, faces des quatre styles (petit, moyen, grand, très grand, verrouillé, plein écran), entités App Intents
- [x] `Widgets` : écran d'accueil, écran verrouillé, StandBy, Mac ; secondes en direct ; configuration par appui long
- [x] `App` : liste (planche d'épreuves), atelier, pendule (iPhone, fenêtre flottante sur Mac), affiche, « Ce qui est arrivé », réglages et devises, calendrier, Siri
- [x] `project.yml` (XcodeGen), droits, README

Prochaine étape (sur le Mac) : `xcodegen generate`, première compilation et corrections, puis la liste « À vérifier sur appareil » du README.

## Conventions

- Documentation et messages de commit en français. Code et identifiants en anglais.
- Toute décision va dans `docs/journal.md` ; cette section « État du projet » reste à jour.
- Garder ce fichier sous 200 lignes.
- Les maquettes doivent utiliser les polices embarquées (`design/maquettes/fonts/`), pas Google Fonts, qui retire des fonctions OpenType.
