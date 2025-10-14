import socket

# List of IPs to check
ip_list = [
    "192.168.7.101", "192.168.7.102", "192.168.7.103", "192.168.7.106", "192.168.7.107",
    "192.168.7.109", "192.168.7.112", "192.168.7.115", "192.168.7.121", "192.168.7.122",
    "192.168.7.123", "192.168.7.124", "192.168.7.125", "192.168.7.126", "192.168.7.127",
    "192.168.7.128", "192.168.7.129", "192.168.7.130", "192.168.7.133", "192.168.7.135",
    "192.168.7.138", "192.168.7.139", "192.168.7.143", "192.168.7.154", "192.168.7.158",
    "192.168.7.171", "192.168.7.172", "192.168.7.175", "192.168.7.181", "192.168.7.182",
    "192.168.7.183", "192.168.7.184", "192.168.7.185", "192.168.7.186", "192.168.7.187",
    "192.168.7.188", "192.168.7.189", "192.168.7.190", "192.168.7.191", "192.168.7.192",
    "192.168.7.193", "192.168.7.194", "192.168.7.195", "192.168.7.196", "192.168.7.198",
    "192.168.7.199"
]

# Ports to test — add/change depending on services you expect to be live
common_ports = [22, 80, 443]

def is_port_open(ip, port, timeout=1):
    try:
        with socket.create_connection((ip, port), timeout=timeout):
            return True
    except:
        return False

def check_ip(ip):
    for port in common_ports:
        if is_port_open(ip, port):
            return f"✅ {ip} is up (Port {port} open)"
    return f"❌ {ip} is not reachable (No open common ports)"

# Run the check
for ip in ip_list:
    print(check_ip(ip))
