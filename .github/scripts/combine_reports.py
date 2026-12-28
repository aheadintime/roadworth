import argparse
import glob
import os
import xml.etree.ElementTree as ET


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--results", required=True)
    args = parser.parse_args()

    summaries = sorted(glob.glob(os.path.join(args.results, "*", "summary.md")))
    junit_files = sorted(glob.glob(os.path.join(args.results, "*", "junit.xml")))

    totals = {
        "tests": 0,
        "failures": 0,
        "errors": 0,
        "skipped": 0,
    }

    for junit_file in junit_files:
        root = ET.parse(junit_file).getroot()
        totals["tests"] += int(root.attrib.get("tests", 0))
        totals["failures"] += int(root.attrib.get("failures", 0))
        totals["errors"] += int(root.attrib.get("errors", 0))
        totals["skipped"] += int(root.attrib.get("skipped", 0))

    passed = totals["tests"] - totals["failures"] - totals["errors"] - totals["skipped"]
    overall = "PASS" if totals["failures"] == 0 and totals["errors"] == 0 else "FAIL"

    lines = [
        "# RoadWorth Test Report",
        "",
        f"## Overall: {overall}",
        "",
        f"- Tests: {totals['tests']}",
        f"- Passed: {passed}",
        f"- Failed: {totals['failures']}",
        f"- Errors: {totals['errors']}",
        f"- Skipped: {totals['skipped']}",
        "",
        "## Packages",
        "",
    ]

    for summary_file in summaries:
        with open(summary_file, "r", encoding="utf-8") as summary:
            lines.extend(summary.read().strip().splitlines())
            lines.append("")

    os.makedirs("combined-test-results", exist_ok=True)
    report_path = os.path.join("combined-test-results", "test-report.md")
    with open(report_path, "w", encoding="utf-8") as report:
        report.write("\n".join(lines).rstrip() + "\n")

    combined = ET.Element(
        "testsuites",
        {
            "name": "RoadWorth Monorepo",
            "tests": str(totals["tests"]),
            "failures": str(totals["failures"]),
            "errors": str(totals["errors"]),
            "skipped": str(totals["skipped"]),
        },
    )
    for junit_file in junit_files:
        root = ET.parse(junit_file).getroot()
        for suite in root.findall("testsuite"):
            combined.append(suite)

    ET.indent(combined, space="  ")
    ET.ElementTree(combined).write(
        os.path.join("combined-test-results", "junit.xml"),
        encoding="utf-8",
        xml_declaration=True,
    )

    summary_output = os.getenv("GITHUB_STEP_SUMMARY")
    if summary_output:
        with open(summary_output, "a", encoding="utf-8") as step_summary:
            step_summary.write("\n".join(lines).rstrip() + "\n")

    print("\n".join(lines))


if __name__ == "__main__":
    main()
