"""Download finished ForgeGUI generation results into assets/gui/v2/raw.

Usage: python tools/forgegui_fetch.py <name>=<job_id> [...]
Polls each job's public result URL (first image) for up to 5 minutes and saves it as raw/<name>.png.
"""

import sys
import time
import urllib.error
import urllib.request
from pathlib import Path

BASE = "https://azyjlkhpdgafuobyxoax.supabase.co/storage/v1/object/public/asset-images/7b6c42c9-30de-4e58-8eb6-ebabbac88f33/mcp"
OUT = Path(__file__).resolve().parent.parent / "assets" / "gui" / "v2" / "raw"


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    pending = dict(arg.split("=", 1) for arg in sys.argv[1:])
    deadline = time.time() + 300
    while pending and time.time() < deadline:
        for name, job in list(pending.items()):
            try:
                with urllib.request.urlopen(f"{BASE}/{job}/u1-e1-0.png", timeout=30) as r:
                    (OUT / f"{name}.png").write_bytes(r.read())
                print("ok", name)
                del pending[name]
            except urllib.error.HTTPError:
                pass
        if pending:
            time.sleep(10)
    for name in pending:
        print("timeout", name)


if __name__ == "__main__":
    main()
