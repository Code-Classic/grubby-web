import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:tijoree_current_onboard/models/organisation_model.dart';

import 'package:http/http.dart' as http;

class ApiProvider extends GetConnect {
  final _baseUrl = 'https://tijoree.iworklab.com:8443';

  Future<OrganizationModel?> getOrganizationalData(
      {required String token}) async {
    OrganizationModel? org;

    var request = await post(
        '$_baseUrl/current-account/organization/invite/fetch-invite',
        jsonEncode({"inviteToken": token}), //"r4v44OfE"
        headers: {
          "content-type": "application/json",
        });

    if (request.status.isOk) {
      org = OrganizationModel.fromJson(request.body);
    } else if (request.statusCode == 400) {
      print(request.statusText);
      if (request.bodyBytes != null) {
        throw request.body['errorCode'];
      }
    } else {
      print(request.statusText);
    }

    return org;
  }

  Future<OrganizationModel?> postData(
      {required String token,
      required String mobile,
      required String accountNo,
      required String email,
      required String customerId,
      required String accountName}) async {
    OrganizationModel? org;

    var request = await post(
        '$_baseUrl/current-account/organization/invite/create-invite',
        jsonEncode({
          "customerId": customerId,
          "accountNo": accountNo,
          "email": email,
          "mobileNumber": mobile,
          "inviteToken": token,
          "accountName": accountName
        }), //"r4v44OfE"
        headers: {
          "content-type": "application/json",
        });

    if (request.status.isOk) {
      org = OrganizationModel.fromJson(request.body);
    } else {
      print(request.statusText);
    }

    return org;
  }
}
