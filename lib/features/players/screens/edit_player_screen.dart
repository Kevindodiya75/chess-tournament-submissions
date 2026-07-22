import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/custom_appbar.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_textfield.dart';
import '../../../models/player.dart';
import '../../../providers/player_provider.dart';

class EditPlayerScreen extends ConsumerStatefulWidget {
  final Player player;

  const EditPlayerScreen({
    super.key,
    required this.player,
  });

  @override
  ConsumerState<EditPlayerScreen> createState() =>
      _EditPlayerScreenState();
}

class _EditPlayerScreenState
    extends ConsumerState<EditPlayerScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _ageController;
  late final TextEditingController _ratingController;

  bool _isUpdating = false;

  @override
  void initState() {
    super.initState();

    _nameController = TextEditingController(
      text: widget.player.name,
    );

    _ageController = TextEditingController(
      text: widget.player.age.toString(),
    );

    _ratingController = TextEditingController(
      text: widget.player.rating.toString(),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    _ratingController.dispose();
    super.dispose();
  }

  Future<void> _updatePlayer() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isUpdating = true;
    });

    try {
      final updatedPlayer = widget.player.copyWith(
        name: _nameController.text.trim(),
        age: int.parse(_ageController.text.trim()),
        rating: int.parse(_ratingController.text.trim()),
      );

      await ref
          .read(playerProvider.notifier)
          .updatePlayer(updatedPlayer);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Player updated successfully",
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
          _isUpdating = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(
        title: AppStrings.editPlayer,
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),

        child: Form(
          key: _formKey,

          child: Column(
            children: [

              const SizedBox(height: 20),

              const CircleAvatar(
                radius: 45,
                child: Icon(
                  Icons.edit,
                  size: 45,
                ),
              ),

              const SizedBox(height: 30),

              CustomTextField(
                controller: _nameController,
                label: "Player Name",
                prefixIcon: Icons.person,
                validator: Validators.validateName,
              ),

              const SizedBox(height: 20),

              TextFormField(
                controller: _ageController,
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
                controller: _ratingController,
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

              const SizedBox(height: 40),

              CustomButton(
                text: "Update Player",
                icon: Icons.save,
                isLoading: _isUpdating,
                onPressed: _updatePlayer,
              ),
            ],
          ),
        ),
      ),
    );
  }
}