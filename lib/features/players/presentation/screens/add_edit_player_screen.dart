import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../data/models/player_model.dart';
import '../controllers/player_controller.dart';

class AddEditPlayerScreen extends ConsumerStatefulWidget {
  final PlayerModel? player; // Pass existing player data to switch to edit mode

  const AddEditPlayerScreen({super.key, this.player});

  @override
  ConsumerState<AddEditPlayerScreen> createState() => _AddEditPlayerScreenState();
}

class _AddEditPlayerScreenState extends ConsumerState<AddEditPlayerScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _ratingController;

  bool get isEditMode => widget.player != null;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.player?.name ?? '');
    _ratingController = TextEditingController(text: widget.player?.rating.toString() ?? '1200');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _ratingController.dispose();
    super.dispose();
  }

  void _saveForm() async {
    if (!_formKey.currentState!.validate()) return;

    final name = _nameController.text.trim();
    final rating = int.tryParse(_ratingController.text.trim()) ?? 1200;

    if (isEditMode) {
      final updatedPlayer = widget.player!.copyWith(name: name, rating: rating);
      await ref.read(playerControllerProvider.notifier).editPlayer(updatedPlayer);
    } else {
      await ref.read(playerControllerProvider.notifier).addPlayer(name, rating);
    }

    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditMode ? 'Edit Player' : 'Add New Player'),
      ),
      body: Padding(
        padding: EdgeInsets.all(16.w),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Player Name',
                  border: OutlineInputBorder(),
                ),
                validator: (val) => (val == null || val.trim().isEmpty) ? 'Please enter a name' : null,
              ),
              SizedBox(height: 16.h),
              TextFormField(
                controller: _ratingController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Initial Rating',
                  border: OutlineInputBorder(),
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) return 'Please enter a rating';
                  if (int.tryParse(val) == null) return 'Please enter a valid number';
                  return null;
                },
              ),
              SizedBox(height: 24.h),
              ElevatedButton(
                onPressed: _saveForm,
                style: ElevatedButton.styleFrom(
                  padding: EdgeInsets.symmetric(vertical: 14.h),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.r)),
                ),
                child: Text(
                  isEditMode ? 'Update Player' : 'Register Player',
                  style: TextStyle(fontSize: 16.sp),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}