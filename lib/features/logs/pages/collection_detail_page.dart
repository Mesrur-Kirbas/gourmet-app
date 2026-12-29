import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_gourmet_app/core/database/gourmet_database.dart';
import 'package:flutter_gourmet_app/features/collections/models/gourmet_collection.dart';
import 'package:flutter_gourmet_app/features/collections/cubit/collection_cubit.dart';
import 'package:flutter_gourmet_app/features/logs/cubit/log_cubit.dart';
import 'package:flutter_gourmet_app/features/logs/pages/new_log_page.dart';
import 'package:flutter_gourmet_app/features/logs/pages/log_detail_page.dart';
import 'package:flutter_gourmet_app/features/logs/repositories/log_repository.dart';
import 'package:material_ui/material_ui.dart';

class CollectionDetailPage extends StatelessWidget {
  const CollectionDetailPage({
    super.key,
    required this.collection,
    required this.userId,
  });
  final GourmetCollection collection;
  final String userId;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => LogCubit(
      LogRepository(GourmetDatabase.instance),
      userId: userId,
      collectionId: collection.id,
    )..load(),
    child: _CollectionDetailView(collection: collection),
  );
}

class _CollectionDetailView extends StatefulWidget {
  const _CollectionDetailView({required this.collection});
  final GourmetCollection collection;
  @override
  State<_CollectionDetailView> createState() => _CollectionDetailViewState();
}

class _CollectionDetailViewState extends State<_CollectionDetailView> {
  GourmetCollection get collection => widget.collection;

  @override
  Widget build(BuildContext context) {
    final appBar = AppBar(
      title: Text(collection.name),
      actions: [
        PopupMenuButton<_CollectionAction>(
          onSelected: (action) => action == _CollectionAction.edit
              ? _editCollection(context)
              : _deleteCollection(context),
          itemBuilder: (_) => [
            const PopupMenuItem(
              value: _CollectionAction.edit,
              child: Text('Koleksiyonu düzenle'),
            ),
            if (!collection.isDefaultList)
              const PopupMenuItem(
                value: _CollectionAction.delete,
                child: Text('Koleksiyonu sil'),
              ),
          ],
        ),
        IconButton(
          tooltip: 'Tarihe göre ara',
          icon: const Icon(Icons.calendar_today_outlined),
          onPressed: () => _pickDate(context),
        ),
        PopupMenuButton<_LogOrder>(
          tooltip: 'Sırala',
          onSelected: (order) {
            if (order == _LogOrder.rating) {
              context.read<LogCubit>().sortByRating();
            } else {
              context.read<LogCubit>().sortByDate();
            }
          },
          itemBuilder: (_) => const [
            PopupMenuItem(
              value: _LogOrder.date,
              child: Text('Tarihe göre sırala'),
            ),
            PopupMenuItem(
              value: _LogOrder.rating,
              child: Text('Puana göre sırala'),
            ),
          ],
        ),
      ],
    );
    return Scaffold(
      appBar: appBar,
      body: BlocConsumer<LogCubit, LogState>(
        listener: (context, state) {
          if (state.errorMessage case final error?) {
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(error)));
          }
        },
        builder: (context, state) {
          if (state.isLoading && state.logs.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state.logs.isEmpty) {
            return const Center(
              child: Text(
                'Henüz ziyaret logu yok.\nİlk deneyimini ekle!',
                textAlign: TextAlign.center,
              ),
            );
          }
          return RefreshIndicator(
            onRefresh: context.read<LogCubit>().load,
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: state.logs.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (_, index) {
                final log = state.logs[index];
                return Card(
                  child: ListTile(
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => BlocProvider.value(
                          value: context.read<LogCubit>(),
                          child: LogDetailPage(
                            log: log,
                            userId: context.read<LogCubit>().userId,
                            collectionId: collection.id,
                            isCollaborative:
                                collection.type == CollectionType.collaborative,
                          ),
                        ),
                      ),
                    ),
                    leading: CircleAvatar(
                      child: Text(
                        log.hasOwnReview
                            ? log.overallRating.toStringAsFixed(1)
                            : '—',
                      ),
                    ),
                    title: Text(log.placeName),
                    subtitle: Text(
                      '${log.district}, ${log.city}\n${log.visitedAt.day}.${log.visitedAt.month}.${log.visitedAt.year}${log.note == null ? '' : ' · ${log.note}'}',
                    ),
                    isThreeLine: log.note != null,
                    trailing: log.hasOwnReview
                        ? IconButton(
                            tooltip: 'Logu sil',
                            icon: const Icon(Icons.delete_outline),
                            onPressed: () => _deleteLog(context, log.visitId),
                          )
                        : null,
                  ),
                );
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openNewLog(context),
        tooltip: 'Log ekle',
        child: const Icon(Icons.add),
      ),
    );
  }

  Future<void> _openNewLog(BuildContext context) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: context.read<LogCubit>(),
          child: const NewLogPage(),
        ),
      ),
    );
    if (saved == true && context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Ziyaret logu kaydedildi.')));
    }
  }

  Future<void> _deleteLog(BuildContext context, String visitId) async {
    final deleted = await context.read<LogCubit>().delete(visitId);
    if (!context.mounted || !deleted) return;
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: const Text('Kişisel log silindi.'),
        duration: const Duration(seconds: 8),
        persist: false,
        action: SnackBarAction(
          label: 'Geri al',
          onPressed: () => context.read<LogCubit>().undoLastDeletion(),
        ),
      ),
    );
  }

  Future<void> _pickDate(BuildContext context) async {
    final selected = await showDatePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
      initialDate: DateTime.now(),
    );
    if (selected != null && context.mounted) {
      context.read<LogCubit>().filterByDate(selected);
    }
  }

  Future<void> _editCollection(BuildContext context) async {
    final collectionCubit = context.read<CollectionCubit>();
    final name = TextEditingController(text: collection.name);
    final description = TextEditingController(text: collection.description);
    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Koleksiyonu düzenle'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: name,
              decoration: const InputDecoration(labelText: 'Ad'),
            ),
            TextField(
              controller: description,
              decoration: const InputDecoration(labelText: 'Açıklama'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Vazgeç'),
          ),
          FilledButton(
            onPressed: () async {
              final saved = await collectionCubit.updateCollection(
                collection,
                name: name.text,
                description: description.text,
              );
              if (dialogContext.mounted) Navigator.pop(dialogContext, saved);
            },
            child: const Text('Kaydet'),
          ),
        ],
      ),
    );
    name.dispose();
    description.dispose();
    if (saved == true && context.mounted) Navigator.of(context).pop();
  }

  Future<void> _deleteCollection(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Koleksiyon silinsin mi?'),
        content: const Text(
          'Koleksiyon bağlantıları silinir; ziyaret kayıtları korunur.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Vazgeç'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Sil'),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      final deleted = await context.read<CollectionCubit>().deleteCollection(
        collection,
      );
      if (deleted && context.mounted) Navigator.of(context).pop();
    }
  }
}

enum _LogOrder { date, rating }

enum _CollectionAction { edit, delete }
