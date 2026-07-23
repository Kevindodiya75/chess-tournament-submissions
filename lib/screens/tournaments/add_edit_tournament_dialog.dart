import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../models/tournament.dart';
import '../../providers/tournament_provider.dart';

class AddEditTournamentDialog extends ConsumerStatefulWidget {
  final Tournament? tournament;
  const AddEditTournamentDialog({super.key, this.tournament});

  @override
  ConsumerState<AddEditTournamentDialog> createState() => _AddEditTournamentDialogState();
}

class _AddEditTournamentDialogState extends ConsumerState<AddEditTournamentDialog> {
  late final TextEditingController _nameController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.tournament?.name ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) return;

    final notifier = ref.read(tournamentListProvider.notifier);

    if (widget.tournament == null) {
      await notifier.addTournament(Tournament(
        name: name,
        createdDate: DateFormat('dd-MM-yyyy').format(DateTime.now()),
      ));
    } else {
      await notifier.updateTournament(widget.tournament!.copyWith(name: name));
    }

    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.tournament != null;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 24),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              isEdit ? 'Edit tournament' : 'New tournament',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            const Text('Tournament name'),
            const SizedBox(height: 6),
            TextField(
              controller: _nameController,
              autofocus: true,
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.emoji_events_outlined),
                hintText: 'e.g. Summer Chess Open',
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _save,
                child: Text(isEdit ? 'Save' : 'Add'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
