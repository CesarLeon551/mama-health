import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mama_health/core/providers/providers.dart';
import 'package:mama_health/core/utils/classification_engine.dart';
import 'package:mama_health/domain/models/blood_pressure_reading.dart';

class BPFormState {
  const BPFormState({
    this.isLoading = false,
    this.saveSuccess = false,
    this.error,
    this.systolicError,
    this.diastolicError,
    this.heartRateError,
    this.liveClassification,
  });

  final bool isLoading;
  final bool saveSuccess;
  final String? error;
  final String? systolicError;
  final String? diastolicError;
  final String? heartRateError;
  final BPClassification? liveClassification;

  BPFormState copyWith({
    bool? isLoading,
    bool? saveSuccess,
    String? error,
    String? systolicError,
    String? diastolicError,
    String? heartRateError,
    BPClassification? liveClassification,
    bool clearErrors = false,
  }) =>
      BPFormState(
        isLoading: isLoading ?? this.isLoading,
        saveSuccess: saveSuccess ?? this.saveSuccess,
        error: clearErrors ? null : error ?? this.error,
        systolicError: clearErrors ? null : systolicError ?? this.systolicError,
        diastolicError:
            clearErrors ? null : diastolicError ?? this.diastolicError,
        heartRateError:
            clearErrors ? null : heartRateError ?? this.heartRateError,
        liveClassification: liveClassification ?? this.liveClassification,
      );
}

class BPFormNotifier extends Notifier<BPFormState> {
  @override
  BPFormState build() => const BPFormState();

  /// Clasificación en tiempo real al cambiar cualquier campo
  void onValuesChanged(String systolicStr, String diastolicStr) {
    final sys = int.tryParse(systolicStr);
    final dia = int.tryParse(diastolicStr);
    if (sys == null || dia == null) return;

    state = state.copyWith(
      liveClassification: ClassificationEngine.classifyBP(sys, dia),
      systolicError: _validateSystolic(sys),
      diastolicError: _validateDiastolic(dia, sys),
    );
  }

  Future<void> save({
    required String systolicStr,
    required String diastolicStr,
    String heartRateStr = '',
    String arm = 'LEFT',
    String notes = '',
  }) async {
    final sys = int.tryParse(systolicStr);
    final dia = int.tryParse(diastolicStr);
    final hr = heartRateStr.isEmpty ? null : int.tryParse(heartRateStr);

    // Validar todos los campos
    final sysError = sys == null
        ? 'Ingresa un número válido'
        : _validateSystolic(sys);
    final diaError = dia == null
        ? 'Ingresa un número válido'
        : _validateDiastolic(dia, sys ?? 0);
    final hrError = heartRateStr.isNotEmpty && hr == null
        ? 'Frecuencia cardíaca inválida'
        : _validateHeartRate(hr);

    if (sysError != null || diaError != null || hrError != null) {
      state = state.copyWith(
        systolicError: sysError,
        diastolicError: diaError,
        heartRateError: hrError,
      );
      return;
    }

    state = state.copyWith(isLoading: true, clearErrors: true);
    try {
      await ref.read(bloodPressureRepositoryProvider).insertReading(
            systolic: sys!,
            diastolic: dia!,
            heartRate: hr,
            arm: arm,
            notes: notes,
          );
      state = state.copyWith(isLoading: false, saveSuccess: true);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  // ── Validaciones ─────────────────────────────────────────────────────────
  String? _validateSystolic(int v) {
    if (v < 50) return 'Valor muy bajo (mín. 50 mmHg)';
    if (v > 300) return 'Valor muy alto (máx. 300 mmHg)';
    if (v >= 180) return '⚠️ Sistólica crítica — considera ir a urgencias';
    return null;
  }

  String? _validateDiastolic(int v, int systolic) {
    if (v < 30) return 'Valor muy bajo (mín. 30 mmHg)';
    if (v > 200) return 'Valor muy alto (máx. 200 mmHg)';
    if (systolic > 0 && v >= systolic) {
      return 'Debe ser menor a la sistólica ($systolic)';
    }
    return null;
  }

  String? _validateHeartRate(int? v) {
    if (v == null) return null;
    if (v < 30) return 'FC muy baja (mín. 30 bpm)';
    if (v > 250) return 'FC muy alta (máx. 250 bpm)';
    return null;
  }
}

final bpFormProvider =
    NotifierProvider<BPFormNotifier, BPFormState>(BPFormNotifier.new);