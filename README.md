# Oz Loup-Garou

Le meneur de jeu du Loup-Garou : distribution des rôles, appels de nuit à voix haute,
chronos, ambiances sonores et narration avec les prénoms des joueurs.

- Site : https://ozvitrine.github.io/Oz_Loup_Garou/
- Jouer dans le navigateur : https://ozvitrine.github.io/Oz_Loup_Garou/jeu/
- Toutes les applications Oz-Vitrine : https://ozvitrine.github.io/

## Contenu du dépôt

| Dossier / fichier | Rôle |
|---|---|
| `index.html`, `guide.html`, `changelog.html`, `privacy.html`, `terms.html` | Site GitHub Pages |
| `jeu/index.html` | Le jeu complet, jouable dans le navigateur |
| `captures/` | Captures d'écran |
| `app/` | Code source de l'application Android (Flutter) |

## Application Android

```
cd app
flutter pub get
dart run flutter_launcher_icons
dart run flutter_native_splash:create
flutter run
```

Toute la logique du jeu est dans `app/assets/www/index.html` ; `jeu/index.html` en est la version navigateur.

© 2026 Oz-Vitrine — Christophe VIDAL. Application indépendante, non affiliée au jeu
« Les Loups-Garous de Thiercelieux ».
