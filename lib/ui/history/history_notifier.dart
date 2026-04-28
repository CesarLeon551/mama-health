import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mama_health/core/providers/providers.dart';
import 'package:mama_health/data/local/database.dart';
import 'package:mama_health/core/utils/classification_engine.dart';
import 'package:mama_health/domain/models/glucose_reading.dart';

/// Entrada unificada del historial (glucosa O presión O peso O comida)
class HistoryEntry {
  const HistoryEntry({
    required this.id,
    required this.type,
    required this.title,
    required this.subtitle,
    required this.classificationLabel,
    required this.classificationColor,
    required this.timestamp,
    this.rawGlucose,
    this.rawBP,
    this.rawWeight,
    this.rawFood,
  });

  final int id;
  final HistoryType type;
  final String title;
  final String subtitle;
  final String classificationLabel;
  final int classificationColor;  // ARGB int para Color()
  final int timestamp;

  // Referencia a dato crudo para editar/borrar
  final GlucoseReading? rawGlucose;
  final BloodPressureReading? rawBP;
  final WeightReading? rawWeight;
  final FoodEntry? rawFood;
}

final historyEntriesProvider =
    Provider<AsyncValue<List<HistoryEntry>>>((ref) {
  final filter = ref.watch(historyFilterProvider);
  final glucoseAsync = ref.watch(glucoseStreamProvider);
  final bpAsync = ref.watch(bloodPressureStreamProvider);
  final weightAsync = ref.watch(weightStreamProvider);
  final foodAsync = ref.watch(foodTodayStreamProvider);

  // Si algún stream tiene error, propagarlo
  if (glucoseAsync.hasError) return AsyncError(glucoseAsync.error!, StackTrace.empty);
  if (bpAsync.hasError) return AsyncError(bpAsync.error!, StackTrace.empty);

  // Si algún stream está cargando, mostrar loading
  if (glucoseAsync.isLoading || bpAsync.isLoading) {
    return const AsyncLoading();
  }

  final entries = <HistoryEntry>[];

  // ── Glucosa ──
  if (filter.type == HistoryType.all || filter.type == HistoryType.glucose) {
    for (final r in glucoseAsync.valueOrNull ?? []) {
      final tag = GlucoseTag.values.firstWhere((t) => t.name == r.tag);
      final cls = ClassificationEngine.classifyGlucose(r.value, tag);
      final color = _hexToArgb(cls.colorHex);

      if (!_matchesDateFilter(r.timestamp, filter)) continue;
      if (!_matchesSearch(
          '${r.value} ${tag.displayName} ${r.notes}', filter.searchQuery)) {
        continue;
      }

      entries.add(HistoryEntry(
        id: r.id,
        type: HistoryType.glucose,
        title: '💉 ${r.value.toStringAsFixed(1)} mg/dL',
        subtitle: '${tag.displayName}${r.notes.isNotEmpty ? " • ${r.notes}" : ""}',
        classificationLabel: cls.label,
        classificationColor: color,
        timestamp: r.timestamp,
        rawGlucose: r,
      ));
    }
  }

  // ── Presión Arterial ──
  if (filter.type == HistoryType.all ||
      filter.type == HistoryType.bloodPressure) {
    for (final r in bpAsync.valueOrNull ?? []) {
      final cls = ClassificationEngine.classifyBP(r.systolic, r.diastolic);
      final color = _hexToArgb(cls.colorHex);

      if (!_matchesDateFilter(r.timestamp, filter)) continue;
      if (!_matchesSearch(
          '${r.systolic} ${r.diastolic} ${r.notes}', filter.searchQuery)) {
        continue;
      }

      entries.add(HistoryEntry(
        id: r.id,
        type: HistoryType.bloodPressure,
        title: '🫀 ${r.systolic}/${r.diastolic} mmHg',
        subtitle: [
          if (r.heartRate != null) '${r.heartRate} bpm',
          if (r.notes.isNotEmpty) r.notes,
        ].join(' • '),
        classificationLabel: cls.label,
        classificationColor: color,
        timestamp: r.timestamp,
        rawBP: r,
      ));
    }
  }

  // ── Peso ──
  if (filter.type == HistoryType.all || filter.type == HistoryType.weight) {
    for (final r in weightAsync.valueOrNull ?? []) {
      if (!_matchesDateFilter(r.timestamp, filter)) continue;
      entries.add(HistoryEntry(
        id: r.id,
        type: HistoryType.weight,
        title: '⚖️ ${r.weightKg.toStringAsFixed(1)} kg',
        subtitle: r.notes.isNotEmpty ? r.notes : 'Sin notas',
        classificationLabel: 'Peso',
        classificationColor: 0xFF2196F3,
        timestamp: r.timestamp,
        rawWeight: r,
      ));
    }
  }

  // ── Alimentos ──
  if (filter.type == HistoryType.all || filter.type == HistoryType.food) {
    for (final r in foodAsync.valueOrNull ?? []) {
      if (!_matchesDateFilter(r.timestamp, filter)) continue;
      if (!_matchesSearch(r.description, filter.searchQuery)) continue;

      final carbsEmoji = switch (r.carbsLevel) {
        'HIGH' => '🔴',
        'LOW'  => '🟢',
        _      => '🟡',
      };

      entries.add(HistoryEntry(
        id: r.id,
        type: HistoryType.food,
        title: '🍽️ ${r.description}',
        subtitle: _categoryDisplayName(r.category),
        classificationLabel: '$carbsEmoji Carbos ${r.carbsLevel.toLowerCase()}',
        classificationColor: 0xFF795548,
        timestamp: r.timestamp,
        rawFood: r,
      ));
    }
  }

  // Ordenar todas las entradas mezcladas por timestamp
  entries.sort((a, b) => b.timestamp.compareTo(a.timestamp));
  return AsyncData(entries);
});

// ── Helpers ──────────────────────────────────────────────────────────────────
bool _matchesDateFilter(int timestamp, HistoryFilter filter) {
  if (filter.dateFrom == null && filter.dateTo == null) return true;
  final dt = DateTime.fromMillisecondsSinceEpoch(timestamp);
  if (filter.dateFrom != null && dt.isBefore(filter.dateFrom!)) return false;
  if (filter.dateTo != null && dt.isAfter(filter.dateTo!)) return false;
  return true;
}

bool _matchesSearch(String text, String query) {
  if (query.isEmpty) return true;
  return text.toLowerCase().contains(query.toLowerCase());
}

int _hexToArgb(String hex) =>
    int.parse(hex.replaceFirst('#', 'FF'), radix: 16);

String _categoryDisplayName(String raw) => switch (raw) {
      'BREAKFAST' => 'Desayuno',
      'LUNCH'     => 'Almuerzo',
      'DINNER'    => 'Cena',
      'SNACK'     => 'Colación',
      _           => raw,
    };