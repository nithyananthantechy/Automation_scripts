import paramiko
import gspread
import os
from datetime import datetime
from google.auth.transport.requests import Request
from google.oauth2.credentials import Credentials
from google_auth_oauthlib.flow import InstalledAppFlow

# ====== Google API config ======
SCOPES = [
    'https://www.googleapis.com/auth/spreadsheets',
    'https://www.googleapis.com/auth/drive'
]
CLIENT_SECRET_FILE = 'client_secret_606559863796-358giaui6jtj4upubd8j744bgajkogjl.apps.googleusercontent.com.json'
SPREADSHEET_NAME = 'Server Checklist'  # Change to match your sheet title exactly

# ====== Server Configuration ======
SERVERS = {
    "CVAT": {
        "ip": "192.168.2.21",
        "username": "dc-cvat-server",
        "password": "Desicrew@2025",
        "port": 22
    },
    "Syslog": {
        "ip": "192.168.2.28",
        "username": "desicrew_syslog_server",
        "password": "Desicrew@2025",
        "port": 22
    },
    "AIOps App": {
        "ip": "103.192.65.59",
        "username": "aiops_app_server",
        "password": "DesiCrew@2025%$#@!",
        "port": 2222
    },
    "AIOps DB": {
        "ip": "103.192.65.60",
        "username": "aiops_db_server",
        "password": "DesiCrew@2025%$#@!",
        "port": 2222
    }
}
# ====== Checklist with commands ======
CHECKS = {
    "System Health - Disk usage (df -h)": ("CVAT", "df -h"),
    "System Health - Memory usage (free -h)": ("CVAT", "free -h"),
    "System Health - CPU load (uptime)": ("CVAT", "uptime"),
    "System Health - Running services": ("CVAT", "systemctl list-units --type=service --state=running"),
    "CVAT - Container status": ("CVAT", "docker ps"),
    "Syslog - Service status": ("Syslog", "systemctl is-active rsyslog"),
    "Syslog - Log disk usage": ("Syslog", "du -sh /var/log"),
    "AIOps App - App response": ("AIOps App", "curl -s -o /dev/null -w '%{http_code}' http://localhost:8000"),
    "Database - Service status": ("AIOps DB", "systemctl is-active mysql")
}

# ====== SSH Command Execution ======
def run_ssh_command(ip, username, password, command, port=22):
    try:
        client = paramiko.SSHClient()
        client.set_missing_host_key_policy(paramiko.AutoAddPolicy())
        client.connect(ip, username=username, password=password, port=port, timeout=10)
        stdin, stdout, stderr = client.exec_command(command)
        output = stdout.read().decode().strip()
        client.close()
        return output
    except Exception as e:
        print(f"[ERROR] {ip} - {e}")
        return None
# ====== Authenticate with Google Sheets ======
def get_sheet():
    creds = None
    if os.path.exists('token.json'):
        creds = Credentials.from_authorized_user_file('token.json', SCOPES)

    if not creds or not creds.valid:
        if creds and creds.expired and creds.refresh_token:
            creds.refresh(Request())
        else:
            flow = InstalledAppFlow.from_client_secrets_file(CLIENT_SECRET_FILE, SCOPES)
            creds = flow.run_local_server(port=8080)
        with open('token.json', 'w') as token:
            token.write(creds.to_json())

    client = gspread.authorize(creds)
    return client.open(SPREADSHEET_NAME).sheet1

# ====== Google Sheet Update ======
def update_google_sheet(sheet, task_status):
    today = datetime.now().strftime("%d-%b")
    header = sheet.row_values(1)
    if today not in header:
        sheet.update_cell(1, len(header) + 1, today)
        col_index = len(header) + 1
    else:
        col_index = header.index(today) + 1

    for i, (task, status) in enumerate(task_status.items(), start=2):
        sheet.update_cell(i, 1, task)
        sheet.update_cell(i, col_index, "✅" if status else "❌")

# ====== Check Runner ======
def perform_checks():
    results = {}
    for task, (server_key, command) in CHECKS.items():
        server = SERVERS.get(server_key)
        if server:
            print(f"[INFO] Running: {task}")
            output = run_ssh_command(
                server["ip"],
                server["username"],
                server["password"],
                command,
                server.get("port", 22)
            )
            results[task] = output is not None and "error" not in output.lower()
        else:
            results[task] = False
    return results
# ====== Main Entrypoint ======
if __name__ == "__main__":
    print("[INFO] Starting server health check automation...")
    sheet = get_sheet()
    status = perform_checks()
    update_google_sheet(sheet, status)
    print("[INFO] Google Sheet updated ✅")
