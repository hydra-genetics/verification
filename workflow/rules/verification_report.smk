__author__ = "Khurram Maqbool"
__copyright__ = "Copyright 2026, Khurram Maqbool"
__email__ = "khurram.maqbool@scilifelab.uu.se"
__license__ = "GPL-3"


rule verification_summary:
    input:
        results=get_verification_results,
    output:
        json="verification/verification_summary/verification_summary.json",
        tsv="verification/verification_summary/verification_summary.tsv",
    params:
        metadata=get_verification_metadata,
    log:
        "verification/verification_summary/verification_summary.log",
    benchmark:
        repeat(
            "verification/verification_summary/verification_summary.benchmark.tsv",
            config.get("verification_summary", {}).get("benchmark_repeats", 1),
        )
    threads: config.get("verification_summary", {}).get("threads", config["default_resources"]["threads"])
    resources:
        mem_mb=config.get("verification_summary", {}).get("mem_mb", config["default_resources"]["mem_mb"]),
        mem_per_cpu=config.get("verification_summary", {}).get("mem_per_cpu", config["default_resources"]["mem_per_cpu"]),
        partition=config.get("verification_summary", {}).get("partition", config["default_resources"]["partition"]),
        threads=config.get("verification_summary", {}).get("threads", config["default_resources"]["threads"]),
        time=config.get("verification_summary", {}).get("time", config["default_resources"]["time"]),
    container:
        config.get("verification_summary", {}).get("container", config["default_container"])
    conda:
        "../envs/hydra_genetics.yaml"
    message:
        "{rule}: summarise verification results in {output.json}"
    script:
        "../scripts/verification_summary.py"


rule verification_html_report:
    input:
        json="verification/verification_summary/verification_summary.json",
        template=ancient(workflow.source_path("../templates/verification_html_report/index.html")),
        css=ancient(workflow.source_path("../templates/verification_html_report/style.css")),
    output:
        html="verification/verification_html_report/verification_report.html",
    params:
        signatures=config.get("verification_html_report", {}).get("signatures", ["Reviewed by", "Approved by"]),
    log:
        "verification/verification_html_report/verification_report.html.log",
    benchmark:
        repeat(
            "verification/verification_html_report/verification_report.html.benchmark.tsv",
            config.get("verification_html_report", {}).get("benchmark_repeats", 1),
        )
    threads: config.get("verification_html_report", {}).get("threads", config["default_resources"]["threads"])
    resources:
        mem_mb=config.get("verification_html_report", {}).get("mem_mb", config["default_resources"]["mem_mb"]),
        mem_per_cpu=config.get("verification_html_report", {}).get("mem_per_cpu", config["default_resources"]["mem_per_cpu"]),
        partition=config.get("verification_html_report", {}).get("partition", config["default_resources"]["partition"]),
        threads=config.get("verification_html_report", {}).get("threads", config["default_resources"]["threads"]),
        time=config.get("verification_html_report", {}).get("time", config["default_resources"]["time"]),
    container:
        config.get("verification_html_report", {}).get("container", config["default_container"])
    conda:
        "../envs/hydra_genetics.yaml"
    message:
        "{rule}: write the verification report {output.html}"
    script:
        "../scripts/verification_html_report.py"
