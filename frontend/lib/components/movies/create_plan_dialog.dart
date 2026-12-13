import 'package:flutter/material.dart';
import 'package:pointer_interceptor/pointer_interceptor.dart';

import '../../models/showtime_model.dart';

/// Devuelve los ids de las 2 a 5 funciones que entran a votación.
class CreatePlanDialog extends StatefulWidget {
  const CreatePlanDialog({super.key, required this.showtimes});

  final List<ShowtimeModel> showtimes;

  static Future<List<int>?> show(BuildContext context, List<ShowtimeModel> showtimes) =>
      showDialog<List<int>>(context: context, builder: (_) => CreatePlanDialog(showtimes: showtimes));

  @override
  State<CreatePlanDialog> createState() => _CreatePlanDialogState();
}

class _CreatePlanDialogState extends State<CreatePlanDialog> {
  final _selected = <int>{};

  String _label(ShowtimeModel st) {
    final date = st.startsAt.toLocal();
    String two(int value) => value.toString().padLeft(2, '0');
    final place = st.room?.cinema?.name ?? st.room?.name ?? '';
    return '${two(date.day)}/${two(date.month)} ${two(date.hour)}:${two(date.minute)} · ${st.format} ${st.language} · $place';
  }

  @override
  Widget build(BuildContext context) {
    return PointerInterceptor(
      child: AlertDialog(
        title: const Text('Elige de 2 a 5 horarios'),
        content: SizedBox(
          width: 440,
          child: ListView(
            shrinkWrap: true,
            children: widget.showtimes
                .map(
                  (st) => CheckboxListTile(
                    dense: true,
                    title: Text(_label(st)),
                    value: _selected.contains(st.id),
                    // Con 5 marcadas solo se puede desmarcar.
                    onChanged: _selected.length >= 5 && !_selected.contains(st.id)
                        ? null
                        : (checked) => setState(
                              () => checked == true ? _selected.add(st.id) : _selected.remove(st.id),
                            ),
                  ),
                )
                .toList(),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancelar')),
          ElevatedButton(
            onPressed: _selected.length < 2 ? null : () => Navigator.of(context).pop(_selected.toList()),
            child: const Text('Crear plan'),
          ),
        ],
      ),
    );
  }
}
