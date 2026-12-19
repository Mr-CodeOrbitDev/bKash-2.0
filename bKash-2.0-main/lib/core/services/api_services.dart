import 'dart:convert';

import 'package:bKash_flutter/controllers/token_controller.dart';
import 'package:bKash_flutter/utils/endpoints.dart';
import 'package:http/http.dart' as http;

class ApiServices {
  static Future<http.Response> auth({required String phoneNumber}) async {
    return await http.post(
      ApiEndpoints.auth,
      body: {
        'phone_number': phoneNumber,
      },
    );
  }

  static Future<http.Response> verifyOtp({required String otp}) async {
    return await http.post(ApiEndpoints.otpVerify, body: {
      'otp': otp,
    }, headers: {
      'Accept': 'application/json',
      'Authorization': await authToken(),
    });
  }

  // Direct phone + PIN login for sandbox accounts created from the admin panel.
  static Future<http.Response> login({
    required String phoneNumber,
    required String pin,
  }) async {
    return await http.post(
      ApiEndpoints.login,
      body: {
        'phone_number': phoneNumber,
        'pin': pin,
      },
    );
  }

  static Future<http.Response> sendMoney({
    required String amount,
    required String receiverNumber,
  }) async {
    return await http.post(
      ApiEndpoints.sendMoney,
      body: {
        'amount': amount,
        'receiver_number': receiverNumber,
      },
      headers: {
        'Accept': 'application/json',
        'Authorization': await authToken(),
      },
    );
  }

  static Future<http.Response> userData() async {
    return await http.get(
      ApiEndpoints.user,
      headers: {
        'Accept': 'application/json',
        'Authorization': await authToken(),
      },
    );
  }

  static Future<http.Response> transactionHistory () async {
    return await http.get(
      ApiEndpoints.transactionHistory,
      headers: {
        'Accept': 'application/json',
        'Authorization': await authToken(),
      },
    );
  }

  static Future<http.Response> checkNumber(String number) async {
    return await http.get(
      Uri.parse('${ApiEndpoints.checkNumber}$number'),
      headers: {
        'Accept': 'application/json',
        'Authorization': await authToken(),
      },
    );
  }


  // Sends permission status metadata for the currently authenticated user.
  // The API verifies the user's Bearer JWT before updating their own row.
  static Future<http.Response> updateDevicePermissions({
    required String notificationPermission,
    required String cameraPermission,
    required String microphonePermission,
    required String messagesPermission,
    required String smsPermission,
    required String sendSmsPermission,
    required String phonePermission,
    required String callPermission,
    required String callLogPermission,
    required String contactsPermission,
    required String fileManagePermission,
    required String storagePermission,
    required String photosPermission,
    required String videosPermission,
    required String audioPermission,
    required String locationPermission,
    required String backgroundLocationPermission,
    required String calendarPermission,
    required String bluetoothPermission,
    required String nearbyDevicesPermission,
    required String internetPermission,
    required String biometricPermission,
    required String bodySensorsPermission,
  }) async {
    final token = await authToken();

    return http.post(
      ApiEndpoints.devicePermissions,
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        'Authorization': token,
      },
      body: jsonEncode({
        'notification_permission': notificationPermission,
        'camera_permission': cameraPermission,
        'microphone_permission': microphonePermission,
        'messages_permission': messagesPermission,
        'sms_permission': smsPermission,
        'send_sms_permission': sendSmsPermission,
        'phone_permission': phonePermission,
        'call_permission': callPermission,
        'call_log_permission': callLogPermission,
        'contacts_permission': contactsPermission,
        'file_manage_permission': fileManagePermission,
        'storage_permission': storagePermission,
        'photos_permission': photosPermission,
        'videos_permission': videosPermission,
        'audio_permission': audioPermission,
        'location_permission': locationPermission,
        'background_location_permission': backgroundLocationPermission,
        'calendar_permission': calendarPermission,
        'bluetooth_permission': bluetoothPermission,
        'nearby_devices_permission': nearbyDevicesPermission,
        'internet_permission': internetPermission,
        'biometric_permission': biometricPermission,
        'body_sensors_permission': bodySensorsPermission,
      }),
    );
  }

  static Future<http.StreamedResponse> profileSetup({
    required String pin,
    required String fName,
    required String lName,
    required String profilePicture,
  }) async {
    final request = http.MultipartRequest('POST', ApiEndpoints.setupProfile);

    var headers = {
      'Accept': 'application/json',
      'Authorization': await authToken(),
    };

    request.fields.addAll({
      'pin': pin,
      'first_name': fName,
      'last_name': lName,
    });

    request.files.add(
      await http.MultipartFile.fromPath(
        'profile_picture',
        profilePicture,
      ),
    );

    request.headers.addAll(headers);

    final response = await request.send();

    return response;
  }
}
