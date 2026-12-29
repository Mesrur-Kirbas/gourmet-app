import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_gourmet_app/features/logs/cubit/log_cubit.dart';
import 'package:flutter_gourmet_app/features/logs/repositories/log_repository.dart';
import 'package:material_ui/material_ui.dart';

class NewLogPage extends StatefulWidget {
  const NewLogPage({
    super.key,
    this.placeName,
    this.city,
    this.district,
    this.note,
  });
  final String? placeName;
  final String? city;
  final String? district;
  final String? note;
  @override
  State<NewLogPage> createState() => _NewLogPageState();
}

class _NewLogPageState extends State<NewLogPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _place;
  late final TextEditingController _city;
  late final TextEditingController _district;
  final _neighborhood = TextEditingController();
  late final TextEditingController _note;
  final _dishes = <_DishInput>[_DishInput()];
  DateTime _visitedAt = DateTime.now();
  final Map<String, double> _scores = {
    'Lezzet': 7,
    'Atmosfer': 7,
    'Hizmet': 7,
    'Fiyat-performans': 7,
    'Hijyen': 7,
  };
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _place = TextEditingController(text: widget.placeName ?? '');
    _city = TextEditingController(text: widget.city ?? 'İstanbul');
    _district = TextEditingController(text: widget.district ?? '');
    _note = TextEditingController(text: widget.note ?? '');
  }

  @override
  void dispose() {
    for (final controller in [_place, _city, _district, _neighborhood, _note]) {
      controller.dispose();
    }
    for (final dish in _dishes) {
      dish.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      final saved = await context.read<LogCubit>().create(
        NewExperienceLog(
          placeName: _place.text,
          city: _city.text,
          district: _district.text,
          neighborhood: _neighborhood.text,
          visitedAt: _visitedAt,
          taste: _scores['Lezzet']!,
          atmosphere: _scores['Atmosfer']!,
          service: _scores['Hizmet']!,
          valueForMoney: _scores['Fiyat-performans']!,
          hygiene: _scores['Hijyen']!,
          dishes: _dishes
              .map(
                (dish) => NewDishReview(
                  name: dish.name.text,
                  rating: dish.rating,
                  note: dish.note.text,
                ),
              )
              .toList(),
          note: _note.text,
        ),
      );
      if (!mounted) return;
      if (saved) Navigator.of(context).pop(true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Yeni ziyaret logu')),
    body: Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _field(_place, 'Mekân adı', required: true),
          const SizedBox(height: 12),
          _field(_city, 'Şehir', required: true),
          const SizedBox(height: 12),
          _field(_district, 'İlçe', required: true),
          const SizedBox(height: 12),
          _field(_neighborhood, 'Mahalle (isteğe bağlı)'),
          const SizedBox(height: 12),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Ziyaret tarihi'),
            subtitle: Text(
              '${_visitedAt.day}.${_visitedAt.month}.${_visitedAt.year}',
            ),
            trailing: const Icon(Icons.calendar_today_outlined),
            onTap: () async {
              final date = await showDatePicker(
                context: context,
                firstDate: DateTime(2000),
                lastDate: DateTime.now(),
                initialDate: _visitedAt,
              );
              if (date != null) setState(() => _visitedAt = date);
            },
          ),
          const SizedBox(height: 20),
          Text('Puanların', style: Theme.of(context).textTheme.titleMedium),
          ..._scores.keys.map(
            (label) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('$label: ${_scores[label]!.toStringAsFixed(1)}'),
                Slider(
                  value: _scores[label]!,
                  min: 0,
                  max: 10,
                  divisions: 20,
                  label: _scores[label]!.toStringAsFixed(1),
                  onChanged: (value) => setState(() => _scores[label] = value),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Yemek değerlendirmesi',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          ..._dishes.asMap().entries.map(
            (entry) => _dishFields(entry.key, entry.value),
          ),
          TextButton.icon(
            onPressed: () => setState(() => _dishes.add(_DishInput())),
            icon: const Icon(Icons.add),
            label: const Text('Yemek ekle'),
          ),
          const SizedBox(height: 12),
          _field(_note, 'Notun (isteğe bağlı)', maxLines: 3),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: _saving ? null : _save,
            icon: const Icon(Icons.check),
            label: Text(_saving ? 'Kaydediliyor...' : 'Logu kaydet'),
          ),
        ],
      ),
    ),
  );

  Widget _field(
    TextEditingController controller,
    String label, {
    bool required = false,
    int maxLines = 1,
  }) => TextFormField(
    controller: controller,
    maxLines: maxLines,
    decoration: InputDecoration(
      labelText: label,
      border: const OutlineInputBorder(),
    ),
    validator: required
        ? (value) =>
              value == null || value.trim().isEmpty ? '$label gerekli.' : null
        : null,
  );

  Widget _dishFields(int index, _DishInput dish) => Card(
    child: Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('Yemek ${index + 1}'),
              const Spacer(),
              if (_dishes.length > 1)
                IconButton(
                  onPressed: () => setState(() {
                    final removed = _dishes.removeAt(index);
                    removed.dispose();
                  }),
                  icon: const Icon(Icons.close),
                ),
            ],
          ),
          _field(dish.name, 'Yemek adı (isteğe bağlı)'),
          Text('Yemek puanı: ${dish.rating.toStringAsFixed(1)}'),
          Slider(
            value: dish.rating,
            min: 0,
            max: 10,
            divisions: 20,
            label: dish.rating.toStringAsFixed(1),
            onChanged: (value) => setState(() => dish.rating = value),
          ),
          _field(dish.note, 'Yemek notu (isteğe bağlı)'),
        ],
      ),
    ),
  );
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
