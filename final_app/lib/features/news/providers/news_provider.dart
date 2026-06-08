import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/article_model.dart';
import '../data/news_repository.dart';

// Provider global para el repositorio
final newsRepositoryProvider = Provider<NewsRepository>((ref) {
  return NewsRepository();
});

// Lista de categorías disponibles
const List<String> newsCategories = [
  'general',
  'business',
  'technology',
  'sports',
  'health',
];

// Nombres legibles para la UI
final Map<String, String> categoryNames = {
  'general': 'General',
  'business': 'Negocios',
  'technology': 'Tecnología',
  'sports': 'Deportes',
  'health': 'Salud',
};

class NewsState {
  final List<Article> articles;
  final bool isLoading;
  final String error;
  final String selectedCategory;

  const NewsState({
    this.articles = const [],
    this.isLoading = false,
    this.error = '',
    this.selectedCategory = 'general',
  });

  NewsState copyWith({
    List<Article>? articles,
    bool? isLoading,
    String? error,
    String? selectedCategory,
  }) {
    return NewsState(
      articles: articles ?? this.articles,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
      selectedCategory: selectedCategory ?? this.selectedCategory,
    );
  }
}

class NewsNotifier extends StateNotifier<NewsState> {
  final NewsRepository _repository;

  NewsNotifier(this._repository) : super(const NewsState()) {
    _initAndLoad();
  }

  Future<void> _initAndLoad() async {
    await _repository.init();
    await fetchNews();
  }

  Future<void> fetchNews({bool isRefresh = false}) async {
    if (!isRefresh) {
      state = state.copyWith(isLoading: true, error: '');
    }

    try {
      final articles = await _repository.getNews(state.selectedCategory);
      state = state.copyWith(
        articles: articles,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  void setCategory(String category) {
    if (state.selectedCategory == category) return;
    
    state = state.copyWith(selectedCategory: category);
    fetchNews();
  }
}

final newsProvider = StateNotifierProvider<NewsNotifier, NewsState>((ref) {
  final repository = ref.watch(newsRepositoryProvider);
  return NewsNotifier(repository);
});
