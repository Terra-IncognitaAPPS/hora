# Hora : brief de départ

> Every second counts.

## Vision

Hora est une application iPhone et Mac de comptes à rebours, pensée d'abord pour ses widgets. Une devise en haut, un compte à rebours en dessous, et rien d'autre. L'esthétique est purement typographique : pas d'icônes décoratives, pas de couleurs criardes, pas de barres de progression. La beauté vient du choix des caractères, des chiffres, des espacements et du silence autour.

Exemple type :

```
EVERY SECOND COUNTS

127 jours
04 : 12 : 57
```

L'app sert à créer et régler les compteurs ; les widgets les font vivre sur l'écran d'accueil, l'écran verrouillé et le bureau du Mac.

Nom : Hora.

## Stack technique

- iOS (prioritaire) et macOS, base de code partagée SwiftUI
- WidgetKit pour les widgets, App Intents pour leur configuration
- SwiftData avec synchronisation CloudKit (un compteur créé sur iPhone apparaît sur le Mac)
- Groupe d'app partagé entre l'app et l'extension de widgets
- Polices embarquées, toutes sous licence SIL Open Font License
- Aucun service tiers, aucune donnée hors iCloud

## Le compteur

Chaque compteur porte :

- **Une devise** (texte libre, facultatif) : « Every Second Counts », « Avant la sortie du livre », « Amsterdam »…
- **Une date et une heure cibles** (fuseau horaire géré, par défaut celui de l'appareil)
- **Un sens** :
  - À rebours : le temps qui reste avant la date
  - Depuis : le temps écoulé depuis une date (« depuis le premier mot du roman »)
- **Une précision d'affichage** : jours seuls / jours et heures / complet (jours, heures, minutes, secondes) / semaines et jours
- **Un style typographique** (voir ci-dessous)
- **Un ton** : clair ou sombre, ou suivant le système

Une bibliothèque de devises proposées à la création (en français et en anglais), toutes modifiables : Every Second Counts, Tempus fugit, Memento mori, Carpe diem, Le temps presse, Encore…

## Les styles typographiques

Le cœur du projet. Quatre styles pour commencer, chacun avec sa paire de polices et sa mise en page :

| Style | Esprit | Polices suggérées |
|---|---|---|
| Didone | Élégance classique, contrastes forts, chiffres monumentaux | Bodoni Moda ou Playfair Display, devise en petites capitales espacées |
| Grotesque | Moderne, suisse, rigoureux | Inter Tight ou Inter, devise en capitales espacées |
| Machine | Horloge, terminal, rythme mécanique | IBM Plex Mono ou JetBrains Mono |
| Éditorial | Livre, page de titre, chiffres elzéviriens | Fraunces ou Instrument Serif, devise en italique |

Règles communes, non négociables :

- Chiffres à chasse fixe (`monospacedDigit()` ou caractères tabulaires) : les chiffres ne doivent jamais bouger latéralement quand les secondes défilent
- La devise toujours plus petite et plus discrète que le nombre
- Une seule couleur de texte, un fond uni ; au plus un accent discret, réglable
- Marges généreuses : un widget n'est jamais plein

Avant de coder les widgets, proposer les quatre styles en maquettes HTML (dossier `design/maquettes/`), chacun décliné dans les tailles de widget, pour choix et ajustement.

## Les widgets (le cœur de l'usage)

### Tailles

- Écran d'accueil iPhone : petit, moyen, grand
- Écran verrouillé : rectangulaire (devise et compteur), circulaire (jours restants), en ligne (« 127 jours, Every Second Counts »)
- Mode En veille (StandBy) de l'iPhone en charge : le compteur en grand, comme une pendule
- Bureau et centre de notifications du Mac : petit, moyen, grand

### Configuration

Chaque widget se configure par un appui long (App Intents) : choix du compteur, style typographique, ton. Plusieurs widgets peuvent afficher des compteurs différents.

### Le défi technique : faire battre les secondes

Un widget ne peut pas se redessiner chaque seconde avec une mise en page libre. La solution :

- Les jours (et les heures si la précision s'arrête là) sont calculés par la chronologie du widget, avec des entrées à chaque changement de jour ou d'heure
- La partie heures : minutes : secondes utilise le texte minuterie du système (`Text(timerInterval:countsDown:)` ou équivalent), que iOS fait défiler en direct sans recharger le widget
- Vérifier dans la documentation actuelle d'Apple les options de mise en forme possibles pour ce texte (police, chiffres tabulaires, alignement) et dire ce qui est faisable avant d'arrêter la mise en page des styles

### Quand la date arrive

- Le widget affiche un état final sobre, propre au style (par exemple « C'est maintenant. » ou la date, en petit), puis la date de passage
- Un compteur « Depuis » ne finit jamais

## Ce qui justifie l'application

L'app ne doit pas être un simple écran de réglages. Quatre raisons de l'ouvrir :

1. **L'atelier.** Créer et régler un compteur en voyant le rendu en direct, dans chaque taille de widget et chaque style, comme une épreuve d'imprimerie.
2. **La pendule.** Un mode plein écran pour poser l'iPhone, l'iPad ou le Mac comme une horloge de bureau : un seul compteur, en très grand, les secondes qui défilent, l'écran qui ne s'éteint pas. Sur Mac, une option fenêtre flottante discrète.
3. **L'affiche.** Exporter un compteur en image, au format écran de verrouillage ou au format carré, pour s'en faire un fond d'écran ou le partager.
4. **Les moments passés.** Quand un compte à rebours atteint sa date, il rejoint une liste « Ce qui est arrivé », avec sa devise et sa date. Une mémoire typographique des échéances franchies.

Et deux facilités :

- Créer depuis le calendrier : choisir un événement existant (EventKit, lecture seule) pour en faire un compteur
- Siri et Raccourcis : « Combien de jours avant Amsterdam ? »

## Écrans

- **La liste des compteurs** : chaque compteur affiché dans son propre style, comme une planche d'épreuves
- **L'atelier** : création et réglage, aperçu en direct dans toutes les tailles
- **La pendule** : plein écran
- **Ce qui est arrivé** : les échéances franchies
- **Réglages** : ton par défaut, style par défaut, bibliothèque de devises

## Construction par vagues

### Vague 1 : le compteur et ses styles

- Maquettes HTML des quatre styles, validées avant tout code
- Modèle de données, synchronisation CloudKit, groupe d'app
- Liste des compteurs et atelier avec aperçu en direct

Livrable : je crée mes compteurs et je vois leur rendu.

### Vague 2 : les widgets

- Widgets d'écran d'accueil, configurables
- Les secondes qui défilent en direct
- Widgets d'écran verrouillé et StandBy
- Widgets Mac

### Vague 3 : l'app qui se justifie

- Mode pendule
- Export en affiche
- Ce qui est arrivé
- Création depuis le calendrier, Siri et Raccourcis

## Ce que l'app ne fait pas

- Pas de notifications ni de rappels (Kronos s'en charge)
- Pas de compte à rebours de la vie entière (c'est le rôle de Moira)
- Pas d'animations décoratives, pas de confettis, pas de barres de progression
- Pas de partage ni de comptes multiples

## Première session Claude Code

- Créer le dossier « Hora », configurer immédiatement Git et un dépôt GitHub privé
- Placer ce brief dans `docs/brief.md`
- Instruction de départ :

> Lis docs/brief.md. Crée un CLAUDE.md court (moins de 200 lignes) qui résume la vision, les règles non négociables et renvoie au brief pour le détail ; tu y tiendras l'état du projet, et l'historique des décisions ira dans docs/journal.md.
>
> Ensuite, avant d'écrire la moindre ligne de code Swift :
>
> - Vérifie dans la documentation Apple actuelle ce qu'un widget permet pour un compte à rebours qui défile à la seconde (texte minuterie, mise en forme, chiffres tabulaires), et dis-moi ce qui est faisable.
> - Propose-moi les quatre styles typographiques en maquettes HTML dans design/maquettes/, chacun dans les tailles petit, moyen et écran verrouillé, en clair et en sombre, avec la devise « Every Second Counts ».
> - Propose l'architecture (modèle de données, groupe d'app, extension de widgets, configuration par App Intents).
>
> Ne code pas encore l'app. Je veux valider les styles et l'approche d'abord.
