import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:flutter_tts/flutter_tts.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'LORD Novel Reader',
      theme: ThemeData.dark(),
      home: const ReaderPage(),
    );
  }
}

class ReaderPage extends StatefulWidget {
  const ReaderPage({super.key});
  @override
  State<ReaderPage> createState() => _ReaderPageState();
}

class _ReaderPageState extends State<ReaderPage> {
  late final WebViewController _web;
  final FlutterTts _tts = FlutterTts();
  final _urlCtrl = TextEditingController(text: 'https://www.google.com');
  bool _isReading = false;

  @override
  void initState() {
    super.initState();
    _web = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Colors.white)
      ..setNavigationDelegate(NavigationDelegate(
        onPageFinished: (_) => setState(() {}),
      ))
      ..loadRequest(Uri.parse('https://www.google.com'));
    _tts.setLanguage('id-ID');
    _tts.setSpeechRate(0.5);
    _tts.setCompletionHandler(() => setState(() => _isReading = false));
  }

  Future<void> _toggleRead() async {
    if (_isReading) {
      await _tts.stop();
      setState(() => _isReading = false);
      return;
    }
    final raw = await _web.runJavaScriptReturningResult(
      "document.body.innerText.substring(0, 8000)") as String;
    final clean = raw.replaceAll('"', '').replaceAll('\\n', ' ');
    setState(() => _isReading = true);
    await _tts.speak(clean);
  }

  void _go() {
    var url = _urlCtrl.text.trim();
    if (!url.startsWith('http')) url = 'https://$url';
    _web.loadRequest(Uri.parse(url));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('LORD Novel Reader'),
        backgroundColor: Colors.black,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _urlCtrl,
                    decoration: const InputDecoration(
                      hintText: 'Masukkan URL...',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    onSubmitted: (_) => _go(),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(onPressed: _go, child: const Text('GO')),
              ],
            ),
          ),
          Expanded(child: WebViewWidget(controller: _web)),
          Container(
            color: Colors.black,
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                TextButton(onPressed: () => _web.goBack(), child: const Text('PREV', style: TextStyle(color: Colors.white))),
                ElevatedButton(onPressed: _toggleRead, child: Text(_isReading ? 'STOP' : 'BACA')),
                TextButton(onPressed: () => _web.goForward(), child: const Text('NEXT', style: TextStyle(color: Colors.white))),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
