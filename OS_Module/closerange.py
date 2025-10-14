import os

def closerange():
    path1="file1.txt"
    path2="file2.txt"
    path3="file3.txt"

    fd1=os.open(path1,os.O_CREAT|os.O_RDWR)
    fd2=os.open(path2,os.O_CREAT|os.O_RDWR)
    fd3=os.open(path3,os.O_CREAT|os.O_RDWR)

    fd_low=min(fd1,fd2,fd3)
    fd_high=max(fd1,fd2,fd3)
    os.closerange(fd_low,fd_high+1)
    print("File descriptors closed successfully.")
if __name__=="__main__":
    closerange()