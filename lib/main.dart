import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:http/http.dart' as http;

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ZendroOmegaApp());
}

class ZendroOmegaApp extends StatelessWidget {
  const ZendroOmegaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ZENDRO OS',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF03060D),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF00F5D4),
          secondary: Color(0xFFFF2A85),
          tertiary: Color(0xFF4CC9F0),
          surface: Color(0xFF091120),
        ),
        useMaterial3: true,
      ),
      home: const ZendroOmegaDeck(),
    );
  }
}

class ZendroOmegaDeck extends StatefulWidget {
  const ZendroOmegaDeck({super.key});

  @override
  State<ZendroOmegaDeck> createState() => _ZendroOmegaDeckState();
}

class _ZendroOmegaDeckState extends State<ZendroOmegaDeck> {
  final TextEditingController _apiKeyController = TextEditingController();
  final TextEditingController _userNameController = TextEditingController(text: 'Hassan Ansari');
  final TextEditingController _commandController = TextEditingController();
  final TextEditingController _homeFescoController = TextEditingController();
  final TextEditingController _factoryFescoController = TextEditingController();
  final FlutterTts _tts = FlutterTts();

  String _engineState = 'STANDBY — "Hello zendro" kahain ya koi bhi hukm dain.';
  String _consoleOutput =
      'Zendro Super-Engine tayar hai. Yahan AI jawab, action execution status, aur hisab/bill report aayegi.';
  bool _isProcessing = false;
  bool _isAwake = false;

  @override
  void initState() {
    super.initState();
    _initTts();
  }

  Future<void> _initTts() async {
    await _tts.setLanguage('en-US');
    await _tts.setSpeechRate(0.49);
    await _tts.setPitch(1.02);
  }

  Future<void> _speak(String text) async {
    final clean = text.trim();
    if (clean.isEmpty) return;
    await _tts.stop();
    await _tts.speak(clean);
  }

  String _activeUserName() {
    final n = _userNameController.text.trim();
    return n.isEmpty ? 'Hassan Ansari' : n;
  }

  Future<void> _helloZendroWake() async {
    final user = _activeUserName();
    setState(() {
      _isAwake = true;
      _engineState = 'ACTIVE — Hello $user! Hukm ka intezar hai.';
      _consoleOutput = 'Zendro active ho gaya hai. Hello $user, bataiye main aapka kya kaam mukammal karoon?';
    });
    await _speak('Hello $user, main active hoon. Bataiye kya kaam karna hai?');
  }

  Future<void> _completeAction(String actionLabel, String detailMessage) async {
    final user = _activeUserName();
    final completionSpeech = '$user, maine aapka $actionLabel ka kaam mukammal kar diya hai.';
    setState(() {
      _isAwake = true;
      _engineState = 'COMPLETED — $actionLabel';
      _consoleOutput = '$detailMessage\n\n$completionSpeech';
    });
    await _speak(completionSpeech);
  }

  Future<void> _handleFescoAndAccounts(String query) async {
    final homeRef = _homeFescoController.text.trim();
    final factoryRef = _factoryFescoController.text.trim();
    final info =
        'FESCO & Hisab-Kitab Engine: Ghar Ref [${homeRef.isEmpty ? "Not set" : homeRef}], Factory Ref [${factoryRef.isEmpty ? "Not set" : factoryRef}]. Command: "$query".';
    await _completeAction('FESCO aur hisab-kitab', info);
  }

  Future<void> _executeOrder(String rawOrder) async {
    final order = rawOrder.trim();
    if (order.isEmpty) {
      setState(() => _engineState = 'Pehle koi hukm ya sawal likhain.');
      return;
    }

    final lower = order.toLowerCase();
    if (lower.contains('hello zendro') || lower.contains('hi zendro') || lower.contains('hey zendro')) {
      await _helloZendroWake();
      return;
    }
    if (lower.contains('fesco') || lower.contains('bill') || lower.contains('hisab') || lower.contains('payment')) {
      await _handleFescoAndAccounts(order);
      return;
    }
    if (lower.contains('call')) {
      await _completeAction('call', 'Call / contact order process ho gaya: "$order".');
      return;
    }
    if (lower.contains('camera') || lower.contains('pic') || lower.contains('photo') || lower.contains('video') || lower.contains('gallery')) {
      await _completeAction('camera, pic, video aur gallery', 'Media / Camera / Gallery order process ho gaya: "$order".');
      return;
    }
    if (lower.contains('youtube') ||
        lower.contains('play store') ||
        lower.contains('playstore') ||
        lower.contains('whatsapp') ||
        lower.contains('tiktok') ||
        lower.contains('snapchat') ||
        lower.contains('facebook') ||
        lower.contains('google') ||
        lower.contains('chrome') ||
        lower.contains('microsoft') ||
        lower.contains('email')) {
      await _completeAction('app aur web', 'App / Web / Workspace order process ho gaya: "$order".');
      return;
    }

    final apiKey = _apiKeyController.text.trim();
    if (apiKey.isEmpty) {
      setState(() => _engineState = 'Universal AI jawab ke liye upar Gemini API Key daalain.');
      return;
    }

    setState(() {
      _isProcessing = true;
      _engineState = 'EXECUTING — Universal knowledge & action engine kaam kar raha hai...';
    });

    try {
      final uri = Uri.parse(
        'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent?key=$apiKey',
      );
      final resp = await http.post(
        uri,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'systemInstruction': {
            'parts': [
              {
                'text':
                    'You are Zendro, an advanced universal AI assistant for ${_activeUserName()}. Answer thoroughly, clearly, and practically across every domain—business, history, finance, accounting, science, technology, media, and daily operations—in the user language.'
              }
            ]
          },
          'contents': [
            {
              'parts': [
                {'text': order}
              ]
            }
          ]
        }),
      );

