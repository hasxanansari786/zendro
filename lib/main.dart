import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:http/http.dart' as http;

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ZendroSuiteApp());
}

class ZendroSuiteApp extends StatelessWidget {
  const ZendroSuiteApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Zendro',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF040711),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF00F5D4),
          secondary: Color(0xFF9B5DE5),
          surface: Color(0xFF0C1426),
        ),
        useMaterial3: true,
      ),
      home: const ZendroCommandHub(),
    );
  }
}

class ZendroCommandHub extends StatefulWidget {
  const ZendroCommandHub({super.key});

  @override
  State<ZendroCommandHub> createState() => _ZendroCommandHubState();
}

class _ZendroCommandHubState extends State<ZendroCommandHub> {
  final TextEditingController _apiKeyController = TextEditingController();
  final TextEditingController _promptController = TextEditingController();
  final TextEditingController _homeRefController = TextEditingController();
  final TextEditingController _factoryRefController = TextEditingController();
  final FlutterTts _tts = FlutterTts();

  String _status = 'ZENDRO ONLINE — "Hello zendro" bolain ya koi bhi kaam likhain.';
  String _output =
      'Yahan Zendro ka jawab, action report, aur ghar/factory FESCO bill details aayengi.';
  bool _loading = false;
  bool _activeGlow = false;

  @override
  void initState() {
    super.initState();
    _initVoice();
  }

  Future<void> _initVoice() async {
    await _tts.setLanguage('en-US');
    await _tts.setSpeechRate(0.48);
    await _tts.setPitch(1.04);
  }

  Future<void> _speak(String text) async {
    final clean = text.trim();
    if (clean.isEmpty) return;
    await _tts.stop();
    await _tts.speak(clean);
  }

  Future<void> _helloZendroWake() async {
    setState(() {
      _activeGlow = true;
      _status = 'HELLO ZENDRO ACTIVE — Hassan Ansari ke liye tayar.';
    });
    await _speak('Hello Hassan Ansari, Zendro active hai. Bataiye kya kaam karna hai?');
  }

  Future<void> _triggerAction(String actionName, String spokenReply) async {
    setState(() {
      _activeGlow = true;
      _status = 'ACTION TRIGGERED: $actionName';
      _output =
          '$actionName command receive ho gayi hai. Agle step mein native OS execution aur accessibility automation isay mukammal karegi.';
    });
    await _speak(spokenReply);
  }

  Future<void> _checkFescoBill() async {
    final homeRef = _homeRefController.text.trim();
    final factoryRef = _factoryRefController.text.trim();
    final speech =
        'Hassan, FESCO bill check module aktif hai. Ghar reference ${homeRef.isEmpty ? "darj nahi" : homeRef} aur Factory reference ${factoryRef.isEmpty ? "darj nahi" : factoryRef}.';
    setState(() {
      _activeGlow = true;
      _status = 'FESCO BILL CHECK READY';
      _output = speech;
    });
    await _speak(speech);
  }

  Future<void> _executeCommand(String rawText) async {
    final text = rawText.trim();
    if (text.isEmpty) {
      setState(() => _status = 'Pehle command ya sawal likhain.');
      return;
    }

    final lower = text.toLowerCase();
    if (lower.contains('hello zendro') || lower.contains('hi zendro')) {
      await _helloZendroWake();
      return;
    }
    if (lower.contains('fesco') || lower.contains('bill')) {
      await _checkFescoBill();
      return;
    }
    if (lower.contains('call')) {
      await _triggerAction('Phone Call', 'Hassan, call action shuru kar diya gaya hai.');
      return;
    }
    if (lower.contains('camera') || lower.contains('pic') || lower.contains('photo')) {
      await _triggerAction('Camera & Photo', 'Hassan, camera action shuru kar diya gaya hai.');
      return;
    }
    if (lower.contains('youtube') || lower.contains('play store') || lower.contains('whatsapp') || lower.contains('tiktok')) {
      await _triggerAction('App Action ($text)', 'Hassan, $text action tayar hai.');
      return;
    }

    final apiKey = _apiKeyController.text.trim();
    if (apiKey.isEmpty) {
      setState(() => _status = 'AI jawab ke liye upar Gemini API Key daalain.');
      return;
    }

    setState(() {
      _loading = true;
      _status = 'ZENDRO THINKING & EXECUTING...';
    });

    try {
      final uri = Uri.parse(
        'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent?key=$apiKey',
      );
      final res = await http.post(
        uri,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'systemInstruction': {
            'parts': [
              {
                'text':
                    'You are Zendro, a high-capability AI assistant for Muhammad Hassan. Answer clearly, accurately, and practically across business, history, science, technology, and daily workflows in the user language.'
              }
            ]
          },
          'contents': [
            {
              'parts': [
                {'text': text}
              ]
            }
          ]
        }),
      );

