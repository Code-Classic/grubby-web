// To parse this JSON data, do
//
//     final organizationModel = organizationModelFromJson(jsonString);

import 'dart:convert';

OrganizationModel organizationModelFromJson(String str) =>
    OrganizationModel.fromJson(json.decode(str));

String organizationModelToJson(OrganizationModel data) =>
    json.encode(data.toJson());

class OrganizationModel {
  OrganizationModel({
    required this.creationDate,
    required this.createdBy,
    required this.lastModifiedDate,
    required this.lastModifiedBy,
    required this.id,
    // required this.customerId,
    required this.accountName,
    // required this.accountNo,
    required this.mobileNumber,
    required this.inviteToken,
    required this.businessType,
    required this.businessCategory,
    required this.companyPanCardNumber,
    required this.gstNumber,
    required this.address,
    required this.city,
    required this.email,
    required this.ifscCode,
    required this.status,
    required this.bankingPartner,
    required this.relationshipManager,
  });

  DateTime creationDate;
  int createdBy;
  DateTime lastModifiedDate;
  int lastModifiedBy;
  int id;
  // String customerId;
  String accountName;
  // String accountNo;
  String mobileNumber;
  String inviteToken;
  String businessType;
  String businessCategory;
  String companyPanCardNumber;
  String gstNumber;
  String address;
  String city;
  String email;
  String ifscCode;
  String status;
  String bankingPartner;
  String relationshipManager;

  factory OrganizationModel.fromJson(Map<String, dynamic> json) =>
      OrganizationModel(
        creationDate: DateTime.parse(json["creationDate"]),
        createdBy: json["createdBy"],
        lastModifiedDate: DateTime.parse(json["lastModifiedDate"]),
        lastModifiedBy: json["lastModifiedBy"],
        id: json["id"],
        // customerId: json["customerId"],
        accountName: json["accountName"] ?? "",
        // accountNo: json["accountNo"],
        mobileNumber: json["mobileNumber"] ?? "",
        inviteToken: json["inviteToken"] ?? "",
        businessType: json["businessType"] ?? "",
        businessCategory: json["businessCategory"] ?? "",
        companyPanCardNumber: json["companyPanCardNumber"] ?? "",
        gstNumber: json["GSTNumber"] ?? "",
        address: json["address"] ?? "",
        city: json["city"] ?? "",
        email: json["email"] ?? "",
        ifscCode: json["ifscCode"] ?? "",
        status: json["status"] ?? "",
        bankingPartner: json["bankingPartner"] ?? "",
        relationshipManager: json["relationshipManager"] ?? "",
      );

  Map<String, dynamic> toJson() => {
        "creationDate": creationDate.toIso8601String(),
        "createdBy": createdBy,
        "lastModifiedDate": lastModifiedDate.toIso8601String(),
        "lastModifiedBy": lastModifiedBy,
        "id": id,
        // "customerId": customerId,
        "accountName": accountName,
        // "accountNo": accountNo,
        "mobileNumber": mobileNumber,
        "inviteToken": inviteToken,
        "businessType": businessType,
        "businessCategory": businessCategory,
        "companyPanCardNumber": companyPanCardNumber,
        "GSTNumber": gstNumber,
        "address": address,
        "city": city,
        "email": email,
        "ifscCode": ifscCode,
        "status": status,
        "bankingPartner": bankingPartner,
        "relationshipManager": relationshipManager,
      };
}
