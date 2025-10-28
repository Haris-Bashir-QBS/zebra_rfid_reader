import 'package:rfid_flutter_android/rfid_flutter_android.dart';
import 'package:zebra_rfid_reader_android_example/entity/app_global_state.dart';

class RfidManager {
  static RfidInterface get instance {
    if (AppGlobalState.instance.isHandset.value) {
      return RfidWithUart.instance;
    } else {
      return RfidWithUra4.instance;
    }
  }
}
