#!/bin/bash

# Check for root privileges
if [ "$EUID" -ne 0 ]; then
    echo "❌ Please run as root or with sudo: sudo $0"
    exit 1
fi

echo "🎯 Installing Kali Linux Tools for Cybersecurity Career Development"
echo "=================================================================="

# Update system
echo "📦 Updating system packages..."
apt update && apt full-upgrade -y

# Install essential dependencies
echo "🔧 Installing essential dependencies..."
apt install -y git curl wget build-essential libssl-dev zlib1g-dev \
libreadline-dev libyaml-dev libsqlite3-dev sqlite3 libxml2-dev \
libxslt1-dev libcurl4-openssl-dev python3-pip ruby-full golang-go

# Career Development Categories
echo " "
echo "🔍 RECONNAISSANCE & OSINT (Phase 1)"
apt install -y \
nmap masscan recon-ng maltego theharvester \
sublist3r amass subfinder dnsrecon dnsenum \
shodan python3-shodan whatweb wafw00f

echo " "
echo "🌐 WEB APPLICATION SECURITY (Phase 2)"
apt install -y \
burpsuite zaproxy nikto sqlmap wpscan joomscan \
dirb dirbuster gobuster ffuf commix xsstrike \
testssl.sh sslscan wfuzz postman

echo " "
echo "🔓 EXPLOITATION & PENETRATION TESTING (Phase 3)"
apt install -y \
metasploit-framework exploitdb searchsploit \
setoolkit beef-xss hydra john hashcat \
medusa patator crackmapexec responder

echo " "
echo "📡 NETWORK SECURITY (Phase 4)"
apt install -y \
wireshark tshark tcpdump netsniff-ng \
ettercap-graphical bettercap hping3 \
netcat socat ncat openvpn

echo " "
echo "📊 FORENSICS & INCIDENT RESPONSE (Phase 5)"
apt install -y \
volatility3 sleuthkit autopsy binwalk \
foremost scalpel bulk-extractor guymager \
log2timeline plaso

echo " "
echo "📶 WIRELESS SECURITY (Phase 6)"
apt install -y \
aircrack-ng kismet reaver wifite \
bully pixiewps hackrf gqrx

echo " "
echo "🔐 CRYPTOGRAPHY & STEGANOGRAPHY (Phase 7)"
apt install -y \
steghide outguess exiftool stegosuite \
hashcat hash-identifier fcrackzip \
john cryptsetup

echo " "
echo "🐛 REVERSE ENGINEERING & MALWARE ANALYSIS (Phase 8)"
apt install -y \
ghidra radare2 cutter binwalk \
strings file hexedit ltrace strace

echo " "
echo "☁️ CLOUD & CONTAINER SECURITY (Phase 9)"
apt install -y \
docker.io trivy cloudsploit pacu \
awscli terraform kubectl

echo " "
echo "🛠️ DEVELOPMENT & AUTOMATION (Phase 10)"
apt install -y \
python3-full ruby-dev npm yarn \
vim nano tmux jq yq

# Install Python tools for career development
echo " "
echo "🐍 Installing Python Security Libraries..."
pip3 install --upgrade pip
pip3 install \
requests beautifulsoup4 scapy pwntools \
paramiko impacket pycryptodome selenium \
pillow numpy pandas matplotlib

# Install Ruby gems for tools
echo " "
echo "💎 Installing Ruby Gems..."
gem install wpscan

# Career-specific tool setups
echo " "
echo "🎓 Setting up Career Development Tools..."

# Initialize Metasploit database
echo "Initializing Metasploit database..."
msfdb init

# Update exploit database
echo "Updating Exploit-DB..."
searchsploit -u

# Download additional wordlists
echo "Downloading common wordlists..."
mkdir -p /usr/share/wordlists
cd /usr/share/wordlists
git clone https://github.com/danielmiessler/SecLists.git

# Create workspace directory
echo "Creating workspace..."
mkdir -p /home/$(logname)/workspace/{labs,reports,tools}
chown -R $(logname):$(logname) /home/$(logname)/workspace

echo " "
echo "✅ Installation Complete!"
echo "=================================================================="
echo "🎯 NEXT STEPS FOR YOUR CAREER:"
echo "1. Practice on: HackTheBox, TryHackMe, VulnHub"
echo "2. Learn: OWASP Top 10, MITRE ATT&CK Framework"
echo "3. Get Certified: CEH, OSCP, CISSP, Security+"
echo "4. Join: Cybersecurity communities and CTF teams"
echo "5. Build: Home lab and GitHub portfolio"
echo " "
echo "🔧 Important Commands to Run After Installation:"
echo "   msfdb init                    # Initialize Metasploit"
echo "   searchsploit -u               # Update exploit database"
echo "   beef-xss                      # Start BeEF framework"
echo "   ghidra                        # Launch Ghidra for RE"
echo "=================================================================="