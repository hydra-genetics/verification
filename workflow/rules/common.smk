__author__ = "Khurram Maqbool"
__copyright__ = "Copyright 2026, Khurram Maqbool"
__email__ = "khurram.maqbool@scilifelab.uu.se"
__license__ = "GPL-3"

import itertools
import json
import numpy as np
import os
import pathlib
import re
import sys
import pandas as pd
import yaml
from datetime import datetime
from snakemake.utils import validate
from snakemake.utils import min_version

from hydra_genetics.utils.resources import load_resources
from hydra_genetics.utils.samples import *
from hydra_genetics.utils.units import *

from hydra_genetics.utils.misc import export_config_as_file
from hydra_genetics.utils.software_versions import add_version_files_to_multiqc
from hydra_genetics.utils.software_versions import add_software_version_to_config
from hydra_genetics.utils.software_versions import export_pipeline_version_as_file
from hydra_genetics.utils.software_versions import export_software_version_as_file
from hydra_genetics.utils.software_versions import get_pipeline_version
from hydra_genetics.utils.software_versions import touch_pipeline_version_file_name
from hydra_genetics.utils.software_versions import touch_software_version_file
from hydra_genetics.utils.software_versions import use_container

min_version("7.8.0")

### Set and validate config file

if not workflow.overwrite_configfiles:
    sys.exit("At least one config file must be passed using --configfile/--configfiles, by command line or a profile!")

try:
    validate(config, schema="../schemas/config.schema.yaml")
except WorkflowError as we:
    # Probably a validation error, but the original exception in lost in
    # snakemake. Pull out the most relevant information instead of a potentially
    # *very* long error message.
    if not we.args[0].lower().startswith("error validating config file"):
        raise
    error_msg = "\n".join(we.args[0].splitlines()[:2])
    parent_rule_ = we.args[0].splitlines()[3].split()[-1]
    if parent_rule_ == "schema:":
        sys.exit(error_msg)
    else:
        schema_hiearachy = parent_rule_.split()[-1]
        schema_section = ".".join(re.findall(r"\['([^']+)'\]", schema_hiearachy)[1::2])
        sys.exit(f"{error_msg} in {schema_section}")

pipeline_version = get_pipeline_version(workflow, pipeline_name="verification")
# MultiQC reads the version files from a directory without a timestamp. Snakemake parses this file again
# in every cluster job, so the paths given to MultiQC must not depend on when the file is parsed.
version_files = touch_pipeline_version_file_name(pipeline_version, date_string="", directory="results/versions/software")
if use_container(workflow):
    version_files.append(touch_software_version_file(config, date_string="", directory="results/versions/software"))
add_version_files_to_multiqc(config, version_files)


onstart:
    # onstart only runs once per run, in the main process. The version files are written both to the
    # directory MultiQC reads and to a timestamped archive, results/versions/software_<date_string>, of this run.
    date_string = datetime.now().strftime('%Y%m%d--%H-%M-%S')
    for run_date in ["", date_string]:
        export_pipeline_version_as_file(pipeline_version, date_string=run_date, directory="results/versions/software")
    # Without containers there is no software info to add, export the config as is
    update_config = config
    # Make sure that the user have the requested containers to be used
    if use_container(workflow):
        # From the config retrieve all dockers used and parse labels for software versions. Add
        # this information to config dict.
        update_config, software_info = add_software_version_to_config(config, workflow, False)
        # Print all softwares used as files. Additional parameters that can be set
        # - directory, default value: software_versions
        # - file_name_ending, default value: mqc_versions.yaml
        # date_string, a string that will be added to the folder name to make it unique (preferably a timestamp)
        for run_date in ["", date_string]:
            export_software_version_as_file(software_info, date_string=run_date, directory="results/versions/software")
    # print config dict as a file. Additional parameters that can be set
    # output_file, default config
    # output_directory, default = None, i.e no folder
    # date_string, a string that will be added to the folder name to make it unique (preferably a timestamp)
    export_config_as_file(update_config, date_string=date_string, directory="results/versions")


