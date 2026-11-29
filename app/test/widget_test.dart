// Test minimal d'Oz Loup-Garou.
// L'écran principal repose sur une WebView et la synthèse vocale du téléphone,
// qui n'existent pas dans les tests automatiques : on vérifie seulement que
// le fichier du jeu est bien déclaré dans les ressources de l'appli.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('le jeu est présent dans assets/www/index.html', () {
    final page = File('assets/www/index.html');
    expect(page.existsSync(), isTrue);
    expect(page.readAsStringSync(), contains('Loup-Garou'));
  });
}
