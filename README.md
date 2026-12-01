# Hora

> Every second counts.

Comptes à rebours typographiques pour iPhone et Mac, pensés d'abord pour leurs widgets.
Vision et périmètre : [docs/brief.md](docs/brief.md). État et règles : [CLAUDE.md](CLAUDE.md).

## Ouvrir le projet

Le projet Xcode est décrit dans `project.yml` et généré par [XcodeGen](https://github.com/yonaskolb/XcodeGen). Le `.xcodeproj` n'est pas versionné.

```bash
brew install xcodegen
```

```bash
xcodegen generate
```

```bash
open Hora.xcodeproj
```

Ensuite, dans Xcode :

1. **Signature** : renseigner l'équipe dans *Signing & Capabilities*, pour les cibles `Hora` et `HoraWidgets`. Tu peux aussi mettre `DEVELOPMENT_TEAM` dans `project.yml` et régénérer.
2. Avec la signature automatique, Xcode crée les identifiants : app `io.terra-incognita.hora`, widgets `io.terra-incognita.hora.widgets`, groupe d'app `group.io.terra-incognita.hora`, conteneur iCloud `iCloud.io.terra-incognita.hora`.
3. Lancer le schéma `Hora` sur un iPhone (iOS 26) ou sur « My Mac » (macOS 26).

## Organisation

| Dossier | Contenu | Cibles |
|---|---|---|
| `Packages/HoraCore` | Logique pure, Foundation seulement : calcul du temps en blocs de 24 h, formats, contenu des faces, instantanés JSON. Testée. | app, widgets |
| `Shared` | Typographie (polices, styles, couleurs), faces SwiftUI, entités App Intents, configuration des widgets | app, widgets |
| `App` | L'app : liste, atelier, pendule, affiche, « Ce qui est arrivé », réglages, calendrier, Siri ; SwiftData + CloudKit | app |
| `Widgets` | L'extension WidgetKit (écran d'accueil, écran verrouillé, StandBy, Mac) | widgets |
| `Resources/Fonts` | Polices embarquées, sous licence SIL OFL, avec leurs licences | app, widgets |
| `design/maquettes` | Planche d'épreuves HTML des quatre styles | — |

## Tests

Le cœur se teste sans Xcode, y compris sous Linux :

```bash
swift test --package-path Packages/HoraCore
```

## À vérifier sur appareil

Le code de l'app et des widgets a été écrit sans compilateur Apple disponible : la première compilation dans Xcode servira de relecture. Voir aussi [docs/faisabilite-widgets.md](docs/faisabilite-widgets.md).

1. Compilation des deux cibles, iOS et macOS.
2. Police embarquée, chiffres tabulaires et elzéviriens dans le texte minuterie du widget.
3. Passage d'un jour au suivant dans le widget, sans saut.
4. Synchronisation iCloud entre l'iPhone et le Mac, et mise à jour des widgets.
5. Pendule : écran qui reste allumé (iPhone) ; fenêtre flottante (Mac).
6. Siri : « Combien de jours avant Amsterdam dans Hora ».