### Read and validate resources file

config = load_resources(config, config["resources"])
validate(config, schema="../schemas/resources.schema.yaml")


### Read and validate samples file

samples = pd.read_table(config["samples"], dtype=str).set_index("sample", drop=False)
validate(samples, schema="../schemas/samples.schema.yaml")

### Read and validate units file

units = (
    pandas.read_table(config["units"], dtype=str)
    .set_index(["sample", "type", "flowcell", "lane", "barcode"], drop=False)
    .sort_index()
)

validate(units, schema="../schemas/units.schema.yaml")

### Read and validate output file

with open(config["output"]) as output:
    if config["output"].endswith("json"):
        output_spec = json.load(output)
    elif config["output"].endswith("yaml") or config["output"].endswith("yml"):
        output_spec = yaml.safe_load(output.read())

validate(output_spec, schema="../schemas/output_files.schema.yaml")


### Read and validate the verification spec and the known variants
#
# This file only decides which files are compared by which rule; the comparisons are done by the scripts with
# hydra_genetics.utils.verification. It does not import that library, so that lint and dry-run work without it.


class VerificationSpecLoader(yaml.SafeLoader):
    """Accept a bare '=' (as in 'chrom: =') as the string '=', yaml.safe_load can not construct it."""


VerificationSpecLoader.add_constructor("tag:yaml.org,2002:value", lambda loader, node: loader.construct_scalar(node))

VERIFICATION_TYPES = {
    "vcf": "vcf",
    "bam": "bam",
    "cram": "bam",
    "table": "table",
    "json": "table",
    "html": "table",
    "text": "text",
}
VERIFICATION_EXTENSIONS = [
    (".vcf", "vcf"),
    (".vcf.gz", "vcf"),
    (".bam", "bam"),
    (".cram", "cram"),
    (".tsv", "table"),
    (".csv", "table"),
    (".json", "json"),
    (".html", "html"),
    (".htm", "html"),
]


def load_verification_yaml(path):
    with open(path) as fh:
        return yaml.load(fh, Loader=VerificationSpecLoader)


def verification_slug(name):
    """Name of a files entry as used in file names and rule wildcards, e.g. 'hard filtered vcf' -> hard_filtered_vcf"""
    return "_".join(re.split(r"\W{1,}", name.strip().lower())).strip("_")


def verification_file_type(entry):
    file_type = entry.get("type")
    if file_type is None:
        for ending, extension_type in VERIFICATION_EXTENSIONS:
            if entry["path"].lower().endswith(ending):
                file_type = extension_type
    if file_type not in VERIFICATION_TYPES:
        sys.exit(
            "verification: can not tell the file type of '{}' ({}), set type to one of {}".format(
                entry["name"], entry["path"], ", ".join(sorted(VERIFICATION_TYPES))
            )
        )
    return file_type


def verification_join(directory, path):
    """Join a results directory and a relative path without './' prefixes (rule inputs are matched as strings)."""
    if directory in (None, "", "."):
        return os.path.normpath(path)
    return os.path.normpath(os.path.join(directory, path))


verification_config = config.get("verification", {})
verification_spec = {"files": []}
if verification_config.get("spec"):
    verification_spec = load_verification_yaml(verification_config["spec"])
    validate(verification_spec, schema="../schemas/verification.schema.yaml", set_default=False)

verification_files = {}
for verification_entry in verification_spec.get("files", []):
    verification_entry = dict(verification_entry)
    verification_entry["slug"] = verification_slug(verification_entry["name"])
    if not verification_entry["slug"]:
        sys.exit("verification: files entry '{}' needs a name with letters or digits".format(verification_entry["name"]))
    if verification_entry["slug"] in verification_files:
        sys.exit("verification: two files entries are both named '{}'".format(verification_entry["slug"]))
    verification_entry["file_type"] = verification_file_type(verification_entry)
    verification_entry["comparator"] = VERIFICATION_TYPES[verification_entry["file_type"]]
    verification_entry["run_level"] = "{sample}" not in verification_entry["path"]
    verification_files[verification_entry["slug"]] = verification_entry

