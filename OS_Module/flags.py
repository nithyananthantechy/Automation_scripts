import os as nith
import stat

def create_new_folder():
    nith.mkdir("C:\\Users\\DELL\\Desktop\\Automation_Scripts\\Test\\NewTest")
    print("New folder created successfully.")

def create_file():
    with open("C:\\Users\\DELL\\Desktop\\Automation_Scripts\\Test\\NewTest\\test.txt", "w") as f:
        f.write("Hello, World!")
        f.close()  

def flag():
    nith.chflags("C:\\Users\\DELL\\Desktop\\Automation_Scripts\\Test\\NewTest\\test.txt", stat.UF_IMMUTABLE)
    print("File flags changed successfully.")
if __name__=="__main__":
    create_new_folder()
    create_file()
    flag()