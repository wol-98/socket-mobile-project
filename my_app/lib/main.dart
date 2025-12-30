// FILE: lib/main.dart
// ==========================================================
// CLIENT-SIDE APPLICATION (FLUTTER)
// This file handles the User Interface and Network Logic.
// ==========================================================

import 'package:flutter/material.dart'; // Core Flutter UI framework
import 'dart:io'; // Required for Raw TCP Socket communication
import 'package:shared_preferences/shared_preferences.dart'; // Plugin to read saved IP address
import 'settings_page.dart'; // Import our custom Settings Screen

// The main function is the entry point of the app
void main() {
  runApp(const MyApp());
}

// Root Widget: Sets up the visual theme and routing
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false, // Hides the red 'Debug' banner
      title: 'Socket Client',
      theme: ThemeData(
        primarySwatch: Colors.teal, // Sets the app's primary color to Teal
      ),
      home: SocketClientScreen(), // Points to our main functionality screen
    );
  }
}

// The Main Screen (Stateful because it needs to update the UI when data changes)
class SocketClientScreen extends StatefulWidget {
  @override
  _SocketClientScreenState createState() => _SocketClientScreenState();
}

class _SocketClientScreenState extends State<SocketClientScreen> {
  // Controller: Allows us to read text from the Input Field
  final TextEditingController messageController = TextEditingController();

  // State Variable: Updates the user on connection status (Connecting, Success, Error)
  String status = "Ready to Connect";

  // ------------------------------------------------------------------------
  // FUNCTION: sendMessage()
  // This is the core logic. It is 'async' because network tasks take time.
  // ------------------------------------------------------------------------
  Future<void> sendMessage() async {
    // 1. Validation: Prevent sending empty messages
    if (messageController.text.isEmpty) return;

    // Update UI to show the user we are working on it
    setState(() {
      status = "Connecting...";
    });

    try {
      // 2. CONFIGURATION: Retrieve the saved IP address from Local Storage
      // We use SharedPreferences so we don't have to hardcode the IP.
      SharedPreferences prefs = await SharedPreferences.getInstance();

      // If no IP is saved (first run), use the default fallback '192.168.1.44'
      String serverIp = prefs.getString('server_ip') ?? '192.168.1.44';
      int port = 6000; // The specific port our Python server is listening on

      // 3. CONNECTION: Establish the TCP Handshake
      // 'await' pauses execution here until the server accepts the connection
      Socket socket = await Socket.connect(serverIp, port);

      // 4. TRANSMISSION: Send the text data to the server
      socket.write(messageController.text);

      // 5. LISTENING: Wait for the Server's Acknowledgment
      socket.listen(
        (List<int> data) {
          // The server sends bytes; we convert them back to a String
          String reply = String.fromCharCodes(data);

          // Update the UI with the server's response
          setState(() {
            status = "Server replied: $reply";
          });

          // Close the connection immediately after success to free resources
          socket.close();
        },
        onError: (error) {
          // Handle transmission errors (e.g., connection drop)
          setState(() {
            status = "Error: $error";
          });
          socket.destroy();
        },
        onDone: () {
          // Cleanup when the server closes the link
          socket.destroy();
        },
      );

      // Clear the input box so the user can type a new message
      messageController.clear();
    } catch (e) {
      // Catch connection errors (e.g., Wrong IP or Server Offline)
      setState(() {
        status = "Connection Failed: $e";
      });
    }
  }

  // ------------------------------------------------------------------------
  // UI BUILDER
  // This constructs the visual layout of the screen.
  // ------------------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Top Navigation Bar
      appBar: AppBar(
        title: Text("Wireless Client"),
        actions: [
          // The Settings Button (Gear Icon)
          IconButton(
            icon: Icon(Icons.settings),
            onPressed: () {
              // Navigate to the Settings Page
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => SettingsPage()),
              );
            },
          )
        ],
      ),

      // Main Body Content
      body: Padding(
        padding: const EdgeInsets.all(20.0), // Add spacing around the edges
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center, // Center vertically
          children: [
            // Decorative Icon
            Icon(Icons.wifi_tethering, size: 80, color: Colors.teal),
            SizedBox(height: 20),

            // Text Input Field
            TextField(
              controller: messageController,
              decoration: InputDecoration(
                labelText: "Type your message",
                border: OutlineInputBorder(), // Creates a clean box border
                prefixIcon: Icon(Icons.message),
              ),
            ),
            SizedBox(height: 20),

            // The SEND Button
            ElevatedButton(
              onPressed: sendMessage, // Links the button to our logic function
              style: ElevatedButton.styleFrom(
                padding: EdgeInsets.symmetric(horizontal: 50, vertical: 15),
              ),
              child: Text("SEND DATA", style: TextStyle(fontSize: 18)),
            ),
            SizedBox(height: 30),

            // Status Text (Feedback Label)
            Text(
              status,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                // Change color to Red if there is an error
                color: status.contains("Failed") ? Colors.red : Colors.black87,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
