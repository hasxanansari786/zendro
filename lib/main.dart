import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:http/http.dart' as http;

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ZendroVoiceApp());
}

class ZendroVoiceApp extends StatelessWidget {
  const ZendroVoiceApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Zendro',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(useMaterial3: true),
      home: const ZendroVoiceScreen(),
    );
  }
}

class ZendroVoiceScreen extends StatefulWidget {
  const ZendroVoiceScreen({super.key});

  @override
  State<ZendroVoiceScreen> createState() => _ZendroVoiceScreenState();
}

class _ZendroVoiceScreenState extends State<ZendroVoiceScreen> {
  final TextEditingController _keyController = TextEditingController();
  final TextEditingController _spokenOrTypedController = TextEditingController();
  final FlutterTts _tts = FlutterTts();

  String _status = 'Hello Zendro ke liye tayar — API Key daal kar bolain ya likhain.';
  String _answer = 'Yahan Zendro ka jawab aayega aur bol kar sunaya jayega.';
  bool _busy = false;
  bool _listeningMode = false;

  @override
  void initState() {
    super.initState();
    _setupVoice();
  }

  Future<void> _setupVoice() async {
    await _tts.setLanguage('en-US');
    await _tts.setSpeechRate(0.48);
    await _tts.setPitch(1.0);
  }

  Future<void> _speak(String text) async {
    final clean = text.trim();
    if (clean.isEmpty) return;
    await _tts.stop();
    await _tts.speak(clean);
  }

  Future<void> _triggerHelloZendro() async {
    setState(() {
      _listeningMode = true;
      _status = 'Hello Zendro active — bolain ya command dain.';
    });
    await _speak('Hello Hassan Ansari, main tayar hoon, bataiye kya karna hai?');
  }

  Future<void> _runZendro(String input) async {
    final apiKey = _keyController.text.trim();
    final query = input.trim();
    if (apiKey.isEmpty) {
      setState(() => _status = 'Pehle Gemini API Key daalain.');
      return;
    }
    if (query.isEmpty) {
      setState(() => _status = 'Pehle command ya sawal dain.');
      return;
    }

    setState(() {
      _busy = true;
      _status = 'Zendro kaam process kar raha hai...';
    });

    try {
      final url = Uri.parse(
        'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent?key=$apiKey',
      );
      final res = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'systemInstruction': {
            'parts': [
              {
                'text':
                    'You are Zendro, an all-round voice assistant for Muhammad Hassan. Reply directly, clearly, and naturally in the user language without forcing fixed categories.'
              }
            ]
          },
          'contents': [
            {
              'parts': [
                {'text': query}
              ]
            }
          ]
        }),
      );

      if (res.statusCode == 200) {
        final decoded = jsonDecode(res.body) as Map<String, dynamic>;
        final candidates = decoded['candidates'] as List<dynamic>? ?? [];
        String textOut = 'Jawab nahi mila.';
        if (candidates.isNotEmpty) {
          final parts = ((candidates.first['content'] as Map<String, dynamic>?)?['parts'] as List<dynamic>?) ?? [];
          if (parts.isNotEmpty) {
            textOut = (parts.first['text'] as String?)?.trim() ?? textOut;
          }
        }
        if (mounted) {
          setState(() {
            _answer = textOut;
            _status = 'Mukammal: jawab bol kar sunaya ja raha hai.';
            _busy = false;
          });
        }
        await _speak(textOut);
      } else {
        if (mounted) {
          setState(() {
            _status = 'API error ${res.statusCode}: Key check karain.';
            _busy = false;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _status = 'Network error: $e';
          _busy = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _keyController.dispose();
    _spokenOrTypedController.dispose();
    _tts.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Zendro')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ElevatedButton.icon(
              onPressed: _triggerHelloZendro,
              icon: Icon(_listeningMode ? Icons.graphic_eq : Icons.record_voice_over),
              label: const Text('Hello Zendro'),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      setState(() => _status = 'Microphone module agle step mein native STT se juray ga.');
                      _speak('Microphone tayar hai.');
                    },
                    icon: const Icon(Icons.mic),
                    label: const Text('Mic'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      setState(() => _status = 'Camera module agle step mein native camera se juray ga.');
                    },
                    icon: const Icon(Icons.camera_alt),
                    label: const Text('Camera'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      setState(() => _status = 'Pic action agle step mein photo capture se juray ga.');
                    },
                    icon: const Icon(Icons.image),
                    label: const Text('Pic'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      setState(() => _status = 'Video action agle step mein video capture se juray ga.');
                    },
                    icon: const Icon(Icons.videocam),
                    label: const Text('Video'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _keyController,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Gemini API Key',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _spokenOrTypedController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Command ya sawal likhain',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            FilledButton(
              onPressed: _busy ? null : () => _runZendro(_spokenOrTypedController.text),
              child: Text(_busy ? 'Kaam chal raha hai...' : 'Run Command'),
            ),
            const SizedBox(height: 12),
            Text(_status),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.white24),
                borderRadius: BorderRadius.circular(10),
              ),
              child: SelectableText(_answer),
            ),
          ],
        ),
      ),
    );
  }
}
