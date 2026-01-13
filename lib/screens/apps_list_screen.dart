import 'package:flutter/material.dart';
import 'package:device_apps/device_apps.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppsListScreen extends StatefulWidget {
  const AppsListScreen({super.key});

  @override
  State<AppsListScreen> createState() => _AppsListScreenState();
}

class _AppsListScreenState extends State<AppsListScreen> {
  List<Application> _apps = [];
  List<String> _savedPackageNames = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final prefs = await SharedPreferences.getInstance();
    List<String> saved = prefs.getStringList('whitelist_packages') ?? [];

    // Lấy danh sách app
    final apps = await DeviceApps.getInstalledApplications(
      includeAppIcons: true,
      includeSystemApps: true, 
      onlyAppsWithLaunchIntent: true,
    );
    apps.sort((a, b) => a.appName.toLowerCase().compareTo(b.appName.toLowerCase()));

    if (mounted) {
      setState(() {
        _savedPackageNames = saved;
        _apps = apps;
        _isLoading = false;
      });
    }
  }

  Future<void> _toggleApp(String packageName, bool isSelected) async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      if (isSelected) {
        _savedPackageNames.add(packageName);
      } else {
        _savedPackageNames.remove(packageName);
      }
    });
    await prefs.setStringList('whitelist_packages', _savedPackageNames);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Chọn App Được Phép"), backgroundColor: Colors.indigo, foregroundColor: Colors.white),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              itemCount: _apps.length,
              itemBuilder: (context, index) {
                Application app = _apps[index];
                bool isSelected = _savedPackageNames.contains(app.packageName);
                return CheckboxListTile(
                  activeColor: Colors.indigo,
                  secondary: app is ApplicationWithIcon ? Image.memory(app.icon, width: 40) : const Icon(Icons.android),
                  title: Text(app.appName),
                  value: isSelected,
                  onChanged: (val) => _toggleApp(app.packageName, val!),
                );
              },
            ),
    );
  }
}