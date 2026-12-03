__author__ = "Khurram Maqbool"
__copyright__ = "Copyright 2026, Khurram Maqbool"
__email__ = "khurram.maqbool@scilifelab.uu.se"
__license__ = "GPL-3"


rule compare_vcf:
    input:
        candidate=get_verification_candidate,
    output:
        json=temp("verification/compare_vcf/{sample}_{type}.{verification_file}.json"),
    params:
        reference=get_verification_reference,
        settings=get_verification_settings,
        max_differences=config.get("compare_vcf", {}).get("max_differences", 100),
    log:
        "verification/compare_vcf/{sample}_{type}.{verification_file}.json.log",
    benchmark:
        repeat(
            "verification/compare_vcf/{sample}_{type}.{verification_file}.json.benchmark.tsv",
            config.get("compare_vcf", {}).get("benchmark_repeats", 1),
        )
    threads: config.get("compare_vcf", {}).get("threads", config["default_resources"]["threads"])
    resources:
        mem_mb=config.get("compare_vcf", {}).get("mem_mb", config["default_resources"]["mem_mb"]),
        mem_per_cpu=config.get("compare_vcf", {}).get("mem_per_cpu", config["default_resources"]["mem_per_cpu"]),
        partition=config.get("compare_vcf", {}).get("partition", config["default_resources"]["partition"]),
        threads=config.get("compare_vcf", {}).get("threads", config["default_resources"]["threads"]),
        time=config.get("compare_vcf", {}).get("time", config["default_resources"]["time"]),
    container:
        config.get("compare_vcf", {}).get("container", config["default_container"])
    conda:
        "../envs/hydra_genetics.yaml"
    message:
        "{rule}: compare {input.candidate} with the reference version"
    script:
        "../scripts/compare_vcf.py"


rule compare_bam:
    input:
        candidate=get_verification_candidate,
    output:
        json=temp("verification/compare_bam/{sample}_{type}.{verification_file}.json"),
    params:
        reference=get_verification_reference,
        settings=get_verification_settings,
        max_differences=config.get("compare_bam", {}).get("max_differences", 100),
    log:
        "verification/compare_bam/{sample}_{type}.{verification_file}.json.log",
    benchmark:
        repeat(
            "verification/compare_bam/{sample}_{type}.{verification_file}.json.benchmark.tsv",
            config.get("compare_bam", {}).get("benchmark_repeats", 1),
        )
    threads: config.get("compare_bam", {}).get("threads", config["default_resources"]["threads"])
    resources:
        mem_mb=config.get("compare_bam", {}).get("mem_mb", config["default_resources"]["mem_mb"]),
        mem_per_cpu=config.get("compare_bam", {}).get("mem_per_cpu", config["default_resources"]["mem_per_cpu"]),
        partition=config.get("compare_bam", {}).get("partition", config["default_resources"]["partition"]),
        threads=config.get("compare_bam", {}).get("threads", config["default_resources"]["threads"]),
        time=config.get("compare_bam", {}).get("time", config["default_resources"]["time"]),
    container:
        config.get("compare_bam", {}).get("container", config["default_container"])
    conda:
        "../envs/hydra_genetics.yaml"
    message:
        "{rule}: compare {input.candidate} with the reference version"
    script:
        "../scripts/compare_bam.py"


rule compare_table:
    input:
        candidate=get_verification_candidate,
    output:
        json=temp("verification/compare_table/{sample}_{type}.{verification_file}.json"),
    params:
        reference=get_verification_reference,
        settings=get_verification_settings,
        max_differences=config.get("compare_table", {}).get("max_differences", 100),
    log:
        "verification/compare_table/{sample}_{type}.{verification_file}.json.log",
    benchmark:
        repeat(
            "verification/compare_table/{sample}_{type}.{verification_file}.json.benchmark.tsv",
            config.get("compare_table", {}).get("benchmark_repeats", 1),
        )
    threads: config.get("compare_table", {}).get("threads", config["default_resources"]["threads"])
    resources:
        mem_mb=config.get("compare_table", {}).get("mem_mb", config["default_resources"]["mem_mb"]),
        mem_per_cpu=config.get("compare_table", {}).get("mem_per_cpu", config["default_resources"]["mem_per_cpu"]),
        partition=config.get("compare_table", {}).get("partition", config["default_resources"]["partition"]),
        threads=config.get("compare_table", {}).get("threads", config["default_resources"]["threads"]),
        time=config.get("compare_table", {}).get("time", config["default_resources"]["time"]),
    container:
        config.get("compare_table", {}).get("container", config["default_container"])
    conda:
        "../envs/hydra_genetics.yaml"
    message:
        "{rule}: compare {input.candidate} with the reference version"
    script:
        "../scripts/compare_table.py"


rule compare_text:
    input:
        candidate=get_verification_candidate,
    output:
        json=temp("verification/compare_text/{sample}_{type}.{verification_file}.json"),
    params:
        reference=get_verification_reference,
        settings=get_verification_settings,
        max_differences=config.get("compare_text", {}).get("max_differences", 100),
    log:
        "verification/compare_text/{sample}_{type}.{verification_file}.json.log",
    benchmark:
        repeat(
            "verification/compare_text/{sample}_{type}.{verification_file}.json.benchmark.tsv",
            config.get("compare_text", {}).get("benchmark_repeats", 1),
        )
    threads: config.get("compare_text", {}).get("threads", config["default_resources"]["threads"])
    resources:
        mem_mb=config.get("compare_text", {}).get("mem_mb", config["default_resources"]["mem_mb"]),
        mem_per_cpu=config.get("compare_text", {}).get("mem_per_cpu", config["default_resources"]["mem_per_cpu"]),
        partition=config.get("compare_text", {}).get("partition", config["default_resources"]["partition"]),
        threads=config.get("compare_text", {}).get("threads", config["default_resources"]["threads"]),
        time=config.get("compare_text", {}).get("time", config["default_resources"]["time"]),
    container:
        config.get("compare_text", {}).get("container", config["default_container"])
    conda:
        "../envs/hydra_genetics.yaml"
    message:
        "{rule}: compare {input.candidate} with the reference version"
    script:
        "../scripts/compare_text.py"


rule compare_run_file:
    input:
        candidate=get_verification_candidate,
    output:
        json=temp("verification/compare_run_file/{verification_file}.json"),
    params:
        reference=get_verification_reference,
        settings=get_verification_settings,
        max_differences=config.get("compare_run_file", {}).get("max_differences", 100),
    log:
        "verification/compare_run_file/{verification_file}.json.log",
    benchmark:
        repeat(
            "verification/compare_run_file/{verification_file}.json.benchmark.tsv",
            config.get("compare_run_file", {}).get("benchmark_repeats", 1),
        )
    threads: config.get("compare_run_file", {}).get("threads", config["default_resources"]["threads"])
    resources:
        mem_mb=config.get("compare_run_file", {}).get("mem_mb", config["default_resources"]["mem_mb"]),
        mem_per_cpu=config.get("compare_run_file", {}).get("mem_per_cpu", config["default_resources"]["mem_per_cpu"]),
        partition=config.get("compare_run_file", {}).get("partition", config["default_resources"]["partition"]),
        threads=config.get("compare_run_file", {}).get("threads", config["default_resources"]["threads"]),
        time=config.get("compare_run_file", {}).get("time", config["default_resources"]["time"]),
    container:
        config.get("compare_run_file", {}).get("container", config["default_container"])
    conda:
        "../envs/hydra_genetics.yaml"
    message:
        "{rule}: compare {input.candidate} with the reference version"
    script:
        "../scripts/compare_run_file.py"
