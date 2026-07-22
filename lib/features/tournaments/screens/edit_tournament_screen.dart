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

class EditTournamentScreen extends ConsumerStatefulWidget {
  final Tournament tournament;

  const EditTournamentScreen({
    super.key,
    required this.tournament,
  });

  @override
  ConsumerState<EditTournamentScreen> createState() =>
      _EditTournamentScreenState();
}

class _EditTournamentScreenState
    extends ConsumerState<EditTournamentScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _locationController;
  late final TextEditingController _dateController;

  bool _isUpdating = false;

  late DateTime _selectedDate;

  @override
  void initState() {
    super.initState();

    _selectedDate = DateFormatter.parse(widget.tournament.date);

    _nameController = TextEditingController(
      text: widget.tournament.name,
    );

    _locationController = TextEditingController(
      text: widget.tournament.location,
    );

    _dateController = TextEditingController(
      text: DateFormatter.format(_selectedDate),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _locationController.dispose();
    _dateController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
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

  Future<void> _updateTournament() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isUpdating = true;
    });

    try {
      final updatedTournament = widget.tournament.copyWith(
        name: _nameController.text.trim(),
        location: _locationController.text.trim(),
        date: DateFormatter.databaseFormat(
          _selectedDate,
        ),
      );

      await ref
          .read(tournamentProvider.notifier)
          .updateTournament(updatedTournament);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Colors.green,
          content: Text(
            "Tournament updated successfully",
          ),
        ),
      );

      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red,
          content: Text(e.toString()),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isUpdating = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(
        title: AppStrings.editTournament,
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
                  Icons.edit_calendar,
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
                prefixIcon: Icons.calendar_today,
                readOnly: true,
                onTap: _pickDate,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return "Please select tournament date";
                  }
                  return null;
                },
              ),

              const SizedBox(height: 40),

              CustomButton(
                text: "Update Tournament",
                icon: Icons.save,
                isLoading: _isUpdating,
                onPressed: _updateTournament,
              ),
            ],
          ),
        ),
      ),
    );
  }
}