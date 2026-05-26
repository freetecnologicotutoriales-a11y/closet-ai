import 'package:flutter/material.dart';
import '../services/api_service.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _ctrl = TextEditingController();
  final _scroll = ScrollController();
  final List<_Message> _messages = [
    _Message(role: 'ai', text: '¡Hola! Soy tu estilista IA personal 👋 Estoy aquí para ayudarte con tu estilo baggy/urbano. ¿En qué te ayudo?'),
  ];
  bool _loading = false;

  final _quickQuestions = [
    '¿Cómo combino mis joggers?',
    'Outfit para salir de noche',
    'Ideas con estilo baggy',
    '¿Qué zapatos van mejor?',
  ];

  Future<void> _send(String text) async {
    if (text.trim().isEmpty) return;
    setState(() {
      _messages.add(_Message(role: 'user', text: text));
      _loading = true;
    });
    _ctrl.clear();
    _scrollDown();

    try {
      final response = await ApiService.chat(text);
      setState(() => _messages.add(_Message(role: 'ai', text: response)));
    } catch (e) {
      setState(() => _messages.add(_Message(role: 'ai', text: 'Error al conectar. Intenta de nuevo.')));
    } finally {
      setState(() => _loading = false);
      _scrollDown();
    }
  }

  void _scrollDown() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) _scroll.animateTo(_scroll.position.maxScrollExtent, duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 20, 20, 0),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text('Estilista IA', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: Colors.white)),
              ),
            ),
            Expanded(
              child: ListView.builder(
                controller: _scroll,
                padding: const EdgeInsets.all(16),
                itemCount: _messages.length + (_loading ? 1 : 0),
                itemBuilder: (_, i) {
                  if (i == _messages.length) {
                    return const Align(
                      alignment: Alignment.centerLeft,
                      child: _Bubble(role: 'ai', child: SizedBox(width: 40, height: 20, child: Center(child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFF888888))))),
                    );
                  }
                  final msg = _messages[i];
                  return _Bubble(role: msg.role, child: Text(msg.text, style: TextStyle(color: msg.role == 'user' ? Colors.black : const Color(0xFFDDDDDD), height: 1.5)));
                },
              ),
            ),
            if (_messages.length <= 1)
              SizedBox(
                height: 44,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: _quickQuestions.map((q) => GestureDetector(
                    onTap: () => _send(q),
                    child: Container(
                      margin: const EdgeInsets.only(right: 8),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1E1E1E),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: const Color(0xFF333333)),
                      ),
                      child: Text(q, style: const TextStyle(color: Color(0xFFAAAAAA), fontSize: 13)),
                    ),
                  )).toList(),
                ),
              ),
            Container(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
              decoration: const BoxDecoration(border: Border(top: BorderSide(color: Color(0xFF222222)))),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _ctrl,
                      style: const TextStyle(color: Colors.white),
                      maxLines: null,
                      decoration: InputDecoration(
                        hintText: 'Pregunta a tu estilista...',
                        hintStyle: const TextStyle(color: Color(0xFF555555)),
                        filled: true,
                        fillColor: const Color(0xFF1E1E1E),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide.none),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                      ),
                      onSubmitted: _send,
                    ),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: () => _send(_ctrl.text),
                    child: Container(
                      width: 44, height: 44,
                      decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                      child: const Center(child: Text('→', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: Colors.black))),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Message {
  final String role;
  final String text;
  _Message({required this.role, required this.text});
}

class _Bubble extends StatelessWidget {
  final String role;
  final Widget child;

  const _Bubble({required this.role, required this.child});

  @override
  Widget build(BuildContext context) {
    final isUser = role == 'user';
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.8),
        decoration: BoxDecoration(
          color: isUser ? Colors.white : const Color(0xFF1E1E1E),
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(18),
            topRight: const Radius.circular(18),
            bottomLeft: Radius.circular(isUser ? 18 : 4),
            bottomRight: Radius.circular(isUser ? 4 : 18),
          ),
        ),
        child: child,
      ),
    );
  }
}
