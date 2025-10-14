import os

def close():
    fd=os.open("files.txt",os.O_CREAT | os.O_RDWR)
    os.write(fd,b"Hello World")
    os.close(fd)
    print("File closed successfully.")

def write():
    fd=os.open("test.txt",os.O_CREAT|os.O_RDWR)
    os.write(fd, b"This is nitheynanathan")
    os.close(fd)
    print("File written successfully.")

if __name__=="__main__":
    close()
    write()
