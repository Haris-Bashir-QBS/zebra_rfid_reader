// import 'package:flutter/material.dart';
// import 'package:package_info_plus/package_info_plus.dart';
// import 'package:rfid_flutter_android/rfid_flutter_android.dart';
// import 'package:signals/signals_flutter.dart';
// import 'package:zebra_rfid_reader_android_example/entity/app_global_state.dart';
// import 'package:zebra_rfid_reader_android_example/view/device_info_view.dart';
// import 'package:zebra_rfid_reader_android_example/view/rfid_main_view.dart';
// import 'package:zebra_rfid_reader_android_example/widget/feature_card.dart';
//
// class RfidFlutterAndroidScreen extends StatelessWidget {
//   const RfidFlutterAndroidScreen({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return Watch.builder(
//       builder: (context) {
//         return MaterialApp(
//           title: 'RFID Flutter Android',
//           theme: ThemeData(
//             colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
//             useMaterial3: true,
//           ),
//           home: const RfidMainPage(),
//         );
//       },
//     );
//   }
// }
//
// class RfidMainPage extends StatefulWidget {
//   const RfidMainPage({super.key});
//
//   @override
//   State<RfidMainPage> createState() => _RfidMainPageState();
// }
//
// class _RfidMainPageState extends State<RfidMainPage>
//     with TickerProviderStateMixin {
//   final _appNameAndVersion = signal('RFID Flutter Demo');
//
//   @override
//   void initState() {
//     super.initState();
//
//     PackageInfo.fromPlatform().then((packageInfo) {
//       _appNameAndVersion.value = 'RFID Flutter Demo_v${packageInfo.version}';
//     });
//
//     DeviceManager.instance.isHandset().then((res) {
//       AppGlobalState.instance.isHandset.value = res.data ?? false;
//     });
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Watch.builder(builder: (context) {
//           return Text(_appNameAndVersion.watch(context));
//         }),
//         backgroundColor: Theme.of(context).colorScheme.inversePrimary,
//         // elevation: 0,
//         actions: [],
//       ),
//       body: SafeArea(
//         child: Padding(
//           padding: const EdgeInsets.all(10.0),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.center,
//             children: [
//               Expanded(
//                 child: Column(
//                   children: [
//                     FeatureCard(
//                       title: "Device Info",
//                       subtitle: "",
//                       icon: Icons.info_outline,
//                       color: Colors.black,
//                       onTap: () {
//                         Navigator.of(context).push(
//                           MaterialPageRoute(
//                             builder: (context) => const DeviceInfoView(),
//                           ),
//                         );
//                       },
//                     ),
//                     const SizedBox(height: 10),
//                     FeatureCard(
//                       title: "Rfid Scanner",
//                       subtitle: "",
//                       icon: Icons.sensors,
//                       color: Colors.blue,
//                       onTap: () {
//                         Navigator.of(context).push(
//                           MaterialPageRoute(
//                             builder: (context) => const RfidMainView(),
//                           ),
//                         );
//                       },
//                     ),
//                     const Spacer(),
//                   ],
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
