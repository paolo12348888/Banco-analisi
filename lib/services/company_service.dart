import 'package:flutter/foundation.dart';

import '../models/company.dart';
import '../models/document.dart';
import 'api_client.dart';

// Servizio dati: imprese e documenti arrivano dal backend
class CompanyService extends ChangeNotifier {
  List<Company> _companies = [];
  Company? _selectedCompany;
  List<CompanyDocument> _documents = [];

  List<Company> get companies => _companies;
  Company? get selectedCompany => _selectedCompany;
  List<CompanyDocument> get documents => _documents;

  /// Scarica le imprese e i documenti della prima. Lancia [ApiException] se fallisce.
  Future<void> load() async {
    final data = await Api.request('GET', '/companies') as List<dynamic>;
    _companies = data.map((e) => Company.fromJson(e as Map<String, dynamic>)).toList();
    _selectedCompany = _companies.isEmpty ? null : _companies.first;
    _documents = await _fetchDocuments();
    notifyListeners();
  }

  Future<List<CompanyDocument>> _fetchDocuments() async {
    final company = _selectedCompany;
    if (company == null) return [];
    try {
      final data = await Api.request('GET', '/companies/${company.id}/documents') as List<dynamic>;
      return data.map((e) => CompanyDocument.fromJson(e as Map<String, dynamic>)).toList();
    } on ApiException {
      return [];
    }
  }

  Future<void> selectCompany(String id) async {
    if (_companies.isEmpty) return;
    _selectedCompany = _companies.firstWhere((c) => c.id == id, orElse: () => _companies.first);
    _documents = [];
    notifyListeners();
    _documents = await _fetchDocuments();
    notifyListeners();
  }

  // Cerca un'impresa tramite nome, codice fiscale o partita IVA
  Future<List<Company>> searchExternalDirectory(String query) async {
    try {
      final data = await Api.request(
        'GET',
        '/companies/search?q=${Uri.encodeQueryComponent(query.trim())}',
      ) as List<dynamic>;
      return data.map((e) => Company.fromJson(e as Map<String, dynamic>)).toList();
    } on ApiException {
      return [];
    }
  }
}
