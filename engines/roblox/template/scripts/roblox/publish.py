"""Publish a built place to the TEST or PROD universe through Open Cloud (roblox.yml / release.yml).

Usage: python3 scripts/roblox/publish.py <test|prod> build/game.rbxl
Env: ROBLOX_API_KEY (secret, scope universe-places:write, owned by the user who owns the game),
     ROBLOX_<TEST|PROD>_UNIVERSE_ID, ROBLOX_<TEST|PROD>_PLACE_ID (repository variables).
Places with EditableImage/EditableMesh, unions, SurfaceAppearance or BaseWrap cannot be updated by API: publish them from Studio.
"""
import json, os, sys, urllib.request


def main():
    target, place_file = sys.argv[1].upper(), sys.argv[2]
    key = os.environ["ROBLOX_API_KEY"]
    uni, place = os.environ[f"ROBLOX_{target}_UNIVERSE_ID"], os.environ[f"ROBLOX_{target}_PLACE_ID"]
    with open(place_file, "rb") as f:
        data = f.read()
    url = f"https://apis.roblox.com/universes/v1/{uni}/places/{place}/versions?versionType=Published"
    req = urllib.request.Request(url, data=data, method="POST", headers={"x-api-key": key, "Content-Type": "application/octet-stream"})
    with urllib.request.urlopen(req, timeout=120) as r:
        v = json.loads(r.read().decode("utf-8"))
    print(f"published {target} place version {v.get('versionNumber')}")


if __name__ == "__main__":
    main()
