# Icône d'Hora : Deux-points

Le « : » du minuteur, crème sur vermillon. Le signe est le deux-points d'Archivo (graisse 900, chasse 62 %), tiré du fichier de police en contour vectoriel, à 60 % de la hauteur, centré.

| Apparence | Fond | Signe |
|---|---|---|
| Claire | `#C4361A` vermillon | `#F6EEE3` crème |
| Sombre | `#15110F` | `#E9502E` vermillon clair |
| Teintée | noir | blanc (le système applique la teinte) |

## Fichiers

- `hora-clair.svg`, `hora-sombre.svg`, `hora-teinte.svg` : les trois apparences, 1024 × 1024.
- `calque-fond-clair.svg` et `calque-deux-points.svg` : les deux calques séparés, pour Icon Composer.
- Les images utilisées par l'app sont dans `Resources/Assets.xcassets/AppIcon.appiconset` (iPhone : 1024 clair, sombre, teinté ; Mac : 16 à 1024).

## Passer à Icon Composer (facultatif)

iOS 26 et macOS 26 acceptent l'icône du catalogue d'images telle quelle. Pour profiter des effets de verre en couches :

1. Ouvrir Icon Composer (Xcode > Open Developer Tool > Icon Composer).
2. Fond : couleur `#C4361A` (version sombre : `#15110F`).
3. Calque : glisser `calque-deux-points.svg`.
4. Enregistrer `Hora.icon` dans `Resources/`, l'ajouter aux sources de l'app dans `project.yml` et régler `ASSETCATALOG_COMPILER_APPICON_NAME: Hora`.
