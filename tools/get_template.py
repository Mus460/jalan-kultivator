# Ambil hanya template rilis (Windows; tambah argumen "android" untuk Android) dari .tpz resmi lewat HTTP Range (zipfile mengecek CRC).
import io, sys, urllib.request, zipfile
URL="https://github.com/godotengine/godot/releases/download/4.8-stable/Godot_v4.8-stable_export_templates.tpz"
class R(io.RawIOBase):
    def __init__(s):
        r=urllib.request.urlopen(urllib.request.Request(URL,method="HEAD")); s.u=r.url; s.n=int(r.headers["Content-Length"]); s.p=0
    def seekable(s): return True
    def readable(s): return True
    def tell(s): return s.p
    def seek(s,o,w=0): s.p=[0,s.p,s.n][w]+o; return s.p
    def readinto(s,b):
        if s.p>=s.n: return 0
        e=min(s.n,s.p+len(b))-1
        d=urllib.request.urlopen(urllib.request.Request(s.u,headers={"Range":f"bytes={s.p}-{e}"})).read()
        b[:len(d)]=d; s.p+=len(d); return len(d)
z=zipfile.ZipFile(io.BufferedReader(R(),4<<20))
for n in z.namelist():
    if n.endswith(("android_release.apk",) if "android" in sys.argv else ("windows_release_x86_64.exe","version.txt")):
        with z.open(n) as f, open(sys.argv[1]+"/"+n.split("/")[-1],"wb") as o:
            while (d:=f.read(4<<20)): o.write(d)
        print("ok",n,flush=True)
