import 'package:flutter_gourmet_app/core/database/gourmet_database.dart';
import 'package:flutter_gourmet_app/features/logs/models/review_scores.dart';
import 'package:flutter_gourmet_app/features/logs/models/shared_visit.dart';
import 'package:flutter_gourmet_app/features/logs/repositories/log_repository.dart';
import 'package:material_ui/material_ui.dart';

class SharedVisitsPage extends StatefulWidget {
  const SharedVisitsPage({
    super.key,
    required this.collectionId,
    required this.userId,
  });
  final String collectionId;
  final String userId;
  @override
  State<SharedVisitsPage> createState() => _SharedVisitsPageState();
}

class _SharedVisitsPageState extends State<SharedVisitsPage> {
  late Future<List<SharedVisit>> _visits;
  final _repository = LogRepository(GourmetDatabase.instance);
  @override
  void initState() {
    super.initState();
    _reload();
  }

  void _reload() => _visits = _repository.unreviewedSharedVisits(
    collectionId: widget.collectionId,
    userId: widget.userId,
  );
  Future<void> _rate(SharedVisit visit) async {
    final scores = await showDialog<ReviewScores>(
      context: context,
      builder: (_) => const SharedReviewScoresDialog(),
    );
    if (scores == null) return;
    await _repository.addReviewToVisit(
      visitId: visit.id,
      userId: widget.userId,
      scores: scores,
    );
    if (mounted) setState(_reload);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Ortak ziyaretler')),
    body: FutureBuilder<List<SharedVisit>>(
      future: _visits,
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.data!.isEmpty) {
          return const Center(child: Text('Puanlanacak ortak ziyaret yok.'));
        }
        return ListView(
          children: [
            for (final visit in snapshot.data!)
              ListTile(
                title: Text(visit.placeName),
                subtitle: Text('${visit.district}, ${visit.city}'),
                trailing: const Text('Puanla'),
                onTap: () => _rate(visit),
              ),
          ],
        );
      },
    ),
  );
}

class SharedReviewScoresDialog extends StatefulWidget {
  const SharedReviewScoresDialog({super.key});
  @override
  State<SharedReviewScoresDialog> createState() => _ScoresDialogState();
}

class _ScoresDialogState extends State<SharedReviewScoresDialog> {
  final _scores = <String, double>{
    'Lezzet': 7,
    'Atmosfer': 7,
    'Hizmet': 7,
    'Fiyat-performans': 7,
    'Hijyen': 7,
  };
  final _note = TextEditingController();

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Kendi puanın'),
    content: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final key in _scores.keys)
            Column(
              children: [
                Text('$key: ${_scores[key]!.toStringAsFixed(1)}'),
                Slider(
                  value: _scores[key]!,
                  min: 0,
                  max: 10,
                  divisions: 20,
                  onChanged: (value) => setState(() => _scores[key] = value),
                ),
              ],
            ),
          TextField(
            controller: _note,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Notun (isteğe bağlı)',
            ),
          ),
        ],
      ),
    ),
    actions: [
      FilledButton(
        onPressed: () => Navigator.pop(
          context,
          ReviewScores(
            taste: _scores['Lezzet']!,
            atmosphere: _scores['Atmosfer']!,
            service: _scores['Hizmet']!,
            valueForMoney: _scores['Fiyat-performans']!,
            hygiene: _scores['Hijyen']!,
            note: _note.text,
          ),
        ),
        child: const Text('Kaydet'),
      ),
    ],
  );
}
