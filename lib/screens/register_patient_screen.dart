// screens/register_patient_screen.dart
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../paitent_bloc/bloc/patient_bloc.dart';

class RegisterPatientScreen extends StatefulWidget {
  const RegisterPatientScreen({super.key});

  @override
  State<RegisterPatientScreen> createState() => _RegisterPatientScreenState();
}

class _RegisterPatientScreenState extends State<RegisterPatientScreen> {
  final _formKey = GlobalKey<FormState>();
  final Map<String, dynamic> _formData = {
    "name": "",
    "phone": "",
    "address": "",
    "branch": "",
    "location": "",
    "treatments": [],
    "totalAmount": "",
    "discount": "",
    "advance": "",
    "balance": "",
    "payment": "",
    "date": null,
    "time": null,
  };

  List branches = [];
  List<String> maleTreatments = [];
  List<String> femaleTreatments = [];
  final List<String> locations = ["Location A", "Location B", "Location C"];

  DateTime? selectedDate;
  TimeOfDay? selectedTime;

  // Persistent controllers
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _totalAmountController = TextEditingController();
  final TextEditingController _discountController = TextEditingController();
  final TextEditingController _advanceController = TextEditingController();
  final TextEditingController _balanceController = TextEditingController();
  final TextEditingController _dateController = TextEditingController();
  final TextEditingController _timeController = TextEditingController();

