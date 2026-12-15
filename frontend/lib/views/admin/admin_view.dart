import 'package:flutter/material.dart';

import '../../components/admin/admin_ops_dialogs.dart';
import '../../components/admin/admin_qr_scanner_dialog.dart';
import '../../components/common/admin_kpi_card.dart';
import '../../components/common/app_primary_button.dart';
import '../../components/common/authenticated_page_scaffold.dart';
import '../../components/common/loading_indicator.dart';
import '../../components/common/max_width_container.dart';
import '../../components/events/create_event_dialog.dart';
import '../../controllers/admin_controller.dart';
import '../../core/app_scope.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../models/event_model.dart';
import '../../models/movie_model.dart';
import '../../models/coupon_model.dart';

class AdminView extends StatefulWidget {
  const AdminView({super.key, this.standalone = false});

  final bool standalone;

  @override
  State<AdminView> createState() => _AdminViewState();
}

class _AdminViewState extends State<AdminView> {
  final _queryCtrl = TextEditingController();
  bool _loaded = false;

  Future<void> _couponForm(BuildContext context, AdminController admin, [CouponModel? existing]) async {
    final code = TextEditingController(text: existing?.code ?? '');
    final value = TextEditingController(text: existing == null ? '' : '${existing.value}');
    final minimum = TextEditingController(text: existing == null ? '0' : '${existing.minimumPurchase}');
    final maxUses = TextEditingController(text: existing?.maxUses == null ? '' : '${existing!.maxUses}');
    var type = existing?.type ?? 'percentage';
    var isActive = existing?.isActive ?? true;
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (ctx) => StatefulBuilder(builder: (_, setState) => AlertDialog(
        title: Text(existing == null ? 'Nuevo cupón' : 'Editar cupón'),
        content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(controller: code, decoration: const InputDecoration(labelText: 'Código')),
          DropdownButtonFormField<String>(value: type, items: const [
            DropdownMenuItem(value: 'percentage', child: Text('Porcentaje')),
            DropdownMenuItem(value: 'fixed', child: Text('Monto fijo')),
          ], onChanged: (v) => setState(() => type = v ?? type)),
          TextField(controller: value, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Valor')),
          TextField(controller: minimum, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Compra mínima')),
          TextField(controller: maxUses, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Usos máximos (opcional)')),
          CheckboxListTile(value: isActive, contentPadding: EdgeInsets.zero, title: const Text('Promoción activa'), onChanged: (v) => setState(() => isActive = v ?? true)),
        ])),
        actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')), FilledButton(onPressed: () => Navigator.pop(ctx, {
          'code': code.text, 'type': type, 'value': double.tryParse(value.text) ?? 0,
          'minimumPurchase': double.tryParse(minimum.text) ?? 0,
          'maxUses': maxUses.text.trim().isEmpty ? null : int.tryParse(maxUses.text),
          'isActive': isActive,
        }), child: const Text('Guardar'))],
      )),
    );
    if (result != null && mounted) {
      final error = await admin.saveCoupon(id: existing?.id, payload: result);
      if (error != null && mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error)));
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_loaded) {
      _loaded = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        AppScope.of(context).adminController.loadStats();
      });
    }
  }

  @override
  void dispose() {
    _queryCtrl.dispose();
    super.dispose();
  }

  Future<void> _importMovie(TmdbPreviewModel item, String status) async {
    final deps = AppScope.of(context);
    final err = await deps.adminController.importMovie(item.tmdbId, status);
    await deps.moviesController.loadInitialCatalog();
    await deps.notificationsController.loadNotifications();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(err ?? '"${item.title}" importada ($status).')),
    );
  }

  Future<void> _runCatalogAction(Future<String?> Function() action) async {
    final deps = AppScope.of(context);
    final err = await action();
    if (!mounted) return;
    await deps.moviesController.loadInitialCatalog();
    await deps.notificationsController.loadNotifications();
    if (err != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err)));
    }
  }

  Future<void> _confirmDelete(
    String title,
    Future<String?> Function() delete, {
    String warning =
        'No se puede deshacer. Si la película tiene reservas, se archivará para conservar los boletos.',
  }) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('¿Eliminar "$title"?'),
        content: Text(warning),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) await _runCatalogAction(delete);
  }

  Future<void> _showEventForm(BuildContext context, AdminController admin, [EventModel? existing]) async {
    final eventsCtrl = AppScope.of(context).eventsController;
    if (eventsCtrl.cinemas.isEmpty) {
      await eventsCtrl.loadCinemas();
    }
    if (!context.mounted) return;
    final res = await CreateEventDialog.show(context, eventsCtrl.cinemas, existing: existing);
    if (res == null || !context.mounted) return;
    final err = await admin.saveEvent(
      id: existing?.id,
      title: res.title,
      description: res.description,
      eventType: res.eventType,
      eventDate: res.eventDate,
      price: res.price,
      cinemaId: res.cinemaId,
      imageUrl: res.imageUrl,
    );
    if (err == null) {
      await eventsCtrl.loadEvents(type: eventsCtrl.selectedType);
      if (context.mounted) {
        await AppScope.of(context).notificationsController.loadNotifications();
      }
    }
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(err ?? (existing == null ? 'Evento publicado y notificación enviada.' : 'Evento actualizado.')),
        ),
      );
    }
  }

  Future<void> _showCreateRoom(BuildContext context, dynamic admin) async {
    final eventsCtrl = AppScope.of(context).eventsController;
    if (eventsCtrl.cinemas.isEmpty) await eventsCtrl.loadCinemas();
    if (!context.mounted) return;
    if (eventsCtrl.cinemas.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(eventsCtrl.errorMessage ?? 'No hay sucursales para agregar salas.')),
      );
      return;
    }
    final res = await CreateRoomDialog.show(context, eventsCtrl.cinemas);
    if (res == null || !context.mounted) return;
    final err = await admin.createRoom(
      cinemaId: res.cinemaId,
      name: res.name,
      roomType: res.roomType,
    );
    if (err == null) await eventsCtrl.loadCinemas();
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(err ?? 'Sala "${res.name}" creada con 48 asientos.')),
      );
    }
  }

  Future<void> _showCreateShowtime(BuildContext context, dynamic admin) async {
    final deps = AppScope.of(context);
    if (deps.eventsController.cinemas.isEmpty) {
      await deps.eventsController.loadCinemas();
    }
    final rooms = deps.eventsController.cinemas.expand((c) => c.rooms).toList();
    final movies = deps.adminController.catalog
        .where((m) => m.status == 'now_playing')
        .toList();
    if (!context.mounted) return;
    if (rooms.isEmpty || movies.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Hace falta al menos una sala y una película en cartelera.')),
      );
      return;
    }
    final res = await CreateShowtimeDialog.show(context, movies, rooms);
    if (res == null || !context.mounted) return;
    final err = await admin.createShowtime(
      movieId: res.movieId,
      roomId: res.roomId,
      startsAt: res.startsAt,
      language: res.language,
      format: res.format,
      price: res.price,
    );
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(err ?? 'Función programada correctamente.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final deps = AppScope.of(context);
    final admin = deps.adminController;

    return ListenableBuilder(
      listenable: admin,
      builder: (context, _) {
        final catalog = admin.catalog;
        final list = ListView(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
          children: [
            MaxWidthContainer(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: AppSpacing.md,
                    runSpacing: AppSpacing.sm,
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        'Panel Administrativo',
                        style: theme.textTheme.headlineMedium,
                      ),
                      Wrap(
                        spacing: AppSpacing.sm,
                        runSpacing: AppSpacing.xs,
                        children: [
                          ElevatedButton.icon(
                            onPressed: () =>
                                AdminQrScannerDialog.show(context, admin),
                            icon: const Icon(
                              Icons.qr_code_scanner_rounded,
                              size: 17,
                            ),
                            label: const Text('Escanear / Validar QR'),
                          ),
                          OutlinedButton.icon(
                            onPressed: () => _showEventForm(context, admin),
                            icon: const Icon(
                              Icons.event_available_outlined,
                              size: 16,
                            ),
                            label: const Text('+ Crear Evento'),
                          ),
                          OutlinedButton.icon(
                            onPressed: () => _showCreateRoom(context, admin),
                            icon: const Icon(Icons.meeting_room_outlined, size: 16),
                            label: const Text('+ Nueva Sala'),
                          ),
                          OutlinedButton.icon(
                            onPressed: () => _showCreateShowtime(context, admin),
                            icon: const Icon(Icons.schedule_outlined, size: 16),
                            label: const Text('+ Nueva Función'),
                          ),
                          OutlinedButton.icon(
                            onPressed: () => _couponForm(context, admin),
                            icon: const Icon(Icons.discount_outlined, size: 16),
                            label: const Text('+ Cupón'),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  if (admin.isLoading)
                    const LoadingIndicator(message: 'Cargando métricas...')
                  else
                    LayoutBuilder(
                      builder: (_, c) {
                        final cols = c.maxWidth > 720 ? 4 : 2;
                        return GridView.count(
                          crossAxisCount: cols,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          mainAxisSpacing: AppSpacing.sm,
                          crossAxisSpacing: AppSpacing.sm,
                          mainAxisExtent: 74,
                          children: [
                            AdminKpiCard(
                              label: 'Películas',
                              value: '${admin.stats['movies'] ?? 0}',
                              icon: Icons.movie_outlined,
                              accentColor: AppColors.info,
                            ),
                            AdminKpiCard(
                              label: 'Cartelera',
                              value: '${admin.stats['nowPlaying'] ?? 0}',
                              icon: Icons.local_movies,
                              accentColor: AppColors.primary,
                            ),
                            AdminKpiCard(
                              label: 'Estrenos',
                              value: '${admin.stats['upcoming'] ?? 0}',
                              icon: Icons.upcoming,
                              accentColor: AppColors.accentWarm,
                            ),
                            AdminKpiCard(
                              label: 'Reservas',
                              value: '${admin.stats['reservations'] ?? 0}',
                              icon: Icons.confirmation_number,
                              accentColor: AppColors.success,
                            ),
                          ],
                        );
                      },
                    ),
                  const SizedBox(height: AppSpacing.lg),
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    Text('Cupones y promociones (${admin.coupons.length})', style: theme.textTheme.titleLarge),
                    TextButton.icon(onPressed: () => _couponForm(context, admin), icon: const Icon(Icons.add), label: const Text('Crear')),
                  ]),
                  ...admin.coupons.map((c) => Card(child: ListTile(
                    dense: true,
                    title: Text(c.code),
                    subtitle: Text('${c.type == 'percentage' ? '${c.value}%' : '\$${c.value.toStringAsFixed(2)}'} · Usos ${c.usedCount}${c.maxUses == null ? '' : '/${c.maxUses}'}'),
                    leading: Icon(c.isActive ? Icons.check_circle_outline : Icons.pause_circle_outline, color: c.isActive ? AppColors.success : Colors.grey),
                    trailing: Wrap(children: [
                      IconButton(icon: const Icon(Icons.edit_outlined), onPressed: () => _couponForm(context, admin, c)),
                      IconButton(icon: const Icon(Icons.delete_outline, color: AppColors.error), onPressed: () => _confirmDelete(c.code, () => admin.deleteCoupon(c.id))),
                    ]),
                  )),),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    'Importar desde TMDB',
                    style: theme.textTheme.titleLarge,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _queryCtrl,
                          onSubmitted: (_) => admin.searchTmdb(_queryCtrl.text),
                          decoration: const InputDecoration(
                            hintText: 'Buscar película en TMDB...',
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      AppPrimaryButton(
                        label: 'Buscar',
                        isLoading: admin.isSearching,
                        onPressed: () => admin.searchTmdb(_queryCtrl.text),
                      ),
                    ],
                  ),
                  ...admin.tmdbResults
                      .take(5)
                      .map(
                        (item) => Card(
                          child: ListTile(
                            dense: true,
                            title: Text('${item.title} (${item.releaseYear})'),
                            subtitle: Text(
                              '★ ${item.tmdbRating.toStringAsFixed(1)}',
                            ),
                            trailing: Wrap(
                              spacing: AppSpacing.xs,
                              children: [
                                IconButton(
                                  icon: const Icon(
                                    Icons.add_circle_outline,
                                    size: 20,
                                    color: AppColors.primary,
                                  ),
                                  tooltip: 'Importar a Cartelera',
                                  onPressed: admin.isImporting
                                      ? null
                                      : () => _importMovie(item, 'now_playing'),
                                ),
                                IconButton(
                                  icon: const Icon(
                                    Icons.schedule,
                                    size: 20,
                                    color: AppColors.accentWarm,
                                  ),
                                  tooltip: 'Importar a Estrenos',
                                  onPressed: admin.isImporting
                                      ? null
                                      : () => _importMovie(item, 'upcoming'),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                  const SizedBox(height: AppSpacing.lg),
                  Text('Eventos (${admin.events.length})', style: theme.textTheme.titleLarge),
                  const SizedBox(height: AppSpacing.sm),
                  ...admin.events.map(
                    (e) => Card(
                      child: ListTile(
                        dense: true,
                        title: Text(e.title),
                        subtitle: Text('${e.formattedDate} · ${e.formattedTime}'),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit_outlined, size: 18),
                              tooltip: 'Editar evento',
                              onPressed: () => _showEventForm(context, admin, e),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline, size: 18, color: AppColors.error),
                              tooltip: 'Eliminar evento',
                              onPressed: () => _confirmDelete(
                                e.title,
                                () async {
                                  final events = AppScope.of(context).eventsController;
                                  final err = await admin.deleteEvent(e.id);
                                  await events.loadEvents(type: events.selectedType);
                                  return err;
                                },
                                warning: 'No se puede deshacer.',
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    'Catálogo (${catalog.length})',
                    style: theme.textTheme.titleLarge,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  ...catalog.map(
                    (m) => Card(
                      child: ListTile(
                        dense: true,
                        title: Text(m.title),
                        subtitle: Text(
                          '${m.status == 'upcoming' ? 'Próximamente' : 'En cartelera'} · ${m.classification}',
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: Icon(
                                m.isFeatured ? Icons.star : Icons.star_border,
                                size: 18,
                                color: m.isFeatured ? AppColors.star : null,
                              ),
                              tooltip: 'Destacar',
                              onPressed: () => _runCatalogAction(
                                () => admin.toggleFeatured(m),
                              ),
                            ),
                            IconButton(
                              icon: const Icon(
                                Icons.delete_outline,
                                size: 18,
                                color: AppColors.error,
                              ),
                              tooltip: 'Eliminar',
                              onPressed: () => _confirmDelete(
                                m.title,
                                () => admin.deleteMovie(m.id),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
        return widget.standalone
            ? AuthenticatedPageScaffold(activeTab: 6, mobileTitle: 'Panel Admin', body: list)
            : list;
      },
    );
  }
}
