
import 'dart:convert';

DeleteTrustBadgeModel deleteTrustBadgeModelFromJson(String str) =>
    DeleteTrustBadgeModel.fromJson(json.decode(str));

String deleteTrustBadgeModelToJson(DeleteTrustBadgeModel data) =>
    json.encode(data.toJson());

class DeleteTrustBadgeModel {
  final bool? success;
  final String? message;
  final Data? data;

  DeleteTrustBadgeModel({
    this.success,
    this.message,
    this.data,
  });

  factory DeleteTrustBadgeModel.fromJson(Map<String, dynamic> json) =>
      DeleteTrustBadgeModel(
        success: json["success"],
        message: json["message"],
        data: json["data"] == null
            ? null
            : Data.fromJson(json["data"]),
      );

  Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "data": data?.toJson(),
      };
}

class Data {
  final String? badgeType;
  final String? status;
  final bool? showUploadForm;
  final List<String>? acceptedDocuments;
  final String? message;
  final bool? hasDocument;
  final dynamic documentUrl;
  final dynamic documentType;
  final dynamic submittedAt;
  final List<dynamic>? documents;

  Data({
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

  factory Data.fromJson(Map<String, dynamic> json) => Data(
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
        submittedAt: json["submitted_at"],
        documents: json["documents"] == null
            ? null
            : List<dynamic>.from(json["documents"].map((x) => x)),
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
        "submitted_at": submittedAt,
        "documents": documents,
      };
}
