import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_gourmet_app/core/database/gourmet_database.dart';
import 'package:flutter_gourmet_app/features/logs/cubit/log_cubit.dart';
import 'package:flutter_gourmet_app/features/logs/models/review_scores.dart';
import 'package:flutter_gourmet_app/features/logs/repositories/log_repository.dart';
import 'package:material_ui/material_ui.dart';

class EditReviewPage extends StatefulWidget {
  const EditReviewPage({super.key, required this.visitId});
  final String visitId;
  @override
  State<EditReviewPage> createState() => _EditReviewPageState();
}

class _EditReviewPageState extends State<EditReviewPage> {
  final _note = TextEditingController();
  final _scores = <String, double>{};
  bool _ready = false;
  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final cubit = context.read<LogCubit>();
    final review = await LogRepository(GourmetDatabase.instance)
        .getReviewScores(visitId: widget.visitId, userId: cubit.userId);
    if (!mounted || review == null) return;
    setState(() {
      _scores.addAll({
        'Lezzet': review.taste,
        'Atmosfer': review.atmosphere,
        'Hizmet': review.service,
        'Fiyat-performans': review.valueForMoney,
        'Hijyen': review.hygiene,
      });
      _note.text = review.note ?? '';
      _ready = true;
    });
  }

  Future<void> _save() async {
    final saved = await context.read<LogCubit>().update(
      widget.visitId,
      ReviewScores(
        taste: _scores['Lezzet']!,
        atmosphere: _scores['Atmosfer']!,
        service: _scores['Hizmet']!,
        valueForMoney: _scores['Fiyat-performans']!,
        hygiene: _scores['Hijyen']!,
        note: _note.text,
      ),
    );
    if (saved && mounted) Navigator.pop(context, true);
  }

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Logu düzenle')),
    body: !_ready
        ? const Center(child: CircularProgressIndicator())
        : ListView(
            padding: const EdgeInsets.all(20),
            children: [
              ..._scores.keys.map(
                (key) => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('$key: ${_scores[key]!.toStringAsFixed(1)}'),
                    Slider(
                      value: _scores[key]!,
                      min: 0,
                      max: 10,
                      divisions: 20,
                      onChanged: (v) => setState(() => _scores[key] = v),
                    ),
                  ],
                ),
              ),
              TextField(
                controller: _note,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Not',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 20),
              FilledButton(onPressed: _save, child: const Text('Güncelle')),
            ],
          ),
  );
}
