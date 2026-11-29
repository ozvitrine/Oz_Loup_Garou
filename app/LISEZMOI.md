# Oz Loup-Garou — appli Android (Flutter)

Le meneur de jeu du Loup-Garou : préparation (joueurs, rôles, extensions), appels de nuit
à voix haute, chronos de jour, vote, égalités et fin de partie.

## Installation sur le PC (Windows)

1. Créer le squelette Flutter :

   ```
   cd D:\Dev
   flutter create --org fr.oz_vitrine --project-name oz_loupgarou --platforms android oz_loupgarou
   ```

2. Copier par-dessus le contenu de ce dossier (remplacer les fichiers existants) :
   - `pubspec.yaml`
   - `lib\main.dart`
   - `assets\www\index.html`
   - `android\app\src\main\AndroidManifest.xml`

3. (Facultatif, pour suivre la même règle que Oz Carte2Visite) dans
   `android\app\build.gradle.kts`, mettre :
   `applicationId = "fr.oz_vitrine.ozloupgarou"`

4. Puis :

   ```
   cd D:\Dev\oz_loupgarou
   flutter pub get
   flutter analyze
   flutter run                 (téléphone branché)
   flutter build appbundle     (pour Google Play)
   ```

## Ce que fait la partie Android

- Affiche le jeu (assets/www/index.html) dans une WebView, sans réseau.
- Voix française du téléphone (flutter_tts) à la place de la voix du navigateur.
- Écran toujours allumé pendant l'utilisation (wakelock_plus).
- Bouton Retour : revient à l'étape précédente de la préparation ; pendant une partie,
  met en pause et demande confirmation avant de quitter.
- Le lien Oz-Vitrine s'ouvre dans le navigateur.

## Mettre à jour le jeu

Toute la logique du jeu est dans `assets/www/index.html`. Pour une évolution, on modifie
ce fichier puis on relance `flutter run`.

## Icône et image au lancement

Les icônes Android sont déjà dans `android/app/src/main/res/mipmap-*`. Pour générer aussi
l'icône adaptative (téléphones à icônes rondes) et l'image au lancement :

```
flutter pub get
dart run flutter_launcher_icons
dart run flutter_native_splash:create
flutter run
```

Pour changer d'icône : remplacer `assets/icon/icon.png` (et `icon_foreground.png`), puis relancer
`dart run flutter_launcher_icons`.
