// screens/patient_list_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:noviindusproject/paitent_bloc/bloc/patient_bloc.dart';
import 'package:noviindusproject/screens/login_screen.dart';
import 'package:noviindusproject/screens/register_patient_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../repository/patient_repository.dart';

class PatientListScreen extends StatelessWidget {
  PatientListScreen({super.key});
  Future<void> _logout(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove("authToken");

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          PatientBloc(context.read<PatientRepository>())..add(FetchPatients()),
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          automaticallyImplyLeading: true,
          iconTheme: const IconThemeData(color: Colors.black),
          title: IconButton(onPressed: () {}, icon: Icon(Icons.arrow_back)),
          actions: [
            Padding(
              padding: EdgeInsets.only(right: 16.0),
              child: InkWell(
                onTap: () async {
                  // await _logout(context);
                },
                child: Icon(Icons.notifications_none, color: Colors.black),
              ),
            ),
          ],
        ),
        body: BlocBuilder<PatientBloc, PatientState>(
          builder: (context, state) {
            if (state is PatientLoading) {
              return const Center(child: CircularProgressIndicator());
            } else if (state is PatientLoaded) {
              if (state.patients.isEmpty) {
                return const Center(child: Text("No patients found"));
              }

              return Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                decoration: InputDecoration(
                                  hintText: "Search for treatments",
                                  hintStyle: const TextStyle(fontSize: 14),
                                  prefixIcon: const Icon(
                                    Icons.search,
                                    size: 20,
                                  ),
                                  filled: true,
                                  fillColor: Color.fromRGBO(
                                    230,
                                    227,
                                    227,
                                    0.247,
                                  ),
                                  contentPadding: const EdgeInsets.symmetric(
                                    vertical: 0,
                                  ),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(8),
                                    borderSide: BorderSide.none,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),

                            Container(
                              height: 40,
                              width: 80,
                              child: Center(
                                child: Text(
                                  "Search",
                                  style: GoogleFonts.aBeeZee(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(10),
                                color: Color(0xFF006837),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 20),

                        Padding(
                          padding: const EdgeInsets.only(left: 5),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                "Sort by :",
                                style: GoogleFonts.aBeeZee(fontSize: 18),
                              ),
                              Container(
                                width: 150,
                                height: 38,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                ),
                                decoration: BoxDecoration(
                                  color: Color.fromRGBO(230, 227, 227, 0.247),
                                  borderRadius: BorderRadius.circular(30),
                                  border: Border.all(
                                    color: const Color.fromARGB(
                                      255,
                                      226,
                                      222,
                                      222,
                                    ),
                                  ),
                                ),
                                child: DropdownButton<String>(
                                  value: "Date",
                                  underline: const SizedBox(),
                                  isExpanded: true,
                                  items: [
                                    DropdownMenuItem(
                                      value: "Date",
                                      child: Text(
                                        "Date",
                                        style: GoogleFonts.aBeeZee(
                                          fontSize: 18,
                                        ),
                                      ),
                                    ),
                                    DropdownMenuItem(
                                      value: "Name",
                                      child: Text("Name"),
                                    ),
                                  ],
                                  onChanged: (_) {},
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 10),
                        Divider(),
                      ],
                    ),
                  ),

                  Expanded(
                    child: RefreshIndicator(
                      onRefresh: () async {
                        context.read<PatientBloc>().add(FetchPatients());
                      },
                      child: ListView.builder(
                        padding: const EdgeInsets.only(bottom: 80),
                        itemCount: state.patients.length,
                        itemBuilder: (context, index) {
                          final p = state.patients[index];
                          return Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            child: Container(
                              decoration: BoxDecoration(
                                color: Color.fromRGBO(199, 197, 197, 0.247),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(12),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      "${index + 1}. ${(p["name"] ?? "Unknown").toString().toUpperCase()}",
                                      style: GoogleFonts.aBeeZee(
                                        fontSize: 22,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),

                                    const SizedBox(height: 4),
                                    Padding(
                                      padding: const EdgeInsets.only(left: 20),
                                      child: Text(
                                        "Couple Combo Package (Rejuven..)",
                                        style: GoogleFonts.aBeeZee(
                                          fontSize: 18,
                                          color: Colors.grey,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Padding(
                                      padding: const EdgeInsets.only(left: 20),
                                      child: Row(
                                        children: [
                                          Icon(
                                            Icons.calendar_today,
                                            size: 16,
                                            color: Colors.red,
                                          ),
                                          SizedBox(width: 4),
                                          Text(
                                            "31/01/2024",
                                            style: GoogleFonts.manrope(
                                              fontSize: 15,
                                              color: Colors.grey,
                                            ),
                                          ),
                                          SizedBox(width: 12),
                                          Icon(
                                            Icons.person,
                                            size: 16,
                                            color: Colors.red,
                                          ),
                                          SizedBox(width: 4),
                                          Text(
                                            "Jithesh",
                                            style: GoogleFonts.manrope(
                                              fontSize: 15,
                                              color: Colors.grey,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    SizedBox(height: 10),
                                    Divider(),

                                    const SizedBox(height: 8),
                                    Align(
                                      alignment: Alignment.centerRight,
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Padding(
                                            padding: const EdgeInsets.only(
                                              left: 21,
                                            ),
                                            child: Text(
                                              "View Booking details",
                                              style: GoogleFonts.aBeeZee(
                                                fontSize: 18,
                                              ),
                                            ),
                                          ),
                                          Icon(
                                            Icons.arrow_forward_ios,
                                            size: 16,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ],
              );
            } else if (state is PatientFailure) {
              return Center(child: Text("Error: ${state.message}"));
            }
            return const SizedBox();
          },
        ),
        bottomNavigationBar: Padding(
          padding: const EdgeInsets.all(16),
          child: SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: () {
                // Navigator.of(context).push(
                //   MaterialPageRoute(
                //     builder: (context) {
                //       return RegisterPatientScreen();
                //     },
                //   ),
                // );
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => BlocProvider.value(
                      value: context.read<PatientBloc>(),
                      child: RegisterPatientScreen(),
                    ),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Color(0xFF006837),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: Text(
                "Register Now",
                style: GoogleFonts.aBeeZee(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
