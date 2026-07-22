import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../models/tournament.dart';
import '../providers/tournament_provider.dart';

class AddTournamentScreen extends ConsumerStatefulWidget {
  final Tournament? tournament;

  const AddTournamentScreen({
    super.key,
    this.tournament,
  });

  @override
  ConsumerState<AddTournamentScreen> createState() =>
      _AddTournamentScreenState();
}

class _AddTournamentScreenState
    extends ConsumerState<AddTournamentScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController nameController;
  late TextEditingController locationController;
  late TextEditingController dateController;

  @override
  void initState() {
    super.initState();

    nameController = TextEditingController(
      text: widget.tournament?.name ?? "",
    );

    locationController = TextEditingController(
      text: widget.tournament?.location ?? "",
    );

    dateController = TextEditingController(
      text: widget.tournament?.date ?? "",
    );
  }

  @override
  void dispose() {
    nameController.dispose();
    locationController.dispose();
    dateController.dispose();
    super.dispose();
  }

  Future<void> selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2025),
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      dateController.text =
          DateFormat("dd/MM/yyyy").format(picked);
    }
  }

  Future<void> saveTournament() async {
    if (!_formKey.currentState!.validate()) return;

    final tournament = Tournament(
      id: widget.tournament?.id,
      name: nameController.text.trim(),
      location: locationController.text.trim(),
      date: dateController.text.trim(),
    );

    if (widget.tournament == null) {
      await ref
          .read(tournamentProvider.notifier)
          .addTournament(tournament);
    } else {
      await ref
          .read(tournamentProvider.notifier)
          .updateTournament(tournament);
    }

    if (mounted) {
      Navigator.pop(context);
    }
  }

  Widget buildField({
    required TextEditingController controller,
    required String label,
    TextInputType keyboardType = TextInputType.text,
    bool readOnly = false,
    VoidCallback? onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        readOnly: readOnly,
        onTap: onTap,
        validator: (value) {
          if (value == null || value.trim().isEmpty) {
            return "Please enter $label";
          }
          return null;
        },
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(
            label == "Tournament Name"
                ? Icons.emoji_events
                : label == "Location"
                    ? Icons.location_on
                    : Icons.calendar_month,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.tournament != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          isEdit
              ? "Edit Tournament"
              : "Add Tournament",
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(18),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [

              buildField(
                controller: nameController,
                label: "Tournament Name",
              ),

              buildField(
                controller: locationController,
                label: "Location",
              ),

              buildField(
                controller: dateController,
                label: "Date",
                readOnly: true,
                onTap: selectDate,
              ),

              const SizedBox(height: 25),

              SizedBox(
                height: 55,
                child: ElevatedButton.icon(
                  icon: Icon(
                    isEdit
                        ? Icons.save
                        : Icons.add,
                  ),
                  label: Text(
                    isEdit
                        ? "Update Tournament"
                        : "Create Tournament",
                  ),
                  onPressed: saveTournament,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}