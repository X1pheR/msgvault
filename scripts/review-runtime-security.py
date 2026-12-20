#!/usr/bin/env python3
"""Release-specific, expiring OS-risk disposition; unknown findings fail closed."""
import datetime
import json
import sys

VERSION = "v0.27.0-x1pher.1"
EXPIRES = datetime.date(2027, 1, 20)
# Exact Bookworm binary package/version/ID tuples, no wildcard or language exceptions.
# Preconditions: non-root read-only production service; Codex/people-sweep disabled,
# no arbitrary subprocess or package installation; wget only local /health.
HIGH = {
    ("CVE-2026-87766", "bubblewrap", "0.8.0-2+deb12u1"),
    ("CVE-2026-91094", "dpkg", "1.21.23"),
    ("CVE-2026-41992", "gzip", "1.12-1"),
    ("CVE-2026-54369", "libacl1", "2.3.1-3"),
    ("CVE-2026-16742", "libsystemd0", "252.39-1~deb12u2"),
    ("CVE-2026-16742", "libudev1", "252.39-1~deb12u2"),
    ("CVE-2025-69720", "libtinfo6", "6.4-4"),
    ("CVE-2025-69720", "ncurses-base", "6.4-4"),
    ("CVE-2025-69720", "ncurses-bin", "6.4-4"),
    ("CVE-2026-9538", "perl-base", "5.36.0-7+deb12u4"),
    ("CVE-2026-58471", "wget", "1.21.3-1+deb12u1"),
    ("CVE-2026-58472", "wget", "1.21.3-1+deb12u1"),
}
MINIZIP = ("CVE-2023-45853", "zlib1g", "1:1.2.13.dfsg-1+deb12u1")


def classify(report, version, today, minizip_absent):
    os_info = report["Metadata"]["OS"]
    results = report["Results"]
    if not isinstance(results, list) or not any(
        r.get("Class") == "os-pkgs" and r.get("Type") == "debian" for r in results
    ):
        raise ValueError("Missing Debian OS scan result")
    scope = (
        version == VERSION
        and today <= EXPIRES
        and os_info["Family"] == "debian"
        and os_info["Name"].split(".")[0] == "12"
    )
    accepted, rejected = [], []
    for result in results:
        for vuln in result.get("Vulnerabilities") or []:
            key = tuple(vuln[k] for k in ("VulnerabilityID", "PkgName", "InstalledVersion"))
            severity = vuln["Severity"]
            if severity not in ("HIGH", "CRITICAL"):
                continue
            eligible = (
                scope and result.get("Class") == "os-pkgs"
                and result.get("Type") == "debian" and not vuln.get("FixedVersion")
            )
            if eligible and (
                (severity == "HIGH" and key in HIGH)
                or (severity == "CRITICAL" and key == MINIZIP and minizip_absent)
            ):
                accepted.append((severity, *key))
            else:
                rejected.append((severity, *key))
    return accepted, rejected


def main():
    report_path, version, proof = sys.argv[1:]
    with open(report_path, encoding="utf-8") as file:
        report = json.load(file)
    accepted, rejected = classify(
        report, version, datetime.datetime.now(datetime.timezone.utc).date(),
        proof == "minizip-absent",
    )
    for finding in accepted:
        print("REVIEWED (temporary production scope):", *finding)
    for finding in rejected:
        print("::error::Unaccepted vulnerability " + " ".join(finding))
    print(f"Exact scan: {len(accepted)} reviewed, {len(rejected)} unaccepted; expiry {EXPIRES}")
    return int(bool(rejected))


if __name__ == "__main__":
    sys.exit(main())
