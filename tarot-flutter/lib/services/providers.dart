import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'dio_client.dart';
import 'storage_service.dart';

/// Secure storage singleton.
final storageProvider = Provider<StorageService>((ref) => StorageService());

/// Dio singleton, wired to read the token from storage on each request.
final dioProvider = Provider<Dio>((ref) {
  return buildDio(ref.watch(storageProvider));
});
