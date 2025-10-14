import paramiko
import socket
from concurrent.futures import ThreadPoolExecutor

# Configuration
USERNAME = "dc0001"
PASSWORD = "DESICREW@12345"
SSH_PORT = 22
TIMEOUT = 5  # seconds

# Load IPs from a file
def load_ip_list(filename):
    with open(filename, "r") as file:
        return [line.strip() for line in file if line.strip()]

# Check SSH connection
def check_ssh(ip):
    client = paramiko.SSHClient()
    client.set_missing_host_key_policy(paramiko.AutoAddPolicy())
    try:
        client.connect(ip, port=SSH_PORT, username=USERNAME, password=PASSWORD, timeout=TIMEOUT)
        client.close()
        return f"[✅] SSH Success: {ip}"
    except (paramiko.AuthenticationException, paramiko.SSHException):
        return f"[❌] SSH Failed (auth/SSH issue): {ip}"
    except socket.timeout:
        return f"[⏳] SSH Timeout: {ip}"
    except Exception as e:
        return f"[⚠️] SSH Error ({ip}): {e}"

def main():
    ip_list = load_ip_list("ip_list.txt")
    print(f"🔍 Checking SSH for {len(ip_list)} IPs...\n")

    with ThreadPoolExecutor(max_workers=20) as executor:
        results = executor.map(check_ssh, ip_list)

    # Print results
    for result in results:
        print(result)

if __name__ == "__main__":
    main()
