import os as CPU

def get_cpu_count():
    return CPU.cpu_count()
def userlogin():
    return CPU.getlogin()

if __name__ == "__main__":
    print("Number of CPU cores:", get_cpu_count())
    print("Current user:", userlogin())