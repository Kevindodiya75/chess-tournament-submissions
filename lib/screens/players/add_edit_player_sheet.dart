import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/player.dart';
import '../../providers/player_provider.dart';
import '../../theme/app_theme.dart';

class AddEditPlayerSheet extends ConsumerStatefulWidget {
  final Player? player;
  const AddEditPlayerSheet({super.key, this.player});

  @override
  ConsumerState<AddEditPlayerSheet> createState() => _AddEditPlayerSheetState();
}

class _AddEditPlayerSheetState extends ConsumerState<AddEditPlayerSheet> {
  late final TextEditingController _nameController;
  late final TextEditingController _eloController;
  late final TextEditingController _birthController;
  late final TextEditingController _phoneController;
  late final TextEditingController _addressController;

  @override
  void initState() {
    super.initState();
    final p = widget.player;
    _nameController = TextEditingController(text: p?.name ?? '');
    _eloController = TextEditingController(text: (p?.elo ?? 900).toString());
    _birthController = TextEditingController(text: p?.birth ?? '');
    _phoneController = TextEditingController(text: p?.phone ?? '');
    _addressController = TextEditingController(text: p?.address ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _eloController.dispose();
    _birthController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  bool get _isValid => _nameController.text.trim().isNotEmpty;

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(2000),
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      final formatted =
          '${picked.day.toString().padLeft(2, '0')}-${picked.month.toString().padLeft(2, '0')}-${picked.year}';
      setState(() => _birthController.text = formatted);
    }
  }

  Future<void> _save() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) return;

    final elo = int.tryParse(_eloController.text.trim()) ?? 900;
    final notifier = ref.read(playerListProvider.notifier);

    final player = Player(
      id: widget.player?.id,
      name: name,
      elo: elo,
      birth: _birthController.text.trim().isEmpty ? null : _birthController.text.trim(),
      phone: _phoneController.text.trim().isEmpty ? null : _phoneController.text.trim(),
      address: _addressController.text.trim().isEmpty ? null : _addressController.text.trim(),
    );

    if (widget.player == null) {
      await notifier.addPlayer(player);
    } else {
      await notifier.updatePlayer(player);
    }

    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.player != null;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: DraggableScrollableSheet(
        initialChildSize: 0.85,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        expand: false,
        builder: (context, scrollController) {
          return Column(
            children: [
              // Green header, exactly like screenshot 3: title + subtitle + close button
              Container(
                padding: const EdgeInsets.all(20),
                decoration: const BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isEdit ? 'Edit player' : 'Add player',
                            style: const TextStyle(
                                color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Created players are saved locally so you can reuse them later.',
                            style: TextStyle(color: Colors.white70),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close, color: Colors.white),
                      style: IconButton.styleFrom(backgroundColor: Colors.white24),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  controller: scrollController,
                  padding: const EdgeInsets.all(20),
                  children: [
                    const Text('Player name', style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _nameController,
                      onChanged: (_) => setState(() {}),
                      decoration: const InputDecoration(prefixIcon: Icon(Icons.person_outline)),
                    ),
                    const SizedBox(height: 16),
                    const Text('Elo', style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _eloController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(prefixIcon: Icon(Icons.bar_chart)),
                    ),
                    const SizedBox(height: 16),
                    const Text('Birth', style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _birthController,
                      readOnly: true,
                      onTap: _pickDate,
                      decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.calendar_today_outlined),
                        hintText: 'DD-MM-YYYY',
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text('Phone', style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(prefixIcon: Icon(Icons.phone_outlined)),
                    ),
                    const SizedBox(height: 16),
                    const Text('Address', style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _addressController,
                      decoration: const InputDecoration(prefixIcon: Icon(Icons.location_on_outlined)),
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _isValid ? _save : null,
                        child: Text(isEdit ? 'Save' : 'Add'),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
