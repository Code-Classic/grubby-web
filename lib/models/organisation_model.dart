// To parse this JSON data, do
//
//     final orgDocumentsModel = orgDocumentsModelFromJson(jsonString);

import 'dart:convert';

OrgDocumentsModel orgDocumentsModelFromJson(String str) => OrgDocumentsModel.fromJson(json.decode(str));

String orgDocumentsModelToJson(OrgDocumentsModel data) => json.encode(data.toJson());

class OrgDocumentsModel {
  final String? uniqueId;
  final String? name;
  final String? email;
  final List<DocumentList>? documentList;

  OrgDocumentsModel({
    this.uniqueId,
    this.name,
    this.email,
    this.documentList,
  });

  factory OrgDocumentsModel.fromJson(Map<String, dynamic> json) => OrgDocumentsModel(
    uniqueId: json["uniqueId"],
    name: json["name"],
    email: json["email"],
    documentList: json["documentList"] == null ? [] : List<DocumentList>.from(json["documentList"]!.map((x) => DocumentList.fromJson(x))),
  );

  Map<String, dynamic> toJson() => {
    "uniqueId": uniqueId,
    "name": name,
    "email": email,
    "documentList": documentList == null ? [] : List<dynamic>.from(documentList!.map((x) => x.toJson())),
  };
}

class DocumentList {
  final List<FileResponse>? fileResponses;
  final String? description;
  final String? title;
  final int? id;
  final bool? formatNeeded;

  DocumentList({
    this.fileResponses,
    this.description,
    this.title,
    this.id,
    this.formatNeeded,
  });

  factory DocumentList.fromJson(Map<String, dynamic> json) => DocumentList(
    fileResponses: json["fileResponses"] == null ? [] : List<FileResponse>.from(json["fileResponses"]!.map((x) => FileResponse.fromJson(x))),
    description: json["description"],
    title: json["title"],
    id: json["id"],
    formatNeeded: json["formatNeeded"],
  );

  Map<String, dynamic> toJson() => {
    "fileResponses": fileResponses == null ? [] : List<dynamic>.from(fileResponses!.map((x) => x.toJson())),
    "description": description,
    "title": title,
    "id": id,
    "formatNeeded": formatNeeded,
  };
}

class FileResponse {
  final String? path;
  final String? filename;

  FileResponse({
    this.path,
    this.filename,
  });

  factory FileResponse.fromJson(Map<String, dynamic> json) => FileResponse(
    path: json["path"],
    filename: json["filename"],
  );

  Map<String, dynamic> toJson() => {
    "path": path,
    "filename": filename,
  };
}
