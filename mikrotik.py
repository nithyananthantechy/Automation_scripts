from librouteros import connect

api = connect(
    username='admin',          # or your API user
    password='Admin@123',               # set correct password if needed
    host='192.168.7.46',
    port=8728
)

for resource in api(cmd='/system/resource/print'):
    print(resource)
