import 'package:flutter/material.dart';
import 'package:pointer_interceptor/pointer_interceptor.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../models/cinema_model.dart';
import '../../models/event_model.dart';

class CreateEventResult {
  const CreateEventResult({required this.title, required this.description, required this.eventType, required this.eventDate, required this.price, this.cinemaId, this.imageUrl});
  final String title;
  final String description;
  final String eventType;
  final DateTime eventDate;
  final double price;
  final int? cinemaId;
  final String? imageUrl;
}

class CreateEventDialog extends StatefulWidget {
  const CreateEventDialog({super.key, required this.cinemas, this.existing});
  final List<CinemaModel> cinemas;
  final EventModel? existing;

  static Future<CreateEventResult?> show(BuildContext context, List<CinemaModel> cinemas, {EventModel? existing}) =>
      showDialog<CreateEventResult>(context: context, builder: (_) => CreateEventDialog(cinemas: cinemas, existing: existing));

  @override
  State<CreateEventDialog> createState() => _CreateEventDialogState();
}

class _CreateEventDialogState extends State<CreateEventDialog> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _priceCtrl = TextEditingController(text: '200');
  final _bannerCtrl = TextEditingController();
  String _type = 'special';
  int? _cinemaId;
  DateTime _selectedDate = DateTime.now().add(const Duration(days: 5));
  TimeOfDay _selectedTime = const TimeOfDay(hour: 19, minute: 30);

  @override
  void initState() {
    super.initState();
    final event = widget.existing;
    if (event == null) {
      if (widget.cinemas.isNotEmpty) _cinemaId = widget.cinemas.first.id;
      return;
    }
    _titleCtrl.text = event.title;
    _descCtrl.text = event.description;
    _priceCtrl.text = event.price.toStringAsFixed(0);
    _type = event.eventType;
    _cinemaId = event.cinemaId;
    _selectedDate = event.eventDate;
    _selectedTime = TimeOfDay.fromDateTime(event.eventDate);
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    _priceCtrl.dispose();
    _bannerCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      // Un evento ya pasado se puede seguir editando.
      firstDate: _selectedDate.isBefore(DateTime.now()) ? _selectedDate : DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null && mounted) setState(() => _selectedDate = picked);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(context: context, initialTime: _selectedTime);
    if (picked != null && mounted) setState(() => _selectedTime = picked);
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop(CreateEventResult(
      title: _titleCtrl.text.trim(),
      description: _descCtrl.text.trim(),
      eventType: _type,
      eventDate: DateTime(_selectedDate.year, _selectedDate.month, _selectedDate.day, _selectedTime.hour, _selectedTime.minute),
      price: double.tryParse(_priceCtrl.text.trim()) ?? 0,
      cinemaId: _cinemaId,
      imageUrl: _bannerCtrl.text.trim(),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final dateLabel = '${_selectedDate.day.toString().padLeft(2, '0')}/${_selectedDate.month.toString().padLeft(2, '0')}/${_selectedDate.year}';
    final timeLabel = '${_selectedTime.hour.toString().padLeft(2, '0')}:${_selectedTime.minute.toString().padLeft(2, '0')} hrs';
    return PointerInterceptor(
      child: AlertDialog(
        backgroundColor: AppColors.darkSurface,
        title: Text(widget.existing == null ? 'Nuevo Evento Especial' : 'Editar evento'),
        content: SizedBox(
          width: 440,
          child: SingleChildScrollView(
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(controller: _titleCtrl, decoration: const InputDecoration(labelText: 'Título del evento'), validator: (v) => (v == null || v.trim().length < 3) ? 'Mínimo 3 caracteres' : null),
                  const SizedBox(height: AppSpacing.sm),
                  DropdownButtonFormField<String>(
                    initialValue: _type,
                    decoration: const InputDecoration(labelText: 'Categoría'),
                    items: const [DropdownMenuItem(value: 'festival', child: Text('Festival')), DropdownMenuItem(value: 'premiere', child: Text('Preestreno')), DropdownMenuItem(value: 'marathon', child: Text('Maratón')), DropdownMenuItem(value: 'special', child: Text('Especial'))],
                    onChanged: (v) => setState(() => _type = v ?? 'special'),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  if (widget.cinemas.isNotEmpty)
                    DropdownButtonFormField<int?>(
                      initialValue: _cinemaId,
                      decoration: const InputDecoration(labelText: 'Sucursal'),
                      items: widget.cinemas.map((c) => DropdownMenuItem<int?>(value: c.id, child: Text(c.name))).toList(),
                      onChanged: (v) => setState(() => _cinemaId = v),
                    ),
                  const SizedBox(height: AppSpacing.sm),
                  Row(children: [
                    Expanded(child: OutlinedButton.icon(onPressed: _pickDate, icon: const Icon(Icons.calendar_today, size: 15), label: Text(dateLabel))),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(child: OutlinedButton.icon(onPressed: _pickTime, icon: const Icon(Icons.access_time, size: 15), label: Text(timeLabel))),
                  ]),
                  const SizedBox(height: AppSpacing.sm),
                  Row(children: [
                    Expanded(child: TextFormField(controller: _priceCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Precio (MXN)'))),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(flex: 2, child: TextFormField(controller: _bannerCtrl, decoration: InputDecoration(labelText: widget.existing == null ? 'URL de banner (opcional)' : 'Nueva URL de banner (vacío = igual)'))),
                  ]),
                  const SizedBox(height: AppSpacing.sm),
                  TextFormField(controller: _descCtrl, maxLines: 3, decoration: const InputDecoration(labelText: 'Descripción'), validator: (v) => (v == null || v.trim().length < 5) ? 'Mínimo 5 caracteres' : null),
                ],
              ),
            ),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancelar')),
          ElevatedButton(onPressed: _submit, child: Text(widget.existing == null ? 'Publicar Evento' : 'Guardar cambios')),
        ],
      ),
    );
  }
}
