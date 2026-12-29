import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_gourmet_app/features/collections/cubit/collection_cubit.dart';
import 'package:flutter_gourmet_app/features/users/repositories/user_repository.dart';
import 'package:material_ui/material_ui.dart';

class NewGroupPage extends StatefulWidget {
  const NewGroupPage({super.key});
  @override
  State<NewGroupPage> createState() => _NewGroupPageState();
}

class _NewGroupPageState extends State<NewGroupPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  bool _isSaving = false;
  bool _isCollaborative = false;
  String? _inviteeId;

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);
    final saved = await context.read<CollectionCubit>().createCollection(
      name: _nameController.text,
      description: _descriptionController.text,
      inviteeId: _isCollaborative ? _inviteeId : null,
    );
    if (!mounted) return;
    setState(() => _isSaving = false);
    if (saved) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Yeni koleksiyon')),
    body: SafeArea(
      child: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              'Deneyimlerini bir arada tut.',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _nameController,
              autofocus: true,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Koleksiyon adı',
                border: OutlineInputBorder(),
              ),
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Bir ad yazmalısın.'
                  : null,
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Ortak koleksiyon'),
              subtitle: const Text(
                'Seçilen kullanıcıya yerel demo daveti gönderilir.',
              ),
              value: _isCollaborative,
              onChanged: (value) => setState(() {
                _isCollaborative = value;
                if (!value) _inviteeId = null;
              }),
            ),
            if (_isCollaborative)
              DropdownButtonFormField<String>(
                initialValue: _inviteeId,
                decoration: const InputDecoration(
                  labelText: 'Davet edilecek kullanıcı',
                  border: OutlineInputBorder(),
                ),
                items: UserRepository.demoUsers
                    .where(
                      (user) =>
                          user.id !=
                          context.read<CollectionCubit>().state.user?.id,
                    )
                    .map(
                      (user) => DropdownMenuItem(
                        value: user.id,
                        child: Text(user.displayName),
                      ),
                    )
                    .toList(),
                onChanged: (value) => setState(() => _inviteeId = value),
                validator: (value) => _isCollaborative && value == null
                    ? 'Bir kullanıcı seçmelisin.'
                    : null,
              ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _descriptionController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Açıklama (isteğe bağlı)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _isSaving ? null : _save,
              icon: _isSaving
                  ? const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.check),
              label: const Text('Kaydet'),
            ),
          ],
        ),
      ),
    ),
  );
}
