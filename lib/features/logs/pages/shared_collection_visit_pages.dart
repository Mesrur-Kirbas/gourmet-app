import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_gourmet_app/core/algorithms/merge_sort.dart';
import 'package:flutter_gourmet_app/core/algorithms/quick_sort.dart';
import 'package:flutter_gourmet_app/core/algorithms/binary_search.dart';
import 'package:flutter_gourmet_app/core/database/gourmet_database.dart';
import 'package:flutter_gourmet_app/features/logs/cubit/log_cubit.dart';
import 'package:flutter_gourmet_app/features/logs/models/review_scores.dart';
import 'package:flutter_gourmet_app/features/logs/pages/shared_visits_page.dart';
import 'package:flutter_gourmet_app/features/logs/models/shared_visit_detail.dart';
import 'package:flutter_gourmet_app/features/logs/repositories/log_repository.dart';
import 'package:flutter_gourmet_app/features/logs/pages/new_log_page.dart';
import 'package:material_ui/material_ui.dart';

class SharedCollectionVisitPage extends StatefulWidget {
  const SharedCollectionVisitPage({
    super.key,
    required this.title,
    required this.collectionId,
    required this.userId,
    required this.appBar,
  });
  final String title, collectionId, userId;
  final PreferredSizeWidget appBar;
  @override
  SharedCollectionVisitPageState createState() =>
      SharedCollectionVisitPageState();
}

class SharedCollectionVisitPageState extends State<SharedCollectionVisitPage> {
  final _repo = LogRepository(GourmetDatabase.instance);
  late Future<List<SharedVisitSummary>> _visits;
  @override
  void initState() {
    super.initState();
    _load();
  }

  List<SharedVisitSummary> _sorted = [];
  List<SharedVisitSummary> _visible = [];
  Future<List<SharedVisitSummary>> _fetch() async {
    final items = await _repo.visitsForSharedCollection(
      widget.collectionId,
      widget.userId,
    );
    _sorted = mergeSort(items, (a, b) => a.visitedAt.compareTo(b.visitedAt));
    _visible = _sorted.reversed.toList();
    return _visible;
  }

  void _load() => _visits = _fetch();
  void sortByDate() => setState(
    () => _visits = Future.value(_visible = _sorted.reversed.toList()),
  );
  void sortByRating() => setState(
    () => _visits = Future.value(
      _visible = quickSort(
        _sorted,
        (a, b) => (b.rating ?? -1).compareTo(a.rating ?? -1),
      ),
    ),
  );
  void filterByDate(DateTime date) {
    DateTime day(DateTime d) => DateTime(d.year, d.month, d.day);
    final matches = binarySearchRange(
      _sorted,
      date,
      (item, target) => day(item.visitedAt).compareTo(day(target)),
    );
    setState(
      () => _visits = Future.value(_visible = matches.reversed.toList()),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: widget.appBar,
    body: FutureBuilder<List<SharedVisitSummary>>(
      future: _visits,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Center(child: Text('Ziyaretler yüklenemedi.'));
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.data!.isEmpty) {
          return const Center(child: Text('Gösterilecek ziyaret yok.'));
        }
        return ListView(
          children: [
            for (final visit in snapshot.data!)
              ListTile(
                title: Text(visit.placeName),
                subtitle: Text('${visit.district}, ${visit.city}'),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => SharedVisitDetailPage(
                      visit: visit,
                      userId: widget.userId,
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    ),
    floatingActionButton: FloatingActionButton(
      tooltip: 'Log ekle',
      child: const Icon(Icons.add),
      onPressed: () async {
        final saved = await Navigator.of(context).push<bool>(
          MaterialPageRoute(
            builder: (_) => BlocProvider.value(
              value: context.read<LogCubit>(),
              child: const NewLogPage(),
            ),
          ),
        );
        if (saved == true && mounted) {
          setState(_load);
        }
      },
    ),
  );
}

class SharedVisitDetailPage extends StatefulWidget {
  const SharedVisitDetailPage({
    super.key,
    required this.visit,
    required this.userId,
  });
  final SharedVisitSummary visit;
  final String userId;
  @override
  State<SharedVisitDetailPage> createState() => _SharedVisitDetailPageState();
}

class _SharedVisitDetailPageState extends State<SharedVisitDetailPage> {
  final _repo = LogRepository(GourmetDatabase.instance);
  late Future<List<SharedReviewDetail>> _reviews;
  @override
  void initState() {
    super.initState();
    _reviews = _repo.reviewsForVisit(widget.visit.id);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(widget.visit.placeName)),
    body: FutureBuilder<List<SharedReviewDetail>>(
      future: _reviews,
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final own = snapshot.data!.any(
          (review) => review.userId == widget.userId,
        );
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            for (final review in snapshot.data!)
              Card(
                child: ListTile(
                  leading: CircleAvatar(
                    child: Text(review.rating.toStringAsFixed(1)),
                  ),
                  title: Text(review.userName),
                  subtitle: review.note == null ? null : Text(review.note!),
                ),
              ),
            if (!own)
              FilledButton(
                onPressed: _add,
                child: const Text('Kendi değerlendirmemi ekle'),
              ),
          ],
        );
      },
    ),
  );
  Future<void> _add() async {
    final scores = await showDialog<ReviewScores>(
      context: context,
      builder: (_) => const SharedReviewScoresDialog(),
    );
    if (scores == null || !mounted) return;
    await _repo.addReviewToVisit(
      visitId: widget.visit.id,
      userId: widget.userId,
      scores: scores,
    );
    if (mounted) {
      setState(() => _reviews = _repo.reviewsForVisit(widget.visit.id));
    }
  }
}
