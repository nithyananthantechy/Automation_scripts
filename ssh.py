import paramiko
import time

# Shared credentials
username = "dc0001"
password = "DESICREW@12345"

# IPs from both ranges — Add yours here
ip_list = [
    "192.168.2.101", "192.168.2.104", "192.168.2.107",  # ← Add more from your list
    "192.168.7.101", "192.168.7.102", "192.168.7.103"
]

# Optional command to run on each machine
command_to_run = "hostname"

# Loop through each IP and connect
for ip in ip_list:
    print(f"\n🔗 Connecting to {ip}...")
    try:
        # Create SSH client
        ssh = paramiko.SSHClient()
        ssh.set_missing_host_key_policy(paramiko.AutoAddPolicy())

        # Connect
        ssh.connect(ip, username=username, password=password, timeout=5)

        # Run command
        stdin, stdout, stderr = ssh.exec_command(command_to_run)
        output = stdout.read().decode().strip()
        print(f"✅ {ip} - Output: {output}")

        # Close connection
        ssh.close()

    except Exception as e:
        print(f"❌ {ip} - Connection failed: {str(e)}")