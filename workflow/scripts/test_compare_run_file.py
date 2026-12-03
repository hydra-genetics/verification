# vim: syntax=python tabstop=4 expandtab
# coding: utf-8

__author__ = "Khurram Maqbool"
__copyright__ = "Copyright 2026, Khurram Maqbool"
__email__ = "khurram.maqbool@scilifelab.uu.se"
__license__ = "GPL-3"

import json
import os

import pytest

pytest.importorskip("hydra_genetics.utils.verification", reason="needs hydra-genetics with hydra_genetics.utils.verification")


def test_compare_run_file(tmp_path):
    from compare_run_file import compare_run_file
    reference, candidate, output = tmp_path / "r.tsv", tmp_path / "c.tsv", tmp_path / "out.json"
    reference.write_text("Sample\tMatch\nS1_T\tyes\n")
    candidate.write_text("Sample\tMatch\nS1_T\tyes\n")
    result = compare_run_file(str(reference), str(candidate), str(output), {"name": "mixup", "key": ["Sample"]})
    assert result["status"] == "identical"
    assert result["sample"] is None
