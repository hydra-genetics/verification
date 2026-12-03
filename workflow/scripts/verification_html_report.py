# vim: syntax=python tabstop=4 expandtab
# coding: utf-8

__author__ = "Khurram Maqbool"
__copyright__ = "Copyright 2026, Khurram Maqbool"
__email__ = "khurram.maqbool@scilifelab.uu.se"
__license__ = "GPL-3"

import json
import logging

try:
    from hydra_genetics.utils import verification
except ImportError:  # pragma: no cover
    verification = None

MISSING_LIBRARY = "this rule needs a hydra-genetics version that includes hydra_genetics.utils.verification"


def setup_logging(log_file):
    logging.basicConfig(filename=log_file, filemode="w", level=logging.INFO,
                        format="{asctime} - {levelname} - {message}", style="{")


def verification_html_report(summary_file, template, css, output, signatures):
    """Render the review report, with one sign-off row per entry in signatures."""
    if verification is None:
        raise ImportError(MISSING_LIBRARY)
    with open(summary_file) as fh:
        summary = json.load(fh)
    summary["metadata"]["signatures"] = list(signatures)
    verification.render_report(summary, template, [css], output)
    logging.info("wrote %s", output)


if __name__ == "__main__":
    setup_logging(snakemake.log[0])
    verification_html_report(snakemake.input.json, snakemake.input.template, snakemake.input.css, snakemake.output.html,
                             snakemake.params.signatures)
