// FILE: lib/settings_page.dart
// ==========================================================
// SETTINGS SCREEN
// Handles dynamic configuration using Local Storage.
// ==========================================================

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart'; // Plugin for Data Persistence

class SettingsPage extends StatefulWidget {
  @override
  _SettingsPageState createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  // Controller for the IP Address Input Field
  final TextEditingController _ipController = TextEditingController();

  // 'initState' runs automatically once when this screen is opened
  @override
  void initState() {
    super.initState();
    _loadIp(); // Load the saved IP immediately
  }

  // ------------------------------------------------------------------------
  // FUNCTION: _loadIp()
  // Reads the saved IP from the phone's internal storage.
  // ------------------------------------------------------------------------
  _loadIp() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      // Key: 'server_ip'
      // Value: The IP string. If null (never saved), use default '192.168.1.44'.
      _ipController.text = prefs.getString('server_ip') ?? '192.168.1.44';
    });
  }

  // ------------------------------------------------------------------------
  // FUNCTION: _saveIp()
  // Writes the new IP to storage so it persists after app restart.
  // ------------------------------------------------------------------------
  _saveIp() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    // Save the text currently in the input box
    await prefs.setString('server_ip', _ipController.text);

    // Show a confirmation popup (SnackBar)
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Configuration Saved!'),
        backgroundColor: Colors.green,
      ),
    );

    // Return to the previous screen (Main App)
    Navigator.pop(context);
  }

  // ------------------------------------------------------------------------
  // UI BUILDER
  // ------------------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Network Settings"),
        backgroundColor: Colors.grey[800],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Instructions
            Text("Server IP Configuration",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            SizedBox(height: 5),
            Text("Enter the Wi-Fi IP of your laptop (e.g., 192.168.1.XX)",
                style: TextStyle(color: Colors.grey[600])),
            SizedBox(height: 15),

            // Input Field
            TextField(
              controller: _ipController,
              decoration: InputDecoration(
                border: OutlineInputBorder(),
                labelText: 'IP Address',
                suffixIcon: Icon(Icons.computer),
              ),
              keyboardType: TextInputType.number, // Number pad for easy typing
            ),
            SizedBox(height: 20),

            // Save Button
            Center(
              child: ElevatedButton.icon(
                onPressed: _saveIp, // Trigger the save function
                icon: Icon(Icons.save),
                label: Text("Save & Return"),
                style: ElevatedButton.styleFrom(
                  padding: EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                  backgroundColor: Colors.teal,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
