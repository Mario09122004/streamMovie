import 'dart:async';

import 'package:flutter/foundation.dart';

import '../core/network/api_client.dart';
import '../models/reservation_model.dart';
import '../services/bookings_service.dart';

class ReminderActionResult {
  const ReminderActionResult({
    required this.ok,
    required this.created,
    required this.feedbackMessage,
  });

  final bool ok;
  final bool created;
  final String feedbackMessage;
}

class NotificationsController extends ChangeNotifier {
  NotificationsController(this._service);

  final BookingsService _service;

  List<NotificationModel> _notifications = [];
  final Set<int> _knownIds = {};
  Timer? _pollTimer;
  bool _hasInitializedSync = false;
  bool _isSyncing = false;
  bool _isLoading = false;
  bool _isMutating = false;
  String? _errorMessage;
  NotificationModel? _pendingAlert;

  List<NotificationModel> get notifications => _notifications;
  int get unreadCount => _notifications.where((n) => !n.isRead).length;
  bool get isLoading => _isLoading;
  bool get isMutating => _isMutating;
  String? get errorMessage => _errorMessage;

  NotificationModel? consumePendingAlert() {
    final alert = _pendingAlert;
    _pendingAlert = null;
    return alert;
  }

  bool hasReminderForMovie(int movieId) =>
      _notifications.any((n) => n.type == 'reminder' && n.relatedMovieId == movieId);

  bool hasReminderFor(String titleOrVenue) =>
      _notifications.any((n) => n.type == 'reminder' && n.message.contains(titleOrVenue));

  void _ensurePollingStarted() {
    _pollTimer ??= Timer.periodic(
      const Duration(seconds: 10),
      (_) => loadNotifications(silent: true),
    );
  }

  void clear() {
    _pollTimer?.cancel();
    _pollTimer = null;
    _knownIds.clear();
    _hasInitializedSync = false;
    _pendingAlert = null;
    _notifications = [];
    _errorMessage = null;
    _isLoading = false;
    _isMutating = false;
    notifyListeners();
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    _pollTimer = null;
    super.dispose();
  }

  Future<void> loadNotifications({bool silent = false}) async {
    if (_isSyncing) return;
    _isSyncing = true;
    _ensurePollingStarted();

    if (!silent) {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();
    }
    try {
      final fetched = await _service.getNotifications();
      if (_hasInitializedSync && silent) {
        for (final item in fetched) {
          if (!item.isRead && !_knownIds.contains(item.id)) {
            _pendingAlert = item;
            break;
          }
        }
      }
      _knownIds.addAll(fetched.map((n) => n.id));
      _hasInitializedSync = true;
      _notifications = fetched;
    } on ApiException catch (e) {
      if (!silent) _errorMessage = e.message;
    } catch (_) {
      if (!silent) _errorMessage = 'No se pudieron cargar las notificaciones.';
    } finally {
      _isSyncing = false;
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> markAsRead(int notificationId) async {
    final idx = _notifications.indexWhere((n) => n.id == notificationId);
    if (idx == -1 || _notifications[idx].isRead) return;

    final previous = _notifications;
    _notifications = [
      for (var i = 0; i < _notifications.length; i++)
        i == idx ? _notifications[i].copyWith(isRead: true) : _notifications[i],
    ];
    notifyListeners();

    try {
      await _service.markNotificationRead(notificationId);
    } catch (_) {
      _notifications = previous;
      notifyListeners();
    }
  }

  Future<void> markAllAsRead() async {
    if (unreadCount == 0) return;

    final previous = _notifications;
    _notifications = _notifications
        .map((n) => n.isRead ? n : n.copyWith(isRead: true))
        .toList();
    notifyListeners();

    try {
      await _service.markAllNotificationsRead();
    } catch (_) {
      _notifications = previous;
      notifyListeners();
    }
  }

  Future<ReminderActionResult> createReminder({
    required String title,
    required String message,
    int? relatedMovieId,
    DateTime? scheduledFor,
    String? scheduledTitle,
    String? scheduledMessage,
  }) async {
    _isMutating = true;
    notifyListeners();
    try {
      final result = await _service.createReminder(
        title: title,
        message: message,
        relatedMovieId: relatedMovieId,
        scheduledFor: scheduledFor?.toUtc().toIso8601String(),
        scheduledTitle: scheduledTitle,
        scheduledMessage: scheduledMessage,
      );
      await loadNotifications();
      final msg = result.created
          ? (result.scheduled
              ? 'Recordatorio activado. Recibirás una alerta al iniciar el evento.'
              : 'Recordatorio activado y guardado en tus notificaciones.')
          : 'Este recordatorio ya estaba activo en tus notificaciones.';
      return ReminderActionResult(
        ok: true,
        created: result.created,
        feedbackMessage: msg,
      );
    } on ApiException catch (e) {
      return ReminderActionResult(
        ok: false,
        created: false,
        feedbackMessage: e.message,
      );
    } catch (_) {
      return const ReminderActionResult(
        ok: false,
        created: false,
        feedbackMessage: 'No se pudo activar el recordatorio.',
      );
    } finally {
      _isMutating = false;
      notifyListeners();
    }
  }
}
