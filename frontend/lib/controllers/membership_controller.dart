import 'package:flutter/foundation.dart';

import '../models/membership_model.dart';
import '../services/membership_service.dart';

class MembershipController extends ChangeNotifier {
  MembershipController(this._service);

  final MembershipService _service;

  List<MembershipModel> _memberships = [];
  List<UserMembershipModel> _myMemberships = [];
  bool _isLoading = false;
  bool _isSubscribing = false;
  String? _errorMessage;
  String? _successMessage;

  List<MembershipModel> get memberships => _memberships;
  List<UserMembershipModel> get myMemberships => _myMemberships;
  bool get isLoading => _isLoading;
  bool get isSubscribing => _isSubscribing;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;
  UserMembershipModel? get activeMembership =>
      _myMemberships.firstWhere(
        (m) => m.isActive,
        orElse: () => throw StateError('No active membership'),
      );

  bool get hasActiveMembership =>
      _myMemberships.any((m) => m.isActive);

  /// Si ya hay una membresía activa, no se permite suscribirse a otra.
  bool get canSubscribe => !hasActiveMembership;

  void clearMessages() {
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();
  }

  Future<void> loadMemberships() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _memberships = await _service.listActive();
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadMyMemberships() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _myMemberships = await _service.listMyMemberships();
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> subscribe(int membershipId) async {
    _isSubscribing = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final membership = await _service.subscribe(membershipId);
      _myMemberships.add(membership);
      _successMessage = 'Membresía ${membership.membership.name} activada.';
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    } finally {
      _isSubscribing = false;
      notifyListeners();
    }
  }

  Future<bool> cancelMyMembership() async {
    _isSubscribing = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await _service.cancelMyMembership();
      _myMemberships = _myMemberships.map((m) {
        if (m.isActive) return m.copyWith(status: 'cancelled');
        return m;
      }).toList();
      _successMessage = 'Membresía cancelada.';
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    } finally {
      _isSubscribing = false;
      notifyListeners();
    }
  }

  Future<bool> extendMembership(int membershipId) async {
    _isSubscribing = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final membership = await _service.extendMembership(membershipId);
      _myMemberships = _myMemberships.map((m) {
        if (m.isActive) return m.copyWith(status: 'cancelled');
        return m;
      }).toList();
      _myMemberships.add(membership);
      _successMessage = 'Membresía ampliada a ${membership.membership.name}.';
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    } finally {
      _isSubscribing = false;
      notifyListeners();
    }
  }
}

extension on UserMembershipModel {
  UserMembershipModel copyWith({String? status}) {
    return UserMembershipModel(
      id: id,
      userId: userId,
      membershipId: membershipId,
      membership: membership,
      startsAt: startsAt,
      expiresAt: expiresAt,
      status: status ?? this.status,
      autoRenew: autoRenew,
    );
  }
}
