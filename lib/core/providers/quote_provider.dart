import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mind_mirror/core/services/quote_service.dart';

/// Provider for QuoteService
final quoteServiceProvider = Provider<QuoteService>((ref) {
  return QuoteService();
});

/// Provider for daily quote
final dailyQuoteProvider = FutureProvider<Quote>((ref) async {
  final quoteService = ref.read(quoteServiceProvider);
  return await quoteService.getDailyQuote();
});
