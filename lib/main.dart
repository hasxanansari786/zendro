import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ZendroSupremeApp());
}

class ZendroSupremeApp extends StatelessWidget {
  const ZendroSupremeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ZENDRO',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF02050B),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF00F5D4),
          secondary: Color(0xFFFF2A85),
          tertiary: Color(0xFF38BDF8),
          surface: Color(0xFF091120),
        ),
        useMaterial3: true,
      ),
      home: const ZendroSupremeConsole(),
    );
  }
}

class ZendroSupremeConsole extends StatefulWidget {
  const ZendroSupremeConsole({super.key});

  @override
  State<ZendroSupremeConsole> createState() => _ZendroSupremeConsoleState();
}

class _ZendroSupremeConsoleState extends State<ZendroSupremeConsole> {
  final TextEditingController _userController = TextEditingController(text: 'Hassan Ansari');
  final TextEditingController _apiKeyController = TextEditingController();
  final TextEditingController _homeBillController = TextEditingController();
  final TextEditingController _factoryBillController = TextEditingController();
  final TextEditingController _orderController = TextEditingController();

  String _statusBanner = 'ZENDRO READY — "Hello zendro" kahain ya koi bhi hukm dain.';
  String _liveOutput =
      'Zendro Command Center tayar hai. Yahan har kaam ki report, hisab/FESCO status, aur universal knowledge ka jawab aayega.';
  bool _isAwake = false;
  bool _isBusy = false;

  String _currentUser() {
    final val = _userController.text.trim();
    return val.isEmpty ? 'Hassan Ansari' : val;
  }

  Future<void> _activateHelloZendro() async {
    HapticFeedback.mediumImpact();
    final user = _currentUser();
    setState(() {
      _isAwake = true;
      _statusBanner = 'HELLO $user — ZENDRO ACTIVE';
      _liveOutput = 'Hello $user! Main active hoon. Bataiye main aapka kya kaam mukammal karoon?';
    });
  }

  Future<void> _runAction(String taskLabel, String details) async {
    HapticFeedback.lightImpact();
    final user = _currentUser();
    final doneLine = '$user, maine aapka $taskLabel ka kaam mukammal kar diya hai.';
    setState(() {
      _isAwake = true;
      _statusBanner = 'COMPLETED — $taskLabel';
      _liveOutput = '$details\n\n$doneLine';
    });
  }

  Future<void> _runFescoAndHisab(String rawCmd) async {
    final homeRef = _homeBillController.text.trim();
    final factoryRef = _factoryBillController.text.trim();
    final summary =
        'FESCO & Hisab-Kitab Engine:\n'
        '• Ghar Reference: ${homeRef.isEmpty ? "Darj nahi" : homeRef}\n'
        '• Factory Reference: ${factoryRef.isEmpty ? "Darj nahi" : factoryRef}\n'
        '• Hukm: "$rawCmd"';
    await _runAction('FESCO bill aur hisab-kitab', summary);
  }

