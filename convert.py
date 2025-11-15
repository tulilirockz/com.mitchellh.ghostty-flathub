import requests
import hashlib
import json
import sys

def handle_git(url: str, block: str):
    return {
        "type": "git",
        "url": url.split("+")[1].lstrip().split("#")[0],
        "commit": url.split("#")[1],
        "dest": f"vendor/p/{block}",
    }

def handle_tar(url: str, block: str):
    m = hashlib.sha256()
    r = requests.get(url)
    for data in r.iter_content(8192):
        m.update(data)
    return {
        "type": "archive",
        "url": url,
        "dest": f"vendor/p/{block}",
        "sha256": m.hexdigest(),
    }

def main() -> int:
    lock_file = sys.argv[1]
    converted = []

    with open(lock_file, "r") as locks_file:
        everything = json.load(locks_file)
        for block in everything:
            url = everything[block]["url"]
            if "git+" in url:
                converted += [handle_git(url, block)]
            else:
                # hashes are sadly most of the time computed differently from what flatpak-builder uses, so we need to fix this all the time
                converted += [handle_tar(url, block)]

    print(json.dumps(converted, indent=4))

    return 0


if __name__ == "__main__":
    raise SystemExit(main())
