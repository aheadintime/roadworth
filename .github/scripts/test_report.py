import argparse
import json
import os
import shutil
import subprocess
import sys
import platform
import xml.etree.ElementTree as ET
from pathlib import PurePosixPath


def parse_machine_output(output):
    tests = {}
    suites = {}

    def events_from(value):
        if isinstance(value, dict):
            yield value
        elif isinstance(value, list):
            for item in value:
                yield from events_from(item)

    for line in output.splitlines():
        line = line.strip()
        if not line:
            continue
        try:
            decoded = json.loads(line)
        except json.JSONDecodeError:
            continue

        for event in events_from(decoded):
            event_type = event.get("type")

            if event_type == "suite":
                suite = event.get("suite", {})
                suites[suite["id"]] = suite.get("path", "unknown")
            elif event_type == "testStart":
                test = event.get("test", {})
                test_id = test["id"]
                test_name = test.get("name", "unknown")
                if test_name.startswith("loading"):
                    continue
                tests[test_id] = {
                    "name": test_name,
                    "suite": suites.get(test.get("suiteID"), "unknown"),
                    "result": "failure",
                    "skipped": False,
                    "errors": [],
                }
            elif event_type == "error":
                test_id = event.get("testID")
                if test_id in tests:
                    tests[test_id]["errors"].append(
                        event.get("error", "Unknown test error")
                    )
                    if event.get("isFailure"):
                        tests[test_id]["result"] = "failure"
                    else:
                        tests[test_id]["result"] = "error"
            elif event_type == "testDone":
                test_id = event.get("testID")
                if test_id not in tests:
                    continue
                test = tests[test_id]
                test["skipped"] = bool(event.get("skipped"))
                if test["skipped"]:
                    test["result"] = "skipped"
                elif event.get("result") == "success":
                    test["result"] = "success"
                elif event.get("result") == "error":
                    test["result"] = "error"

    return tests


def suite_name(path):
    normalized = str(PurePosixPath(path.replace("\\", "/")))
    return normalized.replace("/", ".")


def write_junit(package, tests, output_path, status):
    grouped = {}
    for test in tests.values():
        grouped.setdefault(test["suite"], []).append(test)

    failures = sum(test["result"] == "failure" for test in tests.values())
    errors = sum(test["result"] in ("error",) for test in tests.values())
    skipped = sum(test["result"] == "skipped" for test in tests.values())

    root = ET.Element(
        "testsuites",
        {
            "name": package,
            "tests": str(len(tests)),
            "failures": str(failures),
            "errors": str(errors),
            "skipped": str(skipped),
        },
    )

    for suite_path, suite_tests in sorted(grouped.items()):
        suite = ET.SubElement(
            root,
            "testsuite",
            {
                "name": suite_name(suite_path),
                "tests": str(len(suite_tests)),
                "failures": str(
                    sum(test["result"] == "failure" for test in suite_tests)
                ),
                "errors": str(
                    sum(test["result"] == "error" for test in suite_tests)
                ),
                "skipped": str(
                    sum(test["result"] == "skipped" for test in suite_tests)
                ),
            },
        )

        for test in suite_tests:
            case = ET.SubElement(
                suite,
                "testcase",
                {
                    "name": test["name"],
                    "classname": suite_name(test["suite"]),
                },
            )
            if test["result"] == "skipped":
                ET.SubElement(case, "skipped")
            elif test["result"] in ("failure", "error"):
                tag = "failure" if test["result"] == "failure" else "error"
                child = ET.SubElement(
                    case,
                    tag,
                    {"message": test["errors"][0] if test["errors"] else "Test failed"},
                )
                child.text = "\n".join(test["errors"])

    if not tests:
        ET.SubElement(
            root,
            "testsuite",
            {
                "name": suite_name(package),
                "tests": "0",
                "failures": "0",
                "errors": "0",
                "skipped": "0",
            },
        )

    ET.indent(root, space="  ")
    ET.ElementTree(root).write(output_path, encoding="utf-8", xml_declaration=True)

    passed = sum(test["result"] == "success" for test in tests.values())
    result = "PASS" if status == 0 else "FAIL"
    summary = [
        f"## {package}: {result}",
        "",
        f"- Tests: {len(tests)}",
        f"- Passed: {passed}",
        f"- Failed: {failures}",
        f"- Errors: {errors}",
        f"- Skipped: {skipped}",
    ]
    return "\n".join(summary) + "\n"


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--package", required=True)
    parser.add_argument("--runner", choices=["dart", "flutter"], required=True)
    args = parser.parse_args()

    os.chdir(args.package)
    executable = shutil.which(args.runner)
    if executable is None and platform.system() == "Windows":
        executable = shutil.which(f"{args.runner}.bat")
    if executable is None:
        raise RuntimeError(f"Could not find the {args.runner} executable.")

    command = (
        [executable, "test", "--reporter=json", "test"]
        if args.runner == "dart"
        else [executable, "test", "--machine", "test"]
    )

    process = subprocess.run(
        command,
        stdout=subprocess.PIPE,
        stderr=subprocess.STDOUT,
        text=True,
        encoding="utf-8",
        errors="replace",
    )

    tests = parse_machine_output(process.stdout)
    os.makedirs(".github-test-results", exist_ok=True)
    junit_path = os.path.join(".github-test-results", "junit.xml")
    summary_path = os.path.join(".github-test-results", "summary.md")
    summary = write_junit(
        args.package,
        tests,
        junit_path,
        process.returncode,
    )
    with open(summary_path, "w", encoding="utf-8") as summary_file:
        summary_file.write(summary)

    if process.returncode != 0:
        print(process.stdout)

    print(summary, end="")
    sys.exit(process.returncode)


if __name__ == "__main__":
    main()
