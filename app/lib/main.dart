import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';

const _nuit = Color(0xFF0C1426);

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: _nuit,
    statusBarIconBrightness: Brightness.light,
    systemNavigationBarColor: _nuit,
    systemNavigationBarIconBrightness: Brightness.light,
  ));
  runApp(const OzLoupGarouApp());
}

class OzLoupGarouApp extends StatelessWidget {
  const OzLoupGarouApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Oz Loup-Garou',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: _nuit,
        colorScheme: const ColorScheme.dark(primary: Color(0xFFFF7A3D), surface: Color(0xFF15213B)),
      ),
      home: const MeneurPage(),
    );
  }
}

class MeneurPage extends StatefulWidget {
  const MeneurPage({super.key});

  @override
  State<MeneurPage> createState() => _MeneurPageState();
}

class _MeneurPageState extends State<MeneurPage> {
  late final WebViewController _web;
  final FlutterTts _tts = FlutterTts();

  @override
  void initState() {
    super.initState();
    WakelockPlus.enable(); // l'écran reste allumé pendant la partie
    _initTts();

    _web = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(_nuit)
      ..addJavaScriptChannel('OzTTS', onMessageReceived: (m) => _onVoice(m.message))
      ..setNavigationDelegate(NavigationDelegate(
        onNavigationRequest: (req) {
          final uri = Uri.parse(req.url);
          if (uri.scheme == 'http' || uri.scheme == 'https') {
            launchUrl(uri, mode: LaunchMode.externalApplication);
            return NavigationDecision.prevent;
          }
          return NavigationDecision.navigate;
        },
      ))
      ..loadFlutterAsset('assets/www/index.html');

    final platform = _web.platform;
    if (platform is AndroidWebViewController) {
      // La cloche (Web Audio) doit pouvoir sonner sans toucher l'écran.
      platform.setMediaPlaybackRequiresUserGesture(false);
    }
  }

  Future<void> _initTts() async {
    await _tts.setLanguage('fr-FR');
    await _tts.setPitch(0.85);
    await _tts.awaitSpeakCompletion(false);
  }

  /// Messages envoyés par la page : {cmd: 'speak'|'stop'|'voices', text, rate, pitch, voice}
  Future<void> _onVoice(String raw) async {
    final msg = jsonDecode(raw) as Map<String, dynamic>;
    switch (msg['cmd']) {
      case 'voices':
        // Liste des voix installées sur le téléphone, renvoyée à la page.
        final voices = (await _tts.getVoices as List? ?? [])
            .whereType<Map>()
            .map((v) => {'name': '${v['name']}', 'locale': '${v['locale']}'})
            .toList();
        await _web.runJavaScript('window.ozSetVoices && window.ozSetVoices(${jsonEncode(voices)})');
      case 'speak':
        await _tts.stop();
        final voice = msg['voice'];
        if (voice is Map) {
          await _tts.setVoice({'name': '${voice['name']}', 'locale': '${voice['locale']}'});
        } else {
          await _tts.setLanguage('fr-FR');
        }
        await _tts.setPitch(((msg['pitch'] as num?)?.toDouble() ?? 0.85).clamp(0.5, 2.0));
        // Le web utilise 1.0 = normal ; flutter_tts sur Android utilise 0.5 = normal.
        final rate = ((msg['rate'] as num?)?.toDouble() ?? 0.9) * 0.5;
        await _tts.setSpeechRate(rate.clamp(0.2, 1.0));
        await _tts.speak(msg['text'] as String? ?? '');
      case 'stop':
        await _tts.stop();
    }
  }

  Future<void> _onBack() async {
    final res = await _web.runJavaScriptReturningResult('window.ozBack ? window.ozBack() : "exit"');
    final where = res.toString().replaceAll('"', '');
    if (where == 'handled' || !mounted) return;
    final quitter = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Quitter Oz Loup-Garou ?'),
        content: Text(where == 'game'
            ? 'La partie est en pause. Si vous quittez, elle sera perdue.'
            : 'Voulez-vous fermer l\'application ?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Rester')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Quitter')),
        ],
      ),
    );
    if (quitter == true) {
      await _tts.stop();
      SystemNavigator.pop();
    }
  }

  @override
  void dispose() {
    _tts.stop();
    WakelockPlus.disable();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _onBack();
      },
      child: Scaffold(
        body: SafeArea(child: WebViewWidget(controller: _web)),
      ),
    );
  }
}
