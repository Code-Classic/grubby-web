import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:tijoree_current_onboard/controllers/home_controller.dart';
import 'package:tijoree_current_onboard/models/organisation_model.dart';

import 'package:http/http.dart' as http;
import 'package:tijoree_current_onboard/utils/encryption_helper.dart';
import 'package:tijoree_current_onboard/utils/helper_functions.dart';

const buildVariant = String.fromEnvironment('VARIANT', defaultValue: 'staging');

class ApiProvider extends GetConnect {
  @override
  GetHttpClient get httpClient => GetHttpClient(
    allowAutoSignedCert: super.allowAutoSignedCert,
    baseUrl: _baseUrl,
    findProxy: super.findProxy,
    followRedirects: super.followRedirects,
    maxAuthRetries: super.maxAuthRetries,
    maxRedirects: super.maxRedirects,
    sendUserAgent: super.sendUserAgent,
    timeout: const Duration(seconds: 30),
    userAgent: super.userAgent,
    trustedCertificates: super.trustedCertificates,
    withCredentials: super.withCredentials,
  );
  
  
  final _baseUrl = 'https://apipreprod.tijoree.money:8443';
  // final _baseUrl = buildVariant.toLowerCase() == 'dev'
  //     ? 'https://apidev.tijoree.money:8443'
  //     : buildVariant.toLowerCase() == 'stage'
  //         ? 'https://apistage.tijoree.money:8443'
  //         : 'https://api.tijoree.money:8443';
  // final _baseUrl = 'https://api.tijoree.money:8443';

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
      if (kDebugMode) {
        print(request.statusText);
      }
      if (request.bodyBytes != null) {
        throw request.body['errorCode'];
      }
    } else {
      if (kDebugMode) {
        print(request.statusText);
      }
    }

    return org;
  }

  Future<bool> postData(
      {required String token,
      required String mobile,
      required String accountNo,
      required String email,
      required String customerId,
      required String accountName,
      required String bankingPartner,
      required String ifscCode,
      required String? address,
      required String relationshipManager,
      required String otp}) async {
    bool isOnboarded = false;

    var request = await post(
        '$_baseUrl/current-account/organization/invite/register',
        jsonEncode({
          "customerId": customerId,
          "accountNo": accountNo,
          "email": email,
          "mobileNumber": mobile,
          "inviteToken": token,
          "accountName": accountName,
          "ifscCode": ifscCode,
          "address": address ?? "",
          "otp": await EncryptionHelper.encryptOTP(otp) ,
          "relationshipManager": relationshipManager,
          "bankingPartner": bankingPartner
        }), //"r4v44OfE"
        headers: {
          "content-type": "application/json",
        });

    if (request.status.isOk) {
      isOnboarded = true;
      
    } else {
      if (kDebugMode) {
        print('error: ${request.body['errorUserMsg']}');
      }
      Get.back();
      Future.delayed(const Duration(milliseconds: 300)).then((value) {
        Get.snackbar(
            'Error!', request.body['errorUserMsg'] ?? "Something went wrong",
            backgroundColor: Colors.white,
            leftBarIndicatorColor: Colors.red,
            maxWidth: 250);
      });
    }

    return isOnboarded;
  }

  Future<String?> fetchOtp({required String mobileNumber}) async {
    var request = await post('$_baseUrl/current-account/send-onboarding-otp',
        jsonEncode({"mobileNumber": mobileNumber}), //"r4v44OfE"
        headers: {
          "content-type": "application/json",
        });
    String? org = request.status.isOk ? request.body : null;

    if (!request.status.isOk) {
      Get.snackbar('Error!', request.body['errorUserMsg'],
          backgroundColor: Colors.white,
          leftBarIndicatorColor: Colors.red,
          maxWidth: 250);
    }

    return org;
  }

  Future<bool> verifyAcNumber(
      {required String accountNumber,
      required String inviteToken,
      required String bankingPartner,
      required String customerId}) async {
    
    String endPoint = '/current-account/validate-org';
    
    if(bankingPartner.toLowerCase().contains('unity')){
      endPoint = '/current-account/unity/validate-org';
    }
    
    final request = await post(
          '$_baseUrl$endPoint',
          jsonEncode({
            "accountNo": accountNumber,
            "inviteToken": inviteToken,
            "customerId": customerId
          }),
          headers: {
            "content-type": "application/json",
          });

    if(request.body != null && request.body is bool){
      Get.find<HomeController>().acNotVerifiedReason = null;
      return request.body;
    }else if (request.body != null && request.body['error'] != null) {
      Get.snackbar(
          'Error!', request.body['errorUserMsg'] ?? "Something went wrong",
          backgroundColor: Colors.white,
          leftBarIndicatorColor: Colors.red,
          maxWidth: 250);
      Get.find<HomeController>().acNotVerifiedReason = request.body['errorUserMsg'];
      return false;
    }

    return request.body != null && request.body;
  }
}

//? flutter build web --release; del build/onboard.zip;Compress-Archive build/web/* build/onboard.zip; explorer build
