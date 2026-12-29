enum SearchSuggestionType { place, dish }

class SearchSuggestion {
  const SearchSuggestion({
    required this.label,
    required this.detail,
    required this.type,
  });
  final String label;
  final String detail;
  final SearchSuggestionType type;
}
