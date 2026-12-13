// Tipologie e dettagli dei documenti societari ufficiali

enum DocumentType {
  visura,
  bilancio,
  attoCostitutivo,
  statuto,
  fascicoloCompleto,
  certificatoVigenza,
}

class CompanyDocument {
  final String id;
  final String companyId;
  final String title;
  final DocumentType type;
  final DateTime emissionDate;
  final String protocolNumber;
  final String fileFormat;
  final int fileSizeBytes;
  final bool isVerified;

  CompanyDocument({
    required this.id,
    required this.companyId,
    required this.title,
    required this.type,
    required this.emissionDate,
    required this.protocolNumber,
    this.fileFormat = 'PDF',
    this.fileSizeBytes = 254000,
    this.isVerified = true,
  });

  factory CompanyDocument.fromJson(Map<String, dynamic> json) {
    return CompanyDocument(
      id: json['id'] ?? '',
      companyId: json['companyId'] ?? '',
      title: json['title'] ?? '',
      type: DocumentType.values.firstWhere(
        (t) => t.name == json['type'],
        orElse: () => DocumentType.visura,
      ),
      emissionDate: DateTime.tryParse(json['emissionDate'] ?? '') ?? DateTime.now(),
      protocolNumber: json['protocolNumber'] ?? '',
      fileFormat: json['fileFormat'] ?? 'PDF',
      fileSizeBytes: (json['fileSizeBytes'] as num?)?.toInt() ?? 0,
      isVerified: json['isVerified'] ?? true,
    );
  }

  String get typeLabel {
    switch (type) {
      case DocumentType.visura:
        return 'Visura Camerale';
      case DocumentType.bilancio:
        return 'Bilancio Depositato';
      case DocumentType.attoCostitutivo:
        return 'Atto Costitutivo';
      case DocumentType.statuto:
        return 'Statuto Sociale';
      case DocumentType.fascicoloCompleto:
        return 'Fascicolo d\'Impresa';
      case DocumentType.certificatoVigenza:
        return 'Certificato di Vigenza';
    }
  }
}
