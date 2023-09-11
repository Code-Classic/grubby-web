
import 'dart:convert';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:encrypt/encrypt.dart' as e;
import '../utils/utf.dart';
class EncryptionHelper{
  static const String _iv="12345@L";
  static const String _key="tijoree123#";
  static const String _padding = "PKCS7";

  static const String _ivOtp = "05963#X";
  static const String _keyOtp = "TMRJGV8521@";

  static final  e.Encrypter encrypter = e.Encrypter(e.AES(
      e.Key.fromBase64(base64.encode(UTF.encodeUtf16(_key))),
      mode: e.AESMode.cbc,
      padding: _padding
  ));

  static e.IV getIv(String iv){
    return e.IV.fromBase64(base64.encode(UTF.encodeUtf16(iv)));
  }

  static String encryptBody(String input) {
    String encryptedBase64String = encrypter.encrypt(input, iv: getIv(_iv)).base64;
    return encryptedBase64String;
  }

  static String decryptBody(String encryptedText) {
    Uint8List cipherText = base64.decode(encryptedText);
    final String decrypted = encrypter.decrypt(e.Encrypted(cipherText), iv: getIv(_iv));
    return decrypted;
  }

  static Future<String> encryptOTP(String text)async{
    List<int> plaintext  = utf8.encode(text);// this string will come from parameter
    Uint8List iv = Uint8List.fromList(UTF.encodeUtf16(_ivOtp));
    SecretKey secretKey = SecretKey(UTF.encodeUtf16(_keyOtp));
    SecretBox secretBox = await AesGcm.with192bits().encrypt(plaintext, nonce: iv, secretKey: secretKey);
    String ivCiphertextMacB64 = base64.encode(secretBox.concatenation(nonce: false)); // Base64 encoding of: IV | ciphertext | MAC
    return ivCiphertextMacB64;
  }


  static Future<String> encryptText(String text)async{
    List<int> plaintext  = utf8.encode(text);// this string will come from parameter
    Uint8List iv = Uint8List.fromList(UTF.encodeUtf16(_iv));
    SecretKey secretKey = SecretKey(UTF.encodeUtf16(_key));
    SecretBox secretBox = await AesGcm.with192bits().encrypt(plaintext, nonce: iv, secretKey: secretKey);
    String ivCiphertextMacB64 = base64.encode(secretBox.concatenation(nonce: false)); // Base64 encoding of: IV | ciphertext | MAC
    return ivCiphertextMacB64;
  }

  static Future<String> decryptText(String text)async{
    Uint8List ivCiphertextMac = base64.decode(text); // from the parameter
    Uint8List iv = Uint8List.fromList(UTF.encodeUtf16(_iv));
    Uint8List ciphertext  =ivCiphertextMac.sublist(0, ivCiphertextMac.length - 16);
    Uint8List mac = ivCiphertextMac.sublist(ivCiphertextMac.length - 16);
    SecretKey secretKey = SecretKey(UTF.encodeUtf16(_key));
    SecretBox secretBox = SecretBox(ciphertext, nonce: iv, mac: Mac(mac));
    List<int> decrypted = await AesGcm.with192bits().decrypt(secretBox, secretKey: secretKey,);
    String dec = utf8.decode(decrypted);
    return dec;
  }
}