import os

def create():
    os.mkdir("Test")
    current_dir=os.getcwd()
    print(current_dir)
    os.chdir("Test")
    New_dir=os.getcwd()
    print(New_dir)
if __name__=="__main__":
    create()
    