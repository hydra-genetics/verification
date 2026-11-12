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


def check_known_variants(known_variants, files, output):
    """Check the known variants of one sample in its candidate result files and write the results as JSON."""
    if verification is None:
        raise ImportError(MISSING_LIBRARY)
    results = verification.check_known_variants(known_variants, files)
    for result in results:
        logging.info("%s %s %s: %s %s", result["sample"], result["type"], result["variant_type"], result["status"],
                     result["details"])
    verification.write_json(results, output)
    return results


if __name__ == "__main__":
    setup_logging(snakemake.log[0])
    check_known_variants(snakemake.params.known_variants, snakemake.params.files, snakemake.output.json)
