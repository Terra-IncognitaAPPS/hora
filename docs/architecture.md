# Architecture proposée

Proposition à valider, pas encore codée.

## Principe directeur : une seule fonction de rendu

Une même vue SwiftUI, `CountdownFace`, dessine un compteur à partir de quatre éléments : un style, une taille, un ton et un instant. Les widgets, l'atelier, la liste, la pendule et l'affiche l'appellent tous. L'aperçu de l'atelier est donc *exactement* le widget, comme une épreuve d'imprimerie. Le rendu diffère seulement par la source du temps :

- **dans un widget** : le texte minuterie du système, avec les jours fournis par la chronologie ;
- **dans l'app** : un `TimelineView(.periodic(by: 1))`. Le format libre (`04 : 12 : 57`) y est possible.

## Cibles Xcode

```
Hora.xcodeproj
├─ Hora                 app multiplateforme SwiftUI (iOS + macOS), destination unique
├─ HoraWidgets          extension WidgetKit (iOS + macOS, mêmes sources)
└─ Packages/HoraKit     paquet Swift local, partagé par l'app et l'extension
   ├─ Model/            @Model Countdown, Motto, Preferences ; schéma versionné
   ├─ Time/             calcul des jours et semaines, intervalles de minuterie, entrées de chronologie
   ├─ Typography/       HoraStyle, spécifications de styles, enregistrement des polices
   ├─ Faces/            CountdownFace et ses variantes par taille
   ├─ Intents/          CountdownEntity, requêtes, AppEnums, intentions Siri
   └─ Resources/Fonts/  TTF sous licence OFL + fichiers OFL.txt
```

Les cibles Swift sont minimales. Tout ce qui se teste vit dans `HoraKit`, sous forme de tests unitaires sur le calcul du temps : changement d'heure, fuseaux, passage de la date.

**Versions minimales proposées : iOS 26 et macOS 26.** iOS 27 est sorti, et iOS 26 apporte le rendu « accented » de Liquid Glass. Rien n'impose de remonter plus loin ; à confirmer.

## Modèle de données (SwiftData + CloudKit)

Les contraintes de CloudKit sont les suivantes : toutes les propriétés doivent être optionnelles ou avoir une valeur par défaut, aucun `@Attribute(.unique)` n'est permis, et les relations doivent être optionnelles. Les énumérations sont stockées en `String` brut, pour pouvoir évoluer sans migration.

```swift
@Model final class Countdown {
    var id: UUID = UUID()
    var motto: String = ""                 // devise, vide = pas de devise
    var targetDate: Date = .now            // instant absolu
    var timeZoneID: String = TimeZone.current.identifier  // pour l'édition et l'affichage de la date
    var directionRaw: String = "until"     // until | since
    var precisionRaw: String = "full"      // days | daysHours | full | weeksDays
    var styleRaw: String = "didone"        // didone | grotesque | machine | editorial
    var toneRaw: String = "system"         // light | dark | system
    var accentOn: Bool = false
    var sortIndex: Double = 0
    var createdAt: Date = .now
    var calendarEventID: String?           // si créé depuis le calendrier (lecture seule, pas de lien vivant)
}

@Model final class Motto {                 // bibliothèque de devises, modifiable
    var text: String = ""
    var language: String = "en"
    var sortIndex: Double = 0
    var isBuiltIn: Bool = false
}

@Model final class Preferences {           // une seule instance : style, ton et accent par défaut
    var defaultStyleRaw: String = "didone"
    var defaultToneRaw: String = "system"
}
```

- **« Ce qui est arrivé »** n'est pas une entité à part. C'est une requête : les compteurs `until` dont `targetDate < maintenant`, triés par date. Il n'y a ni double écriture ni état à synchroniser.
- **Les jours** : je propose des blocs de 24 h (86 400 s), cohérents avec le minuteur. L'autre option, ce sont des jours calendaires dans le fuseau du compteur : elle est plus juste au changement d'heure, mais introduit une heure « fantôme » deux fois par an. À trancher ; voir le journal.
- Le singleton `Preferences` est dédoublonné au lancement. CloudKit peut créer deux instances si deux appareils démarrent hors ligne.

## Groupe d'app et stockage

- Groupe d'app `group.<préfixe>.hora`, conteneur iCloud `iCloud.<préfixe>.hora` (les identifiants restent à fixer).
- **L'app** ouvre le magasin dans le conteneur du groupe, avec `ModelConfiguration(groupContainer: .identifier(…), cloudKitDatabase: .private(…))`. C'est elle seule qui synchronise.
- **L'extension** ouvre le *même fichier*, avec `cloudKitDatabase: .none`, en lecture seule. Un ingénieur Apple le recommande sur les forums : le widget ne doit pas synchroniser, c'est le rôle de l'app.
- Quand des données changent, l'app appelle `WidgetCenter.shared.reloadAllTimelines()`. Cela vaut pour une modification locale comme pour un changement distant (`NSPersistentStoreRemoteChange`).

