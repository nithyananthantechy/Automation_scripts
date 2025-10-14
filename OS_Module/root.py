import os
def create_folder():
    os.mkdir("/mnt/c/Users/DELL/Desktop/Automation_Scripts/Python/OS_Module/Test123")
    print("Folder created successfully.")
def root():
    print(os.getcwd())
    print(os.chroot("/mnt/c/Users/DELL/Desktop/Automation_Scripts/Python/OS_Module/Test123"))
    print(os.getcwd())
if __name__=="__main__":
    create_folder()
    root()