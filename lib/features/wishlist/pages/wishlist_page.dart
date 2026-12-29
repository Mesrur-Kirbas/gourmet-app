import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_gourmet_app/core/database/gourmet_database.dart';
import 'package:flutter_gourmet_app/features/wishlist/cubit/wishlist_cubit.dart';
import 'package:flutter_gourmet_app/features/wishlist/models/wishlist_item.dart';
import 'package:flutter_gourmet_app/features/wishlist/repositories/wishlist_repository.dart';
import 'package:flutter_gourmet_app/features/logs/cubit/log_cubit.dart';
import 'package:flutter_gourmet_app/features/logs/pages/new_log_page.dart';
import 'package:flutter_gourmet_app/features/logs/repositories/log_repository.dart';
import 'package:material_ui/material_ui.dart';

class WishlistPage extends StatelessWidget {
  const WishlistPage({super.key, required this.userId});
  final String userId;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) =>
        WishlistCubit(WishlistRepository(GourmetDatabase.instance), userId)
          ..load(),
    child: _WishlistView(userId: userId),
  );
}

class _WishlistView extends StatefulWidget {
  const _WishlistView({required this.userId});
  final String userId;
  @override
  State<_WishlistView> createState() => _WishlistViewState();
}

class _WishlistViewState extends State<_WishlistView> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _city = TextEditingController(text: 'İstanbul');
  final _district = TextEditingController();
  final _note = TextEditingController();

  @override
  void dispose() {
    for (final item in [_name, _city, _district, _note]) {
      item.dispose();
    }
    super.dispose();
  }

  Future<void> _add() async {
    if (!_formKey.currentState!.validate()) return;
    await context.read<WishlistCubit>().add(
      name: _name.text,
      city: _city.text,
      district: _district.text,
      note: _note.text,
    );
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Denenecek mekanlar')),
    body: BlocBuilder<WishlistCubit, List<WishlistItem>>(
      builder: (context, items) => items.isEmpty
          ? const Center(child: Text('Henüz denenecek bir mekan yok.'))
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: items.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (_, index) {
                final item = items[index];
                return Card(
                  child: ListTile(
                    leading: const CircleAvatar(
                      child: Icon(Icons.bookmark_outline),
                    ),
                    title: Text(item.placeName),
                    subtitle: Text(
                      '${item.district}, ${item.city}${item.note == null ? '' : ' · ${item.note}'}',
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () =>
                          context.read<WishlistCubit>().remove(item.id),
                    ),
                    onTap: () => _turnIntoLog(item),
                  ),
                );
              },
            ),
    ),
    floatingActionButton: FloatingActionButton.extended(
      onPressed: _showAddSheet,
      icon: const Icon(Icons.add),
      label: const Text('Mekan ekle'),
    ),
  );

  void _showAddSheet() => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (sheetContext) => Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        20,
        20,
        MediaQuery.viewInsetsOf(sheetContext).bottom + 20,
      ),
      child: Form(
        key: _formKey,
        child: Wrap(
          runSpacing: 12,
          children: [
            Text(
              'Denenecek mekan',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            _field(_name, 'Mekan adı', true),
            _field(_city, 'Şehir', true),
            _field(_district, 'İlçe', true),
            _field(_note, 'Not (isteğe bağlı)', false),
            FilledButton(onPressed: _add, child: const Text('Kaydet')),
          ],
        ),
      ),
    ),
  );

  Future<void> _turnIntoLog(WishlistItem item) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => BlocProvider(
          create: (_) => LogCubit(
            LogRepository(GourmetDatabase.instance),
            userId: widget.userId,
            collectionId: 'my-list-${widget.userId}',
          ),
          child: NewLogPage(
            placeName: item.placeName,
            city: item.city,
            district: item.district,
            note: item.note,
          ),
        ),
      ),
    );
    if (saved == true && mounted) {
      await context.read<WishlistCubit>().remove(item.id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Mekan ziyaret loguna taşındı.')),
        );
      }
    }
  }

  Widget _field(
    TextEditingController controller,
    String label,
    bool required,
  ) => TextFormField(
    controller: controller,
    decoration: InputDecoration(
      labelText: label,
      border: const OutlineInputBorder(),
    ),
    validator: required
        ? (value) =>
              value == null || value.trim().isEmpty ? '$label gerekli.' : null
        : null,
  );
}
