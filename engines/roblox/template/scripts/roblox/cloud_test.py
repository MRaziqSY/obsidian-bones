"""Run Jest-Roblox inside the TEST place through Open Cloud Luau Execution (CI, roblox.yml).

Usage: python3 scripts/roblox/cloud_test.py build/test.rbxl
Env: ROBLOX_API_KEY (secret; scopes universe-places:write + universe.place.luau-execution-session:write),
     ROBLOX_TEST_UNIVERSE_ID, ROBLOX_TEST_PLACE_ID (repository variables).
One task per CI run: Luau Execution allows 5 task creations per minute per key and per IP, 5 minutes runtime, no physics.
"""
import json, os, sys, time, urllib.request

API = "https://apis.roblox.com"


def call(method, url, key, body=None, ctype="application/json"):
    req = urllib.request.Request(url, data=body, method=method, headers={"x-api-key": key, "Content-Type": ctype})
    with urllib.request.urlopen(req, timeout=120) as r:
        return json.loads(r.read().decode("utf-8") or "{}")


def main():
    place_file = sys.argv[1]
    key = os.environ["ROBLOX_API_KEY"]
    uni, place = os.environ["ROBLOX_TEST_UNIVERSE_ID"], os.environ["ROBLOX_TEST_PLACE_ID"]
    with open(place_file, "rb") as f:
        data = f.read()
    v = call("POST", f"{API}/universes/v1/{uni}/places/{place}/versions?versionType=Saved", key, data, "application/octet-stream")
    version = v["versionNumber"]
    print(f"saved test place version {version}")
    here = os.path.dirname(os.path.abspath(__file__))
    with open(os.path.join(here, "run_jest.luau"), encoding="utf-8") as f:
        script = f.read()
    task = call("POST", f"{API}/cloud/v2/universes/{uni}/places/{place}/versions/{version}/luau-execution-session-tasks", key,
                json.dumps({"script": script, "timeout": "300s"}).encode("utf-8"))
    path = task["path"]
    for _ in range(80):
        time.sleep(5)
        task = call("GET", f"{API}/cloud/v2/{path}", key)
        if task.get("state") in ("COMPLETE", "FAILED", "CANCELLED"):
            break
    try:
        logs = call("GET", f"{API}/cloud/v2/{path}/logs", key)
        for entry in logs.get("luauExecutionSessionTaskLogs", []):
            for m in entry.get("messages", []):
                print(m)
    except Exception as e:  # logs are a convenience; the state decides
        print(f"(no logs: {e})")
    state = task.get("state")
    print(f"Luau Execution task: {state}")
    if state != "COMPLETE":
        print(json.dumps(task.get("error", {}), indent=2))
        sys.exit(1)


if __name__ == "__main__":
    main()
