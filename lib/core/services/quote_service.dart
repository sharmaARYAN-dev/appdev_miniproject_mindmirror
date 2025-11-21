import 'package:mind_mirror/core/services/api_service.dart';
import 'package:mind_mirror/core/services/api_cache.dart';
import 'package:mind_mirror/core/utils/network_info.dart';

/// Service for fetching motivational quotes
class QuoteService {
  final ApiService _apiService;
  final ApiCache _cache;
  final NetworkInfo _networkInfo;

  static const String _apiUrl = 'https://api.quotable.io/random';
  static const String _cacheKey = 'daily_quote';
  static const Duration _cacheDuration = Duration(hours: 24);

  QuoteService({
    ApiService? apiService,
    ApiCache? cache,
    NetworkInfo? networkInfo,
  })  : _apiService = apiService ?? ApiService(),
        _cache = cache ?? ApiCache(),
        _networkInfo = networkInfo ?? NetworkInfo();

  /// Fetch quote with offline fallback
  Future<Quote> getDailyQuote() async {
    // Try cache first
    final cachedQuote = await _getCachedQuote();
    if (cachedQuote != null) {
      return cachedQuote;
    }

    // Check network connectivity
    final isOnline = await _networkInfo.isConnected;
    if (!isOnline) {
      return _getFallbackQuote();
    }

    // Fetch from API
    try {
      final response = await _apiService.get(
        '$_apiUrl?tags=wisdom|inspirational|success',
      );

      final quote = Quote.fromJson(response);
      
      // Cache the quote
      await _cache.put(_cacheKey, response);
      
      return quote;
    } catch (e) {
      // Fallback to local quote on error
      return _getFallbackQuote();
    }
  }

  Future<Quote?> _getCachedQuote() async {
    final cached = await _cache.get(_cacheKey, ttl: _cacheDuration);
    if (cached != null) {
      return Quote.fromJson(cached);
    }
    return null;
  }

  Quote _getFallbackQuote() {
    // Local fallback quotes
    final fallbacks = [
      Quote(
        content: 'The only way to do great work is to love what you do.',
        author: 'Steve Jobs',
      ),
      Quote(
        content: 'Believe you can and you\'re halfway there.',
        author: 'Theodore Roosevelt',
      ),
      Quote(
        content: 'The mind is everything. What you think you become.',
        author: 'Buddha',
      ),
      Quote(
        content: 'Knowing yourself is the beginning of all wisdom.',
        author: 'Aristotle',
      ),
    ];

    // Return random fallback
    return fallbacks[DateTime.now().day % fallbacks.length];
  }
}

/// Quote model
class Quote {
  final String content;
  final String author;

  Quote({
    required this.content,
    required this.author,
  });

  factory Quote.fromJson(Map<String, dynamic> json) {
    return Quote(
      content: json['content'] as String,
      author: json['author'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'content': content,
      'author': author,
    };
  }
}
