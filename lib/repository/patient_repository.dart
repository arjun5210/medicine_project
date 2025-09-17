import '../core/api_client.dart';

class PatientRepository {
  final String token;
  PatientRepository(this.token);

  Future<List<Map<String, dynamic>>> getPatients() async {
    final api = ApiClient(token: token);
    final response = await api.get("PatientList");
    final patientList = response["patient"] ?? [];
    return List<Map<String, dynamic>>.from(
      patientList.map((p) {
        p["id"] = p["id"]?.toString() ?? "";
        return p;
      }),
    );
  }

  Future<void> registerPatient(Map<String, dynamic> data) async {
    final api = ApiClient(token: token);

    // Convert treatment lists to comma-separated strings
    if (data.containsKey("male")) {
      data["male"] = (data["male"] as List<dynamic>? ?? []).join(",");
    }
    if (data.containsKey("female")) {
      data["female"] = (data["female"] as List<dynamic>? ?? []).join(",");
    }
    if (data.containsKey("treatments")) {
      data["treatments"] = (data["treatments"] as List<dynamic>? ?? []).join(
        ",",
      );
    }

    // Ensure numeric fields are doubles
    data["total_amount"] = double.tryParse("${data["total_amount"]}") ?? 0.0;
    data["discount_amount"] =
        double.tryParse("${data["discount_amount"]}") ?? 0.0;
    data["advance_amount"] =
        double.tryParse("${data["advance_amount"]}") ?? 0.0;
    data["balance_amount"] =
        double.tryParse("${data["balance_amount"]}") ?? 0.0;

    await api.post("PatientUpdate", data);
  }

  Future<List<Map<String, dynamic>>> getBranches() async {
    final api = ApiClient(token: token);
    final response = await api.get("BranchList");
    final branches = response["branches"] ?? [];
    return List<Map<String, dynamic>>.from(
      branches.map((b) {
        b["id"] = b["id"]?.toString() ?? "";
        return b;
      }),
    );
  }

  Future<List<Map<String, dynamic>>> getTreatments() async {
    final api = ApiClient(token: token);
    final response = await api.get("TreatmentList");
    final treatments = response["treatments"] ?? [];
    return List<Map<String, dynamic>>.from(
      treatments.map((t) {
        t["id"] = t["id"]?.toString() ?? "";
        return t;
      }),
    );
  }
}