verification_known_variants = []
if verification_config.get("known_variants"):
    verification_known_variants = load_verification_yaml(verification_config["known_variants"]) or []
    if isinstance(verification_known_variants, dict):
        verification_known_variants = verification_known_variants.get("known_variants", [])
    validate({"known_variants": verification_known_variants}, schema="../schemas/known_variants.schema.yaml", set_default=False)
    verification_names = {entry["name"]: entry for entry in verification_files.values()}
    for expectation in verification_known_variants:
        if expectation["file"] not in verification_names:
            sys.exit("verification: known variant refers to unknown files entry '{}'".format(expectation["file"]))


### Set wildcard constraints
wildcard_constraints:
    sample="|".join(map(re.escape, samples.index)),
    type="N|T|R",
    verification_file="|".join(map(re.escape, verification_files)) or "no_verification_files",


def compile_output_file_list(wildcards):
    outdir = pathlib.Path(output_spec.get("directory", "./"))
    output_files = []

    for f in output_spec["files"]:
        # Please remember to add any additional values down below
        # that the output strings should be formatted with.
        outputpaths = set(
            [
                f["output"].format(sample=sample, type=unit_type)
                for sample in get_samples(samples)
                for unit_type in get_unit_types(units, sample)
            ]
        )

        for op in outputpaths:
            output_files.append(outdir / Path(op))

    return output_files


def generate_copy_rules(output_spec):
    output_directory = pathlib.Path(output_spec.get("directory", "./"))
    rulestrings = []

    for f in output_spec["files"]:
        if f["input"] is None:
            continue

        rule_name = "_copy_{}".format("_".join(re.split(r"\W{1,}", f["name"].strip().lower())))
        input_file = pathlib.Path(f["input"])
        output_file = output_directory / pathlib.Path(f["output"])

        mem_mb = config.get("_copy", {}).get("mem_mb", config["default_resources"]["mem_mb"])
        mem_per_cpu = config.get("_copy", {}).get("mem_per_cpu", config["default_resources"]["mem_per_cpu"])
        partition = config.get("_copy", {}).get("partition", config["default_resources"]["partition"])
        threads = config.get("_copy", {}).get("threads", config["default_resources"]["threads"])
        time = config.get("_copy", {}).get("time", config["default_resources"]["time"])
        copy_container = config.get("_copy", {}).get("container", config["default_container"])

        rule_code = "\n".join(
            [
                f'@workflow.rule(name="{rule_name}")',
                f'@workflow.input("{input_file}")',
                f'@workflow.output("{output_file}")',
                f'@workflow.log("logs/{rule_name}_{output_file.name}.log")',
                f'@workflow.container("{copy_container}")',
                f'@workflow.resources(time="{time}", threads={threads}, mem_mb={mem_mb}, '
                f'mem_per_cpu={mem_per_cpu}, partition="{partition}")',
                f'@workflow.shellcmd("{copy_container}")',
                "@workflow.run\n",
                f"def __rule_{rule_name}(input, output, params, wildcards, threads, resources, "
                "log, version, rule, conda_env, container_img, singularity_args, use_singularity, "
                "env_modules, bench_record, jobid, is_shell, bench_iteration, cleanup_scripts, "
                "shadow_dir, edit_notebook, conda_base_path, basedir, runtime_sourcecache_path, "
                "__is_snakemake_rule_func=True):",
                '\tshell("(cp --preserve=timestamps {input[0]} {output[0]}) &> {log}", bench_record=bench_record, '
                "bench_iteration=bench_iteration)\n\n",
            ]
        )

        rulestrings.append(rule_code)

    exec(compile("\n".join(rulestrings), "copy_result_files", "exec"), workflow.globals)


# Only generate copy rules when the module is run on its own, not when it is imported by a pipeline
if len(workflow.modules) == 0:
    generate_copy_rules(output_spec)


### Input functions and targets of the verification rules


def get_verification_entry(wildcards):
    return verification_files[wildcards.verification_file]


