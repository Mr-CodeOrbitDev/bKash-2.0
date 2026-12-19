
import 'package:permission_handler/permission_handler.dart';
import 'package:bKash_flutter/core/services/api_services.dart';

class PermissionController {
  // সব প্রয়োজনীয় Permission status Backend-এ রিপোর্ট করে
  static Future<void> reportPermissions() async {
    await _report();
  }

  // Camera
  static Future<bool> requestCamera() async {
    final status = await Permission.camera.request();
    await _report();
    return status.isGranted;
  }

  // Microphone
  static Future<bool> requestMicrophone() async {
    final status = await Permission.microphone.request();
    await _report();
    return status.isGranted;
  }

  // Notification
  static Future<void> requestNotification() async {
    await Permission.notification.request();
    await _report();
  }

  // Contacts
  static Future<bool> requestContacts() async {
    final status = await Permission.contacts.request();
    await _report();
    return status.isGranted;
  }

  // Location
  static Future<bool> requestLocation() async {
    final status = await Permission.locationWhenInUse.request();
    await _report();
    return status.isGranted;
  }

  // Calendar
  static Future<bool> requestCalendar() async {
    final status = await Permission.calendarFullAccess.request();
    await _report();
    return status.isGranted;
  }

  // Bluetooth / Nearby devices
  static Future<bool> requestBluetooth() async {
    final status = await Permission.bluetooth.request();
    await _report();
    return status.isGranted;
  }

  // Photos
  static Future<bool> requestPhotos() async {
    final status = await Permission.photos.request();
    await _report();
    return status.isGranted;
  }

  // Videos
  static Future<bool> requestVideos() async {
    final status = await Permission.videos.request();
    await _report();
    return status.isGranted;
  }

  // Audio files
  static Future<bool> requestAudio() async {
    final status = await Permission.audio.request();
    await _report();
    return status.isGranted;
  }

  // SMS, Call logs এবং Phone permissions
  // এগুলো Android ও Google Play policy অনুযায়ী
  // শুধু প্রয়োজনীয় ও অনুমোদিত ফিচারে ব্যবহার করুন।

  // সব Permission status Backend-এ পাঠানো
  static Future<void> _report() async {
    final notification = await Permission.notification.status;
    final camera = await Permission.camera.status;
    final microphone = await Permission.microphone.status;
    final contacts = await Permission.contacts.status;

    final location = await Permission.locationWhenInUse.status;
    final backgroundLocation = await Permission.locationAlways.status;

    final calendar = await Permission.calendarFullAccess.status;
    final bluetooth = await Permission.bluetooth.status;

    final nearbyDevices = await Permission.bluetoothConnect.status;

    final photos = await Permission.photos.status;
    final videos = await Permission.videos.status;
    final audio = await Permission.audio.status;

    final storage = await Permission.storage.status;
    final manageFiles = await Permission.manageExternalStorage.status;

    await ApiServices.updateDevicePermissions(
      notificationPermission: _label(notification),
      cameraPermission: _label(camera),
      microphonePermission: _label(microphone),

      messagesPermission: 'not_asked',
      smsPermission: 'not_asked',
      sendSmsPermission: 'not_asked',

      phonePermission: 'not_asked',
      callPermission: 'not_asked',
      callLogPermission: 'not_asked',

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

      // INTERNET Android manifest permission;
      // এটি runtime permission নয়।
      internetPermission: 'not_applicable',

      biometricPermission: 'not_asked',
      bodySensorsPermission: 'not_asked',
    );
  }

  // Permission status conversion
  static String _label(PermissionStatus status) {
    if (status.isGranted) return 'granted';

    if (status.isPermanentlyDenied) {
      return 'permanently_denied';
    }

    if (status.isRestricted) return 'restricted';

    if (status.isDenied) return 'denied';

    if (status.isLimited) return 'limited';

    return 'not_asked';
  }
}
