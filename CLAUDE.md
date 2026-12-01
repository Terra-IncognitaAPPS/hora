# Hora

> Every second counts.

Application de comptes à rebours pour iPhone (prioritaire) et Mac, pensée d'abord pour ses widgets : une devise en haut, un compte à rebours en dessous, rien d'autre. Esthétique purement typographique.

Brief complet : [docs/brief.md](docs/brief.md). Historique des décisions : [docs/journal.md](docs/journal.md) (y consigner chaque décision, datée).

## Documents

- `docs/brief.md` : vision, fonctionnalités, vagues. La référence.
- `docs/faisabilite-widgets.md` : ce que WidgetKit permet pour les secondes en direct.
- `docs/architecture.md` : cibles, modèle de données, groupe d'app, widgets, App Intents.
- `design/maquettes/index.html` : planche d'épreuves des quatre styles, avec les polices embarquées.

## Stack

- SwiftUI, code partagé entre iOS et macOS ; WidgetKit ; App Intents pour la configuration des widgets et pour Siri.
- SwiftData avec synchronisation CloudKit (base privée). Groupe d'app partagé entre l'app et l'extension.
- Polices embarquées, toutes sous licence SIL OFL. Aucun service tiers, aucune donnée hors iCloud.

## Règles non négociables

1. **Chiffres à chasse fixe** : `tnum` ou `monospacedDigit()`. Les chiffres ne bougent jamais latéralement quand les secondes défilent. Toute police doit réellement avoir `tnum` : le vérifier dans le fichier, pas sur la foi de sa réputation.
2. **La devise est toujours plus petite et plus discrète que le nombre.**
3. **Une seule couleur de texte, un fond uni.** Au plus un accent discret, réglable (désactivé par défaut).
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
- Le widget ne synchronise pas : il lit le magasin du groupe en lecture seule. L'app synchronise et recharge les chronologies.

## Les quatre styles (proposition, en attente de validation)

| Style | Police | Chiffres | Devise |
|---|---|---|---|
| Didone | Bodoni Moda (axe optique) | alignés tabulaires | capitales espacées |
| Grotesque | Inter Tight | tabulaires | capitales espacées |
| Machine | IBM Plex Mono | chasse fixe, compte « J−127 » | capitales mono |
| Éditorial | EB Garamond (à la place de Fraunces) | elzéviriens tabulaires | italique |

## État du projet

**Vague 1, étape 0 : validation.** Aucun code Swift écrit, volontairement.

Fait :
- [x] Dépôt Git local, brief, CLAUDE.md, journal
- [x] Étude de faisabilité des secondes en direct
- [x] Maquettes HTML des quatre styles (petit, moyen, écran verrouillé ; clair et sombre ; état final)
- [x] Proposition d'architecture

En attente de l'utilisateur :
- [ ] Création du dépôt GitHub privé, impossible depuis la session cloud, puis poussée
- [ ] Choix et ajustement des styles
- [x] Arbitrages : `04 : 12 : 57` dans l'app, jours en blocs de 24 h, iOS 26 et macOS 26
- [ ] Validation de l'architecture et des points ouverts (voir ci-dessous)

Points ouverts :
- Choix des polices : EB Garamond pour l'Éditorial, « J−127 » pour Machine
- Identifiants (bundle, groupe d'app, conteneur iCloud)
- Synchronisation du widget Mac quand l'app Mac est fermée

Prochaine étape après validation : projet Xcode, paquet `HoraKit` (temps et typographie, avec tests), puis un widget de test minimal sur appareil pour lever les inconnues listées dans `docs/faisabilite-widgets.md`.

## Conventions

- Documentation et messages de commit en français. Code et identifiants en anglais.
- Toute décision va dans `docs/journal.md` ; cette section « État du projet » reste à jour.
- Garder ce fichier sous 200 lignes.
- Les maquettes doivent utiliser les polices embarquées (`design/maquettes/fonts/`), pas Google Fonts, qui retire des fonctions OpenType.
