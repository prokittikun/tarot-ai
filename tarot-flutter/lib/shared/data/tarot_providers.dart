import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../services/providers.dart';
import '../models/tarot_models.dart';
import 'tarot_repository.dart';

final tarotRepositoryProvider = Provider<TarotRepository>(
  (ref) => TarotRepository(ref.watch(dioProvider)),
);

/// Today's shared daily card.
final dailyProvider = FutureProvider<DailyCard>(
  (ref) => ref.watch(tarotRepositoryProvider).daily(),
);

/// All 22 cards (for catalogue / lookups).
final cardsProvider = FutureProvider<List<TarotCard>>(
  (ref) => ref.watch(tarotRepositoryProvider).cards(),
);

/// Reading history list.
final historyProvider = FutureProvider<List<Reading>>(
  (ref) => ref.watch(tarotRepositoryProvider).history(),
);

/// Single reading detail by id.
final readingDetailProvider = FutureProvider.family<Reading, String>(
  (ref, id) => ref.watch(tarotRepositoryProvider).detail(id),
);

/// Holds the most recent reading produced by the Reading screen, so the
/// Result screen can read it without an extra fetch.
final lastReadingProvider = StateProvider<Reading?>((ref) => null);

/// Submits a tarot reading request.
class ReadingController extends AsyncNotifier<Reading?> {
  @override
  Future<Reading?> build() async => null;

  Future<Reading> submit(String question, String category) async {
    state = const AsyncLoading();
    final repo = ref.read(tarotRepositoryProvider);
    final reading = await repo.read(question, category);
    state = AsyncData(reading);
    ref.read(lastReadingProvider.notifier).state = reading;
    ref.invalidate(historyProvider); // refresh history after a new reading
    return reading;
  }
}

final readingControllerProvider =
    AsyncNotifierProvider<ReadingController, Reading?>(ReadingController.new);
