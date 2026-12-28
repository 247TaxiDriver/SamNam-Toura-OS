// SPDX-License-Identifier: GPL-3.0-or-later | Author: Sami Slman Toura (QOSAMI_CORE) <TOURASAMI@quantum.os>
import subprocess,json,hashlib,urllib.request
def gh(*a): return subprocess.check_output(["gh","api",*a],text=True)
user=json.loads(gh("user")); print("OWNER",user["login"],user.get("email"))
repos=json.loads(gh("user/repos?per_page=100&affiliation=owner"))
print("REPOS_PAGE1",len(repos),"PRIVATE",sum(r["private"] for r in repos))
raw="https://raw.githubusercontent.com/247TaxiDriver/SamNam-Toura-OS/genesis/identity/OWNER.env"
try:
 d=urllib.request.urlopen(raw,timeout=10).read(); print("RAW_OK",hashlib.sha256(d).hexdigest()[:16],len(d))
except Exception as e: print("RAW_PRIVATE_REPO",type(e).__name__)
