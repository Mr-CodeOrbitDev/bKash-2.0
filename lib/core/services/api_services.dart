import 'dart:convert';
import 'package:bKash_flutter/controllers/token_controller.dart';
import 'package:bKash_flutter/utils/endpoints.dart';
import 'package:http/http.dart' as http;

class ApiServices {
  static Future<http.Response> login({required String phoneNumber, required String pin}) async {
    return http.post(ApiEndpoints.login, headers: {'Accept':'application/json','Content-Type':'application/json'}, body: jsonEncode({'phoneNumber':phoneNumber,'pin':pin}));
  }
  static Future<http.Response> auth({required String phoneNumber}) async => http.post(ApiEndpoints.auth, body: {'phone_number': phoneNumber});
  static Future<http.Response> verifyOtp({required String otp}) async => http.post(ApiEndpoints.otpVerify, body: {'otp': otp}, headers: {'Accept':'application/json','Authorization': await authToken()});
  static Future<http.Response> sendMoney({required String amount, required String receiverNumber}) async => http.post(ApiEndpoints.sendMoney, body: {'amount':amount,'receiver_number':receiverNumber}, headers: {'Accept':'application/json','Authorization':await authToken()});
  static Future<http.Response> userData() async => http.get(ApiEndpoints.user, headers: {'Accept':'application/json','Authorization':await authToken()});
  static Future<http.Response> transactionHistory() async => http.get(ApiEndpoints.transactionHistory, headers: {'Accept':'application/json','Authorization':await authToken()});
  static Future<http.Response> checkNumber(String number) async => http.get(Uri.parse('${ApiEndpoints.checkNumber}$number'), headers: {'Accept':'application/json','Authorization':await authToken()});
  static Future<http.StreamedResponse> profileSetup({required String pin, required String fName, required String lName, required String profilePicture}) async {
    final request=http.MultipartRequest('POST',ApiEndpoints.setupProfile);
    request.headers.addAll({'Accept':'application/json','Authorization':await authToken()});
    request.fields.addAll({'pin':pin,'first_name':fName,'last_name':lName});
    request.files.add(await http.MultipartFile.fromPath('profile_picture',profilePicture));
    return request.send();
  }
}
