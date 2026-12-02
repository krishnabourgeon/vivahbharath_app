// Response of `POST trust-badges` (upload a trust badge document).
//
//     final addTrustBadgeModel = addTrustBadgeModelFromJson(jsonString);
//
// Parsing is null-tolerant: missing keys fall back to empty values instead of
// throwing, since the backend omits some of them (e.g. `submitted_at`).

import 'dart:convert';

AddTrustBadgeModel addTrustBadgeModelFromJson(String str) =>
    AddTrustBadgeModel.fromJson(json.decode(str));

String addTrustBadgeModelToJson(AddTrustBadgeModel data) =>
    json.encode(data.toJson());

String _str(dynamic v) => v == null ? '' : v.toString();

bool _bool(dynamic v) => v == true || v == 1 || v == '1' || v == 'true';

DateTime? _date(dynamic v) => v == null ? null : DateTime.tryParse('$v');

Map<String, dynamic> _map(dynamic v) =>
    v is Map ? Map<String, dynamic>.from(v) : const {};

List<Map<String, dynamic>> _maps(dynamic v) => v is List
    ? [for (final e in v) if (e is Map) Map<String, dynamic>.from(e)]
    : const [];

class AddTrustBadgeModel {
  final bool success;
  final String message;
  final Data data;

  AddTrustBadgeModel({
    required this.success,
    required this.message,
    required this.data,
  });

  factory AddTrustBadgeModel.fromJson(Map<String, dynamic> json) =>
      AddTrustBadgeModel(
        success: _bool(json["success"]),
        message: _str(json["message"]),
        data: Data.fromJson(_map(json["data"])),
      );

  Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "data": data.toJson(),
      };
}

class Data {
  final String badgeType;
  final String status;
  final bool showUploadForm;
  final List<String> acceptedDocuments;
  final String message;
  final bool hasDocument;
  final String documentUrl;
  final String documentType;
  final DateTime? submittedAt;
  final List<Document> documents;

  Data({
    required this.badgeType,
    required this.status,
    required this.showUploadForm,
    required this.acceptedDocuments,
    required this.message,
    required this.hasDocument,
    required this.documentUrl,
    required this.documentType,
    required this.submittedAt,
    required this.documents,
  });

  factory Data.fromJson(Map<String, dynamic> json) => Data(
        badgeType: _str(json["badge_type"]),
        status: _str(json["status"]),
        showUploadForm: _bool(json["show_upload_form"]),
        acceptedDocuments: json["accepted_documents"] is List
            ? [for (final x in json["accepted_documents"]) _str(x)]
            : const [],
        message: _str(json["message"]),
        hasDocument: _bool(json["has_document"]),
        documentUrl: _str(json["document_url"]),
        documentType: _str(json["document_type"]),
        submittedAt: _date(json["submitted_at"]),
        documents: [
          for (final m in _maps(json["documents"])) Document.fromJson(m)
        ],
      );

  Map<String, dynamic> toJson() => {
        "badge_type": badgeType,
        "status": status,
        "show_upload_form": showUploadForm,
        "accepted_documents": acceptedDocuments,
        "message": message,
        "has_document": hasDocument,
        "document_url": documentUrl,
        "document_type": documentType,
        "submitted_at": submittedAt?.toIso8601String(),
        "documents": [for (final d in documents) d.toJson()],
      };
}

class Document {
  final int id;
  final String status;
  final String fileName;
  final String documentType;
  final String documentUrl;
  final DateTime? submittedAt;

  Document({
    required this.id,
    required this.status,
    required this.fileName,
    required this.documentType,
    required this.documentUrl,
    required this.submittedAt,
  });

  factory Document.fromJson(Map<String, dynamic> json) => Document(
        id: json["id"] is int
            ? json["id"]
            : int.tryParse(_str(json["id"])) ?? 0,
        status: _str(json["status"]),
        fileName: _str(json["file_name"]),
        documentType: _str(json["document_type"]),
        documentUrl: _str(json["document_url"]),
        submittedAt: _date(json["submitted_at"]),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "status": status,
        "file_name": fileName,
        "document_type": documentType,
        "document_url": documentUrl,
        "submitted_at": submittedAt?.toIso8601String(),
      };
}
