import 'package:dio/src/response.dart';

import '../models/organisation_model.dart';
import 'api_helper.dart';

const buildVariant = String.fromEnvironment('VARIANT', defaultValue: 'staging');

class ApiProvider{
  final ApiHelper _apiHelper = ApiHelper.to;
  // GetHttpClient get httpClient => GetHttpClient(
  //       allowAutoSignedCert: super.allowAutoSignedCert,
  //       baseUrl: _baseUrl,
  //       findProxy: super.findProxy,
  //       followRedirects: super.followRedirects,
  //       maxAuthRetries: super.maxAuthRetries,
  //       maxRedirects: super.maxRedirects,
  //       sendUserAgent: super.sendUserAgent,
  //       timeout: const Duration(seconds: 30),
  //       userAgent: super.userAgent,
  //       trustedCertificates: super.trustedCertificates,
  //       withCredentials: super.withCredentials,
  //     );

  // final _baseUrl = 'https://api.tijoree.money';
  // final _baseUrl = buildVariant.toLowerCase() == 'dev'
  //     ? 'https://apidev.tijoree.money:8443'
  //     : buildVariant.toLowerCase() == 'stage'
  //         ? 'https://apistage.tijoree.money:8443'
  //         : 'https://api.tijoree.money:8443';
  // final _baseUrl = 'https://api.tijoree.money:8443';

  // Future<List<BillerReceiptsModel>?> getReceiptsByTijoreeIds({
  //   int? page = 0,
  //   int? size = 10,
  //   String? search,
  //   String? fromDate,
  //   String? toDate,
  // }) async {
  //   final body = {
  //     'page': page,
  //     'size': size,
  //     'sort_type': 'desc',
  //     'sort_by': 'creationDate',
  //     'date_from': fromDate,
  //     'date_to': toDate,
  //     'searchKey': search,
  //   };
  //   final resp = await _apiHelper
  //       .apiPost(
  //     '/getSuccessTransactions',
  //     body,
  //     servicePath: 'utility-bills/transactions',
  //   )
  //       .catchError((e) {
  //     throw Exception(e);
  //   });
  //   if (resp.data != null && resp.data is List<dynamic>) {
  //     return (resp.data as List<dynamic>)
  //         .map((e) => BillerReceiptsModel.fromJson(e as Map<String, dynamic>))
  //         .toList();
  //   } else {
  //     throw Exception(resp.data);
  //   }
  // }

  Future getOrganizationDocuments({
    required String uniqueId,
  }) async {
    final resp = await _apiHelper
        .apiGet(
      'doc-collection/fetch-company?uniqueId=$uniqueId',
      servicePath: '/utility-mail/',
    )
        .catchError((e) {
      throw Exception(e);
    });
    print('6666666666666666666666666666$resp');
    return resp.data;
  }
}
