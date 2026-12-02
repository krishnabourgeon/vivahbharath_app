
import 'dart:convert';

ViewTrustBadgeModel viewTrustBadgeModelFromJson(String str) =>
    ViewTrustBadgeModel.fromJson(json.decode(str));

String viewTrustBadgeModelToJson(ViewTrustBadgeModel data) =>
    json.encode(data.toJson());

class ViewTrustBadgeModel {
  final bool? success;
  final String? message;
  final List<TrustBadge>? data;

  ViewTrustBadgeModel({
    this.success,
    this.message,
    this.data,
  });

  factory ViewTrustBadgeModel.fromJson(Map<String, dynamic> json) =>
      ViewTrustBadgeModel(
        success: json["success"],
        message: json["message"],
        data: json["data"] == null
            ? null
            : List<TrustBadge>.from(
                json["data"].map((x) => TrustBadge.fromJson(x)),
              ),
      );

  Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "data": data?.map((x) => x.toJson()).toList(),
      };
}

class TrustBadge {
  final String? badgeType;
  final String? status;
  final bool? showUploadForm;
  final List<String>? acceptedDocuments;
  final String? message;
  final bool? hasDocument;
  final String? documentUrl;
  final String? documentType;
  final DateTime? submittedAt;
  final List<Document>? documents;

  TrustBadge({
    this.badgeType,
    this.status,
    this.showUploadForm,
    this.acceptedDocuments,
    this.message,
    this.hasDocument,
    this.documentUrl,
    this.documentType,
    this.submittedAt,
    this.documents,
  });

  factory TrustBadge.fromJson(Map<String, dynamic> json) => TrustBadge(
        badgeType: json["badge_type"],
        status: json["status"],
        showUploadForm: json["show_upload_form"],
        acceptedDocuments: json["accepted_documents"] == null
            ? null
            : List<String>.from(json["accepted_documents"].map((x) => x)),
        message: json["message"],
        hasDocument: json["has_document"],
        documentUrl: json["document_url"],
        documentType: json["document_type"],
        submittedAt: json["submitted_at"] == null
            ? null
            : DateTime.tryParse(json["submitted_at"].toString()),
        documents: json["documents"] == null
            ? null
            : List<Document>.from(
                json["documents"].map((x) => Document.fromJson(x)),
              ),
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
        "documents": documents?.map((x) => x.toJson()).toList(),
      };
}

class Document {
  final int? id;
  final String? status;
  final String? fileName;
  final String? documentType;
  final String? documentUrl;
  final DateTime? submittedAt;

  Document({
    this.id,
    this.status,
    this.fileName,
    this.documentType,
    this.documentUrl,
    this.submittedAt,
  });

  factory Document.fromJson(Map<String, dynamic> json) => Document(
        id: json["id"] is int
            ? json["id"]
            : int.tryParse('${json["id"] ?? ''}'),
        status: json["status"],
        fileName: json["file_name"],
        documentType: json["document_type"],
        documentUrl: json["document_url"],
        submittedAt: json["submitted_at"] == null
            ? null
            : DateTime.tryParse(json["submitted_at"].toString()),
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
