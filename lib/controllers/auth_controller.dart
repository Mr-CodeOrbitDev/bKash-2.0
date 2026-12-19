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
  RxString number = RxString('');

  RxString otp = RxString('');

  RxString pin = RxString('');

  RxString fName = RxString('');

  RxString lName = RxString('');

  File? profilePicture;

  final homeController = Get.put(HomeController());

  // Sandbox accounts are created from the admin panel, so there is no
  // self-registration / OTP step here — just move straight to the PIN screen.
  Future auth() async {
    Get.toNamed(
      RouteNames.pin,
      arguments: {
        'state': 'login',
      },
    );
  }

  Future verifyOtp() async {
    final response = await ApiServices.verifyOtp(
      otp: otp.value,
    );

    final decode = jsonDecode(response.body);

    if (response.statusCode != 200) {
      return Get.snackbar('Error', decode['message']);
    }

    print(response.body);

    if (decode['state'] == 'login') {
      final response = await ApiServices.userData();

      homeController.userData.value = userModelFromJson(response.body);
      update();

    }

    return Get.toNamed(
      RouteNames.pin,
      arguments: {
        'state': decode['state'],
      },
    );
  }

  // Calls /api/v1/login with the phone number + PIN already entered.
  // Returns true on success (token + user stored), false otherwise.
  Future<bool> loginWithPin() async {
    final response = await ApiServices.login(
      phoneNumber: number.value,
      pin: pin.value,
    );

    final decoded = jsonDecode(response.body);

    if (response.statusCode != 200) {
      Get.snackbar('Error', decoded['message'] ?? 'Invalid phone number or PIN');
      return false;
    }

    final token = decoded['token'];
    final user = decoded['user'] ?? {};

    await SharedServices.setData(SetType.string, 'token', token ?? '');

    homeController.userData.value = UserModel(
      phoneNumber: user['phone_number'],
      firstName: user['display_name'],
    );
    homeController.update();

    return true;
  }

  Future setupProfile() async {
    final response = await ApiServices.profileSetup(
      pin: pin.value,
      fName: fName.value,
      lName: lName.value,
      profilePicture: profilePicture!.path,
    );

    if (response.statusCode != 200) {
      print(response.reasonPhrase);
      return Get.snackbar('Error', 'Something is wrong');
    }

    print(await response.stream.bytesToString());

    Get.offAllNamed(RouteNames.home);
  }

  pickProfilePicture() async {
    final image = await ImagePicker().pickImage(source: ImageSource.gallery);

    print(image!.path);

    profilePicture = File(image.path);

    update();
  }
}
