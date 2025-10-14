import os
import ctypes

# Set the directory where your DLL is located
dll_path = r"C:\my_libs"

# Check if directory exists
if not os.path.isdir(dll_path):
    raise FileNotFoundError(f"Directory does not exist: {dll_path}")

os.add_dll_directory(dll_path)

dll_full_path = os.path.join(dll_path, "mylib.dll")

# Check if DLL exists
if not os.path.isfile(dll_full_path):
    raise FileNotFoundError(f"DLL not found: {dll_full_path}")

# Now you can load the DLL
mylib = ctypes.CDLL(dll_full_path)

# Use a function from the DLL (example)
# result = mylib.my_function(42)
# print("Result:", result)