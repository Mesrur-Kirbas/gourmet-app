import 'package:flutter_gourmet_app/features/logs/models/review_scores.dart';
import 'package:flutter_gourmet_app/features/logs/repositories/log_repository.dart';
import 'package:material_ui/material_ui.dart';

class AddVisitReviewPage extends StatefulWidget {
  const AddVisitReviewPage({
    super.key,
    required this.repository,
    required this.visitId,
    required this.collectionId,
    required this.userId,
  });
  final LogRepository repository;
  final String visitId, collectionId, userId;
  @override
  State<AddVisitReviewPage> createState() => _AddVisitReviewPageState();
}

class _DishInput {
  final name = TextEditingController();
  final note = TextEditingController();
  double rating = 7;
  void dispose() {
    name.dispose();
    note.dispose();
  }
}

class _AddVisitReviewPageState extends State<AddVisitReviewPage> {
  final _scores = <String, double>{
    'Lezzet': 7,
    'Atmosfer': 7,
    'Hizmet': 7,
    'Fiyat-performans': 7,
    'Hijyen': 7,
  };
  final _note = TextEditingController();
  final _dishes = <_DishInput>[];
  bool _saving = false;
  @override
  void dispose() {
    _note.dispose();
    for (final dish in _dishes) {
      dish.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      await widget.repository.addReviewToVisit(
        visitId: widget.visitId,
        collectionId: widget.collectionId,
        userId: widget.userId,
        scores: ReviewScores(
          taste: _scores['Lezzet']!,
          atmosphere: _scores['Atmosfer']!,
          service: _scores['Hizmet']!,
          valueForMoney: _scores['Fiyat-performans']!,
          hygiene: _scores['Hijyen']!,
          note: _note.text,
        ),
        dishes: _dishes
            .map(
              (d) => NewDishReview(
                name: d.name.text,
                rating: d.rating,
                note: d.note.text,
              ),
            )
            .toList(),
      );
      if (mounted) Navigator.pop(context, true);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Değerlendirme kaydedilemedi.')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Kendi değerlendirmeni ekle')),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        for (final key in _scores.keys) ...[
          Text('$key: ${_scores[key]!.toStringAsFixed(1)}'),
          Slider(
            value: _scores[key]!,
            min: 0,
            max: 10,
            divisions: 20,
            onChanged: (v) => setState(() => _scores[key] = v),
          ),
        ],
        TextField(
          controller: _note,
          maxLines: 3,
          decoration: const InputDecoration(
            labelText: 'Notun',
            border: OutlineInputBorder(),
          ),
        ),
        for (final dish in _dishes)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  TextField(
                    controller: dish.name,
                    decoration: const InputDecoration(labelText: 'Yemek adı'),
                  ),
                  Text('Yemek puanı: ${dish.rating.toStringAsFixed(1)}'),
                  Slider(
                    value: dish.rating,
                    min: 0,
                    max: 10,
                    divisions: 20,
                    onChanged: (v) => setState(() => dish.rating = v),
                  ),
                  TextField(
                    controller: dish.note,
                    decoration: const InputDecoration(labelText: 'Yemek notu'),
                  ),
                ],
              ),
            ),
          ),
        TextButton.icon(
          onPressed: () => setState(() => _dishes.add(_DishInput())),
          icon: const Icon(Icons.add),
          label: const Text('Yemek ekle'),
        ),
        FilledButton(
          onPressed: _saving ? null : _save,
          child: Text(_saving ? 'Kaydediliyor...' : 'Kaydet'),
        ),
      ],
    ),
  );
}
