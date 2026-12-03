# vim: syntax=python tabstop=4 expandtab
# coding: utf-8

__author__ = "Khurram Maqbool"
__copyright__ = "Copyright 2026, Khurram Maqbool"
__email__ = "khurram.maqbool@scilifelab.uu.se"
__license__ = "GPL-3"

import logging

try:
    from hydra_genetics.utils import verification
except ImportError:  # pragma: no cover
    verification = None

MISSING_LIBRARY = "this rule needs a hydra-genetics version that includes hydra_genetics.utils.verification"


def setup_logging(log_file):
    logging.basicConfig(filename=log_file, filemode="w", level=logging.INFO,
                        format="{asctime} - {levelname} - {message}", style="{")


def compare_bam(reference, candidate, output, settings, max_differences=100, sample=None, unit_type=None, threads=1):
    """Compare one candidate file with its reference version and write the result as JSON."""
    if verification is None:
        raise ImportError(MISSING_LIBRARY)
    logging.info("comparing reference %s with candidate %s", reference, candidate)
    result = verification.compare_bam(reference, candidate, settings, max_differences, threads=threads)
    result.update({"name": settings.get("name"), "path": settings.get("path"), "sample": sample, "type": unit_type})
    logging.info("%s: %s", settings.get("name"), result["status"])
    for message in result["messages"]:
        logging.info(message)
    verification.write_json(result, output)
    return result


if __name__ == "__main__":
    setup_logging(snakemake.log[0])
    compare_bam(
        snakemake.params.reference,
        snakemake.input.candidate,
        snakemake.output.json,
        snakemake.params.settings,
        snakemake.params.max_differences,
        snakemake.wildcards.sample,
        snakemake.wildcards.type,
        threads=snakemake.threads,
    )
