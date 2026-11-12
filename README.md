# <img src="images/hydragenetics.png" width=40 /> hydra-genetics/verification

#### Snakemake module for verifying results between versions of a hydra-genetics pipeline

![Lint](https://github.com/hydra-genetics/verification/actions/workflows/lint.yaml/badge.svg?branch=develop)
![Snakefmt](https://github.com/hydra-genetics/verification/actions/workflows/snakefmt.yaml/badge.svg?branch=develop)
![snakemake dry run](https://github.com/hydra-genetics/verification/actions/workflows/snakemake-dry-run.yaml/badge.svg?branch=develop)
![integration test](https://github.com/hydra-genetics/verification/actions/workflows/integration.yaml/badge.svg?branch=develop)

![pycodestyle](https://github.com/hydra-genetics/verification/actions/workflows/pycodestyle.yaml/badge.svg?branch=develop)
![pytest](https://github.com/hydra-genetics/verification/actions/workflows/pytest.yaml/badge.svg?branch=develop)

[![License: GPL-3](https://img.shields.io/badge/License-GPL3-yellow.svg)](https://opensource.org/licenses/gpl-3.0.html)

## :speech_balloon: Introduction

The module verifies a new version of a hydra-genetics pipeline against the previous one:

- **compares result files** of the two versions (VCF, BAM/CRAM, TSV/CSV, JSON, HTML report tables and data, text)
  with per-column tolerances, using hydra filter expressions to select VCF variants;
- **checks known (true positive) variants** (SNV, INDEL, CNV, MSI, TMB, fusions, ...) in validation samples;
- **writes a report** with a verdict, all differences and a sign-off block, to be reviewed, signed and archived.

What is compared is described in `config/verification.yaml` (see
[docs/verification_yaml.md](docs/verification_yaml.md); `config/verification.yaml` is an example for GMS-Solid).

## :heavy_exclamation_mark: Dependencies

In order to use this module, the following dependencies are required:

[![hydra-genetics](https://img.shields.io/badge/hydragenetics-unreleased-blue)](https://github.com/hydra-genetics/)
[![pandas](https://img.shields.io/badge/pandas-1.3.1-blue)](https://pandas.pydata.org/)
[![python](https://img.shields.io/badge/python-3.8-blue)
[![snakemake](https://img.shields.io/badge/snakemake-7.8.0-blue)](https://snakemake.readthedocs.io/en/stable/)
[![singularity](https://img.shields.io/badge/singularity-3.0.0-blue)](https://sylabs.io/docs/)

> **Note:** the rules use `hydra_genetics.utils.verification`, which is not part of a hydra-genetics release yet.
> Until it is, the scripts only run where the development version of hydra-genetics is installed (no container
> has it yet); `requirements.txt`, `workflow/envs/hydra_genetics.yaml` and `default_container` must be updated
> to the first release that includes it. Lint and dry-run work with released versions.

## :school_satchel: Preparations

### Sample data

Input data should be added to [`samples.tsv`](https://github.com/hydra-genetics/verification/blob/develop/config/samples.tsv)
and [`units.tsv`](https://github.com/hydra-genetics/verification/blob/develop/config/units.tsv).
The following information need to be added to these files:

| Column Id | Description |
| --- | --- |
| **`samples.tsv`** |
| sample | unique sample/patient id, one per row |
| **`units.tsv`** |
| sample | same sample/patient id as in `samples.tsv` |
| type | data type identifier (one letter), can be one of **T**umor, **N**ormal, **R**NA |
| platform | type of sequencing platform, e.g. `NovaSeq` |
| machine | specific machine id, e.g. NovaSeq instruments have `@Axxxxx` |
| flowcell | identifer of flowcell used |
| lane | flowcell lane number |
| barcode | sequence library barcode/index, connect forward and reverse indices by `+`, e.g. `ATGC+ATGC` |
| fastq1/2 | absolute path to forward and reverse reads |
| adapter | adapter sequences to be trimmed, separated by comma |

## :white_check_mark: Testing

The workflow repository contains a small test dataset `.tests/integration` which can be run like so:

```bash
$ cd .tests/integration
$ snakemake -s ../../workflow/Snakefile --configfiles ../../config/config.yaml config/config.yaml -j1 --use-singularity
```
`../../config/config.yaml` is the original config-file, while `config/config.yaml` is the test config. By defining two config-files the latter overwrites any overlapping variables in the first config-file.

The test data (`reference_results/` and `candidate_results/`) are small synthetic files with planted differences;
the comments in `.tests/integration/config/verification.yaml` and `known_variants.yaml` give the status each
check is expected to get. `Snakefile_module` runs the module imported with a prefix, as a pipeline would.

## :rocket: Usage

To use this module in your workflow, follow the description in the
[snakemake docs](https://snakemake.readthedocs.io/en/stable/snakefiles/modularization.html#modules).
Add the module to your `Snakefile` like so:

```bash
module verification:
    snakefile:
        github(
            "hydra-genetics/verification",
            path="workflow/Snakefile",
            tag="1.0.0",
        )
    config:
        config


use rule * from verification as verification_*
```

and set the `verification` section of the config (see [docs/verification_yaml.md](docs/verification_yaml.md)):

```yaml
verification:
  spec: "config/verification.yaml"
  reference_directory: "/path/to/results/of/the/previous/version"
  candidate_directory: ""        # the pipeline produces the candidate files in the same run
  known_variants: "config/known_variants.yaml"
  pipeline: "GMS-Solid"
  reference_version: "v1.8.1"
  candidate_version: "v1.9.0"
```

The module can also be run on its own on two existing result directories (set `candidate_directory`).

### Input files

| File | Description |
|---|---|
| `<reference_directory>/<path>` | results of the previous version for every `files` entry of the spec; only read |
| `<candidate_directory>/<path>` | results of the new version; rule inputs, produced by the pipeline when the module is imported |

### Output files

The following output files should be targeted via another rule:

| File | Description |
|---|---|
| `verification/verification_html_report/verification_report.html` | review report with verdict, differences, known variants and sign-off block |
| `verification/verification_summary/verification_summary.json` | verdict, totals and every comparison and known variant result |
| `verification/verification_summary/verification_summary.tsv` | one row per comparison and known variant check |

## :judge: Rule Graph
![rule_graph_reference](images/rulegraph.svg)