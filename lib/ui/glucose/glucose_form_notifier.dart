import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mama_health/core/providers/providers.dart';
import 'package:mama_health/core/utils/classification_engine.dart';
import 'package:mama_health/domain/models/glucose_reading.dart';

class GlucoseFormState {
  const GlucoseFormState({
    this.isLoading = false,
    this.saveSuccess = false,
    this.error,
    this.valueError,
    this.liveClassification,
  });

  final bool isLoading;
  final bool saveSuccess;
  final String? error;
  final String? valueError;
  final GlucoseClassification? liveClassification;

  GlucoseFormState copyWith({
    bool? isLoading,
    bool? saveSuccess,
    String? error,
    String? valueError,
    GlucoseClassification? liveClassification,
    bool clearError = false,
  }) =>
      GlucoseFormState(
        isLoading: isLoading ?? this.isLoading,
        saveSuccess: saveSuccess ?? this.saveSuccess,
        error: clearError ? null : error ?? this.error,
        valueError: valueError,
        liveClassification: liveClassification ?? this.liveClassification,
      );
}

class GlucoseFormNotifier extends Notifier<GlucoseFormState> {
  @override
  GlucoseFormState build() => const GlucoseFormState();

  /// Clasificación en tiempo real mientras el usuario escribe
  void onValueChanged(String input, GlucoseTag tag) {
    final value = double.tryParse(input);
    if (value == null) {
      state = state.copyWith(liveClassification: null, valueError: null);
      return;
    }
    final cls = ClassificationEngine.classifyGlucose(value, tag);
    state = state.copyWith(
      liveClassification: cls,
      valueError: _validateValue(value),
    );
  }

  Future<void> save({
    required String valueStr,
    required GlucoseTag tag,
    required String notes,
  }) async {
    final value = double.tryParse(valueStr);
    if (value == null) {
      state = state.copyWith(valueError: 'Ingresa un número válido');
      return;
    }
    final error = _validateValue(value);
    if (error != null) {
      state = state.copyWith(valueError: error);
      return;
    }

    state = state.copyWith(isLoading: true, clearError: true);
    try {
      await ref.read(glucoseRepositoryProvider).insertReading(
            value: value,
            tag: tag,
            notes: notes,
          );
      state = state.copyWith(isLoading: false, saveSuccess: true);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  String? _validateValue(double v) {
    if (v < 20) return 'Valor muy bajo. Verifica tu glucómetro.';
    if (v > 600) return 'Valor muy alto. Verifica el dato.';
    if (v > 400) return '⚠️ Valor extremo. Consulta urgencias.';
    return null;
  }
}

final glucoseFormProvider =
    NotifierProvider<GlucoseFormNotifier, GlucoseFormState>(
  GlucoseFormNotifier.new,
);