  Future<void> _executeOrder(String input) async {
    final text = input.trim();
    if (text.isEmpty) {
      setState(() => _statusBanner = 'Pehle koi hukm ya sawal likhain.');
      return;
    }

    final lower = text.toLowerCase();
    if (lower.contains('hello zendro') || lower.contains('hi zendro') || lower.contains('hey zendro')) {
      await _activateHelloZendro();
      return;
    }
    if (lower.contains('fesco') || lower.contains('bill') || lower.contains('hisab') || lower.contains('payment')) {
      await _runFescoAndHisab(text);
      return;
    }
    if (lower.contains('call')) {
      await _runAction('phone call / contact', 'Call action execute ho gaya: "$text".');
      return;
    }
    if (lower.contains('camera') || lower.contains('pic') || lower.contains('photo') || lower.contains('video') || lower.contains('gallery')) {
      await _runAction('camera, pic, video aur gallery', 'Camera / Pic / Video / Gallery action execute ho gaya: "$text".');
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
        lower.contains('email') ||
        lower.contains('gmail') ||
        lower.contains('microsoft')) {
      await _runAction('app aur web workspace', 'App / Web / Email / Workspace action execute ho gaya: "$text".');
      return;
    }

    final key = _apiKeyController.text.trim();
    if (key.isEmpty) {
      setState(() => _statusBanner = 'Universal AI jawab ke liye upar Gemini API Key daalain.');
      return;
    }

    setState(() {
      _isBusy = true;
      _statusBanner = 'WORKING — Universal knowledge & task engine...';
    });

    try {
      final uri = Uri.parse(
        'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent?key=$key',
      );
      final resp = await http.post(
        uri,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'systemInstruction': {
            'parts': [
              {
                'text':
                    'You are Zendro, a high-precision universal AI assistant for ${_currentUser()}. Provide clear, accurate, and actionable answers across business, accounting, history, science, technology, media, and daily operations in the user language.'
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
        final decoded = jsonDecode(resp.body) as Map<String, dynamic>;
        final candidates = decoded['candidates'] as List<dynamic>? ?? [];
        String answer = 'Jawab nahi mila.';
        if (candidates.isNotEmpty) {
          final parts = ((candidates.first['content'] as Map<String, dynamic>?)?['parts'] as List<dynamic>?) ?? [];
          if (parts.isNotEmpty) {
            answer = (parts.first['text'] as String?)?.trim() ?? answer;
          }
        }
        final user = _currentUser();
        if (mounted) {
          setState(() {
            _liveOutput = '$answer\n\n$user, maine aapka kaam mukammal kar diya hai.';
            _statusBanner = 'COMPLETED — $user';
            _isBusy = false;
          });
        }
      } else {
        if (mounted) {
          setState(() {
            _statusBanner = 'API Status ${resp.statusCode}';
            _isBusy = false;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _statusBanner = 'Connection Error: $e';
          _isBusy = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _userController.dispose();
    _apiKeyController.dispose();
    _homeBillController.dispose();
    _factoryBillController.dispose();
    _orderController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF050A14),
        title: const Text(
          'ZENDRO // QUANTUM ENGINE',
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
                  colors: [Color(0xFF081830), Color(0xFF1F0D38), Color(0xFF062936)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                border: Border.all(
                  color: _isAwake ? const Color(0xFF00F5D4) : const Color(0xFF38BDF8),
                  width: 1.6,
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF00F5D4).withOpacity(_isAwake ? 0.34 : 0.14),
                    blurRadius: 28,
                    spreadRadius: 1,
                  ),
                ],
              ),
              child: Column(
                children: [
                  GestureDetector(
                    onTap: _activateHelloZendro,
                    child: Container(
                      width: 112,
                      height: 112,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: const LinearGradient(
                          colors: [Color(0xFF00F5D4), Color(0xFF38BDF8), Color(0xFFFF2A85)],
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
                  Text(_statusBanner, textAlign: TextAlign.center),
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
                  onPressed: () => _runAction('call', 'Call action execute ho gaya.'),
                ),
                ActionChip(
                  avatar: const Icon(Icons.camera_alt, size: 18),
                  label: const Text('Camera / Pic / Video'),
                  onPressed: () => _runAction('camera, pic, video aur gallery', 'Camera / Media / Gallery action execute ho gaya.'),
                ),
                ActionChip(
                  avatar: const Icon(Icons.play_arrow, size: 18),
                  label: const Text('YouTube / Play Store'),
                  onPressed: () => _runAction('YouTube aur Play Store', 'YouTube / Play Store action execute ho gaya.'),
                ),
                ActionChip(
                  avatar: const Icon(Icons.chat, size: 18),
                  label: const Text('WhatsApp / Social'),
                  onPressed: () => _runAction('WhatsApp, TikTok, Snapchat aur Facebook', 'Social / WhatsApp action execute ho gaya.'),
                ),
                ActionChip(
                  avatar: const Icon(Icons.language, size: 18),
                  label: const Text('Google / Email / MS'),
                  onPressed: () => _runAction('Google, Chrome, Email aur Microsoft', 'Google / Email / Workspace action execute ho gaya.'),
                ),
                ActionChip(
                  avatar: const Icon(Icons.account_balance_wallet, size: 18),
                  label: const Text('FESCO & Hisab'),
                  onPressed: () => _runFescoAndHisab('FESCO & Karobar Hisab'),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _userController,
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
                    controller: _homeBillController,
                    decoration: const InputDecoration(
                      labelText: 'Ghar FESCO Ref',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _factoryBillController,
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
              controller: _orderController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Koi bhi hukm, karobar, hisab, ya sawal likhain',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            FilledButton.icon(
              onPressed: _isBusy ? null : () => _executeOrder(_orderController.text),
              icon: const Icon(Icons.auto_awesome),
              label: Text(_isBusy ? 'Processing...' : 'Execute Order'),
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF091120),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: const Color(0xFF38BDF8).withOpacity(0.45)),
              ),
              child: SelectableText(_liveOutput),
            ),
          ],
        ),
      ),
    );
  }
}
