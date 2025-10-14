from librouteros import connect
from librouteros.exceptions import TrapError

try:
    api = connect(
        host='192.168.7.46',
        username='api_user',
        password='Admin@123',
    )
    print("Connection successful!")
except TrapError as e:
    print("Connection failed (TrapError):", e)
except Exception as e:
    print("Connection failed (Other):", e)
