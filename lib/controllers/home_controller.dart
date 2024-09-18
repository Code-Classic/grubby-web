import 'package:get/get.dart';

import '../models/organisation_model.dart';
import '../network/api_provider.dart';
import '../utils/snackbar_alerts.dart';

class HomeController extends GetxController {
  Iterable<DocumentList> orgsDocs = <DocumentList>[];
  String? uniqueId;
  String? OrgName;
  String? email;
  RxInt docLength = 10.obs;

  @override
  void onInit() async {
    await fetchOrganizationDoc();
    super.onInit();
  }

  Future<void> fetchOrganizationDoc() async {
    final orgDoc = await ApiProvider()
        .getOrganizationDocuments(
      uniqueId: 'aAF4JnBE1726141307297',
    )
        .catchError((e) {
      print('33333333333333333333$e');
      SnackbarAlerts().snackbarError(title: 'Error', subtitle: e.toString());
      return null;
    });

    final jsonData = OrgDocumentsModel.fromJson(orgDoc as Map<String, dynamic>);
    uniqueId = jsonData.uniqueId;
    OrgName = jsonData.name;
    email = jsonData.email;
    docLength.value = jsonData.documentList!.length;

    print('11111111111111111111111111${docLength.value}');

    orgsDocs = jsonData.documentList!;
    //});
  }
}
