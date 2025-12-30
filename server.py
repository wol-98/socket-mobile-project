import socket
import threading
import sqlite3

# --- CONFIGURATION ---
SERVER_IP = '0.0.0.0'  # Listen on all network interfaces
SERVER_PORT = 6000     # The port the Flutter app will connect to

# --- DATABASE SETUP ---
def init_db():
    """Initializes the SQLite database and creates the table."""
    try:
        conn = sqlite3.connect('app_data.db')
        cursor = conn.cursor()
        cursor.execute("""
            CREATE TABLE IF NOT EXISTS messages (
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                client_ip TEXT,
                message TEXT,
                timestamp DATETIME DEFAULT CURRENT_TIMESTAMP
            )
        """)
        conn.commit()
        conn.close()
        print("[DB] Database initialized.")
    except Exception as e:
        print(f"[DB ERROR] {e}")

# --- CLIENT HANDLING ---
def handle_client(client_socket, client_address):
    """Handles communication with a connected device."""
    print(f"[NEW CONNECTION] {client_address} connected.")
    
    try:
        # 1. Receive Data (Buffer size 1024 bytes)
        message = client_socket.recv(1024).decode('utf-8')
        
        if message:
            print(f"[{client_address[0]}] Received: {message}")
            
            # 2. Save to Database
            conn = sqlite3.connect('app_data.db')
            cursor = conn.cursor()
            cursor.execute("INSERT INTO messages (client_ip, message) VALUES (?, ?)", 
                           (client_address[0], message))
            conn.commit()
            conn.close()
            
            # 3. Send Acknowledgment back to Flutter
            client_socket.send("Data Saved!".encode('utf-8'))
            
    except Exception as e:
        print(f"[ERROR] {e}")
    finally:
        client_socket.close()
        print(f"[CLOSED] Connection with {client_address} closed.")

# --- MAIN SERVER LOOP ---
def start_server():
    init_db()
    server = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
    # Bind socket to IP and Port
    server.bind((SERVER_IP, SERVER_PORT))
    server.listen(5)
    print(f"[LISTENING] Server is running on Port {SERVER_PORT}")
    print(f"[INFO] waiting for mobile connection...")

    while True:
        # Accept new connections
        client_sock, addr = server.accept()
        # Start a new thread for this client so others can connect too
        thread = threading.Thread(target=handle_client, args=(client_sock, addr))
        thread.start()

if __name__ == "__main__":
    start_server()