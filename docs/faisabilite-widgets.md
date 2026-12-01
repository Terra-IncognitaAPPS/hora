# Faire battre les secondes dans un widget : ce qui est faisable

Vérifié le 1er décembre 2026 dans la documentation Apple (référence SwiftUI et WidgetKit, notes techniques, forums développeurs, sessions WWDC). « À vérifier sur appareil » signale ce que la documentation ne tranche pas.

## En bref

| Question | Réponse |
|---|---|
| Des secondes qui défilent sans recharger le widget ? | **Oui.** Avec le texte minuterie du système (`Text(timerInterval:…)`, iOS 16 et macOS 13). |
| Des jours qui défilent en direct ? | **Oui**, mais par une entrée de chronologie à chaque changement de jour. Le texte minuterie ne connaît pas les jours : au-delà de 24 h, il cumule les heures (`3052:12:57`). |
| Le format `04 : 12 : 57` du brief ? | **Non**, pas pour les secondes en direct. Le système produit `4:12:57` : heure sans zéro initial, deux-points collés, séparateurs non réglables. |
| Police embarquée, chiffres tabulaires ? | **Probablement oui.** Le texte minuterie est un `Text` : `.font`, `.monospacedDigit()`, `.tracking` et la couleur s'y appliquent normalement. Aucune doc ne l'exclut, mais aucune ne le garantit : premier test sur appareil. |
| Alignement ? | **Oui, avec une contrainte.** Dans un widget, ce texte s'étire sur toute la largeur disponible. Il faut lui donner un cadre fixe (`frame(width:)`) et un `multilineTextAlignment`. |
| Écran verrouillé toujours allumé ? | Le système **masque les secondes** quand la luminosité est réduite. Hora doit alors afficher les jours seuls (`isLuminanceReduced`). |

## Les outils disponibles

### 1. `Text(timerInterval:pauseTime:countsDown:showsHours:)`, l'outil principal

- Disponible depuis iOS 16, macOS 13 et watchOS 9.
- Signature : `init(timerInterval: ClosedRange<Date>, pauseTime: Date? = nil, countsDown: Bool = true, showsHours: Bool = true)`.
- Il compte à rebours (`countsDown: true`) ou vers le haut (`false`), à l'intérieur d'un intervalle. Cela couvre les deux sens d'Hora : **à rebours** et **depuis**.
- Format : `H:MM:SS`. Sous une heure, c'est probablement `MM:SS` (`59:59`), d'après la doc du format équivalent d'iOS 18. **À vérifier sur appareil**, avec `showsHours`.
- Note de la doc : « In a widget, this Text becomes horizontally flexible and expands to fill the available width. »

### 2. `Text(date, style: .timer)`, l'ancêtre (iOS 14)

Même format. Il ne s'arrête pas à zéro : une fois la date passée, il repart vers le haut. Il est moins précis à piloter que le précédent, donc **écarté**.

### 3. `Text(.currentDate, format: …)` avec `SystemFormatStyle` (iOS 18, macOS 15)

- `.timer(countingDownIn:showsHours:maxFieldCount:maxPrecision:)` : c'est l'équivalent moderne du n° 1. Il est un peu plus réglable : le nombre de champs, et la précision (à la minute, par exemple).
- `.stopwatch(startingAt:…)` : **ce format complète les heures avec des zéros** (`04:12:57`), mais il ne fait que compter vers le haut. Il pourrait servir aux compteurs « Depuis ». Cela donnerait toutefois un rendu différent entre « À rebours » et « Depuis ». **Non retenu** pour l'instant, mais à garder en tête.
- `.offset(to:allowedFields:maxFieldCount:)` : **ce format peut afficher les jours en direct** (« 127 jours, 4 heures »). Mais la formulation est imposée par le système et localisée, dans un seul bloc de texte, sans mise en forme par partie. C'est contraire à l'esprit typographique d'Hora. **Écarté**, sauf peut-être pour le widget en ligne de l'écran verrouillé.

## L'approche retenue

Le nombre de jours est du texte ordinaire : la chronologie du widget le recalcule à chaque changement de jour. Le reste de la journée est confié au texte minuterie :

```
entrée à t0 : jours = ⌊(cible − t0) / 86 400⌋
              minuterie sur [t0 … cible − jours × 86 400]  (toujours < 24 h)
à la fin de cette minuterie : l'entrée suivante prend le relais, avec jours − 1
```

- **À rebours** : une entrée à chaque passage de jour, puis une entrée finale à la date cible, pour l'état « C'est maintenant. ».
- **Depuis** : même principe, avec `countsDown: false`. Il n'y a jamais d'état final.
- Ces entrées sont calculées à l'avance, par exemple 30 jours d'entrées avec la politique `.atEnd`. Elles ne consomment pas le budget de rechargement : Apple compte 40 à 70 rechargements par jour, et recommande des entrées espacées d'environ 5 minutes au moins.

