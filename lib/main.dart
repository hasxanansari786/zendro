import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:http/http.dart' as http;

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ZendroApp());
}

class ZendroApp extends StatelessWidget {
  const ZendroApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Zendro',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF04070E),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF00F5D4),
          secondary: Color(0xFF7B2CBF),
          surface: Color(0xFF0B1324),
        ),
        useMaterial3: true,
      ),
      home: const ZendroNeuralScreen(),
    );
  }
}

class ZendroNeuralScreen extends StatefulWidget {
  const ZendroNeuralScreen({super.key});

  @override
  State<ZendroNeuralScreen> createState() => _ZendroNeuralScreenState();
}

class _ZendroNeuralScreenState extends State<ZendroNeuralScreen> {
  final TextEditingController _apiKeyController = TextEditingController();
  final TextEditingController _commandController = TextEditingController();
  final TextEditingController _homeRefController = TextEditingController();
  final TextEditingController _factoryRefController = TextEditingController();
  final FlutterTts _tts = FlutterTts();

  String _status = 'ZENDRO CORE ONLINE — Hello Zendro bolain ya command dain.';
  String _responseText =
      'Yahan Zendro ka jawab, action execution status, aur FESCO bill summary nazar aayegi.';
  bool _isLoading = false;
  bool _isAwake = false;

  @override
  void initState() {
    super.initState();
    _initTts();
  }

  Future<void> _initTts() async {
    await _tts.setLanguage('en-US');
    await _tts.setSpeechRate(0.48);
    await _tts.setPitch(1.03);
  }

  Future<void> _speak(String message) async {
    final clean = message.trim();
    if (clean.isEmpty) return;
    await _tts.stop();
    await _tts.speak(clean);
  }

  Future<void> _activateHelloZendro() async {
    setState(() {
      _isAwake = true;
      _status = 'HELLO ZENDRO ACTIVE — Hassan Ansari ke liye tayar.';
    });
    await _speak('Hello Hassan Ansari, Zendro active hai. Bataiye kya kaam karna hai?');
  }

  Future<void> _triggerActionPreview(String title, String speechText) async {
    setState(() {
      _status = 'ACTION READY: $title';
      _responseText = '$title module tayar hai. Agle step mein native OS intent/accessibility ke saath execute hoga.';
    });
    await _speak(speechText);
  }

  Future<void> _checkFescoStatus() async {
    final homeRef = _homeRefController.text.trim();
    final factoryRef = _factoryRefController.text.trim();
    final msg =
        'Hassan, FESCO bill check module tayar hai. Ghar reference ${homeRef.isEmpty ? "pending" : homeRef} aur Factory reference ${factoryRef.isEmpty ? "pending" : factoryRef}. Live portal/API lookup agle step mein jora jayega.';
    setState(() {
      _status = 'FESCO BILL MODULE';
      _responseText = msg;
    });
    await _speak(msg);
  }

