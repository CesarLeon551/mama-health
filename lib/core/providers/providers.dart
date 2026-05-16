import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mama_health/data/local/database.dart';
import 'package:mama_health/data/repositories/blood_pressure_repository.dart';
import 'package:mama_health/data/repositories/food_repository.dart';
import 'package:mama_health/data/repositories/glucose_repository.dart';
import 'package:mama_health/data/repositories/profile_repository.dart';
import 'package:mama_health/data/repositories/weight_repository.dart';

// ── Singleton de base de datos ───────────────────────────────────────────────
final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

// ── Repositorios ─────────────────────────────────────────────────────────────
final glucoseRepositoryProvider = Provider<GlucoseRepository>(
  (ref) => GlucoseRepository(ref.watch(databaseProvider)),
);
final bloodPressureRepositoryProvider = Provider<BloodPressureRepository>(
  (ref) => BloodPressureRepository(ref.watch(databaseProvider)),
);
final weightRepositoryProvider = Provider<WeightRepository>(
  (ref) => WeightRepository(ref.watch(databaseProvider)),
);
final foodRepositoryProvider = Provider<FoodRepository>(
  (ref) => FoodRepository(ref.watch(databaseProvider)),
);
final profileRepositoryProvider = Provider<ProfileRepository>(
  (ref) => ProfileRepository(ref.watch(databaseProvider)),
);

// ── Streams reactivos ─────────────────────────────────────────────────────────
final glucoseStreamProvider = StreamProvider(
  (ref) => ref.watch(glucoseRepositoryProvider).watchAll(),
);
final bloodPressureStreamProvider = StreamProvider(
  (ref) => ref.watch(bloodPressureRepositoryProvider).watchAll(),
);
final weightStreamProvider = StreamProvider(
  (ref) => ref.watch(weightRepositoryProvider).watchAll(),
);
final foodTodayStreamProvider = StreamProvider(
  (ref) => ref.watch(foodRepositoryProvider).watchToday(),
);
final userProfileStreamProvider = StreamProvider(
  (ref) => ref.watch(profileRepositoryProvider).watchProfile(),
);

// ── Filtro de historial (estado global) ──────────────────────────────────────
final historyFilterProvider =
    StateNotifierProvider<HistoryFilterNotifier, HistoryFilter>(
  (_) => HistoryFilterNotifier(),
);

class HistoryFilter {
  const HistoryFilter({
    this.type = HistoryType.all,
    this.dateFrom,
    this.dateTo,
    this.searchQuery = '',
  });

  final HistoryType type;
  final DateTime? dateFrom;
  final DateTime? dateTo;
  final String searchQuery;

  HistoryFilter copyWith({
    HistoryType? type,
    DateTime? dateFrom,
    DateTime? dateTo,
    String? searchQuery,
    bool clearDates = false,
  }) =>
      HistoryFilter(
        type: type ?? this.type,
        dateFrom: clearDates ? null : dateFrom ?? this.dateFrom,
        dateTo: clearDates ? null : dateTo ?? this.dateTo,
        searchQuery: searchQuery ?? this.searchQuery,
      );
}

enum HistoryType { all, glucose, bloodPressure, weight, food }

class HistoryFilterNotifier extends StateNotifier<HistoryFilter> {
  HistoryFilterNotifier() : super(const HistoryFilter());

  void setType(HistoryType type) => state = state.copyWith(type: type);
  void setDateRange(DateTime from, DateTime to) =>
      state = state.copyWith(dateFrom: from, dateTo: to);
  void setSearchQuery(String q) => state = state.copyWith(searchQuery: q);
  void clearFilters() => state = const HistoryFilter();
}