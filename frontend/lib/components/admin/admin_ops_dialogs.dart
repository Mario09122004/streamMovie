import 'package:flutter/material.dart';
import 'package:pointer_interceptor/pointer_interceptor.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../models/cinema_model.dart';
import '../../models/movie_model.dart';

class CreateRoomResult {
  const CreateRoomResult({required this.cinemaId, required this.name, required this.roomType});
  final int cinemaId;
  final String name;
  final String roomType;
}

class CreateRoomDialog extends StatefulWidget {
  const CreateRoomDialog({super.key, required this.cinemas});
  final List<CinemaModel> cinemas;

  static Future<CreateRoomResult?> show(BuildContext context, List<CinemaModel> cinemas) =>
      showDialog<CreateRoomResult>(context: context, builder: (_) => CreateRoomDialog(cinemas: cinemas));

  @override
  State<CreateRoomDialog> createState() => _CreateRoomDialogState();
}

class _CreateRoomDialogState extends State<CreateRoomDialog> {
  final _nameCtrl = TextEditingController();
  late int _cinemaId = widget.cinemas.first.id;
  String _type = 'standard';

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PointerInterceptor(
      child: AlertDialog(
        backgroundColor: AppColors.darkSurface,
        title: const Text('Nueva Sala'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<int>(
              initialValue: _cinemaId,
              decoration: const InputDecoration(labelText: 'Sucursal'),
              items: widget.cinemas.map((c) => DropdownMenuItem(value: c.id, child: Text(c.name))).toList(),
              onChanged: (v) => setState(() => _cinemaId = v ?? _cinemaId),
            ),
            const SizedBox(height: AppSpacing.sm),
            TextField(controller: _nameCtrl, decoration: const InputDecoration(labelText: 'Nombre de sala (ej. Sala 4 VIP)')),
            const SizedBox(height: AppSpacing.sm),
            DropdownButtonFormField<String>(
              initialValue: _type,
              decoration: const InputDecoration(labelText: 'Tipo'),
              items: const [DropdownMenuItem(value: 'standard', child: Text('Tradicional 2D')), DropdownMenuItem(value: 'vip', child: Text('VIP')), DropdownMenuItem(value: 'imax', child: Text('IMAX')), DropdownMenuItem(value: '3d', child: Text('3D'))],
              onChanged: (v) => setState(() => _type = v ?? 'standard'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancelar')),
          ElevatedButton(
            onPressed: () {
              if (_nameCtrl.text.trim().length < 2) return;
              Navigator.of(context).pop(CreateRoomResult(cinemaId: _cinemaId, name: _nameCtrl.text.trim(), roomType: _type));
            },
            child: const Text('Crear Sala'),
          ),
        ],
      ),
    );
  }
}

class CreateShowtimeResult {
  const CreateShowtimeResult({required this.movieId, required this.roomId, required this.startsAt, required this.language, required this.format, required this.price});
  final int movieId;
  final int roomId;
  final DateTime startsAt;
  final String language;
  final String format;
  final double price;
}

class CreateShowtimeDialog extends StatefulWidget {
  const CreateShowtimeDialog({super.key, required this.movies, required this.rooms});
  final List<MovieModel> movies;
  final List<RoomModel> rooms;

  static Future<CreateShowtimeResult?> show(BuildContext context, List<MovieModel> movies, List<RoomModel> rooms) =>
      showDialog<CreateShowtimeResult>(context: context, builder: (_) => CreateShowtimeDialog(movies: movies, rooms: rooms));

  @override
  State<CreateShowtimeDialog> createState() => _CreateShowtimeDialogState();
}

class _CreateShowtimeDialogState extends State<CreateShowtimeDialog> {
  final _priceCtrl = TextEditingController(text: '95');
  late int _movieId = widget.movies.first.id;
  late int _roomId = widget.rooms.first.id;
  String _lang = 'SUB';
  String _format = '2D';
  DateTime _date = DateTime.now().add(const Duration(days: 1));
  TimeOfDay _time = const TimeOfDay(hour: 18, minute: 0);

  @override
  void dispose() {
    _priceCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDateTime() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 60)),
    );
    if (d == null || !mounted) return;
    final t = await showTimePicker(context: context, initialTime: _time);
    if (!mounted) return;
    setState(() {
      _date = d;
      if (t != null) _time = t;
    });
  }

  @override
  Widget build(BuildContext context) {
    final dtLabel = '${_date.day}/${_date.month} · ${_time.hour.toString().padLeft(2, '0')}:${_time.minute.toString().padLeft(2, '0')}';
    return PointerInterceptor(
      child: AlertDialog(
        backgroundColor: AppColors.darkSurface,
        title: const Text('Nueva Función'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<int>(
                initialValue: _movieId,
                decoration: const InputDecoration(labelText: 'Película'),
                items: widget.movies.map((m) => DropdownMenuItem(value: m.id, child: Text(m.title, overflow: TextOverflow.ellipsis))).toList(),
                onChanged: (v) => setState(() => _movieId = v ?? _movieId),
              ),
              const SizedBox(height: AppSpacing.sm),
              DropdownButtonFormField<int>(
                initialValue: _roomId,
                decoration: const InputDecoration(labelText: 'Sala'),
                items: widget.rooms.map((r) => DropdownMenuItem(value: r.id, child: Text('${r.name} (${r.roomType})'))).toList(),
                onChanged: (v) => setState(() => _roomId = v ?? _roomId),
              ),
              const SizedBox(height: AppSpacing.sm),
              Row(children: [
                Expanded(child: DropdownButtonFormField<String>(initialValue: _lang, decoration: const InputDecoration(labelText: 'Idioma'), items: const [DropdownMenuItem(value: 'SUB', child: Text('SUB')), DropdownMenuItem(value: 'DOB', child: Text('DOB'))], onChanged: (v) => setState(() => _lang = v ?? 'SUB'))),
                const SizedBox(width: AppSpacing.sm),
                Expanded(child: DropdownButtonFormField<String>(initialValue: _format, decoration: const InputDecoration(labelText: 'Formato'), items: const [DropdownMenuItem(value: '2D', child: Text('2D')), DropdownMenuItem(value: '3D', child: Text('3D')), DropdownMenuItem(value: 'IMAX', child: Text('IMAX')), DropdownMenuItem(value: 'VIP', child: Text('VIP'))], onChanged: (v) => setState(() => _format = v ?? '2D'))),
              ]),
              const SizedBox(height: AppSpacing.sm),
              Row(children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _pickDateTime,
                    icon: const Icon(Icons.schedule, size: 15),
                    label: Text(dtLabel),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(child: TextField(controller: _priceCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Precio MXN'))),
              ]),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancelar')),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(CreateShowtimeResult(movieId: _movieId, roomId: _roomId, startsAt: DateTime(_date.year, _date.month, _date.day, _time.hour, _time.minute), language: _lang, format: _format, price: double.tryParse(_priceCtrl.text.trim()) ?? 95)),
            child: const Text('Crear Función'),
          ),
        ],
      ),
    );
  }
}
