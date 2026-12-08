import 'package:flutter/material.dart';

import '../models/recap.dart';
import '../services/recap_service.dart';

class RecapProvider extends ChangeNotifier {
  final RecapService recapService;

  RecapProvider({required this.recapService});

  Recap? _recap;
  Recap? _todayRecap;

  bool _isLoading = false;
  String? _errorMessage;

  String? _from;
  String? _to;

  Recap? get recap => _recap;
  Recap? get todayRecap => _todayRecap;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  String? get from => _from;
  String? get to => _to;

  // Hapus data lama (mis. dari akun lain atau hari sebelumnya)
  // sebelum layar dibuka lagi.
  void clear() {
    _recap = null;
    _todayRecap = null;
    _errorMessage = null;
    _from = null;
    _to = null;
  }

  Future<void> fetchToday() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _todayRecap = await recapService.getTodayRecap();
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchAdminRecap({
    String? from,
    String? to,
  }) async {
    _isLoading = true;
    _errorMessage = null;

    _from = from;
    _to = to;

    notifyListeners();

    try {
      final results = await Future.wait([
        recapService.getRecap(from: from, to: to),
        recapService.getTodayRecap(),
      ]);

      _recap = results[0];
      _todayRecap = results[1];
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> refresh({required bool isAdmin}) async {
    if (isAdmin) {
      await fetchAdminRecap(from: _from, to: _to);
    } else {
      await fetchToday();
    }
  }

  Future<void> resetDateFilter() async {
    await fetchAdminRecap();
  }
}