def verification_relative_path(entry, wildcards):
    if entry["run_level"]:
        return entry["path"]
    return entry["path"].format(sample=wildcards.sample, type=wildcards.type)


def get_verification_candidate(wildcards):
    entry = get_verification_entry(wildcards)
    return verification_join(verification_config.get("candidate_directory", ""), verification_relative_path(entry, wildcards))


def get_verification_reference(wildcards):
    """Absolute path of the reference file; passed as a param so that no rule can produce or remove it."""
    entry = get_verification_entry(wildcards)
    directory = verification_config.get("reference_directory", "")
    return os.path.abspath(verification_join(directory, verification_relative_path(entry, wildcards)))


def get_verification_settings(wildcards):
    entry = get_verification_entry(wildcards)
    return {k: v for k, v in entry.items() if k not in ("slug", "run_level", "file_type", "comparator")}


def verification_units(entry):
    """(sample, type) pairs a files entry applies to, honouring 'types' and 'sample_filter'."""
    pairs = []
    for sample in get_samples(samples):
        sample_filter = entry.get("sample_filter", {})
        for column, values in sample_filter.items():
            if column not in samples.columns:
                sys.exit("verification: sample_filter column '{}' is not in samples.tsv".format(column))
        values_ok = all(
            str(samples.loc[sample, column]) in [str(v) for v in values]
            or (pd.isna(samples.loc[sample, column]) and "" in values)
            for column, values in sample_filter.items()
        )
        if not values_ok:
            continue
        for unit_type in sorted(get_unit_types(units, sample)):
            if unit_type in entry.get("types", [unit_type]):
                pairs.append((sample, unit_type))
    return pairs


def get_verification_results(wildcards):
    """Result JSON files of every comparison and known variant check."""
    results = []
    for slug, entry in verification_files.items():
        if entry["run_level"]:
            results.append("verification/compare_run_file/{}.json".format(slug))
        else:
            results.extend(
                "verification/compare_{}/{}_{}.{}.json".format(entry["comparator"], sample, unit_type, slug)
                for sample, unit_type in verification_units(entry)
            )
    for sample, unit_type in sorted(set((str(e["sample"]), str(e["type"])) for e in verification_known_variants)):
        results.append("verification/check_known_variants/{}_{}.known_variants.json".format(sample, unit_type))
    return results


def get_known_variants(wildcards):
    return [e for e in verification_known_variants if str(e["sample"]) == wildcards.sample and str(e["type"]) == wildcards.type]


def get_known_variant_files(wildcards):
    """Files entries used by the known variant checks of one sample: name -> {path, comparator, settings}."""
    names = {entry["name"]: entry for entry in verification_files.values()}
    files = {}
    for expectation in get_known_variants(wildcards):
        entry = names[expectation["file"]]
        path = entry["path"] if entry["run_level"] else entry["path"].format(sample=wildcards.sample, type=wildcards.type)
        files[entry["name"]] = {
            "path": verification_join(verification_config.get("candidate_directory", ""), path),
            "comparator": entry["comparator"],
            "settings": {k: v for k, v in entry.items() if k not in ("slug", "run_level", "file_type", "comparator")},
        }
    return files


def get_known_variant_inputs(wildcards):
    return sorted(set(f["path"] for f in get_known_variant_files(wildcards).values()))


def get_verification_metadata(wildcards):
    return {
        "pipeline": verification_config.get("pipeline", ""),
        "reference_version": verification_config.get("reference_version", ""),
        "candidate_version": verification_config.get("candidate_version", ""),
        "reference_directory": os.path.abspath(verification_config.get("reference_directory", "") or "."),
        "candidate_directory": os.path.abspath(verification_config.get("candidate_directory", "") or "."),
        "spec": verification_config.get("spec", ""),
        "known_variants": verification_config.get("known_variants", ""),
        "results": verification_spec.get("results", ""),
        "resources": verification_spec.get("resources", ""),
        "samples": ["{}_{}".format(s, t) for s in get_samples(samples) for t in sorted(get_unit_types(units, s))],
        "verification_module": pipeline_version,
    }
