import paramiko
import socket
from concurrent.futures import ThreadPoolExecutor

# Config
USERNAME = "dc0001"
PASSWORD = "DESICREW@12345"
SSH_PORT = 22
TIMEOUT = 5

# Path to check on remote system (Windows-style path)
WINDOWS_FILE_PATH = "C:/Program Files/Algomox/Data/aiops/aiops-agent/node_agent_info"

# Load IPs from file
def load_ip_list(filename):
    with open(filename, "r") as file:
        return [line.strip() for line in file if line.strip()]

# Run command on remote and return output
def run_ssh_command(ip, command):
    client = paramiko.SSHClient()
    client.set_missing_host_key_policy(paramiko.AutoAddPolicy())
    try:
        client.connect(ip, port=SSH_PORT, username=USERNAME, password=PASSWORD, timeout=TIMEOUT)
        stdin, stdout, stderr = client.exec_command(command)
        output = stdout.read().decode().strip()
        client.close()
        return output
    except Exception as e:
        return None

# Full SSH check
def check_ssh_and_node_agent(ip):
    try:
        client = paramiko.SSHClient()
        client.set_missing_host_key_policy(paramiko.AutoAddPolicy())
        client.connect(ip, port=SSH_PORT, username=USERNAME, password=PASSWORD, timeout=TIMEOUT)

        # Check if file exists
        check_cmd = f'if exist "{WINDOWS_FILE_PATH}" (echo exists) else (echo missing)'
        stdin, stdout, stderr = client.exec_command(check_cmd)
        file_status = stdout.read().decode().strip()

        if file_status == "exists":
            # Now check if file is empty
            size_cmd = f'for %A in ("{WINDOWS_FILE_PATH}") do @echo %~zA'
            stdin, stdout, stderr = client.exec_command(size_cmd)
            file_size_output = stdout.read().decode().strip()

            if file_size_output == "0":
                result = f"[⚠️ EMPTY FILE] {ip} - node_agent_info is EMPTY"
            else:
                result = f"[✅ OK] {ip} - node_agent_info exists and has content"
        else:
            result = f"[❌ MISSING] {ip} - node_agent_info NOT FOUND"

        client.close()
        return result

    except (paramiko.AuthenticationException, paramiko.SSHException):
        return f"[❌ SSH Failed] {ip}"
    except socket.timeout:
        return f"[⏳ SSH Timeout] {ip}"
    except Exception as e:
        return f"[⚠️ Error] {ip} - {e}"

def main():
    ip_list = load_ip_list("ip_list.txt")
    print(f"🔍 Checking SSH and node_agent_info for {len(ip_list)} IPs...\n")

    with ThreadPoolExecutor(max_workers=20) as executor:
        results = executor.map(check_ssh_and_node_agent, ip_list)

    for result in results:
        print(result)

if __name__ == "__main__":
    main()
