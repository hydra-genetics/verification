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


def verification_summary(results, metadata, output_json, output_tsv):
    """Combine all result JSON files into one summary (JSON and TSV)."""
    if verification is None:
        raise ImportError(MISSING_LIBRARY)
    summary = verification.summarise_results(list(results), metadata)
    logging.info("verdict: %s, totals: %s", summary["verdict"], summary["totals"])
    verification.write_json(summary, output_json)
    verification.write_summary_tsv(summary, output_tsv)
    return summary


if __name__ == "__main__":
    setup_logging(snakemake.log[0])
    verification_summary(snakemake.input.results, dict(snakemake.params.metadata), snakemake.output.json,
                         snakemake.output.tsv)
