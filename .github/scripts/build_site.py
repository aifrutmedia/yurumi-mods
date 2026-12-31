import hashlib
import json
import os
import re
import subprocess
import urllib.request

LIVE = "https://yurumi.pages.dev"
LIMIT = 25 * 1024 * 1024
CUT = {
    "win": "Yurumi-Cut-Windows.exe", "macarm": "Yurumi-Cut-macOS-M1.zip",
    "mac": "Yurumi-Cut-macOS-Intel.zip", "linux": "Yurumi-Cut-Linux.tar.gz",
}
CLICKER = {"win": ("Yurumi-Auto-Clicker-Windows.exe", ".exe"), "macarm": ("Yurumi-Auto-Clicker-macOS.zip", "-macOS.zip")}
CLICKER_REPO = "aifrutmedia/yurumi-autoclicker-releases"


def get(url, headers=None):
    request = urllib.request.Request(url, headers={"User-Agent": "yurumi-site", **(headers or {})})
    with urllib.request.urlopen(request, timeout=120) as response:
        return response.read()


def save(name, body, digest):
    if hashlib.sha256(body).hexdigest() != digest:
        raise SystemExit(f"{name}: hash mismatch")
    if len(body) > LIMIT:
        raise SystemExit(f"{name}: too big for Pages")
    with open(os.path.join("site/files", name), "wb") as out:
        out.write(body)
    print("ok", name, len(body))


os.makedirs("site/files", exist_ok=True)

raw = get(LIVE + "/cut.json")
cut = json.loads(raw)
for key, name in CUT.items():
    save(name, get(f"{LIVE}/files/{name}"), cut["hash"][key])
with open("site/cut.json", "wb") as out:
    out.write(raw)

if os.environ.get("CLICKER_FRESH"):
    clicker = json.load(open("site/clicker.json"))
else:
    raw = get(LIVE + "/clicker.json")
    clicker = json.loads(raw)
    if "files" in clicker:
        for key, name in clicker["files"].items():
            save(name, get(f"{LIVE}/files/{name}"), clicker["hash"][key])
        with open("site/clicker.json", "wb") as out:
            out.write(raw)
    else:
        release = json.loads(subprocess.check_output(["gh", "api", f"repos/{CLICKER_REPO}/releases/latest"]))
        version = release["tag_name"].removeprefix("autoclicker-")
        assets = {a["name"]: a for a in release["assets"]}
        clicker = {"version": version, "date": release["published_at"][:10], "sizes": {}, "hash": {}}
        for key, (name, end) in CLICKER.items():
            asset = assets[f"Yurumi-Auto-Clicker-{version}{end}"]
            digest = asset["digest"].removeprefix("sha256:")
            save(name, get(asset["browser_download_url"]), digest)
            clicker["sizes"][key], clicker["hash"][key] = asset["size"], digest
        clicker["size"] = clicker["sizes"]["win"]
        with open("site/clicker.json", "w") as out:
            json.dump(clicker, out)

if "files" in clicker:
    page = open("site/index.html", encoding="utf-8").read()
    page, count = re.subn(r'linux: "[^"]*Auto-Clicker[^"]*"', f'linux: "files/{clicker["files"]["linux"]}"', page)
    if count != 1:
        raise SystemExit("clicker linux link not found")
    open("site/index.html", "w", encoding="utf-8").write(page)

api = f"https://api.cloudflare.com/client/v4/accounts/{os.environ['CLOUDFLARE_ACCOUNT_ID']}/pages/projects/yurumi"
auth = {"Authorization": "Bearer " + os.environ["CLOUDFLARE_API_TOKEN"]}
live_id = json.loads(get(api, auth))["result"]["canonical_deployment"]["id"]
live = json.loads(get(f"{api}/deployments/{live_id}", auth))["result"].get("files") or {}
lost = [p for p in live if not os.path.exists("site" + p)]
if lost:
    raise SystemExit("these live files would disappear: " + ", ".join(lost))
