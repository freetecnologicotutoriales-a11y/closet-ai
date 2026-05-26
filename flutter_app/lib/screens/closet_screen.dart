import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:shimmer/shimmer.dart';
import '../services/api_service.dart';

const categories = ['Todos', 'top', 'bottom', 'shoes', 'outerwear', 'accessory', 'dress'];
const categoryLabels = {
  'top': 'Tops', 'bottom': 'Bottoms', 'shoes': 'Zapatos',
  'outerwear': 'Outerwear', 'accessory': 'Accesorios', 'dress': 'Vestidos',
};

class ClosetScreen extends StatefulWidget {
  const ClosetScreen({super.key});

  @override
  State<ClosetScreen> createState() => _ClosetScreenState();
}

class _ClosetScreenState extends State<ClosetScreen> {
  List<Map<String, dynamic>> _clothes = [];
  bool _loading = true;
  bool _uploading = false;
  String _filter = 'Todos';

  @override
  void initState() {
    super.initState();
    _loadClothes();
  }

  Future<void> _loadClothes() async {
    setState(() => _loading = true);
    try {
      final data = await ApiService.getClothing();
      setState(() => _clothes = data);
    } catch (e) {
      _showError(e.toString());
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _addClothing() async {
    final picker = ImagePicker();
    final image = await picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
    if (image == null || !mounted) return;

    final name = await _showNameDialog();
    if (name == null || name.isEmpty) return;

    final category = await _showCategoryDialog();
    if (category == null) return;

    setState(() => _uploading = true);
    try {
      await ApiService.addClothing(name: name, category: category, filePath: image.path);
      await _loadClothes();
    } catch (e) {
      _showError(e.toString());
    } finally {
      setState(() => _uploading = false);
    }
  }

  Future<String?> _showNameDialog() {
    final ctrl = TextEditingController();
    return showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A1A),
        title: const Text('Nombre de la prenda', style: TextStyle(color: Colors.white)),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          style: const TextStyle(color: Colors.white),
          decoration: const InputDecoration(hintText: 'Ej: Hoodie negro oversized'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
          TextButton(onPressed: () => Navigator.pop(context, ctrl.text), child: const Text('OK')),
        ],
      ),
    );
  }

  Future<String?> _showCategoryDialog() {
    return showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A1A),
        title: const Text('Categoría', style: TextStyle(color: Colors.white)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: categories.where((c) => c != 'Todos').map((cat) => ListTile(
            title: Text(categoryLabels[cat] ?? cat, style: const TextStyle(color: Colors.white)),
            onTap: () => Navigator.pop(context, cat),
          )).toList(),
        ),
      ),
    );
  }

  void _confirmDelete(String id, String name) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A1A),
        title: const Text('Eliminar', style: TextStyle(color: Colors.white)),
        content: Text('¿Eliminar "$name"?', style: const TextStyle(color: Color(0xFFAAAAAA))),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await ApiService.deleteClothing(id);
              setState(() => _clothes.removeWhere((c) => c['id'] == id));
            },
            child: const Text('Eliminar', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _showError(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), backgroundColor: Colors.red));
  }

  List<Map<String, dynamic>> get _filtered =>
      _filter == 'Todos' ? _clothes : _clothes.where((c) => c['category'] == _filter).toList();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Mi Closet', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: Colors.white)),
                  ElevatedButton(
                    onPressed: _uploading ? null : _addClothing,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: Colors.black,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    ),
                    child: _uploading
                        ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black))
                        : const Text('+ Agregar', style: TextStyle(fontWeight: FontWeight.w700)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 40,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: categories.length,
                itemBuilder: (_, i) {
                  final cat = categories[i];
                  final active = _filter == cat;
                  return GestureDetector(
                    onTap: () => setState(() => _filter = cat),
                    child: Container(
                      margin: const EdgeInsets.only(right: 8),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: active ? Colors.white : Colors.transparent,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: active ? Colors.white : const Color(0xFF333333)),
                      ),
                      child: Text(
                        cat == 'Todos' ? 'Todos' : (categoryLabels[cat] ?? cat),
                        style: TextStyle(
                          color: active ? Colors.black : const Color(0xFF666666),
                          fontWeight: active ? FontWeight.w700 : FontWeight.normal,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: _loading
                  ? _buildShimmer()
                  : _filtered.isEmpty
                      ? const Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text('Tu closet está vacío', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w600)),
                              SizedBox(height: 8),
                              Text('Agrega tu primera prenda', style: TextStyle(color: Color(0xFF666666))),
                            ],
                          ),
                        )
                      : RefreshIndicator(
                          onRefresh: _loadClothes,
                          color: Colors.white,
                          child: GridView.builder(
                            padding: const EdgeInsets.fromLTRB(12, 0, 12, 100),
                            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              childAspectRatio: 0.75,
                              crossAxisSpacing: 12,
                              mainAxisSpacing: 12,
                            ),
                            itemCount: _filtered.length,
                            itemBuilder: (_, i) => _ClothingCard(
                              item: _filtered[i],
                              onLongPress: () => _confirmDelete(_filtered[i]['id'], _filtered[i]['name']),
                            ),
                          ),
                        ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildShimmer() {
    return Shimmer.fromColors(
      baseColor: const Color(0xFF1A1A1A),
      highlightColor: const Color(0xFF2A2A2A),
      child: GridView.builder(
        padding: const EdgeInsets.all(12),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2, childAspectRatio: 0.75, crossAxisSpacing: 12, mainAxisSpacing: 12,
        ),
        itemCount: 6,
        itemBuilder: (_, __) => Container(decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16))),
      ),
    );
  }
}

class _ClothingCard extends StatelessWidget {
  final Map<String, dynamic> item;
  final VoidCallback onLongPress;

  const _ClothingCard({required this.item, required this.onLongPress});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onLongPress: onLongPress,
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF1A1A1A),
          borderRadius: BorderRadius.circular(16),
        ),
        clipBehavior: Clip.hardEdge,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: CachedNetworkImage(
                imageUrl: item['image_url'] ?? '',
                fit: BoxFit.cover,
                width: double.infinity,
                placeholder: (_, __) => Shimmer.fromColors(
                  baseColor: const Color(0xFF1A1A1A),
                  highlightColor: const Color(0xFF2A2A2A),
                  child: Container(color: Colors.white),
                ),
                errorWidget: (_, __, ___) => const Icon(Icons.image_not_supported, color: Color(0xFF444444)),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item['name'] ?? '', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 14), maxLines: 1, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 2),
                  Text(categoryLabels[item['category']] ?? item['category'] ?? '', style: const TextStyle(color: Color(0xFF666666), fontSize: 12)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
