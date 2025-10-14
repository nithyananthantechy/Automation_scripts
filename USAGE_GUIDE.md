# Kali Linux Shell Projects - Complete Usage Guide

## 🚀 Quick Start Commands

### Security Tools
\`\`\`bash
# Password analysis
./src/cli/main.sh security passwords check 'YourPassword123!'
./src/cli/main.sh security passwords generate 20

# File integrity monitoring
./src/cli/main.sh security integrity create-baseline
./src/cli/main.sh security integrity verify
./src/cli/main.sh security integrity monitor

# Penetration testing
./src/cli/main.sh security pentest check-tools
./src/cli/main.sh security pentest identify-hash 'hash_here'
./src/cli/main.sh security pentest generate-wordlist company

# Vulnerability scanning
./src/cli/main.sh security quick
./src/cli/main.sh security vulnerability /var/www
\`\`\`

### Network Tools
\`\`\`bash
# Port scanning
./src/cli/main.sh network ports localhost 22,80,443
./src/cli/main.sh network ports 192.168.1.1 1-1000

# Network information
./src/cli/main.sh network info
./src/cli/main.sh network connections
\`\`\`

### Monitoring Tools
\`\`\`bash
# System monitoring
./src/cli/main.sh monitor system start
./src/cli/main.sh monitor system stats

# Log analysis
./src/modules/forensic/log_analyzer.sh analyze /var/log/syslog
./src/modules/forensic/log_analyzer.sh monitor /var/log/auth.log
\`\`\`

## 🛡️ Kali Linux Specific Features

### 1. Password Security
- **Strength Analysis**: Check password complexity and common patterns
- **Secure Generation**: Create cryptographically secure passwords
- **Bulk Checking**: Analyze multiple passwords from a file

### 2. File Integrity Monitoring
- **Baseline Creation**: Create checksums of critical system files
- **Real-time Monitoring**: Detect unauthorized file changes
- **Alert System**: Get notified of integrity violations

### 3. Penetration Testing Helpers
- **Tool Verification**: Check installed security tools
- **Hash Identification**: Identify unknown hash types
- **Wordlist Generation**: Create targeted wordlists for brute force

### 4. Network Reconnaissance
- **Port Scanning**: Discover open ports and services
- **Service Detection**: Identify running services
- **Vulnerability Scanning**: Basic vulnerability assessment

## 🔧 Advanced Usage

### Automated Security Audits
Create a script that runs multiple security checks:

\`\`\`bash
#!/bin/bash
echo "Starting Security Audit..."
./src/cli/main.sh security integrity verify
./src/cli/main.sh security quick
./src/cli/main.sh network ports localhost
echo "Audit complete!"
\`\`\`

### Continuous Monitoring
Set up real-time monitoring for critical systems:

\`\`\`bash
# Monitor file integrity in background
nohup ./src/cli/main.sh security integrity monitor > integrity.log &

# Monitor logs in real-time
./src/modules/forensic/log_analyzer.sh monitor /var/log/syslog
\`\`\`

## ⚠️ Important Notes

- **Legal Use**: Only use these tools on systems you own or have explicit permission to test
- **Backup**: Always create backups before making system changes
- **Updates**: Keep your Kali Linux and tools updated regularly
- **Documentation**: Maintain logs of all security testing activities

## 🆘 Troubleshooting

If a tool isn't working:
1. Check if required packages are installed: sudo apt update && sudo apt install [package]
2. Verify file permissions: chmod +x script_name.sh
3. Check the logs: cat logs/security.log

Your Kali Linux shell scripting environment is now equipped with professional security tools! 🎉
