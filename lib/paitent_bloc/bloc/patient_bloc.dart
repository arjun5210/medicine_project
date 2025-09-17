import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';
import 'package:noviindusproject/repository/patient_repository.dart';

part 'patient_event.dart';
part 'patient_state.dart';

class PatientBloc extends Bloc<PatientEvent, PatientState> {
  final PatientRepository repository;
  PatientBloc(this.repository) : super(PatientInitial()) {
    on<PatientEvent>((event, emit) {
      // TODO: implement event handler
    });
    on<FetchPatients>((event, emit) async {
      emit(PatientLoading());
      try {
        final patients = await repository.getPatients();
        emit(PatientLoaded(patients));
      } catch (e) {
        emit(PatientFailure(e.toString()));
      }
    });
    on<RegisterPatient>((event, emit) async {
      emit(PatientLoading());
      try {
        await repository.registerPatient(event.data);
        final patients = await repository.getPatients();
        emit(PatientLoaded(patients));
      } catch (e) {
        emit(PatientFailure(e.toString()));
      }
    });
    on<FetchBranches>((event, emit) async {
      emit(PatientLoading());
      try {
        final branches = await repository.getBranches();
        emit(BranchesLoaded(branches));
      } catch (e) {
        emit(PatientFailure(e.toString()));
      }
    });
    on<FetchTreatments>((event, emit) async {
      emit(PatientLoading());
      try {
        final treatments = await repository.getTreatments();

        // Suppose your API returns a `gender` field
        final male = treatments.where((t) => t["gender"] == "male").toList();
        final female = treatments
            .where((t) => t["gender"] == "female")
            .toList();

        emit(TreatmentsLoaded(maleTreatments: male, femaleTreatments: female));
      } catch (e) {
        emit(PatientFailure(e.toString()));
      }
    });
  }
}
