import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:http/http.dart' as http;

const userName = 'Swetha'; // change to the name you want
// 10.0.2.2 = your computer, seen from the Android emulator
const api = String.fromEnvironment('API', defaultValue: 'http://10.0.2.2:8000');
const purple = Color(0xFF6D4BB5);

void main() => runApp(MaterialApp(
      title: 'TalkMate AI',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: purple, scaffoldBackgroundColor: const Color(0xFFF3ECFF)),
      home: const Home(),
    ));

class Home extends StatefulWidget {
  const Home({super.key});
  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  int tab = 0;
  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(child: IndexedStack(index: tab, children: const [World(), Chat()])),
        bottomNavigationBar: NavigationBar(
          selectedIndex: tab,
          onDestinationSelected: (i) => setState(() => tab = i),
          destinations: const [
            NavigationDestination(icon: Icon(Icons.pets), label: 'Friends'),
            NavigationDestination(icon: Icon(Icons.chat_bubble), label: 'Talk'),
          ],
        ),
      );
}

class World extends StatelessWidget {
  const World({super.key});
  @override
  Widget build(BuildContext context) {
    final h = DateTime.now().hour;
    final greet = h < 12 ? 'Good morning' : h < 17 ? 'Good afternoon' : 'Good evening';
    return Column(children: [
      const SizedBox(height: 32),
      Text('$greet, $userName! 💜', style: const TextStyle(fontSize: 26, color: purple, fontWeight: FontWeight.bold)),
      const Expanded(child: Center(child: Animal('🐘', 'Toot toot! I missed you!', 160))),
      const Wrap(spacing: 24, runSpacing: 16, alignment: WrapAlignment.center, children: [
        Animal('🐶', 'Woof woof!', 56),
        Animal('🐱', 'Meow~', 56),
        Animal('🐰', 'Hop hop!', 56),
        Animal('🐼', 'Hug time!', 56),
        Animal('🦋', 'Flutter flutter!', 56),
      ]),
      const SizedBox(height: 32),
    ]);
  }
}

/// Emoji placeholder that bounces and speaks. Swap in Rive or Lottie later.
class Animal extends StatefulWidget {
  final String emoji, sound;
  final double size;
  const Animal(this.emoji, this.sound, this.size, {super.key});
  @override
  State<Animal> createState() => _AnimalState();
}

class _AnimalState extends State<Animal> {
  final tts = FlutterTts();
  bool up = false;

  Future<void> tap() async {
    setState(() => up = true);
    await tts.setPitch(1.6);
    await tts.speak(widget.sound);
    await Future.delayed(const Duration(milliseconds: 400));
    if (mounted) setState(() => up = false);
  }

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: tap,
        child: AnimatedScale(
          scale: up ? 1.3 : 1,
          duration: const Duration(milliseconds: 400),
          curve: Curves.elasticOut,
          child: Text(widget.emoji, style: TextStyle(fontSize: widget.size)),
        ),
      );
}

class Chat extends StatefulWidget {
  const Chat({super.key});
  @override
  State<Chat> createState() => _ChatState();
}

class _ChatState extends State<Chat> {
  final input = TextEditingController();
  final tts = FlutterTts();
  final List<Map<String, String>> messages = [];
  bool busy = false;

  Future<void> send() async {
    final text = input.text.trim();
    if (text.isEmpty || busy) return;
    input.clear();
    setState(() {
      messages.add({'role': 'user', 'content': text});
      busy = true;
    });
    String reply;
    try {
      final r = await http
          .post(Uri.parse('$api/chat'),
              headers: {'Content-Type': 'application/json'},
              body: jsonEncode({'messages': messages.length > 10 ? messages.sublist(messages.length - 10) : messages}))
          .timeout(const Duration(seconds: 90));
      if (r.statusCode != 200) throw Exception(r.statusCode);
      reply = jsonDecode(utf8.decode(r.bodyBytes))['reply'];
    } catch (e) {
      reply = 'I could not reach the server. Please try again.';
    }
    if (!mounted) return;
    setState(() {
      messages.add({'role': 'assistant', 'content': reply});
      busy = false;
    });
  }

  @override
  Widget build(BuildContext context) => Column(children: [
        Expanded(
          child: ListView(reverse: true, padding: const EdgeInsets.all(12), children: [
            for (final m in messages.reversed)
              Align(
                alignment: m['role'] == 'user' ? Alignment.centerRight : Alignment.centerLeft,
                child: Card(
                  color: m['role'] == 'user' ? const Color(0xFFFFD9EC) : Colors.white,
                  child: InkWell(
                    onTap: () => tts.speak(m['content']!), // tap to hear
                    child: Padding(padding: const EdgeInsets.all(12), child: Text(m['content']!)),
                  ),
                ),
              ),
          ]),
        ),
        if (busy) const LinearProgressIndicator(),
        Padding(
          padding: const EdgeInsets.all(8),
          child: Row(children: [
            Expanded(child: TextField(controller: input, onSubmitted: (_) => send(),
                decoration: const InputDecoration(hintText: 'Type in Tamil or English'))),
            IconButton(onPressed: send, icon: const Icon(Icons.send), tooltip: 'Send'),
          ]),
        ),
      ]);
}