**Les précisions sans secondes** : le format libre est possible, à condition de rester raisonnable.

- *Jours seuls* et *semaines et jours* : une entrée par jour. La mise en page est entièrement libre.
- *Jours et heures* : une entrée par heure (24 par jour). La mise en page est libre, avec le format `04 h` ou `04 : 00` au choix.
- Une précision *à la minute* en format libre demanderait une entrée par minute. C'est au-delà de ce qu'Apple recommande, donc **non garanti**. Dans ce cas, on utiliserait le texte minuterie avec `maxPrecision: .seconds(60)`.

## Conséquences pour la mise en page des styles

1. **Le minuteur s'écrit `4:12:57`** dans tous les widgets avec secondes. Les maquettes ont un bouton « WidgetKit / Idéal » pour comparer les deux formats. Le format `04 : 12 : 57` reste possible dans l'app (atelier, pendule, affiche), où Hora dessine chaque seconde lui-même.
   **Décidé** : l'app utilise `04 : 12 : 57`, les widgets avec secondes `4:12:57`.
2. **Les chiffres ne bougent pas à la seconde** : les chiffres tabulaires suffisent. La largeur change seulement aux transitions rares : `10:00:00` → `9:59:59` une fois par jour, et le passage de 100 à 99 jours. Une mise en page centrée ou ferrée à gauche absorbe ces changements.
   Un minuteur ferré à droite demande un cadre de largeur fixe, calculé sur `23:59:59` dans la police du style. C'est le cas du Grotesque.
3. **Les polices doivent réellement posséder `tnum`.** Vérification faite dans les fichiers :

| Police | tnum | onum | smcp | Verdict |
|---|---|---|---|---|
| Bodoni Moda | oui | oui | oui | **Didone** ✓ |
| Playfair Display | **non** | oui | oui | écartée |
| Inter Tight | oui | — | — | **Grotesque** ✓ |
| IBM Plex Mono / JetBrains Mono | chasse fixe | — | — | **Machine** ✓ |
| Fraunces (Google et version d'origine) | **non** | **non** | non | écartée |
| Instrument Serif | **non** | **non** | non | écartée |
| EB Garamond | oui | oui | oui | **Éditorial** ✓ (proposée) |
| Source Serif 4 | oui | oui | oui | alternative Éditorial |

4. **Les chiffres elzéviriens tabulaires** (onum + tnum) exigent une police créée avec ces réglages OpenType, via un descripteur de police Core Text. `monospacedDigit()` seul ne suffit pas. **À vérifier sur appareil** que le texte minuterie respecte ces réglages.

## Contextes d'affichage

- **Écran verrouillé** (rectangulaire, circulaire) : rendu « vibrant » monochrome, imposé par le système. L'accent et le ton y sont ignorés. Les polices embarquées sont *a priori* acceptées : à vérifier.
- **Widget en ligne** : police et couleur du système, imposées (WWDC22). Il ne contient que du texte : « 127 jours, Every Second Counts ».
- **Toujours allumé** : les secondes sont masquées par le système. Hora affiche les jours seuls (`isLuminanceReduced`).
- **StandBy** : seul le petit widget y figure, agrandi. Il faut un fond amovible (`containerBackgroundRemovable`). La nuit, le système le teinte en rouge, ce qui convient à un design monochrome.
- **Écran d'accueil teinté ou transparent (Liquid Glass, iOS 26)** : rendu « accented ». Le fond est retiré et le texte devient blanc ou teinté. Un design purement typographique y survit bien. Il faut marquer la devise et le nombre avec `widgetAccentable`, à affiner.
- **Mac** : tailles petit, moyen, grand et très grand. Pas d'écran verrouillé. Les widgets du bureau passent en rendu « vibrant » (désaturé).
- iOS / macOS 27 introduit `systemExtraLargePortrait`. Non prévu pour l'instant.

## Ce qui reste à vérifier sur appareil (premier test de la vague 2)

1. Police embarquée et `monospacedDigit()` appliquées au texte minuterie, sur l'écran d'accueil, l'écran verrouillé et le Mac.
2. Chiffres elzéviriens (onum) via descripteur de police dans le texte minuterie.
3. Format exact sous une heure (`59:59` ou `0:59:59`) et comportement de `showsHours: false`.
4. Arrêt propre à `0:00:00` quand l'intervalle se termine, et relais par l'entrée suivante sans « saut ».
5. Largeur du minuteur avec un cadre fixe et l'alignement à droite (Grotesque).
