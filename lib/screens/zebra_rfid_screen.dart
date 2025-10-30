import 'dart:async';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:zebra_rfid_reader_android/zebra_rfid_reader_android.dart';
import 'package:zebra_rfid_reader_platform_interface/zebra_rfid_reader_platform_interface.dart';

class TagData {
  final String tagId;
  final int? rssi;
  final DateTime timestamp;

  TagData({
    required this.tagId,
    this.rssi,
    required this.timestamp,
  });
}

class ZebraRfidScreen extends StatefulWidget {
  const ZebraRfidScreen({super.key});

  @override
  State<ZebraRfidScreen> createState() => _ZebraRfidScreenState();
}

class _ZebraRfidScreenState extends State<ZebraRfidScreen> {
  final _platform = ZebraRfidReaderAndroid();
  final List<TagData> _allTags = [];
  final Map<String, TagData> _uniqueTags = {};
  bool _connected = false;
  bool _isZebraDevice = false;
  bool _checkingDevice = true;
  bool _isConnecting = false;
  bool _showUniqueOnly = false;

  StreamSubscription<dynamic>? _tagSubscription;
  StreamSubscription<dynamic>? _statusSubscription;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _checkIfZebraDevice();
      if (_isZebraDevice) {
        await _initPlatformState();
      }
    });
  }

  @override
  void dispose() {
    _tagSubscription?.cancel();
    _statusSubscription?.cancel();
    super.dispose();
  }

  Future<void> _checkIfZebraDevice() async {
    try {
      final deviceInfo = DeviceInfoPlugin();
      final androidInfo = await deviceInfo.androidInfo;
      final manufacturer = androidInfo.manufacturer.toLowerCase();
      final model = androidInfo.model.toLowerCase();
      print("Device Manufacturer: $manufacturer, Model: $model");
      setState(() {
        _isZebraDevice =
            manufacturer.contains('zebra') || model.contains('zebra');
        _checkingDevice = false;
      });

      if (!_isZebraDevice) {
        debugPrint("⚠️ This is not a Zebra RFID device: $manufacturer $model");
      }
    } catch (e) {
      debugPrint("Error checking device info: $e");
      setState(() => _checkingDevice = false);
    }
  }

  Future<void> _initPlatformState() async {
    try {
      _tagSubscription = _platform.onRfidReadEvent().listen((event) {
        _playBeep();
        setState(() {
          RfidData readRfid = event.rfid;
          final tagData = TagData(
            tagId: readRfid.data,
            rssi: readRfid.rssi,
            timestamp: DateTime.now(),
          );

          _allTags.insert(0, tagData);
          _uniqueTags[readRfid.data] = tagData;
        });
      });

      _statusSubscription = _platform.onScannerStatusEvent().listen((event) {
        setState(() {
          _connected = event.status.isConnected;
          _isConnecting = false;
        });
      });
    } catch (e) {
      debugPrint("Error initializing Zebra platform: $e");
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error initializing RFID reader: $e')),
      );
    }
  }

  void _playBeep() {
    try {
      SystemSound.play(SystemSoundType.click);
      HapticFeedback.lightImpact();
    } catch (e) {
      debugPrint("Error playing sound: $e");
    }
  }

  Future<void> _handleConnectToggle() async {
    setState(() => _isConnecting = true);

    try {
      if (_connected) {
        await _platform.disconnect();
        setState(() {
          _connected = false;
          _allTags.clear();
          _uniqueTags.clear();
        });
      } else {
        await _platform.connect();
        setState(() {
          _connected = true;
          _allTags.clear();
          _uniqueTags.clear();
        });
      }
    } catch (e) {
      debugPrint("Connection error: $e");
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Connection error: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => _isConnecting = false);
      }
    }
  }

  Color _getRssiColor(int? rssi) {
    if (rssi == null) return Colors.grey;
    if (rssi >= -50) return Colors.green;
    if (rssi >= -65) return Colors.lightGreen;
    if (rssi >= -75) return Colors.orange;
    return Colors.red;
  }

  String _getRssiLabel(int? rssi) {
    if (rssi == null) return 'N/A';
    if (rssi >= -50) return 'Excellent';
    if (rssi >= -65) return 'Good';
    if (rssi >= -75) return 'Fair';
    return 'Weak';
  }

  int _getRssiSignalBars(int? rssi) {
    if (rssi == null) return 0;
    if (rssi >= -50) return 4;
    if (rssi >= -65) return 3;
    if (rssi >= -75) return 2;
    return 1;
  }

  Widget _buildSignalStrengthIndicator(int? rssi) {
    final bars = _getRssiSignalBars(rssi);
    final color = _getRssiColor(rssi);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(4, (index) {
        final height = 4.0 + (index * 3.0);
        return Container(
          width: 3,
          height: height,
          margin: const EdgeInsets.only(right: 1.5),
          decoration: BoxDecoration(
            color: index < bars ? color : Colors.grey.shade300,
            borderRadius: BorderRadius.circular(1),
          ),
        );
      }),
    );
  }

  Widget _buildDashboard() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        border: Border(
          bottom: BorderSide(color: Colors.grey.shade300, width: 1),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildStatCard(
              'Total',
              _allTags.length.toString(),
              Icons.receipt_long,
              Colors.blue,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildStatCard(
              'Unique',
              _uniqueTags.length.toString(),
              Icons.label,
              Colors.green,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(
      String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 2,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
              Text(
                label,
                style: TextStyle(
                  fontSize: 10,
                  color: Colors.grey.shade600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAllTagsList() {
    return ListView.builder(
      padding: const EdgeInsets.all(8),
      itemCount: _allTags.length,
      itemBuilder: (context, index) {
        final tagData = _allTags[index];
        final tag = tagData.tagId;
        final isFirstOccurrence =
            _allTags.indexWhere((t) => t.tagId == tag) == index;
        final occurrenceCount = _allTags.where((t) => t.tagId == tag).length;

        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          elevation: isFirstOccurrence ? 2 : 1,
          color: isFirstOccurrence ? Colors.blue.shade50 : Colors.white,
          child: ListTile(
            dense: true,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            leading: CircleAvatar(
              backgroundColor:
                  isFirstOccurrence ? Colors.blue : Colors.grey.shade400,
              radius: 16,
              child: Text(
                '${index + 1}',
                style: const TextStyle(color: Colors.white, fontSize: 11),
              ),
            ),
            title: Text(
              tag,
              style: TextStyle(
                fontFamily: 'monospace',
                fontSize: 13,
                fontWeight:
                    isFirstOccurrence ? FontWeight.bold : FontWeight.normal,
              ),
            ),
            subtitle: Row(
              children: [
                _buildSignalStrengthIndicator(tagData.rssi),
                const SizedBox(width: 6),
                Text(
                  tagData.rssi != null
                      ? '${tagData.rssi} dBm'
                      : 'No signal data',
                  style: TextStyle(
                    fontSize: 10,
                    color: _getRssiColor(tagData.rssi),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(width: 4),
                Text(
                  '• ${_getRssiLabel(tagData.rssi)}',
                  style: TextStyle(
                    fontSize: 10,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
            trailing: isFirstOccurrence
                ? occurrenceCount > 1
                    ? Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.orange,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          'x$occurrenceCount',
                          style: const TextStyle(
                            fontSize: 11,
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      )
                    : Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.green,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text(
                          'NEW',
                          style: TextStyle(fontSize: 9, color: Colors.white),
                        ),
                      )
                : const Icon(Icons.repeat, color: Colors.grey, size: 16),
          ),
        );
      },
    );
  }

  Widget _buildUniqueTagsList() {
    final uniqueTagsList = _uniqueTags.entries.toList();

    return ListView.builder(
      padding: const EdgeInsets.all(8),
      itemCount: uniqueTagsList.length,
      itemBuilder: (context, index) {
        final entry = uniqueTagsList[index];
        final tag = entry.key;
        final tagData = entry.value;
        final occurrenceCount = _allTags.where((t) => t.tagId == tag).length;

        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          elevation: 1,
          child: ListTile(
            dense: true,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            leading: CircleAvatar(
              backgroundColor: Colors.green,
              radius: 16,
              child: Text(
                '${index + 1}',
                style: const TextStyle(color: Colors.white, fontSize: 11),
              ),
            ),
            title: Text(
              tag,
              style: const TextStyle(
                fontFamily: 'monospace',
                fontSize: 13,
              ),
            ),
            subtitle: Row(
              children: [
                _buildSignalStrengthIndicator(tagData.rssi),
                const SizedBox(width: 6),
                Text(
                  tagData.rssi != null
                      ? '${tagData.rssi} dBm'
                      : 'No signal data',
                  style: TextStyle(
                    fontSize: 10,
                    color: _getRssiColor(tagData.rssi),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(width: 4),
                Text(
                  '• ${_getRssiLabel(tagData.rssi)}',
                  style: TextStyle(
                    fontSize: 10,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
            trailing: occurrenceCount > 1
                ? Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.blue,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      'x$occurrenceCount',
                      style: const TextStyle(
                        fontSize: 11,
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  )
                : null,
          ),
        );
      },
    );
  }

  Widget _buildConnectionToggle() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(color: Colors.grey.shade300, width: 1),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: _connected ? Colors.green : Colors.grey,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                _connected ? 'Connected' : 'Disconnected',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: _connected ? Colors.green : Colors.grey.shade700,
                ),
              ),
            ],
          ),
          if (_isConnecting)
            const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          else
            Transform.scale(
              scale: 0.8,
              child: Switch(
                value: _connected,
                onChanged: (value) => _handleConnectToggle(),
                activeColor: Colors.green,
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_checkingDevice) {
      return const Center(child: CircularProgressIndicator());
    }

    if (!_isZebraDevice) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.warning_amber_rounded, size: 64, color: Colors.orange),
              SizedBox(height: 16),
              Text(
                'Not a Zebra Device',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 8),
              Text(
                'This application requires a Zebra RFID reader device to function properly.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: Colors.grey),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      children: [
        _buildConnectionToggle(),
        _buildDashboard(),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border(
              bottom: BorderSide(color: Colors.grey.shade300, width: 1),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _showUniqueOnly ? 'Showing Unique Tags' : 'Showing All Reads',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
              OutlinedButton.icon(
                onPressed: () {
                  setState(() {
                    _showUniqueOnly = !_showUniqueOnly;
                  });
                },
                icon: Icon(
                  _showUniqueOnly ? Icons.view_list : Icons.filter_list,
                  size: 16,
                ),
                label: Text(
                  _showUniqueOnly ? 'Show All' : 'Show Unique',
                  style: const TextStyle(fontSize: 12),
                ),
                style: OutlinedButton.styleFrom(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  minimumSize: const Size(0, 32),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: _allTags.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.nfc,
                        size: 64,
                        color: Colors.grey.shade400,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        _connected
                            ? 'Waiting for RFID tags...'
                            : 'Connect to start reading',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                )
              : _showUniqueOnly
                  ? _buildUniqueTagsList()
                  : _buildAllTagsList(),
        ),
      ],
    );
  }
}
