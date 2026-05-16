import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mama_health/core/providers/providers.dart';

class ProfileFormState {
  const ProfileFormState({
    this.isLoading = false,
    this.saveSuccess = false,
    this.error,
    this.nameError,
    this.dateError,
  });
  final bool isLoading;
  final bool saveSuccess;
  final String? error;
  final String? nameError;
  final String? dateError;

  ProfileFormState copyWith({
    bool? isLoading,
    bool? saveSuccess,
    String? error,
    String? nameError,
    String? dateError,
    bool clearErrors = false,
  }) =>
      ProfileFormState(
        isLoading: isLoading ?? this.isLoading,
        saveSuccess: saveSuccess ?? this.saveSuccess,
        error: clearErrors ? null : error ?? this.error,
        nameError: clearErrors ? null : nameError,
        dateError: clearErrors ? null : dateError,
      );
}

class ProfileFormNotifier extends Notifier<ProfileFormState> {
  @override
  ProfileFormState build() => const ProfileFormState();

  Future<void> save({
    required String name,
    required DateTime? pregnancyStartDate,
    String doctorName = '',
    String doctorPhone = '',
    double targetGlucoseFasting = 95.0,
    double targetGlucosePostMeal = 120.0,
    int targetSystolicMax = 140,
    int targetDiastolicMax = 90,
  }) async {
    // Validaciones
    final nameError =
        name.trim().isEmpty ? 'El nombre es obligatorio' : null;
    final dateError =
        pregnancyStartDate == null ? 'Selecciona la fecha' : null;

    if (nameError != null || dateError != null) {
      state = state.copyWith(nameError: nameError, dateError: dateError);
      return;
    }

    state = state.copyWith(isLoading: true, clearErrors: true);
    try {
      await ref.read(profileRepositoryProvider).saveProfile(
            name: name.trim(),
            pregnancyStartDate: pregnancyStartDate!,
            doctorName: doctorName.trim(),
            doctorPhone: doctorPhone.trim(),
            targetGlucoseFasting: targetGlucoseFasting,
            targetGlucosePostMeal: targetGlucosePostMeal,
            targetSystolicMax: targetSystolicMax,
            targetDiastolicMax: targetDiastolicMax,
          );
      state = state.copyWith(isLoading: false, saveSuccess: true);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }
}

final profileFormProvider =
    NotifierProvider<ProfileFormNotifier, ProfileFormState>(
  ProfileFormNotifier.new,
);