  List<Map<String, dynamic>> addedTreatments = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final bloc = context.read<PatientBloc>();
      bloc.add(FetchBranches());
      bloc.add(FetchTreatments());
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _totalAmountController.dispose();
    _discountController.dispose();
    _advanceController.dispose();
    _balanceController.dispose();
    _dateController.dispose();
    _timeController.dispose();
    super.dispose();
  }

  void _submit() async {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();

      // Update _formData from controllers
      _formData["name"] = _nameController.text;
      _formData["phone"] = _phoneController.text;
      _formData["address"] = _addressController.text;
      _formData["totalAmount"] = _totalAmountController.text;
      _formData["discount"] = _discountController.text;
      _formData["advance"] = _advanceController.text;
      _formData["balance"] = _balanceController.text;
      _formData["date"] = _dateController.text;
      _formData["time"] = _timeController.text;
      _formData["treatments"] = addedTreatments;

      context.read<PatientBloc>().add(RegisterPatient(_formData));

      await _generatePDF();
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2022),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        selectedDate = picked;
        _dateController.text = DateFormat("dd/MM/yyyy").format(picked);
      });
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (picked != null) {
      setState(() {
        selectedTime = picked;
        _timeController.text = picked.format(context);
      });
    }
  }

  InputDecoration _inputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      filled: true,
      fillColor: Colors.grey.shade200,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Colors.grey, width: 1),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Colors.green, width: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        actions: [
          InkWell(
            onTap: () async {},
            child: Icon(Icons.notifications_none, color: Colors.black),
          ),
        ],
      ),
      body: BlocConsumer<PatientBloc, PatientState>(
        listener: (context, state) {
          if (state is PatientLoaded) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text("Patient Registered Successfully")),
            );
          } else if (state is PatientFailure) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text("Error: ${state.message}")));
          } else if (state is BranchesLoaded) {
            setState(() => branches = state.branches);
          } else if (state is TreatmentsLoaded) {
            setState(() {
              maleTreatments = List<String>.from(state.maleTreatments);
              femaleTreatments = List<String>.from(state.femaleTreatments);
            });
          }
        },
        builder: (context, state) {
          if (state is PatientLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          return Padding(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: ListView(
                children: [
                  Text(
                    "Register",
                    style: GoogleFonts.manrope(
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Divider(),
                  _buildTextField("Name", _nameController),
                  _buildTextField(
                    "Whatsapp Number",
                    _phoneController,
                    keyboard: TextInputType.phone,
                  ),
                  _buildTextField("Address", _addressController),
                  _buildDropdown(
                    "Location",
                    locations,
                    (val) => _formData["location"] = val,
                  ),
                  _buildDropdown(
                    "Branch",
                    branches.map((b) => b["name"].toString()).toList(),
                    (val) => _formData["branch"] = val,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    "Treatments",
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  ...addedTreatments.map((treatment) {
                    return Card(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(color: Colors.grey.shade300),
                      ),
                      child: ListTile(
                        title: Text(treatment["name"]),
                        subtitle: Row(
                          children: [
                            if (treatment["maleCount"] > 0)
                              Chip(
                                label: Text("Male ${treatment["maleCount"]}"),
                              ),
                            if (treatment["femaleCount"] > 0)
                              Chip(
                                label: Text(
                                  "Female ${treatment["femaleCount"]}",
                                ),
                              ),
                          ],
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.close, color: Colors.red),
                          onPressed: () {
                            setState(() {
                              addedTreatments.remove(treatment);
                            });
                          },
                        ),
                      ),
                    );
                  }),
                  const SizedBox(height: 8),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.grey,
                    ),
                    onPressed: _showAddTreatmentDialog,
                    child: const Text("+ Add Treatments"),
                  ),
                  const SizedBox(height: 16),
                  _buildTextField(
                    "Total Amount",
                    _totalAmountController,
                    keyboard: TextInputType.number,
                  ),
                  _buildTextField(
                    "Discount Amount",
                    _discountController,
                    keyboard: TextInputType.number,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    "Payment Option",
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  Row(
                    children: ["Cash", "Card", "UPI"].map((payment) {
                      return Expanded(
                        child: RadioListTile(
                          title: Text(payment),
                          value: payment,
                          groupValue: _formData["payment"],
                          onChanged: (val) =>
                              setState(() => _formData["payment"] = val),
                        ),
                      );
                    }).toList(),
                  ),
                  _buildTextField(
                    "Advance Amount",
                    _advanceController,
                    keyboard: TextInputType.number,
                  ),
                  _buildTextField(
                    "Balance Amount",
                    _balanceController,
                    keyboard: TextInputType.number,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _dateController,
                    readOnly: true,
                    decoration: _inputDecoration(
                      "Treatment Date",
                    ).copyWith(suffixIcon: const Icon(Icons.calendar_today)),
                    onTap: _pickDate,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _timeController,
                    readOnly: true,
                    decoration: _inputDecoration(
                      "Treatment Time",
                    ).copyWith(suffixIcon: const Icon(Icons.access_time)),
                    onTap: _pickTime,
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Color(0xFF006837),
                      ),
                      onPressed: _submit,
                      child: const Text(
                        "Save",
                        style: TextStyle(fontSize: 16, color: Colors.white),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildTextField(
    String label,
    TextEditingController controller, {
    TextInputType keyboard = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20, top: 20),
      child: TextFormField(
        controller: controller,
        decoration: _inputDecoration(label),
        keyboardType: keyboard,
        validator: (val) => val == null || val.isEmpty ? "Enter $label" : null,
      ),
    );
  }

  Widget _buildDropdown(
    String label,
    List<String> items,
    Function(String?) onChanged,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10, top: 20),
      child: DropdownButtonFormField<String>(
        decoration: _inputDecoration(label),
        items: items
            .map((item) => DropdownMenuItem(value: item, child: Text(item)))
            .toList(),
        onChanged: onChanged,
      ),
    );
  }

  void _showAddTreatmentDialog() {
    String? selectedTreatment;
    int maleCount = 0;
    int femaleCount = 0;

    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Text("Add Treatment"),
          content: StatefulBuilder(
            builder: (context, setStateDialog) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<String>(
                    decoration: _inputDecoration("Select Treatment"),
                    items: [...maleTreatments, ...femaleTreatments]
                        .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                        .toList(),
                    onChanged: (val) {
                      setStateDialog(() {
                        selectedTreatment = val;
                      });
                    },
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          decoration: _inputDecoration("Male Count"),
                          keyboardType: TextInputType.number,
                          onChanged: (val) {
                            maleCount = int.tryParse(val) ?? 0;
                          },
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextFormField(
                          decoration: _inputDecoration("Female Count"),
                          keyboardType: TextInputType.number,
                          onChanged: (val) {
                            femaleCount = int.tryParse(val) ?? 0;
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              );
            },
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () {
                if (selectedTreatment != null) {
                  setState(() {
                    addedTreatments.add({
                      "name": selectedTreatment!,
                      "maleCount": maleCount,
                      "femaleCount": femaleCount,
                    });
                  });
                  Navigator.pop(ctx);
                }
              },
              child: const Text("Add"),
            ),
          ],
        );
      },
    );
  }

  Future<void> _generatePDF() async {
    final pdf = pw.Document();

    final Uint8List logoBytes = await rootBundle
        .load('assets/images/actual_logo.png')
        .then((b) => b.buffer.asUint8List());
    final logo = pw.MemoryImage(logoBytes);

    pdf.addPage(
      pw.MultiPage(
        margin: const pw.EdgeInsets.all(24),
        build: (context) => [
          pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Image(logo, height: 80, width: 80),
              pw.SizedBox(width: 16),
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    "KUMARAKOM",
                    style: pw.TextStyle(
                      fontSize: 20,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                  pw.Text(
                    "Cheepunkal P.O, Kumarakom, Kottayam, Kerala - 686563",
                  ),
                  pw.Text("e-mail: unknowken@gmail.com"),
                  pw.Text("Mob : +91 9876543210 | +91 9876543210"),
                  pw.Text("GST No: 32AABCU9603R1ZW"),
                ],
              ),
            ],
          ),
          pw.SizedBox(height: 20),
          pw.Container(
            width: double.infinity,
            color: PdfColors.green100,
            padding: const pw.EdgeInsets.all(8),
            child: pw.Text(
              "Patient Details",
              style: pw.TextStyle(
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.green900,
              ),
            ),
          ),
          pw.SizedBox(height: 8),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text("Name: ${_formData["name"]}"),
                  pw.Text("Address: ${_formData["address"]}"),
                  pw.Text("WhatsApp: ${_formData["phone"]}"),
                ],
              ),
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    "Booked On: ${DateFormat("dd/MM/yyyy").format(DateTime.now())}",
                  ),
                  pw.Text("Treatment Date: ${_formData["date"] ?? ""}"),
                  pw.Text("Treatment Time: ${_formData["time"] ?? ""}"),
                ],
              ),
            ],
          ),
          pw.SizedBox(height: 20),
          pw.Table(
            border: pw.TableBorder.all(color: PdfColors.grey300),
            columnWidths: {
              0: const pw.FlexColumnWidth(3),
              1: const pw.FlexColumnWidth(2),
              2: const pw.FlexColumnWidth(2),
              3: const pw.FlexColumnWidth(2),
              4: const pw.FlexColumnWidth(2),
            },
            children: [
              pw.TableRow(
                decoration: const pw.BoxDecoration(color: PdfColors.green100),
                children: [
                  _tableHeader("Treatment"),
                  _tableHeader("Price"),
                  _tableHeader("Male"),
                  _tableHeader("Female"),
                  _tableHeader("Total"),
                ],
              ),
              ...addedTreatments.map((t) {
                double price = 230;
                int male = t["maleCount"];
                int female = t["femaleCount"];
                double total = price * (male + female);

                return pw.TableRow(
                  children: [
                    _tableCell(t["name"]),
                    _tableCell("₹$price"),
                    _tableCell("$male"),
                    _tableCell("$female"),
                    _tableCell("₹$total"),
                  ],
                );
              }),
            ],
          ),
          pw.SizedBox(height: 20),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.end,
            children: [
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.end,
                children: [
                  pw.Text(
                    "Total Amount: ₹${_formData["totalAmount"]}",
                    style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                  ),
                  pw.Text("Discount: ₹${_formData["discount"]}"),
                  pw.Text("Advance: ₹${_formData["advance"]}"),
                  pw.Text(
                    "Balance: ₹${_formData["balance"]}",
                    style: pw.TextStyle(
                      fontWeight: pw.FontWeight.bold,
                      color: PdfColors.green900,
                    ),
                  ),
                ],
              ),
            ],
          ),
          pw.SizedBox(height: 30),
          pw.Center(
            child: pw.Column(
              children: [
                pw.Text(
                  "Thank you for choosing us",
                  style: pw.TextStyle(
                    fontSize: 16,
                    fontWeight: pw.FontWeight.bold,
                    color: PdfColors.green,
                  ),
                ),
                pw.SizedBox(height: 4),
                pw.Text(
                  "Your well-being is our commitment, and we're honored you've entrusted us with your health journey",
                  textAlign: pw.TextAlign.center,
                  style: const pw.TextStyle(
                    fontSize: 10,
                    color: PdfColors.grey700,
                  ),
                ),
                pw.SizedBox(height: 20),
                pw.Text(
                  "Love ♥",
                  style: pw.TextStyle(color: PdfColors.grey700),
                ),
              ],
            ),
          ),
        ],
      ),
    );

    await Printing.layoutPdf(onLayout: (format) async => pdf.save());
  }

  pw.Widget _tableHeader(String text) {
    return pw.Padding(
      padding: const pw.EdgeInsets.all(6),
      child: pw.Text(text, style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
    );
  }

  pw.Widget _tableCell(String text) {
    return pw.Padding(
      padding: const pw.EdgeInsets.all(6),
      child: pw.Text(text),
    );
  }
}
