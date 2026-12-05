import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../models/genre_model.dart';
import '../../models/user_model.dart';

Future<({String fullName, String phone, List<int> genres})?> showEditProfileDialog(
  BuildContext context, {
  required UserModel user,
  required List<GenreModel> availableGenres,
}) async {
  final nameCtrl = TextEditingController(text: user.fullName ?? '');
  final phoneCtrl = TextEditingController(text: user.phone ?? '');
  final selected = Set<int>.from(user.preferredGenres);

  final saved = await showDialog<bool>(
    context: context,
    builder: (dlgCtx) => StatefulBuilder(
      builder: (ctx, setDlgState) => AlertDialog(
        title: const Text('Editar Perfil'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Nombre')),
              const SizedBox(height: AppSpacing.md),
              TextField(controller: phoneCtrl, decoration: const InputDecoration(labelText: 'Teléfono')),
              const SizedBox(height: AppSpacing.md),
              Wrap(
                spacing: AppSpacing.xs,
                children: availableGenres
                    .map((g) => FilterChip(
                          label: Text(g.name),
                          selected: selected.contains(g.id),
                          onSelected: (v) => setDlgState(() => v ? selected.add(g.id) : selected.remove(g.id)),
                        ))
                    .toList(),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(dlgCtx).pop(false), child: const Text('Cancelar')),
          ElevatedButton(onPressed: () => Navigator.of(dlgCtx).pop(true), child: const Text('Guardar')),
        ],
      ),
    ),
  );

  if (saved != true) return null;
  return (fullName: nameCtrl.text.trim(), phone: phoneCtrl.text.trim(), genres: selected.toList());
}

