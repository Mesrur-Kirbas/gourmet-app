import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_gourmet_app/core/algorithms/binary_search.dart';
import 'package:flutter_gourmet_app/core/algorithms/merge_sort.dart';
import 'package:flutter_gourmet_app/core/algorithms/quick_sort.dart';
import 'package:flutter_gourmet_app/core/data_structures/undo_stack.dart';
import 'package:flutter_gourmet_app/features/logs/models/deleted_review.dart';
import 'package:flutter_gourmet_app/features/logs/models/experience_log.dart';
import 'package:flutter_gourmet_app/features/logs/models/review_scores.dart';
import 'package:flutter_gourmet_app/features/logs/repositories/log_repository.dart';

class LogState {
  const LogState({
    this.logs = const [],
    this.isLoading = false,
    this.errorMessage,
  });
  final List<ExperienceLog> logs;
  final bool isLoading;
  final String? errorMessage;

  LogState copyWith({
    List<ExperienceLog>? logs,
    bool? isLoading,
    String? errorMessage,
  }) => LogState(
    logs: logs ?? this.logs,
    isLoading: isLoading ?? this.isLoading,
    errorMessage: errorMessage,
  );
}

class LogCubit extends Cubit<LogState> {
  LogCubit(this._repository, {required this.userId, required this.collectionId})
    : super(const LogState());
  final LogRepository _repository;
  final String userId;
  final String collectionId;
  final UndoStack<DeletedReview> _deletedReviews = UndoStack();
  List<ExperienceLog> _dateSortedLogs = const [];

  Future<void> load() async {
    emit(state.copyWith(isLoading: true, errorMessage: null));
    try {
      final logs = await _repository.getForCollection(
        collectionId: collectionId,
        userId: userId,
      );
      _dateSortedLogs = mergeSort(logs, _compareLogDate);
      emit(LogState(logs: _dateSortedLogs.reversed.toList()));
    } catch (_) {
      emit(
        state.copyWith(
          isLoading: false,
          errorMessage: 'Ziyaretler yüklenemedi.',
        ),
      );
    }
  }

  Future<bool> create(NewExperienceLog draft) async {
    try {
      await _repository.create(
        userId: userId,
        collectionId: collectionId,
        draft: draft,
      );
      await load();
      return true;
    } catch (_) {
      emit(state.copyWith(errorMessage: 'Log kaydedilemedi.'));
      return false;
    }
  }

  Future<bool> delete(String visitId) async {
    try {
      final deleted = await _repository.deletePersonalReview(
        userId: userId,
        visitId: visitId,
      );
      if (deleted == null) return false;
      _deletedReviews.push(deleted);
      await load();
      return true;
    } catch (_) {
      emit(state.copyWith(errorMessage: 'Log silinemedi.'));
      return false;
    }
  }

  Future<bool> update(String visitId, ReviewScores scores) async {
    try {
      await _repository.updateReview(
        visitId: visitId,
        userId: userId,
        scores: scores,
      );
      await load();
      return true;
    } catch (_) {
      emit(state.copyWith(errorMessage: 'Log güncellenemedi.'));
      return false;
    }
  }

  Future<bool> undoLastDeletion() async {
    final deleted = _deletedReviews.pop();
    if (deleted == null) return false;
    try {
      await _repository.restorePersonalReview(deleted);
      await load();
      return true;
    } catch (_) {
      _deletedReviews.push(deleted);
      emit(state.copyWith(errorMessage: 'Silinen log geri getirilemedi.'));
      return false;
    }
  }

  void sortByRating() {
    emit(
      LogState(
        logs: quickSort(
          _dateSortedLogs,
          (a, b) => b.overallRating.compareTo(a.overallRating),
        ),
      ),
    );
  }

  void sortByDate() => emit(LogState(logs: _dateSortedLogs.reversed.toList()));

  void filterByDate(DateTime date) {
    final matches = binarySearchRange(
      _dateSortedLogs,
      date,
      (log, target) =>
          _calendarDate(log.visitedAt).compareTo(_calendarDate(target)),
    );
    emit(LogState(logs: matches.reversed.toList()));
  }

  int _compareLogDate(ExperienceLog first, ExperienceLog second) =>
      first.visitedAt.compareTo(second.visitedAt);
  DateTime _calendarDate(DateTime value) =>
      DateTime(value.year, value.month, value.day);
}
