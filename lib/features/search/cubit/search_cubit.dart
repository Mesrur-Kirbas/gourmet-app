import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_gourmet_app/core/data_structures/trie.dart';
import 'package:flutter_gourmet_app/core/algorithms/turkish_search_normalizer.dart';
import 'package:flutter_gourmet_app/features/search/models/search_suggestion.dart';
import 'package:flutter_gourmet_app/features/search/repositories/search_repository.dart';

class SearchState {
  const SearchState({this.matches = const [], this.isLoading = false});
  final List<SearchSuggestion> matches;
  final bool isLoading;
}

class SearchCubit extends Cubit<SearchState> {
  SearchCubit(this._repository, this._userId) : super(const SearchState());
  final SearchRepository _repository;
  final String _userId;
  final Trie<SearchSuggestion> _trie = Trie();
  List<SearchSuggestion> _all = const [];

  Future<void> load() async {
    emit(const SearchState(isLoading: true));
    _all = await _repository.getSuggestionsForUser(_userId);
    for (final suggestion in _all) {
      _trie.insert(
        TurkishSearchNormalizer.normalize(suggestion.label),
        suggestion,
      );
    }
    emit(SearchState(matches: _all));
  }

  void search(String query) {
    final normalized = TurkishSearchNormalizer.normalize(query);
    emit(
      SearchState(
        matches: normalized.isEmpty ? _all : _trie.findByPrefix(normalized),
      ),
    );
  }
}
