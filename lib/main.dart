import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:flutter_tts/flutter_tts.dart';

void main() => runApp(LordApp());

class LordApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'LORD Novel Reader',
      theme: ThemeData.dark(),
      home: HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late WebViewController controller;
  FlutterTts tts = FlutterTts();
  TextEditingController urlCtrl = TextEditingController(text: 'https://www.google.com/search?q=novel');
  String status = 'Siap';
  bool isPlaying = false;
  String currentText = '';

  @override
  void initState() {
    super.initState();
    controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(NavigationDelegate(
        onPageFinished: (url) { setState(() { status = 'Halaman kebuka'; }); },
      ))
      ..loadRequest(Uri.parse(urlCtrl.text));
    tts.setLanguage('id-ID');
    tts.setSpeechRate(0.5);
    tts.setPitch(1.0);
  }

  Future<void> extractAndSpeak() async {
    setState(() { status = 'Lagi ngambil teks novel...'; });
    try {
      final result = await controller.runJavaScriptReturningResult(
        "(() => { let ps = document.querySelectorAll('p'); let t=''; ps.forEach(p=>{ if(p.innerText.length>50) t+=p.innerText+' '; }); if(t.length<500){ t=document.body.innerText; } return t.substring(0, 8000); })()"
      );
      String clean = result.toString().replaceAll(r'\"', '').replaceAll(r'\n', ' ');
      if (clean.length < 100) { setState(() { status = 'Teks dikit, coba buka chapter dulu!'; }); return; }
      currentText = clean;
      setState(() { status = 'Lagi dibacain... ${clean.length} huruf'; isPlaying = true; });
      await tts.speak(clean);
    } catch (e) {
      setState(() { status = 'Error: $e'; });
    }
  }

  Future<void> stopSpeak() async {
    await tts.stop();
    setState(() { isPlaying = false; status = 'Berhenti'; });
  }

  void goUrl() {
    String u = urlCtrl.text.trim();
    if (!u.startsWith('http')) { u = 'https://www.google.com/search?q=' + Uri.encodeComponent(u); }
    controller.loadRequest(Uri.parse(u));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('LORD PUBG Novel Reader')),
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.all(8),
            child: Row(children: [
              Expanded(child: TextField(controller: urlCtrl, decoration: InputDecoration(hintText: 'Cari novel / paste link...', border: OutlineInputBorder()))),
              SizedBox(width: 8),
              ElevatedButton(onPressed: goUrl, child: Text('GO')),
            ]),
          ),
          Container(padding: EdgeInsets.all(8), color: Colors.grey[900], child: Text(status, style: TextStyle(fontSize: 12))),
          Expanded(child: WebViewWidget(controller: controller)),
          Container(
            padding: EdgeInsets.all(10),
            color: Colors.black,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton.icon(onPressed: () => controller.goBack(), icon: Icon(Icons.skip_previous), label: Text('PREV')),
                ElevatedButton.icon(
                  onPressed: isPlaying ? stopSpeak : extractAndSpeak,
                  icon: Icon(isPlaying ? Icons.stop : Icons.play_arrow),
                  label: Text(isPlaying ? 'STOP' : 'BACA'),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                ),
                ElevatedButton.icon(onPressed: () => controller.goForward(), icon: Icon(Icons.skip_next), label: Text('NEXT')),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
