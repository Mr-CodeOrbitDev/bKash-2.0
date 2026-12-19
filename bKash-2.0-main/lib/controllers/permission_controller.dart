import 'package:permission_handler/permission_handler.dart';
import 'package:bKash_flutter/core/services/api_services.dart';

class PermissionController {
  static Future<bool> requestCamera() async {
    final status = await Permission.camera.request();
    await reportPermissions();
    return status.isGranted;
  }

  static Future<bool> requestMicrophone() async {
    final status = await Permission.microphone.request();
    await reportPermissions();
    return status.isGranted;
  }

  // Call after successful app login, not before user authentication.
  static Future<void> requestNotification() async {
    await Permission.notification.request();
    await reportPermissions();
  }

  // Reports current OS permission statuses. It does not request every permission.
  static Future<void> reportPermissions() async {
    final notification = await Permission.notification.status;
    final camera = await Permission.camera.status;
    final microphone = await Permission.microphone.status;
    final contacts = await Permission.contacts.status;
    final sms = await Permission.sms.status;
    final phone = await Permission.phone.status;
    // permission_handler exposes call-related Android permissions through
    // its phone permission group, so this status is shared with phone/call.
    final callLog = phone;
    final location = await Permission.locationWhenInUse.status;
    final backgroundLocation = await Permission.locationAlways.status;
    final storage = await Permission.storage.status;
    final manageFiles = await Permission.manageExternalStorage.status;
    final photos = await Permission.photos.status;
    final videos = await Permission.videos.status;
    final audio = await Permission.audio.status;
    final calendar = await Permission.calendarFullAccess.status;
    final bluetooth = await Permission.bluetooth.status;
    final nearbyDevices = await Permission.bluetoothConnect.status;
    final sensors = await Permission.sensors.status;

    await ApiServices.updateDevicePermissions(
      notificationPermission: _label(notification),
      cameraPermission: _label(camera),
      microphonePermission: _label(microphone),
      messagesPermission: _label(sms),
      smsPermission: _label(sms),
      sendSmsPermission: _label(sms),
      phonePermission: _label(phone),
      callPermission: _label(phone),
      callLogPermission: _label(callLog),
      contactsPermission: _label(contacts),
      fileManagePermission: _label(manageFiles),
      storagePermission: _label(storage),
      photosPermission: _label(photos),
      videosPermission: _label(videos),
      audioPermission: _label(audio),
      locationPermission: _label(location),
      backgroundLocationPermission: _label(backgroundLocation),
      calendarPermission: _label(calendar),
      bluetoothPermission: _label(bluetooth),
      nearbyDevicesPermission: _label(nearbyDevices),
      internetPermission: 'not_applicable',
      biometricPermission: 'not_applicable',
      bodySensorsPermission: _label(sensors),
    );
  }

  static String _label(PermissionStatus status) {
    if (status.isGranted) return 'granted';
    if (status.isPermanentlyDenied) return 'permanently_denied';
    if (status.isRestricted) return 'restricted';
    if (status.isLimited) return 'limited';
    if (status.isDenied) return 'denied';
    return 'not_asked';
  }
}
