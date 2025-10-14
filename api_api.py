from librouteros import connect

api = connect(username='apiuser', password='StrongPassword123', host='192.168.7.46')

for resource in api(cmd='/system/resource/print'):
    print(resource)
