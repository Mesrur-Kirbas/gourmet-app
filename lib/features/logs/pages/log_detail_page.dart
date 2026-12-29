import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_gourmet_app/core/database/gourmet_database.dart';
import 'package:flutter_gourmet_app/features/logs/cubit/log_cubit.dart';
import 'package:flutter_gourmet_app/features/logs/models/dish_review.dart';
import 'package:flutter_gourmet_app/features/logs/models/experience_log.dart';
import 'package:flutter_gourmet_app/features/logs/pages/add_visit_review_page.dart';
import 'package:flutter_gourmet_app/features/logs/pages/edit_review_page.dart';
import 'package:flutter_gourmet_app/features/logs/repositories/log_repository.dart';
import 'package:material_ui/material_ui.dart';

class LogDetailPage extends StatefulWidget {
  const LogDetailPage({
    super.key,
    required this.log,
    required this.userId,
    required this.collectionId,
    this.isCollaborative = false,
  });
  final ExperienceLog log;
  final String userId, collectionId;
  final bool isCollaborative;
  @override
  State<LogDetailPage> createState() => _LogDetailPageState();
}

class _LogDetailPageState extends State<LogDetailPage> {
  final _repo = LogRepository(GourmetDatabase.instance);
  late Future<List<Map<String, Object?>>> _reviews;
  @override
  void initState() {
    super.initState();
    _reload();
  }

  void _reload() => _reviews = _repo.visibleReviews(
    collectionId: widget.collectionId,
    visitId: widget.log.visitId,
    userId: widget.userId,
  );
  Future<void> _refresh() async {
    if (!mounted) return;
    setState(_reload);
    await context.read<LogCubit>().load();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(widget.log.placeName)),
    body: FutureBuilder<List<Map<String, Object?>>>(
      future: _reviews,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Center(child: Text('Değerlendirmeler yüklenemedi.'));
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final reviews = snapshot.data!;
        final own = reviews.any((r) => r['user_id'] == widget.userId);
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text('${widget.log.district}, ${widget.log.city}'),
            for (final review in reviews) _reviewCard(review),
            if (widget.isCollaborative && !own)
              FilledButton.icon(
                onPressed: () async {
                  final saved = await Navigator.of(context).push<bool>(
                    MaterialPageRoute(
                      builder: (_) => AddVisitReviewPage(
                        repository: _repo,
                        visitId: widget.log.visitId,
                        collectionId: widget.collectionId,
                        userId: widget.userId,
                      ),
                    ),
                  );
                  if (saved == true) await _refresh();
                },
                icon: const Icon(Icons.add),
                label: const Text('Kendi değerlendirmemi ekle'),
              ),
          ],
        );
      },
    ),
  );
  Widget _reviewCard(Map<String, Object?> review) {
    final id = review['user_id'] as String;
    final own = id == widget.userId;
    final fields = {
      'Lezzet': 'taste',
      'Atmosfer': 'atmosphere',
      'Hizmet': 'service',
      'Fiyat-performans': 'value_for_money',
      'Hijyen': 'hygiene',
    };
    final average =
        fields.values
            .map((key) => (review[key] as num).toDouble())
            .reduce((a, b) => a + b) /
        5;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${review['display_name']} · ${average.toStringAsFixed(1)} / 10',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                if (own)
                  IconButton(
                    tooltip: 'Değerlendirmeyi düzenle',
                    icon: const Icon(Icons.edit_outlined),
                    onPressed: () async {
                      final cubit = context.read<LogCubit>();
                      await Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => BlocProvider.value(
                            value: cubit,
                            child: EditReviewPage(visitId: widget.log.visitId),
                          ),
                        ),
                      );
                      await _refresh();
                    },
                  ),
              ],
            ),
            for (final entry in fields.entries)
              Text(
                '${entry.key}: ${(review[entry.value] as num).toStringAsFixed(1)}',
              ),
            if (review['note'] != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(review['note'] as String),
              ),
            FutureBuilder<List<DishReview>>(
              future: _repo.getDishes(visitId: widget.log.visitId, userId: id),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return const Text('Yemekler yüklenemedi.');
                }
                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const SizedBox.shrink();
                }
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 12),
                    const Text('Yemekler'),
                    for (final dish in snapshot.data!)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          '${dish.name} · ${dish.rating.toStringAsFixed(1)}',
                        ),
                        subtitle: dish.note == null ? null : Text(dish.note!),
                        trailing: own
                            ? PopupMenuButton<String>(
                                onSelected: (action) =>
                                    _dishAction(dish, action),
                                itemBuilder: (_) => const [
                                  PopupMenuItem(
                                    value: 'edit',
                                    child: Text('Düzenle'),
                                  ),
                                  PopupMenuItem(
                                    value: 'delete',
                                    child: Text('Sil'),
                                  ),
                                ],
                              )
                            : null,
                      ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _dishAction(DishReview dish, String action) async {
    if (action == 'delete') {
      await _repo.deleteDish(dish.id);
      await _refresh();
      return;
    }
    final name = TextEditingController(text: dish.name);
    final note = TextEditingController(text: dish.note);
    var rating = dish.rating;
    final updated = await showDialog<DishReview>(
      context: context,
      builder: (dialog) => StatefulBuilder(
        builder: (dialog, change) => AlertDialog(
          title: const Text('Yemek değerlendirmesi'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: name,
                decoration: const InputDecoration(labelText: 'Yemek adı'),
              ),
              Text('Puan: ${rating.toStringAsFixed(1)}'),
              Slider(
                value: rating,
                min: 0,
                max: 10,
                divisions: 20,
                onChanged: (v) => change(() => rating = v),
              ),
              TextField(
                controller: note,
                decoration: const InputDecoration(labelText: 'Not'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialog),
              child: const Text('Vazgeç'),
            ),
            FilledButton(
              onPressed: () {
                if (name.text.trim().isNotEmpty) {
                  Navigator.pop(
                    dialog,
                    DishReview(
                      id: dish.id,
                      name: name.text.trim(),
                      rating: rating,
                      note: note.text,
                    ),
                  );
                }
              },
              child: const Text('Kaydet'),
            ),
          ],
        ),
      ),
    );
    name.dispose();
    note.dispose();
    if (updated != null) {
      await _repo.updateDish(updated);
      await _refresh();
    }
  }
}