      if (res.statusCode == 200) {
        final decoded = jsonDecode(res.body) as Map<String, dynamic>;
        final candidates = decoded['candidates'] as List<dynamic>? ?? [];
        String answer = 'Jawab nahi mila.';
        if (candidates.isNotEmpty) {
          final parts = ((candidates.first['content'] as Map<String, dynamic>?)?['parts'] as List<dynamic>?) ?? [];
          if (parts.isNotEmpty) {
            answer = (parts.first['text'] as String?)?.trim() ?? answer;
          }
        }
        if (mounted) {
          setState(() {
            _output = answer;
            _status = 'COMPLETED — Jawab bol kar sunaya ja raha hai.';
            _loading = false;
          });
        }
        await _speak(answer);
      } else {
        if (mounted) {
          setState(() {
            _status = 'API Error ${res.statusCode}';
            _loading = false;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _status = 'Network Error: $e';
          _loading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _apiKeyController.dispose();
    _promptController.dispose();
    _homeRefController.dispose();
    _factoryRefController.dispose();
    _tts.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'ZENDRO // NEURAL CORE',
          style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.5),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                gradient: const LinearGradient(
                  colors: [Color(0xFF0A192F), Color(0xFF1E1035), Color(0xFF092B36)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                border: Border.all(
                  color: _activeGlow ? const Color(0xFF00F5D4) : const Color(0xFF7B2CBF),
                  width: 1.6,
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF00F5D4).withOpacity(_activeGlow ? 0.30 : 0.12),
                    blurRadius: 26,
                    spreadRadius: 1,
                  ),
                ],
              ),
              child: Column(
                children: [
                  GestureDetector(
                    onTap: _helloZendroWake,
                    child: Container(
                      width: 108,
                      height: 108,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: const LinearGradient(
                          colors: [Color(0xFF00F5D4), Color(0xFF3A86FF), Color(0xFFFF006E)],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF00F5D4).withOpacity(0.55),
                            blurRadius: 30,
                          ),
                        ],
                      ),
                      child: const Icon(Icons.graphic_eq, size: 48, color: Colors.black),
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'HELLO ZENDRO',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, letterSpacing: 2),
                  ),
                  const SizedBox(height: 6),
                  Text(_status, textAlign: TextAlign.center),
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
                  onPressed: () => _triggerAction('Call', 'Hassan, call action tayar hai.'),
                ),
                ActionChip(
                  avatar: const Icon(Icons.camera_alt, size: 18),
                  label: const Text('Camera / Pic'),
                  onPressed: () => _triggerAction('Camera', 'Hassan, camera action tayar hai.'),
                ),
                ActionChip(
                  avatar: const Icon(Icons.play_circle, size: 18),
                  label: const Text('YouTube'),
                  onPressed: () => _triggerAction('YouTube', 'Hassan, YouTube action tayar hai.'),
                ),
                ActionChip(
                  avatar: const Icon(Icons.shop, size: 18),
                  label: const Text('Play Store'),
                  onPressed: () => _triggerAction('Play Store', 'Hassan, Play Store action tayar hai.'),
                ),
                ActionChip(
                  avatar: const Icon(Icons.chat, size: 18),
                  label: const Text('WhatsApp'),
                  onPressed: () => _triggerAction('WhatsApp', 'Hassan, WhatsApp action tayar hai.'),
                ),
                ActionChip(
                  avatar: const Icon(Icons.bolt, size: 18),
                  label: const Text('FESCO Bill'),
                  onPressed: _checkFescoBill,
                ),
              ],
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _apiKeyController,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Gemini API Key',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _homeRefController,
                    decoration: const InputDecoration(
                      labelText: 'Ghar FESCO Ref',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _factoryRefController,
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
              controller: _promptController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Koi bhi sawal, kaam, ya action command likhain',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            FilledButton.icon(
              onPressed: _loading ? null : () => _executeCommand(_promptController.text),
              icon: const Icon(Icons.bolt),
              label: Text(_loading ? 'Running...' : 'Run Zendro'),
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF0C1426),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.white24),
              ),
              child: SelectableText(_output),
            ),
          ],
        ),
      ),
    );
  }
}
