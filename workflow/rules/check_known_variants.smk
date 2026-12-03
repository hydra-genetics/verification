__author__ = "Khurram Maqbool"
__copyright__ = "Copyright 2026, Khurram Maqbool"
__email__ = "khurram.maqbool@scilifelab.uu.se"
__license__ = "GPL-3"


rule check_known_variants:
    input:
        files=get_known_variant_inputs,
    output:
        json=temp("verification/check_known_variants/{sample}_{type}.known_variants.json"),
    params:
        known_variants=get_known_variants,
        files=get_known_variant_files,
    log:
        "verification/check_known_variants/{sample}_{type}.known_variants.json.log",
    benchmark:
        repeat(
            "verification/check_known_variants/{sample}_{type}.known_variants.json.benchmark.tsv",
            config.get("check_known_variants", {}).get("benchmark_repeats", 1),
        )
    threads: config.get("check_known_variants", {}).get("threads", config["default_resources"]["threads"])
    resources:
        mem_mb=config.get("check_known_variants", {}).get("mem_mb", config["default_resources"]["mem_mb"]),
        mem_per_cpu=config.get("check_known_variants", {}).get("mem_per_cpu", config["default_resources"]["mem_per_cpu"]),
        partition=config.get("check_known_variants", {}).get("partition", config["default_resources"]["partition"]),
        threads=config.get("check_known_variants", {}).get("threads", config["default_resources"]["threads"]),
        time=config.get("check_known_variants", {}).get("time", config["default_resources"]["time"]),
    container:
        config.get("check_known_variants", {}).get("container", config["default_container"])
    conda:
        "../envs/hydra_genetics.yaml"
    message:
        "{rule}: check known variants in {wildcards.sample}_{wildcards.type}"
    script:
        "../scripts/check_known_variants.py"
