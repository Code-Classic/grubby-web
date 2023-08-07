import 'package:get/get.dart';

class AppTexts extends Translations {
  static const welcome = "Welcome";

  static const thankYou = "Thank you";

  static const thisLinkExpired = "This link has expired";

  static const thisAccountAlreadyOnBoarded =
      "This account has been already on-boarded. If any issue persists contact Tijoree for assistance";

  static const accountAlreadyOnBoardedTitle = "Account Already On-boarded";

  static const thisLinkInvalid = "This link is invalid";

  static const contactTijoreeReceiveNewLink =
      "Please contact Tijoree to receive a new URL. The URL will be active for 24 hours";

  static const accountWillBeActivatedWithin24Hours =
      "Your account will be activated within 24 hours";

  static const fewClicksAwayFromVerifyingYourself =
      'You are just few clicks away from verifying yourself.';

  static const businessName = '';

  static const enterYourRegisteredMobileNumber =
      'Please enter your registered mobile number';

  static const enterYourRegisteredEmailAddress =
      'Please enter your registered Email Address';

  static const enterYourCustomerID = 'Please enter your Customer ID';
  static const enterYourRelationshipManager =
      'Please enter your Relationship Manager';

  static const enterYourAccountNumber = 'Please enter your Account Number';

  static const enterYourIfscCode = 'Please enter your IFSC Code';

  static const thisLinkWillExpireWithin24Hrs =
      'NOTE: This link will expire within 24 hrs.';

  static const iHaveReadAll = 'I have read all ';

  static const termsAndConditions = 'Terms and Conditions';

  static const submit = 'Submit';

  static const hintMobileNumber = 'XXXXXX';
  static const hintEmailAddress = 'XXXXXXXXX@XXXXX.com';
  static const hintCustomerId = 'XXX';
  static const hintRelationshipManager = 'XXXX';
  static const hintAccountNumber = 'XXXXXXXXXXX';
  static const hintIfscCode = '0XXXX20';

  static const yesbIfscPrefix = 'YESB';

  static const confirmSubmission = 'Confirm Submission!';

  static const cancel = 'Cancel';

  static const invalidMobileNumber = 'Invalid mobile number';
  static const invalidEmail = 'Invalid email';
  static const emailMismatch = 'Email does not match';
  static const invalidCustomerId = 'Invalid customer Id';
  static const invalidName = 'Invalid name';
  static const invalidAccountNumber = 'Invalid account number';
  static const contactTijoreeForSolution = 'Server Issue. Please contact Tijoree for assistance.';
  static const invalidIfscCode = 'Please Enter IFSC code';

  static const areYouSureInfoProvidedIsCorrect =
      'Are you sure the information you provided is correct?';
  @override
  Map<String, Map<String, String>> get keys => {
        'en_US': {
          welcome: welcome,
          thankYou: thankYou,
          thisLinkExpired: thisLinkExpired,
          contactTijoreeReceiveNewLink: contactTijoreeReceiveNewLink,
          accountWillBeActivatedWithin24Hours:
              accountWillBeActivatedWithin24Hours,
          fewClicksAwayFromVerifyingYourself:
              fewClicksAwayFromVerifyingYourself,
          businessName: businessName,
          enterYourRegisteredMobileNumber: enterYourRegisteredMobileNumber,
          enterYourRegisteredEmailAddress: enterYourRegisteredEmailAddress,
          enterYourCustomerID: enterYourCustomerID,
          enterYourAccountNumber: enterYourAccountNumber,
          thisLinkWillExpireWithin24Hrs: thisLinkWillExpireWithin24Hrs,
          iHaveReadAll: iHaveReadAll,
          termsAndConditions: termsAndConditions,
          submit: submit,
          hintMobileNumber: hintMobileNumber,
          hintEmailAddress: hintEmailAddress,
          hintCustomerId: hintCustomerId,
          hintAccountNumber: hintAccountNumber,
          confirmSubmission: confirmSubmission,
          cancel: cancel,
          areYouSureInfoProvidedIsCorrect: areYouSureInfoProvidedIsCorrect,
          invalidMobileNumber: invalidMobileNumber,
          invalidEmail: invalidEmail,
          invalidCustomerId: invalidCustomerId,
          invalidAccountNumber: invalidAccountNumber,
          thisLinkInvalid: thisLinkInvalid,
        },
      };
}
