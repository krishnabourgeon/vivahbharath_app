// To parse this JSON data, do
//
//     final myPhotosModel = myPhotosModelFromJson(jsonString);

import 'dart:convert';

MyPhotosModel myPhotosModelFromJson(String str) => MyPhotosModel.fromJson(json.decode(str));

String myPhotosModelToJson(MyPhotosModel data) => json.encode(data.toJson());

class MyPhotosModel {
    final bool? success;
    final Data? data;

    MyPhotosModel({
        this.success,
        this.data,
    });

    factory MyPhotosModel.fromJson(Map<String, dynamic> json) => MyPhotosModel(
        success: json["success"],
        data: json["data"] == null ? null : Data.fromJson(json["data"]),
    );

    Map<String, dynamic> toJson() => {
        "success": success,
        "data": data?.toJson(),
    };
}

class Data {
    final String? name;
    final dynamic mainImageUrl;
    final int? mainTypeId;
    final int? photoCount;
    final int? totalSlots;
    final String? addedText;
    final bool? hidePhoto;
    final Rules? rules;
    final List<Photo>? photos;

    Data({
        this.name,
        this.mainImageUrl,
        this.mainTypeId,
        this.photoCount,
        this.totalSlots,
        this.addedText,
        this.hidePhoto,
        this.rules,
        this.photos,
    });

    factory Data.fromJson(Map<String, dynamic> json) => Data(
        name: json["name"],
        mainImageUrl: json["main_image_url"],
        mainTypeId: json["main_type_id"],
        photoCount: json["photo_count"],
        totalSlots: json["total_slots"],
        addedText: json["added_text"],
        hidePhoto: json["hide_photo"],
        rules: json["rules"] == null ? null : Rules.fromJson(json["rules"]),
        photos: json["photos"] == null ? [] : List<Photo>.from(json["photos"]!.map((x) => Photo.fromJson(x))),
    );

    Map<String, dynamic> toJson() => {
        "name": name,
        "main_image_url": mainImageUrl,
        "main_type_id": mainTypeId,
        "photo_count": photoCount,
        "total_slots": totalSlots,
        "added_text": addedText,
        "hide_photo": hidePhoto,
        "rules": rules?.toJson(),
        "photos": photos == null ? [] : List<dynamic>.from(photos!.map((x) => x.toJson())),
    };
}

class Photo {
    final int? typeId;
    final String? typeName;
    final String? label;
    final dynamic imageId;
    final dynamic imageUrl;
    final bool? isMainImage;
    final bool? hasPhoto;

    Photo({
        this.typeId,
        this.typeName,
        this.label,
        this.imageId,
        this.imageUrl,
        this.isMainImage,
        this.hasPhoto,
    });

    factory Photo.fromJson(Map<String, dynamic> json) => Photo(
        typeId: json["type_id"],
        typeName: json["type_name"],
        label: json["label"],
        imageId: json["image_id"],
        imageUrl: json["image_url"],
        isMainImage: json["is_main_image"],
        hasPhoto: json["has_photo"],
    );

    Map<String, dynamic> toJson() => {
        "type_id": typeId,
        "type_name": typeName,
        "label": label,
        "image_id": imageId,
        "image_url": imageUrl,
        "is_main_image": isMainImage,
        "has_photo": hasPhoto,
    };
}

class Rules {
    final List<String>? formats;
    final int? maxSizeMb;
    final int? minDimension;
    final int? maxDimension;

    Rules({
        this.formats,
        this.maxSizeMb,
        this.minDimension,
        this.maxDimension,
    });

    factory Rules.fromJson(Map<String, dynamic> json) => Rules(
        formats: json["formats"] == null ? [] : List<String>.from(json["formats"]!.map((x) => x)),
        maxSizeMb: json["max_size_mb"],
        minDimension: json["min_dimension"],
        maxDimension: json["max_dimension"],
    );

    Map<String, dynamic> toJson() => {
        "formats": formats == null ? [] : List<dynamic>.from(formats!.map((x) => x)),
        "max_size_mb": maxSizeMb,
        "min_dimension": minDimension,
        "max_dimension": maxDimension,
    };
}
