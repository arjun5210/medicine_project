part of 'patient_bloc.dart';

@immutable
sealed class PatientEvent {}

class FetchPatients extends PatientEvent {}

class RegisterPatient extends PatientEvent {
  final Map<String, dynamic> data;
  RegisterPatient(this.data);
}

class FetchBranches extends PatientEvent {}

class FetchTreatments extends PatientEvent {}