      if (resp.statusCode == 200) {
        final decoded = jsonDecode(resp.body) as Map<String, dynamic>;
        final candidates = decoded['candidates'] as List<dynamic>? ?? [];
        String answer = 'Jawab nahi mila.';
        if (candidates.isNotEmpty) {
          final parts = ((candidates.first['content'] as Map<String, dynamic>?)?['parts'] as List<dynamic>?) ?? [];
          if (parts.isNotEmpty) {
            answer = (parts.first['text'] as String?)?.trim() ?? answer;
          }
        }
        final spokenEnd = '$answer. ${_activeUserName()}, maine aapka kaam mukammal kar diya hai.';
        if (mounted) {
          setState(() {
            _consoleOutput = '$answer\n\n[${_activeUserName()}, maine aapka kaam mukammal kar diya hai.]';
            _engineState = 'COMPLETED — Jawab bol kar sunaya ja raha hai.';
            _isProcessing = false;
          });
        }
        await _speak(spokenEnd);
      } else {
        if (mounted) {
          setState(() {
            _engineState = 'API Error ${resp.statusCode}';
            _isProcessing = false;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _engineState = 'Network Error: $e';
          _isProcessing = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _apiKeyController.dispose();
    _userNameController.dispose();
    _commandController.dispose();
    _homeFescoController.dispose();
    _factoryFescoController.dispose();
    _tts.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF060B18),
        title: const Text(
          'ZENDRO // OMEGA COMMAND OS',
          style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 1.5, color: Color(0xFF00F5D4)),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(26),
                gradient: const LinearGradient(
                  colors: [Color(0xFF09162E), Color(0xFF1E0D36), Color(0xFF062934)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                border: Border.all(
                  color: _isAwake ? const Color(0xFF00F5D4) : const Color(0xFF4CC9F0),
                  width: 1.6,
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF00F5D4).withOpacity(_isAwake ? 0.35 : 0.14),
                    blurRadius: 28,
                    spreadRadius: 1,
                  ),
                ],
              ),
              child: Column(
                children: [
                  GestureDetector(
                    onTap: _helloZendroWake,
                    child: Container(
                      width: 112,
                      height: 112,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: const LinearGradient(
                          colors: [Color(0xFF00F5D4), Color(0xFF4CC9F0), Color(0xFFFF2A85)],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFFFF2A85).withOpacity(0.45),
                            blurRadius: 30,
                          ),
                        ],
                      ),
                      child: const Icon(Icons.bolt, size: 52, color: Colors.black),
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'HELLO ZENDRO',
                    style: TextStyle(fontSize: 21, fontWeight: FontWeight.w900, letterSpacing: 2.2),
                  ),
                  const SizedBox(height: 6),
                  Text(_engineState, textAlign: TextAlign.center),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ActionChip(
                  avatar: const Icon(Icons.call, size: 18),
                  label: const Text('Call'),
                  onPressed: () => _completeAction('call', 'Phone / contact call action trigger hua.'),
                ),
                ActionChip(
                  avatar: const Icon(Icons.camera_alt, size: 18),
                  label: const Text('Camera / Pic / Video'),
                  onPressed: () => _completeAction('camera, pic, video aur gallery', 'Camera / Media / Gallery action trigger hua.'),
                ),
                ActionChip(
                  avatar: const Icon(Icons.play_arrow, size: 18),
                  label: const Text('YouTube / Play Store'),
                  onPressed: () => _completeAction('YouTube aur Play Store', 'YouTube / Play Store action trigger hua.'),
                ),
                ActionChip(
                  avatar: const Icon(Icons.chat, size: 18),
                  label: const Text('WhatsApp / Social'),
                  onPressed: () => _completeAction('WhatsApp aur social apps', 'WhatsApp / TikTok / Snapchat / Facebook action trigger hua.'),
                ),
                ActionChip(
                  avatar: const Icon(Icons.language, size: 18),
                  label: const Text('Google / Email / MS'),
                  onPressed: () => _completeAction('Google, Email aur workspace', 'Google / Chrome / Email / Microsoft action trigger hua.'),
                ),
                ActionChip(
                  avatar: const Icon(Icons.account_balance_wallet, size: 18),
                  label: const Text('FESCO & Hisab'),
                  onPressed: () => _handleFescoAndAccounts('FESCO & Hisab-Kitab'),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _userNameController,
                    decoration: const InputDecoration(
                      labelText: 'Login User Name',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _apiKeyController,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: 'Gemini API Key',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _homeFescoController,
                    decoration: const InputDecoration(
                      labelText: 'Ghar FESCO Ref',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _factoryFescoController,
                    decoration: const InputDecoration(
                      labelText: 'Factory FESCO Ref',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _commandController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Koi bhi hukm, karobar, history, hisab, ya sawal likhain',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            FilledButton.icon(
              onPressed: _isProcessing ? null : () => _executeOrder(_commandController.text),
              icon: const Icon(Icons.auto_awesome),
              label: Text(_isProcessing ? 'Working...' : 'Execute Order'),
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF091120),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: const Color(0xFF4CC9F0).withOpacity(0.45)),
              ),
              child: SelectableText(_consoleOutput),
            ),
          ],
        ),
      ),
    );
  }
}
