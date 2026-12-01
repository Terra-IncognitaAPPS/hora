# Journal des décisions

Les entrées les plus récentes en haut. Chaque entrée indique la date, la décision ou la proposition, et la raison.
Statut : **décidé**, **proposé** (en attente de validation) ou **abandonné**.

---

## 2026-12-01 : démarrage

- **Décidé** : le projet commence par des documents et des maquettes. Aucun code Swift avant validation des styles et de l'approche (consigne du brief).
- **Décidé** : les maquettes embarquent les fichiers de polices (`design/maquettes/fonts/`). Le service Google Fonts retire certaines fonctions OpenType : les chiffres elzéviriens d'EB Garamond s'affichaient en chiffres alignés.
- **Proposé** : Éditorial passe de Fraunces / Instrument Serif à **EB Garamond**. Fraunces et Instrument Serif n'ont ni `tnum` ni `onum` (vérifié avec fontTools, dans la version Google et dans la version d'origine de Fraunces). Ils enfreindraient la règle des chiffres fixes. L'alternative est Source Serif 4.
- **Proposé** : Didone retient **Bodoni Moda** seule. Playfair Display n'a pas de `tnum`.
- **Proposé** : Machine retient **IBM Plex Mono**, avec le compte écrit « J−127 » (« J+43 » pour un compteur Depuis, et « J » à l'arrivée).
- **Constat** : dans un widget, le minuteur s'écrit `4:12:57`. Le format `04 : 12 : 57` est impossible pour des secondes en direct. Détails dans `docs/faisabilite-widgets.md`.
- **Proposé** : les jours sont fournis par la chronologie, un par jour ; le reste de la journée par `Text(timerInterval:)`. `SystemFormatStyle.offset`, qui affiche les jours en direct, est écarté : sa formulation est imposée par le système.
- **Proposé** : les jours sont comptés en blocs de 24 h, et non en jours calendaires. *À trancher.*
- **Proposé** : le widget lit le magasin SwiftData en lecture seule, sans synchroniser. Seule l'app synchronise avec CloudKit.
- **Proposé** : versions minimales iOS 26 et macOS 26.
- **Bloqué** : la création du dépôt GitHub privé est impossible depuis la session cloud (pas de jeton GitHub valide). Le dépôt est initialisé en local ; à créer côté utilisateur.
