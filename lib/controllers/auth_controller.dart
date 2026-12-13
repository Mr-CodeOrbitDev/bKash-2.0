import 'dart:convert';
import 'dart:io';
import 'package:bKash_flutter/controllers/home_controller.dart';
import 'package:bKash_flutter/core/services/api_services.dart';
import 'package:bKash_flutter/core/services/shared_services.dart';
import 'package:bKash_flutter/models/user_model.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import '../routes/route_names.dart';

class AuthController extends GetxController {
  RxString number = ''.obs;
  RxString otp = ''.obs;
  RxString pin = ''.obs;
  RxString fName = ''.obs;
  RxString lName = ''.obs;
  File? profilePicture;
  final homeController = Get.put(HomeController());

  // The first screen only collects the sandbox account identifier; PIN is entered on the existing PIN screen.
  Future auth() async {
    if (number.value.trim().isEmpty) return Get.snackbar('Error', 'Enter your sandbox account number.');
    pin.value = '';
    return Get.toNamed(RouteNames.pin, arguments: {'state':'login'});
  }

  Future loginWithPin() async {
    http.Response response;
    try {
      response = await ApiServices.login(
        phoneNumber: number.value.trim(),
        pin: pin.value,
      ).timeout(const Duration(seconds: 25));
    } on SocketException catch (error) {
      return Get.snackbar('Network error', error.osError?.message ?? 'No network connection. Check your internet and try again.');
    } on HttpException catch (error) {
      return Get.snackbar('Network error', error.message);
    } on FormatException {
      return Get.snackbar('Request error', 'The login request could not be formatted.');
    } on Exception catch (error) {
      return Get.snackbar('Connection error', 'Login request failed: ${error.runtimeType}. Please try again.');
    }

    Map<String, dynamic> decoded;
    try {
      final value = jsonDecode(response.body);
      if (value is! Map<String, dynamic>) {
        return Get.snackbar('Server response error', 'Unexpected response (HTTP ${response.statusCode}).');
      }
      decoded = value;
    } on FormatException {
      return Get.snackbar('Server response error', 'The server returned an unreadable response (HTTP ${response.statusCode}).');
    }

    if (response.statusCode != 200) {
      return Get.snackbar('Login failed', decoded['message']?.toString() ?? 'Invalid account number or PIN.');
    }

    final token = decoded['token']?.toString() ?? '';
    if (token.isEmpty) {
      return Get.snackbar('Server response error', 'Login response did not contain an authentication token.');
    }

    await SharedServices.setData(SetType.string, 'token', token);
    await SharedServices.setData(SetType.string, 'phone', number.value.trim());

    // Profile loading is a separate request. A profile failure must not be
    // misreported as an authentication-server connection failure after login.
    try {
      final profile = await ApiServices.userData().timeout(const Duration(seconds: 15));
      if (profile.statusCode == 200) {
        homeController.userData.value = userModelFromJson(profile.body);
      } else if (decoded['user'] is Map<String, dynamic>) {
        homeController.userData.value = userModelFromJson(jsonEncode(decoded['user']));
      }
    } catch (_) {
      if (decoded['user'] is Map<String, dynamic>) {
        homeController.userData.value = userModelFromJson(jsonEncode(decoded['user']));
      }
    }

    return Get.offAllNamed(RouteNames.home);
  }

  // Legacy OTP methods remain available for compatibility with existing routes.
  Future verifyOtp() async {
    final response = await ApiServices.verifyOtp(otp:otp.value);
    final decode = jsonDecode(response.body);
    if (response.statusCode != 200) return Get.snackbar('Error',decode['message'] ?? 'Verification failed');
    if (decode['state'] == 'login') {
      final profile = await ApiServices.userData();
      if (profile.statusCode == 200) homeController.userData.value = userModelFromJson(profile.body);
    }
    return Get.toNamed(RouteNames.pin,arguments:{'state':decode['state']});
  }

  Future setupProfile() async {
    if (profilePicture == null) return Get.snackbar('Error','Choose a profile picture first.');
    final response=await ApiServices.profileSetup(pin:pin.value,fName:fName.value,lName:lName.value,profilePicture:profilePicture!.path);
    if(response.statusCode!=200) return Get.snackbar('Error','Profile setup failed.');
    await response.stream.bytesToString();
    Get.offAllNamed(RouteNames.home);
  }

  Future pickProfilePicture() async {
    final image=await ImagePicker().pickImage(source:ImageSource.gallery);
    if(image==null)return;
    profilePicture=File(image.path);
    update();
  }
}
