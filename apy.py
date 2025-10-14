from librouteros import connect

api = connect(
    host='192.168.7.46',
    username='api_user',
    password='Admin@123',
)

interfaces = list(api.path('interface'))  # Fetch all interfaces

for interface in interfaces:
    print(interface)

for interface in interfaces:
    name = interface.get('name')
    running = interface.get('running')
    disabled = interface.get('disabled')
    rx_error = interface.get('rx-error')
    tx_error = interface.get('tx-error')
    link_downs = interface.get('link-downs')

    if running and not disabled and rx_error == 0 and tx_error == 0:
        print(f"{name} is UP and healthy.")
    else:
        print(f"{name} has issues or is down.")
