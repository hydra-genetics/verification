# Introduction

The verification module compares the results of two versions of a hydra-genetics pipeline, checks known (true
positive) variants in a set of validation samples and writes a report that can be reviewed, signed and archived.

![Rule graph](images/rulegraph.svg)

## How a verification is run

1. Run the **new** pipeline version on the validation samples, with an output list and resources adapted for
   verification (`results` and `resources` in `verification.yaml`).
2. Keep the results of the **previous** version (the reference); they are only read, never modified.
3. Run this module, either on its own on the two result directories or imported into the pipeline, where the
   candidate files are produced in the same run.
4. Review `results/verification/verification_report.html`, comment and sign it.

## Statuses

| Comparison | Meaning |
|---|---|
| identical | the compared values are the same |
| within_tolerance | values differ, but within the tolerances of the spec |
| different | values differ more than allowed, or records are only in one file |
| missing | the reference file does not exist |
| error | the files could not be compared, the report says why |

| Known variant | Meaning |
|---|---|
| found | present and meeting the expectations |
| not_found | not present |
| failed_expectation | present, but e.g. the allele frequency is below the expected minimum |
| not_checked | the file to look in does not exist |
| error | the check could not be done |

The verdict is *passed* when every comparison is identical or within tolerance and every known variant is found,
otherwise *review required*. A run with differences still finishes, so that the report can be reviewed.

## Input files

| File | Description |
|---|---|
| `verification.spec` (`config/verification.yaml`) | files to compare and how, see [verification.yaml](verification_yaml.md) |
| `verification.known_variants` | known variants to check, see [verification.yaml](verification_yaml.md#known-variants) |
| `<reference_directory>/<path>` | result files of the previous version |
| `<candidate_directory>/<path>` | result files of the new version |

## Output files

| File | Description |
|---|---|
| `verification/verification_summary/verification_summary.json` | verdict, totals and all results |
| `verification/verification_summary/verification_summary.tsv` | one row per comparison and known variant check |
| `verification/verification_html_report/verification_report.html` | the review report |
