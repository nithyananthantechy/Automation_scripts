#Import os and stat Library
import os,stat

#set a flag
os.chflags("/tmp/test.txt", stat.UF_IMMUTABLE)