import subprocess as cat

import os

def tasklist():
    result=cat.run(["tasklist"], capture_output=True, text=True)
    return result.stdout.strip()

def get_current_user():
    result=cat.run(["whoami"], capture_output=True, text=True)
    return result.stdout.strip()

def get_system_info():
    result=cat.run(["systeminfo"], capture_output=True, text=True)
    return result.stdout.strip()

def get_environment_variables():
    result=cat.run(["set"], capture_output=True, text=True, shell=True)
    return result.stdout.strip()

def get_ip_config():
    result=cat.run(["ipconfig"], capture_output=True, text=True)
    return result.stdout.strip()

def get_os_count():
    result=os.cpu_count()
    return result

def store_detail():
    fd = os.open("system_details.txt", os.O_CREAT | os.O_RDWR)
    os.write(fd, get_current_user().encode() + b"\n")
    os.write(fd, get_system_info().encode() + b"\n")
    os.write(fd, get_environment_variables().encode() + b"\n")
    os.write(fd, get_ip_config().encode() + b"\n")
    os.write(fd, str(get_os_count()).encode() + b"\n")  # convert int to str, then encode
    os.close(fd)
    print("File written successfully.")


def store_detail2():
    with open("system_details2.txt", "w", encoding="utf-8") as f:
        f.write(get_current_user() + "\n\n")
        f.write(get_system_info() + "\n\n")
        f.write(get_environment_variables() + "\n\n")
        f.write(get_ip_config() + "\n\n")
        f.write(str(get_os_count()) + "\n\n")
    print("File written successfully.")



if __name__=="__main__":
    #tasklist()
    print(get_current_user())
    print(get_system_info())
    print(get_environment_variables())
    print(get_ip_config())
    print(get_os_count())
    store_detail()
    store_detail2()