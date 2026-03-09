import 'dart:io';

import 'package:flutter/services.dart';

class RuStoreService {
  RuStoreService._();

  static final RuStoreService instance = RuStoreService._();

  static const MethodChannel _channel = MethodChannel(
    'com.example.cyber_runner/rustore',
  );

  bool get isSupported => Platform.isAndroid;

  Future<bool> checkForUpdate() async {
    if (!isSupported) {
      return false;
    }
    final result = await _channel.invokeMethod<bool>('checkForUpdate');
    return result ?? false;
  }

  Future<int?> startFlexibleUpdate() async {
    if (!isSupported) {
      return null;
    }
    return _channel.invokeMethod<int>('startFlexibleUpdate');
  }

  Future<bool> completeUpdate() async {
    if (!isSupported) {
      return false;
    }
    final result = await _channel.invokeMethod<bool>('completeUpdate');
    return result ?? false;
  }

  Future<bool> requestReview() async {
    if (!isSupported) {
      return false;
    }
    final result = await _channel.invokeMethod<bool>('requestReview');
    return result ?? false;
  }

  Future<bool> launchReview() async {
    if (!isSupported) {
      return false;
    }
    final result = await _channel.invokeMethod<bool>('launchReview');
    return result ?? false;
  }

  Future<bool> requestAndLaunchReview() async {
    if (!isSupported) {
      return false;
    }
    final prepared = await requestReview();
    if (!prepared) {
      return false;
    }
    return launchReview();
  }
}
