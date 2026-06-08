import 'package:dio/dio.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'article_model.dart';

class NewsRepository {
  final Dio _dio;
  static const String _boxName = 'news_cache';
  
  // Clave de API por defecto (usaremos una gratuita temporal o mock si falla)
  static const String _apiKey = 'f8cc3c19eb19a007c08b62c45f49f485'; // GNews API key (ejemplo)

  NewsRepository({Dio? dio}) : _dio = dio ?? Dio() {
    _dio.options.baseUrl = 'https://gnews.io/api/v4';
    _dio.options.connectTimeout = const Duration(seconds: 5);
    _dio.options.receiveTimeout = const Duration(seconds: 3);
  }

  Future<void> init() async {
    if (!Hive.isBoxOpen(_boxName)) {
      await Hive.openBox(_boxName);
    }
  }

  Future<List<Article>> getNews(String category) async {
    try {
      // Intentar obtener de red
      final response = await _dio.get(
        '/top-headlines',
        queryParameters: {
          'category': category == 'general' ? 'general' : category,
          'lang': 'es',
          'apikey': _apiKey,
          'max': 10,
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> articlesJson = response.data['articles'];
        final articles = articlesJson
            .map((json) => Article.fromJson(json, category))
            .toList();
            
        // Guardar en cache
        await _saveToCache(category, articles);
        return articles;
      }
    } catch (e) {
      // Si falla la red, intentar cache
      final cached = _getFromCache(category);
      if (cached.isNotEmpty) {
        return cached;
      }
      
      // Si no hay cache ni red, retornar mock para probar UI
      return _getMockData(category);
    }
    
    // Fallback
    return _getMockData(category);
  }

  Future<void> _saveToCache(String category, List<Article> articles) async {
    final box = Hive.box(_boxName);
    final mappedData = articles.map((a) => a.toHive()).toList();
    await box.put(category, mappedData);
  }

  List<Article> _getFromCache(String category) {
    if (!Hive.isBoxOpen(_boxName)) return [];
    
    final box = Hive.box(_boxName);
    final cachedData = box.get(category);
    
    if (cachedData != null && cachedData is List) {
      try {
        return cachedData.map((e) {
          final map = Map<dynamic, dynamic>.from(e);
          return Article.fromHive(map);
        }).toList();
      } catch (_) {
        return [];
      }
    }
    return [];
  }

  List<Article> _getMockData(String category) {
    return [
      Article(
        id: 'mock1',
        title: 'Nuevas tendencias en zapatillas de running para 2026',
        description: 'Las principales marcas apuestan por la sostenibilidad y materiales reciclados sin perder rendimiento.',
        url: 'https://example.com',
        imageUrl: 'https://images.unsplash.com/photo-1542291026-7eec264c27ff',
        source: 'Deportes Hoy',
        publishedAt: DateTime.now().subtract(const Duration(hours: 2)),
        category: category,
      ),
      Article(
        id: 'mock2',
        title: 'El impacto del eCommerce en tiendas físicas de calzado',
        description: 'Cómo las tiendas tradicionales se están adaptando con experiencias inmersivas.',
        url: 'https://example.com',
        imageUrl: 'https://images.unsplash.com/photo-1449505278894-297fdb3edbc1',
        source: 'Negocios Globales',
        publishedAt: DateTime.now().subtract(const Duration(hours: 5)),
        category: category,
      ),
      Article(
        id: 'mock3',
        title: 'Lanzamiento exclusivo: Air Max 2026',
        description: 'Nike anuncia su nueva línea con amortiguación adaptativa por IA.',
        url: 'https://example.com',
        imageUrl: 'https://images.unsplash.com/photo-1605348532760-6753d2c43329',
        source: 'Sneaker News',
        publishedAt: DateTime.now().subtract(const Duration(days: 1)),
        category: category,
      ),
    ];
  }
}
