import json
import os
import socket
import sys
import time

MOUNT = os.environ.get("MOUNT_PATH", "/mnt/oss")
REGION = os.environ.get("CLUSTER_REGION", "unknown")
PREFIX = os.environ.get("OSS_PREFIX", "test-proj")


def main():
    base = os.path.join(MOUNT, PREFIX)
    marker_path = os.path.join(base, "input", "marker.txt")
    results = {"cluster_region": REGION, "host": socket.gethostname(),
               "mount": MOUNT, "checks": {}}

    results["checks"]["mount_exists"] = os.path.isdir(MOUNT)
    entries = os.listdir(base) if os.path.isdir(base) else []
    results["checks"]["prefix_listable"] = os.path.isdir(base)
    results["entries"] = entries[:50]

    ok_read = False
    if os.path.isfile(marker_path):
        with open(marker_path) as f:
            content = f.read().strip()
        ok_read = content == "test-proj-oss-mount-marker"
        results["marker_content"] = content
    results["checks"]["marker_read_ok"] = ok_read

    ok_write = False
    out_dir = os.path.join(base, "results")
    os.makedirs(out_dir, exist_ok=True)
    out_file = os.path.join(out_dir, f"result-{REGION}-{int(time.time())}.json")
    payload = {"region": REGION, "ts": time.time(), "host": socket.gethostname()}
    with open(out_file, "w") as f:
        json.dump(payload, f)
    with open(out_file) as f:
        ok_write = json.load(f) == payload
    results["checks"]["write_read_back_ok"] = ok_write
    results["result_file"] = out_file

    passed = all(results["checks"].values())
    results["passed"] = passed
    print(json.dumps(results, indent=2, ensure_ascii=False))
    print("OSS_MOUNT_TEST_PASS" if passed else "OSS_MOUNT_TEST_FAIL")
    sys.exit(0 if passed else 1)


if __name__ == "__main__":
    main()