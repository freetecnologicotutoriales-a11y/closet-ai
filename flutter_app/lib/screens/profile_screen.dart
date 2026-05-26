import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = Supabase.instance.client.auth.currentUser;
    final email = user?.email ?? '';
    final initial = email.isNotEmpty ? email[0].toUpperCase() : 'U';

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Perfil', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: Colors.white)),
              const SizedBox(height: 32),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(color: const Color(0xFF1A1A1A), borderRadius: BorderRadius.circular(20)),
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 40,
                      backgroundColor: Colors.white,
                      child: Text(initial, style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w800, color: Colors.black)),
                    ),
                    const SizedBox(height: 16),
                    Text(email, style: const TextStyle(color: Colors.white, fontSize: 16)),
                    const SizedBox(height: 8),
                    const Text('Estilo: Baggy / Urbano', style: TextStyle(color: Color(0xFF888888), fontSize: 14)),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              const Text('Mi estilo', style: TextStyle(color: Color(0xFF888888), fontSize: 13, fontWeight: FontWeight.w600, letterSpacing: 1)),
              const SizedBox(height: 12),
              ...['Baggy', 'Streetwear', 'Casual urbano', 'Oversized'].map((tag) => Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E1E1E),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFF333333)),
                ),
                child: Text(tag, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
              )),
              const Spacer(),
              GestureDetector(
                onTap: () async {
                  final confirm = await showDialog<bool>(
                    context: context,
                    builder: (_) => AlertDialog(
                      backgroundColor: const Color(0xFF1A1A1A),
                      title: const Text('Cerrar sesión', style: TextStyle(color: Colors.white)),
                      content: const Text('¿Seguro?', style: TextStyle(color: Color(0xFFAAAAAA))),
                      actions: [
                        TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar')),
                        TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Salir', style: TextStyle(color: Colors.red))),
                      ],
                    ),
                  );
                  if (confirm == true) await Supabase.instance.client.auth.signOut();
                },
                child: Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 24),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFF333333)),
                  ),
                  child: const Center(child: Text('Cerrar sesión', style: TextStyle(color: Colors.red, fontWeight: FontWeight.w700))),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
