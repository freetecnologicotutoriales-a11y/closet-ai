import 'package:flutter/material.dart';
import '../services/api_service.dart';

const occasions = ['casual', 'salir', 'trabajo', 'deporte', 'fiesta'];

class OutfitsScreen extends StatefulWidget {
  const OutfitsScreen({super.key});

  @override
  State<OutfitsScreen> createState() => _OutfitsScreenState();
}

class _OutfitsScreenState extends State<OutfitsScreen> {
  String _occasion = 'casual';
  Map<String, dynamic>? _suggestions;
  List<Map<String, dynamic>> _saved = [];
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _loadSaved();
  }

  Future<void> _loadSaved() async {
    try {
      final data = await ApiService.getOutfits();
      setState(() => _saved = data);
    } catch (_) {}
  }

  Future<void> _getSuggestions() async {
    setState(() { _loading = true; _suggestions = null; });
    try {
      final data = await ApiService.suggestOutfits(_occasion);
      setState(() => _suggestions = data);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString()), backgroundColor: Colors.red),
        );
      }
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _saveOutfit(Map<String, dynamic> outfit) async {
    try {
      await ApiService.saveOutfit(outfit['nombre'], [], outfit['descripcion'] ?? '');
      await _loadSaved();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('"${outfit['nombre']}" guardado'), backgroundColor: Colors.green),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString()), backgroundColor: Colors.red),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Outfits', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: Colors.white)),
              const SizedBox(height: 24),
              const Text('¿Para qué ocasión?', style: TextStyle(color: Color(0xFF888888), fontSize: 13, fontWeight: FontWeight.w600, letterSpacing: 1)),
              const SizedBox(height: 12),
              SizedBox(
                height: 40,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: occasions.map((occ) {
                    final active = _occasion == occ;
                    return GestureDetector(
                      onTap: () => setState(() => _occasion = occ),
                      child: Container(
                        margin: const EdgeInsets.only(right: 8),
                        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                        decoration: BoxDecoration(
                          color: active ? Colors.white : Colors.transparent,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: active ? Colors.white : const Color(0xFF333333)),
                        ),
                        child: Text(
                          occ[0].toUpperCase() + occ.substring(1),
                          style: TextStyle(color: active ? Colors.black : const Color(0xFF666666), fontWeight: active ? FontWeight.w700 : FontWeight.normal),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _loading ? null : _getSuggestions,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  child: _loading
                      ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black))
                      : const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text('✨ ', style: TextStyle(fontSize: 20)),
                            Text('Generar outfits con IA', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                          ],
                        ),
                ),
              ),
              if (_suggestions != null) ...[
                const SizedBox(height: 24),
                ...(_suggestions!['outfits'] as List? ?? []).map((outfit) => _OutfitCard(
                  outfit: outfit,
                  onSave: () => _saveOutfit(outfit),
                )),
              ],
              if (_saved.isNotEmpty) ...[
                const SizedBox(height: 32),
                const Text('Guardados', style: TextStyle(color: Color(0xFF888888), fontSize: 13, fontWeight: FontWeight.w600, letterSpacing: 1)),
                const SizedBox(height: 12),
                ..._saved.map((outfit) => Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1A1A1A),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFF333333)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(outfit['name'] ?? '', style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700)),
                      if (outfit['notes'] != null) ...[
                        const SizedBox(height: 6),
                        Text(outfit['notes'], style: const TextStyle(color: Color(0xFFAAAAAA))),
                      ],
                    ],
                  ),
                )),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _OutfitCard extends StatelessWidget {
  final Map<String, dynamic> outfit;
  final VoidCallback onSave;

  const _OutfitCard({required this.outfit, required this.onSave});

  @override
  Widget build(BuildContext context) {
    final prendas = outfit['prendas'] as List? ?? [];
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF2A2A2A)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(child: Text(outfit['nombre'] ?? '', style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700))),
              GestureDetector(
                onTap: onSave,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(color: Colors.white12, borderRadius: BorderRadius.circular(10)),
                  child: const Text('Guardar', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 13)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(outfit['descripcion'] ?? '', style: const TextStyle(color: Color(0xFFAAAAAA), height: 1.5)),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: prendas.map((p) => Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(color: const Color(0xFF2A2A2A), borderRadius: BorderRadius.circular(8)),
              child: Text(p.toString(), style: const TextStyle(color: Color(0xFFCCCCCC), fontSize: 13)),
            )).toList(),
          ),
          if (outfit['consejo'] != null) ...[
            const SizedBox(height: 12),
            Text('💡 ${outfit['consejo']}', style: const TextStyle(color: Color(0xFF888888), fontSize: 13, fontStyle: FontStyle.italic, height: 1.5)),
          ],
        ],
      ),
    );
  }
}