⚠︎ **Limite à connaître** : un compteur créé sur l'iPhone n'atteint le widget du Mac que lorsque l'app Mac a tourné et synchronisé. Sans l'app ouverte, le widget du Mac peut rester en retard. Plusieurs parades sont possibles, à décider en vague 2 :

1. l'accepter et le documenter ;
2. un agent de connexion léger qui garde la synchronisation active ;
3. un instantané JSON dans le conteneur du groupe, ce qui ne règle pas le problème de fond.

## Extension de widgets

```swift
@main struct HoraWidgetBundle: WidgetBundle {
    var body: some Widget {
        CountdownWidget()       // écran d'accueil iOS et Mac + StandBy (systemSmall/Medium/Large, +ExtraLarge sur Mac)
        CountdownAccessory()    // écran verrouillé : rectangulaire, circulaire, en ligne (iOS uniquement)
    }
}
```

- **Fournisseur** : `AppIntentTimelineProvider`. Il calcule les entrées avec `HoraKit.Time` : une par jour (ou par heure pour *jours et heures*), sur environ 30 jours, plus une entrée finale à la date cible. La politique est `.atEnd`.
- **Entrée** : `CountdownEntry`, qui contient l'instantané du compteur (une structure valeur, pas le `@Model`), les jours entiers, l'intervalle du minuteur, l'état (`running`, `arrived`) et la configuration choisie.
- **Vue** : `CountdownFace(snapshot, family, mode: .widget(interval))`. Elle lit `widgetFamily`, `widgetRenderingMode` et `isLuminanceReduced` dans l'environnement.
- **Fond** : `containerBackground(for: .widget)`, amovible, pour StandBy et les écrans teintés.
- **Polices** : enregistrées par `CTFontManagerRegisterFontURLs` depuis le paquet, une fois par processus, dans l'app comme dans l'extension. Les chiffres elzéviriens et les petites capitales passent par un descripteur Core Text (`kNumberCaseType`, `kNumberSpacingType`, `kLowerCaseType`).

## Configuration par App Intents

```swift
struct CountdownEntity: AppEntity { id, motto, targetDate … }    // lu depuis le magasin partagé
struct CountdownQuery: EntityStringQuery { entities(for:), suggestedEntities(), defaultResult(), entities(matching:) }

enum StyleChoice: String, AppEnum { case countdown /* style du compteur */, didone, grotesque, machine, editorial }
enum ToneChoice:  String, AppEnum { case countdown, light, dark, system }

struct ConfigureCountdownIntent: WidgetConfigurationIntent {
    @Parameter(title: "Compteur") var countdown: CountdownEntity?
    @Parameter(title: "Style", default: .countdown) var style: StyleChoice
    @Parameter(title: "Ton", default: .countdown) var tone: ToneChoice
}
```

- Par défaut, le widget **hérite** du style et du ton du compteur. L'appui long permet de les surcharger pour ce widget seulement.
- Plusieurs widgets peuvent afficher des compteurs différents : chaque widget garde sa propre configuration.

**Siri et Raccourcis** (vague 3) :

- `HowLongUntilIntent(countdown:)` renvoie un dialogue, par exemple « 127 jours avant Amsterdam ».
- `AppShortcutsProvider` porte des phrases françaises et anglaises (« Combien de jours avant ${countdown} dans Hora »).
- Ces intentions réutilisent `CountdownEntity` et sa requête textuelle.

## Écrans de l'app

| Écran | iOS | macOS |
|---|---|---|
| Liste (planche d'épreuves) | `NavigationStack`, grille de `CountdownFace` en taille moyenne | `NavigationSplitView` |
| Atelier | formulaire + aperçus en direct (petit, moyen, grand, verrouillé) | inspecteur à droite |
| Pendule (vague 3) | plein écran, `isIdleTimerDisabled` | fenêtre plein écran, ou flottante (`.windowLevel(.floating)`) |
| Affiche (vague 3) | `ImageRenderer` → `ShareLink` / Photos | même chose, plus l'enregistrement en fichier |
| Ce qui est arrivé (vague 3) | liste typographique | même chose |
| Réglages | style et ton par défaut, devises | fenêtre `Settings` |

## Ordre de travail proposé pour la vague 1 (après validation)

1. Projet Xcode, paquet `HoraKit`, groupe d'app et capacités iCloud.
2. `HoraKit.Time`, avec ses tests : c'est la partie qui doit être juste.
3. `HoraKit.Typography` : les quatre styles d'après les maquettes validées, et l'enregistrement des polices.
4. Le modèle SwiftData et sa synchronisation, vérifiée sur deux appareils.
5. La liste et l'atelier avec aperçu en direct.
6. *(Anticipé depuis la vague 2)* un widget de test minimal, pour lever les inconnues de [faisabilite-widgets.md](faisabilite-widgets.md) avant de figer les styles.
