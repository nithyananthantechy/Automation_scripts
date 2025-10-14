#!/bin/bash
# auto_ssh_login.sh
HOST="192.168.2.28"
USER="desicrew_syslog_server"

# Auto login using SSH key
ssh -i ~/.ssh/id_rsa $USER@$HOST
