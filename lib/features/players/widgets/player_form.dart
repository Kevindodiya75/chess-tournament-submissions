import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/utils/validators.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_textfield.dart';

class PlayerForm extends StatelessWidget {
  final GlobalKey<FormState> formKey;

  final TextEditingController nameController;
  final TextEditingController ageController;
  final TextEditingController ratingController;

  final String buttonText;
  final IconData buttonIcon;

  final bool isLoading;

  final VoidCallback onSubmit;

  const PlayerForm({
    super.key,
    required this.formKey,
    required this.nameController,
    required this.ageController,
    required this.ratingController,
    required this.buttonText,
    required this.buttonIcon,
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
              Icons.person,
              size: 45,
            ),
          ),

          const SizedBox(height: 30),

          CustomTextField(
            controller: nameController,
            label: "Player Name",
            prefixIcon: Icons.person,
            validator: Validators.validateName,
          ),

          const SizedBox(height: 20),

          TextFormField(
            controller: ageController,
            keyboardType: TextInputType.number,
            validator: Validators.validateAge,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
            ],
            decoration: const InputDecoration(
              labelText: "Age",
              prefixIcon: Icon(Icons.cake),
            ),
          ),

          const SizedBox(height: 20),

          TextFormField(
            controller: ratingController,
            keyboardType: TextInputType.number,
            validator: Validators.validateRating,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
            ],
            decoration: const InputDecoration(
              labelText: "Chess Rating",
              prefixIcon: Icon(Icons.star),
            ),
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