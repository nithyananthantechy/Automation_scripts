import ipaddress
import re


# 🔧 Function to validate IP addresses
def is_valid_ip(ip):
    try:
        ipaddress.IPv4Address(ip)
        return True
    except ipaddress.AddressValueError:
        return False


# --- Provided raw IP addresses ---
raw_ips = """
192.168.2.102
192.168.2.103
192.168.7.104
192.168.2.106
192.168.2.105
192.168.2.113
192.168.2.115
192.168.2.117
192.168.2.122
192.168.2.123
192.168.2.126
192.168.2.128
192.168.2.129
192.168.2.132
192.168.2.136
192.168.2.139
192.168.2.144
192.168.2.145
192.168.2.148
192.168.2.163
192.168.2.169
192.168.2.174
192.168.2.178
192.168.2.181
192.168.2.182
192.168.2.184
192.168.2.185
192.168.2.88
192.168.2.189
192.168.2.192
192.168.2.193
192.168.2.194
192.168.2.195
192.168.2.196
192.168.2.197
192.168.2.199
192.168.2.200
192.168.7.120
192.168.7.144
192.168.7.145
192.168.7.146
192.168.7.147
192.168.7.149
192.168.7.151
192.168.7.152
192.168.7.153
192.168.7.155
192.168.7.156
192.168.7.159
192.168.7.161
192.168.7.162
192.168.7.163
192.168.7.164
192.168.7.165
192.168.7.166
192.168.7.167
192.168.7.168
192.168.7.169
192.168.2.109
192.168.7.170
192.168.7.180
192.168.7.197
192.168.7.92
192.168.7.211
192.168.2.211
192.168.2.250
192.168.2.98
192.168.2.224
192.168.2.221
192.168.2.220
192.168.2.218
192.168.2.217
192.168.2.80
192.168.7.85
192.168.2.133
192.168.7.119
192.168.2.150
192.168.2.166
192.168.2.190
192.168.2.191
192.168.7.23
192.168.7.105
192.168.7.221
192.168.7.108
192.168.7.110
192.168.7.111
192.168.18.61
192.168.7.113
192.168.7.114
192.168.7.116
192.168.7.117
192.168.7.118
192.168.7.131
192.168.7.132
192.168.7.134
192.168.7.137
192.168.7.140
192.168.7.141
192.168.7.142
192.168.7.148
192.168.7.150
192.168.7.157
192.168.7.160
192.168.7.173
192.168.7.174
192.168.7.176
192.168.7.177
192.168.7.178
192.168.7.179
192.168.7.209
192.168.7.93
192.168.7.200
192.168.7.239
192.168.7.46
192.168.7.136
192.168.157.192
192.168.157.36
192.168.7.49
192.168.7.82
192.168.3.210
192.168.3.205
192.168.3.192
192.168.3.202
192.168.3.123
192.168.7.81
192.168.215.31
192.168.3.53
"""

# --- Extract IP addresses ---
ip_pattern = r'\b(?:\d{1,3}\.){3}\d{1,3}\b'
ip_list = re.findall(ip_pattern, raw_ips)

# --- Validate and sort unique IPs ---
provided_ips = sorted(
    set(ip for ip in ip_list if is_valid_ip(ip)),
    key=lambda ip: ipaddress.IPv4Address(ip)
)

# --- Save the sorted provided IPs (Optional) ---
with open("C:/Users/DC_AIOps/Documents/sorted_ips_output.txt", "w") as file:
    file.write("\n".join(provided_ips))
print("✅ Sorted IPs saved to sorted_ips_output.txt")


# --- Define a function to find missing IPs in a given range ---
def find_missing_ips(range_start: str, range_end: str, provided_ips_list: list) -> list:
    start_ip = ipaddress.IPv4Address(range_start)
    end_ip = ipaddress.IPv4Address(range_end)

    # Generate all IPs in the range
    all_ips = {ipaddress.IPv4Address(int(start_ip) + i) for i in range(int(end_ip) - int(start_ip) + 1)}

    # Filter the provided IPs to only those in this range
    provided_set = {ipaddress.IPv4Address(ip) for ip in provided_ips_list if start_ip <= ipaddress.IPv4Address(ip) <= end_ip}

    # Find missing IPs
    missing_ips = sorted(all_ips - provided_set)
    return missing_ips


# --- Define the two ranges ---
range1_start, range1_end = "192.168.2.101", "192.168.2.200"
range2_start, range2_end = "192.168.7.101", "192.168.7.200"

# --- Find missing IPs for each range ---
missing_range1 = find_missing_ips(range1_start, range1_end, provided_ips)
missing_range2 = find_missing_ips(range2_start, range2_end, provided_ips)

# --- Display the results ---
print("\nMissing IPs in Range 1 (192.168.2.101 to 192.168.2.200):")
for ip in missing_range1:
    print(ip)

print("\nMissing IPs in Range 2 (192.168.7.101 to 192.168.7.200):")
for ip in missing_range2:
    print(ip)