  Future<void> _runZendroCommand(String input) async {
    final text = input.trim();
    if (text.isEmpty) {
      setState(() => _status = 'Pehle sawal ya command likhain.');
      return;
    }

    final lower = text.toLowerCase();
    if (lower.contains('hello zendro') || lower.contains('hi zendro')) {
      await _activateHelloZendro();
      return;
    }
    if (lower.contains('fesco') || lower.contains('bill')) {
      await _checkFescoStatus();
      return;
    }
    if (lower.contains('call')) {
      await _triggerActionPreview('Phone Call', 'Hassan, call action trigger kar diya gaya hai.');
      return;
    }
    if (lower.contains('camera') || lower.contains('pic') || lower.contains('photo')) {
      await _triggerActionPreview('Camera & Photo', 'Hassan, camera action trigger kar diya gaya hai.');
      return;
    }
    if (lower.contains('youtube') || lower.contains('play store') || lower.contains('whatsapp') || lower.contains('tiktok')) {
      await _triggerActionPreview('App Action ($text)', 'Hassan, $text ka action trigger kar diya gaya hai.');
      return;
    }

    final apiKey = _apiKeyController.text.trim();
    if (apiKey.isEmpty) {
      setState(() => _status = 'AI jawab ke liye upar Gemini API Key daalain.');
      return;
    }

    setState(() {
      _isLoading = true;
      _status = 'ZENDRO PROCESSING...';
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
                    'You are Zendro, a high-precision AI assistant for Muhammad Hassan. Provide clear, practical, and comprehensive answers across business, history, science, technology, and daily operations in the user language.'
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

      if (resp.statusCode == 200) {
        final data = jsonDecode(resp.body) as Map<String, dynamic>;
        final candidates = data['candidates'] as List<dynamic>? ?? [];
        String answer = 'Jawab nahi mila.';
        if (candidates.isNotEmpty) {
          final parts = ((candidates.first['content'] as Map<String, dynamic>?)?['parts'] as List<dynamic>?) ?? [];
          if (parts.isNotEmpty) {
            answer = (parts.first['text'] as String?)?.trim() ?? answer;
          }
        }
        if (mounted) {
          setState(() {
            _responseText = answer;
            _status = 'COMPLETED — Bol kar sunaya ja raha hai.';
            _isLoading = false;
          });
        }
        await _speak(answer);
      } else {
        if (mounted) {
          setState(() {
            _status = 'API Error ${resp.statusCode}';
            _isLoading = false;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _status = 'Network Error: $e';
          _isLoading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _apiKeyController.dispose();
    _commandController.dispose();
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
          'ZENDRO // QUANTUM OS',
          style: TextStyle(fontWeight: FontWeight.w700, letterSpacing: 1.4),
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
                  colors: [Color(0xFF0B162C), Color(0xFF1A103C), Color(0xFF0A2A38)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                border: Border.all(
                  color: _isAwake ? const Color(0xFF00F5D4) : const Color(0xFF5E60CE),
                  width: 1.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF00F5D4).withOpacity(_isAwake ? 0.28 : 0.10),
                    blurRadius: 24,
                    spreadRadius: 1,
                  ),
                ],
              ),
              child: Column(
                children: [
                  GestureDetector(
                    onTap: _activateHelloZendro,
                    child: Container(
                      width: 104,
                      height: 104,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: const LinearGradient(
                          colors: [Color(0xFF00F5D4), Color(0xFF3A86FF), Color(0xFF9B5DE5)],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF00F5D4).withOpacity(0.5),
                            blurRadius: 28,
                          ),
                        ],
                      ),
                      child: const Icon(Icons.auto_awesome, size: 46, color: Colors.black),
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'HELLO ZENDRO',
                    style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold, letterSpacing: 2),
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
                  onPressed: () => _triggerActionPreview('Call Action', 'Hassan, call action tayar hai.'),
                ),
                ActionChip(
                  avatar: const Icon(Icons.camera_alt, size: 18),
                  label: const Text('Camera / Pic'),
                  onPressed: () => _triggerActionPreview('Camera Action', 'Hassan, camera action tayar hai.'),
                ),
                ActionChip(
                  avatar: const Icon(Icons.play_arrow, size: 18),
                  label: const Text('YouTube'),
                  onPressed: () => _triggerActionPreview('YouTube Action', 'Hassan, YouTube action tayar hai.'),
                ),
                ActionChip(
                  avatar: const Icon(Icons.shop, size: 18),
                  label: const Text('Play Store'),
                  onPressed: () => _triggerActionPreview('Play Store Action', 'Hassan, Play Store action tayar hai.'),
                ),
                ActionChip(
                  avatar: const Icon(Icons.chat, size: 18),
                  label: const Text('WhatsApp'),
                  onPressed: () => _triggerActionPreview('WhatsApp Action', 'Hassan, WhatsApp action tayar hai.'),
                ),
                ActionChip(
                  avatar: const Icon(Icons.bolt, size: 18),
                  label: const Text('FESCO Bill'),
                  onPressed: _checkFescoStatus,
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
              controller: _commandController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Koi bhi sawal, business, history, ya action command likhain',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            FilledButton.icon(
              onPressed: _isLoading ? null : () => _runZendroCommand(_commandController.text),
              icon: const Icon(Icons.bolt),
              label: Text(_isLoading ? 'Executing...' : 'Run Zendro'),
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF0B1324),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.white24),
              ),
              child: SelectableText(_responseText),
            ),
          ],
        ),
      ),
    );
  }
}
