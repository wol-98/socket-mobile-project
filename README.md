This project is designed to fulfill the requirements of a socket interface application integrated with a database. 
It features a custom Android Mobile Client that communicates over Wi-Fi with a Python Backend, storing all transmission logs permanently in an SQLite database.

**Key Features**
**Python Multi-Threaded Server:** 
Handles concurrent connections efficiently using threading.
**Persistent Storage:** 
Automatically logs all incoming messages, timestamps, and sender IPs into an SQLite database (app_data.db).
**Flutter Mobile Client**: 
A modern, responsive Android application.
**Dynamic Configuration:** 
Features a custom Settings Page that allows users to configure the target Server IP dynamically without recompiling the code.
**Error Handling:** 
 Robust connection management that handles network timeouts and server disconnects gracefully.

**Technology Stack**
**Backend**: Python 3, socket library, sqlite3, threading
**Frontend**: Flutter (Dart), shared_preferences (for local storage)
**Protocol**: TCP/IP (Port 6000)

**Setup & Installation**
1. Server Side (Linux/Windows/Mac)
The server runs on any machine with Python installed.

# Cloning the repository
git clone https://github.com/wol-98/socket-mobile-project.git

# Navigate to the project folder
cd socket-mobile-project

# Run the server
python3 server.py
The server will start listening on Port 6000.

**2. Client Side (Mobile)**
The mobile app is built with Flutter.
**Option A** 
(Install APK): Transfer the app-release.apk (if provided in releases) to the Android device and install.
**Option B** 
(Build from Source):
cd my_app
flutter pub get
flutter run

**Usage Guide**
Start the Server: **Run python3 server.py on your computer**
Note your computer's IP address (e.g., run hostname -I on Linux).
Configure the App:
Open the mobile app.
Tap the Gear Icon (Settings) in the top right.
Enter your computer's IP address and click Save.
**Send Data**: Type a message in the text field and hit **SEND**

**Verify:**
The message appears instantly on the Server terminal.
The server sends a confirmation reply ("Server replied...").

**Check Database**:
To prove persistence, running the SQL command on the server:

sqlite3 app_data.db "SELECT * FROM messages;"

**Author**: Wol Wol
**Stream**: TYBSC-IT
**UID**   : 2305074

**Project submitted for Network Socket Programming**.

