# Journal des décisions

Les entrées les plus récentes en haut. Chaque entrée indique la date, la décision ou la proposition, et la raison.
Statut : **décidé**, **proposé** (en attente de validation) ou **abandonné**.

---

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
