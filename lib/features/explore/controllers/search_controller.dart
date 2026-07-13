import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/providers/api_providers.dart';
import '../../../core/services/news_repository.dart';
import '../../../core/models/article_model.dart';

class SearchState {
  final String query;
  final List<ArticleModel> results;
  final bool isSearching;
  final String? error;

  SearchState({
    this.query = '',
    this.results = const [],
    this.isSearching = false,
    this.error,
  });

  SearchState copyWith({
    String? query,
    List<ArticleModel>? results,
    bool? isSearching,
    String? error,
  }) {
    return SearchState(
      query: query ?? this.query,
      results: results ?? this.results,
      isSearching: isSearching ?? this.isSearching,
      error: error,
    );
  }
}

class SearchController extends StateNotifier<SearchState> {
  final NewsRepository _repository;
  int _activeSearchId = 0;

  SearchController(this._repository) : super(SearchState());

  void search(String query) async {
    if (query.isEmpty) {
      _activeSearchId++;
      state = state.copyWith(query: '', results: [], isSearching: false);
      return;
    }

    final searchId = ++_activeSearchId;
    state = state.copyWith(query: query, isSearching: true, error: null);

    try {
      final normalizedQuery = query.trim().toLowerCase();
      
      // Thực hiện tìm kiếm từ khóa tự do qua API
      final results = await _repository.searchArticles(query);

      if (searchId == _activeSearchId) {
        // Lọc kết quả tại local để đảm bảo tính chính xác cao nhất
        final filteredResults = results.where((article) {
          final titleMatch = article.title.toLowerCase().contains(normalizedQuery);
          final contentMatch = (article.content ?? '').toLowerCase().contains(normalizedQuery);
          final descriptionMatch = (article.description ?? '').toLowerCase().contains(normalizedQuery);
          return titleMatch || contentMatch || descriptionMatch;
        }).toList();

        state = state.copyWith(results: filteredResults, isSearching: false);
      }
    } catch (e) {
      if (searchId == _activeSearchId) {
        state = state.copyWith(isSearching: false, error: e.toString());
      }
    }
  }

  void clearSearch() {
    state = SearchState();
  }
}

final searchControllerProvider = StateNotifierProvider<SearchController, SearchState>((ref) {
  final repository = ref.watch(newsRepositoryProvider);
  return SearchController(repository);
});
