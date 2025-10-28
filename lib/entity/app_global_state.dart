import 'package:flutter/material.dart';
import 'package:rfid_flutter_android/rfid_flutter_android.dart';
import 'package:signals/signals.dart';

class AppGlobalState {
  // 单例实例
  static final AppGlobalState _instance = AppGlobalState._();

  static AppGlobalState get instance => _instance;

  // 全局状态 signals
  final Signal<Locale> currentLocale = Signal(const Locale('en'));
  final Signal<bool> isHandset = Signal(true);

  AppGlobalState._() {
    DeviceManager.instance.isHandset().then((res) {
      isHandset.value = res.isEffective;
    });
  }
}
