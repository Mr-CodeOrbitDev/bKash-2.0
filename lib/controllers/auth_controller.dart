import 'dart:convert';
import 'dart:io';
import 'package:bKash_flutter/controllers/home_controller.dart';
import 'package:bKash_flutter/core/services/api_services.dart';
import 'package:bKash_flutter/core/services/shared_services.dart';
import 'package:bKash_flutter/models/user_model.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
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
    try {
      final response = await ApiServices.login(phoneNumber:number.value.trim(),pin:pin.value);
      final decoded = jsonDecode(response.body);
      if (response.statusCode != 200) return Get.snackbar('Login failed', decoded['message'] ?? 'Invalid account number or PIN.');
      await SharedServices.setData(SetType.string,'token',decoded['token']);
      await SharedServices.setData(SetType.string,'phone',number.value.trim());
      final profile = await ApiServices.userData();
      if (profile.statusCode == 200) homeController.userData.value = userModelFromJson(profile.body);
      return Get.offAllNamed(RouteNames.home);
    } catch (_) {
      return Get.snackbar('Connection error','Could not reach the authentication server. Please try again.');
    }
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
