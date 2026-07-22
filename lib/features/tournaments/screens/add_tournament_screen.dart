import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/custom_appbar.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_textfield.dart';
import '../../../models/tournament.dart';
import '../../../providers/tournament_provider.dart';

class AddTournamentScreen extends ConsumerStatefulWidget {
  const AddTournamentScreen({super.key});

  @override
  ConsumerState<AddTournamentScreen> createState() =>
      _AddTournamentScreenState();
}

class _AddTournamentScreenState
    extends ConsumerState<AddTournamentScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _locationController = TextEditingController();
  final _dateController = TextEditingController();

  bool _isSaving = false;

  DateTime? _selectedDate;

  @override
  void dispose() {
    _nameController.dispose();
    _locationController.dispose();
    _dateController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
    );

    if (pickedDate != null) {
      setState(() {
        _selectedDate = pickedDate;
        _dateController.text =
            DateFormatter.format(pickedDate);
      });
    }
  }

  Future<void> _saveTournament() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_selectedDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please select a tournament date"),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      final tournament = Tournament(
        name: _nameController.text.trim(),
        location: _locationController.text.trim(),
        date: DateFormatter.databaseFormat(_selectedDate!),
      );

      await ref
          .read(tournamentProvider.notifier)
          .addTournament(tournament);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Tournament created successfully",
          ),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(
        title: "Add Tournament",
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              const CircleAvatar(
                radius: 45,
                child: Icon(
                  Icons.emoji_events,
                  size: 45,
                ),
              ),

              const SizedBox(height: 30),

              CustomTextField(
                controller: _nameController,
                label: "Tournament Name",
                prefixIcon: Icons.emoji_events,
                validator: Validators.validateTournament,
              ),

              const SizedBox(height: 20),

              CustomTextField(
                controller: _locationController,
                label: "Location",
                prefixIcon: Icons.location_on,
                validator: Validators.validateLocation,
              ),

              const SizedBox(height: 20),

              CustomTextField(
                controller: _dateController,
                label: "Tournament Date",
                prefixIcon: Icons.calendar_month,
                readOnly: true,
                onTap: _pickDate,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return "Please select a date";
                  }
                  return null;
                },
              ),

              const SizedBox(height: 40),

              CustomButton(
                text: "Create Tournament",
                icon: Icons.save,
                isLoading: _isSaving,
                onPressed: _saveTournament,
              ),
            ],
          ),
        ),
      ),
    );
  }
}