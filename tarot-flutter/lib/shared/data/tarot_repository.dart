import 'package:dio/dio.dart';

import '../../core/error/failure.dart';
import '../models/tarot_models.dart';

/// Talks to /tarot and /cards endpoints.
class TarotRepository {
  final Dio _dio;
  TarotRepository(this._dio);

  Future<List<TarotCard>> cards() async {
    return _list('/cards', TarotCard.fromJson);
  }

  Future<DailyCard> daily() async {
    try {
      final res = await _dio.get('/tarot/daily');
      return DailyCard.fromJson(res.data['data'] as Map<String, dynamic>);
    } catch (e) {
      throw Failure.fromDio(e);
    }
  }

  Future<Reading> read(String question, String category) async {
    try {
      final res = await _dio.post('/tarot/read', data: {
        'question': question,
        'category': category,
      });
      return Reading.fromJson(res.data['data'] as Map<String, dynamic>);
    } catch (e) {
      throw Failure.fromDio(e);
    }
  }

  Future<List<Reading>> history({int limit = 20, int offset = 0}) async {
    return _list(
      '/tarot/history?limit=$limit&offset=$offset',
      Reading.fromJson,
    );
  }

  Future<Reading> detail(String id) async {
    try {
      final res = await _dio.get('/tarot/history/$id');
      return Reading.fromJson(res.data['data'] as Map<String, dynamic>);
    } catch (e) {
      throw Failure.fromDio(e);
    }
  }

  Future<List<T>> _list<T>(
    String path,
    T Function(Map<String, dynamic>) parse,
  ) async {
    try {
      final res = await _dio.get(path);
      final list = (res.data['data'] as List?) ?? [];
      return list.map((e) => parse(e as Map<String, dynamic>)).toList();
    } catch (e) {
      throw Failure.fromDio(e);
    }
  }
}
