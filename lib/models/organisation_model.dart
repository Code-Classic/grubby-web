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
  final String? orgType;
  final String? orgStatus;
  final String? link;
  final List<DocumentList>? documentList;

  OrgDocumentsModel({
    this.uniqueId,
    this.name,
    this.email,
    this.orgType,
    this.orgStatus,
    this.link,
    this.documentList,
  });

  factory OrgDocumentsModel.fromJson(Map<String, dynamic> json) => OrgDocumentsModel(
    uniqueId: json["uniqueId"],
    name: json["name"],
    email: json["email"],
    orgType: json["orgType"],
    orgStatus: json["orgStatus"],
    link: json["link"],
    documentList: json["documentList"] == null ? [] : List<DocumentList>.from(json["documentList"]!.map((x) => DocumentList.fromJson(x))),
  );

  Map<String, dynamic> toJson() => {
    "uniqueId": uniqueId,
    "name": name,
    "email": email,
    "orgType": orgType,
    "orgStatus": orgStatus,
    "link": link,
    "documentList": documentList == null ? [] : List<dynamic>.from(documentList!.map((x) => x.toJson())),
  };
}

class DocumentList {
  final List<FileResponse>? fileResponses;
  final String? description;
  final String? title;
  final int? id;
  final String? kycDocStatus;
  final bool? formatNeeded;
  final String? formatPath;

  DocumentList({
    this.fileResponses,
    this.description,
    this.title,
    this.id,
    this.kycDocStatus,
    this.formatNeeded,
    this.formatPath,
  });

  factory DocumentList.fromJson(Map<String, dynamic> json) => DocumentList(
    fileResponses: json["fileResponses"] == null ? [] : List<FileResponse>.from(json["fileResponses"]!.map((x) => FileResponse.fromJson(x))),
    description: json["description"],
    title: json["title"],
    id: json["id"],
    kycDocStatus: json["kycDocStatus"],
    formatNeeded: json["formatNeeded"],
    formatPath: json["formatPath"],
  );

  Map<String, dynamic> toJson() => {
    "fileResponses": fileResponses == null ? [] : List<dynamic>.from(fileResponses!.map((x) => x.toJson())),
    "description": description,
    "title": title,
    "id": id,
    "kycDocStatus": kycDocStatus,
    "formatNeeded": formatNeeded,
    "formatPath": formatPath,
  };
}

class FileResponse {
  final String? path;
  final String? filename;
  final String? kycDocStatus;
  final String? fileId;

  FileResponse({
    this.path,
    this.filename,
    this.kycDocStatus,
    this.fileId,
  });

  factory FileResponse.fromJson(Map<String, dynamic> json) => FileResponse(
    path: json["path"],
    filename: json["filename"],
    kycDocStatus: json["kycDocStatus"],
    fileId: json["fileId"],
  );

  Map<String, dynamic> toJson() => {
    "path": path,
    "filename": filename,
    "kycDocStatus": kycDocStatus,
    "fileId": fileId,
  };
}
