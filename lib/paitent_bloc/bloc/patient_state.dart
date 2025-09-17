part of 'patient_bloc.dart';

@immutable
sealed class PatientState {}

final class PatientInitial extends PatientState {}

class PatientLoading extends PatientState {}

class PatientLoaded extends PatientState {
  final List patients;
  PatientLoaded(this.patients);
}

class PatientFailure extends PatientState {
  final String message;
  PatientFailure(this.message);
}

class BranchesLoaded extends PatientState {
  final List branches;
  BranchesLoaded(this.branches);
}

class TreatmentsLoaded extends PatientState {
  final List maleTreatments;
  final List femaleTreatments;

  TreatmentsLoaded({
    required this.maleTreatments,
    required this.femaleTreatments,
  });
}
