import 'package:flutter/foundation.dart';

import '../db/invoice_db.dart';
import '../models/invoice.dart';

class InvoiceProvider extends ChangeNotifier {
  InvoiceProvider(this._db) { load(); }
  final InvoiceDb _db;
  List<Invoice> _invoices = [];
  bool _loading = true;
  String? _error;

  List<Invoice> get invoices => List.unmodifiable(_invoices);
  bool get loading => _loading;
  String? get error => _error;

  Future<void> load() async {
    _loading = true;
    notifyListeners();
    try {
      _invoices = await _db.all();
      _error = null;
    } catch (error) {
      _error = 'Could not load invoices: $error';
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<Invoice> save(Invoice invoice) async {
    final id = await _db.insert(invoice);
    final saved = invoice.withId(id);
    await load();
    return saved;
  }

  Future<void> delete(int id) async {
    await _db.delete(id);
    await load();
  }

  Future<Invoice> update(Invoice invoice) async {
    await _db.update(invoice);
    await load();
    return invoice;
  }
}
