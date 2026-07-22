import 'package:flutter/material.dart';

import '../../../core/utils/validators.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_textfield.dart';

class TournamentForm extends StatelessWidget {
  final GlobalKey<FormState> formKey;

  final TextEditingController nameController;
  final TextEditingController locationController;
  final TextEditingController dateController;

  final String buttonText;
  final IconData buttonIcon;

  final bool isLoading;

  final VoidCallback onDateTap;
  final VoidCallback onSubmit;

  const TournamentForm({
    super.key,
    required this.formKey,
    required this.nameController,
    required this.locationController,
    required this.dateController,
    required this.buttonText,
    required this.buttonIcon,
    required this.onDateTap,
    required this.onSubmit,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return Form(
      key: formKey,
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
            controller: nameController,
            label: "Tournament Name",
            prefixIcon: Icons.emoji_events,
            validator: Validators.validateTournament,
          ),

          const SizedBox(height: 20),

          CustomTextField(
            controller: locationController,
            label: "Location",
            prefixIcon: Icons.location_on,
            validator: Validators.validateLocation,
          ),

          const SizedBox(height: 20),

          CustomTextField(
            controller: dateController,
            label: "Tournament Date",
            prefixIcon: Icons.calendar_month,
            readOnly: true,
            onTap: onDateTap,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return "Please select a tournament date";
              }
              return null;
            },
          ),

          const SizedBox(height: 35),

          CustomButton(
            text: buttonText,
            icon: buttonIcon,
            isLoading: isLoading,
            onPressed: onSubmit,
          ),
        ],
      ),
    );
  }
}