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


def test_compare_bam_missing_reference(tmp_path):
    from compare_bam import compare_bam
    candidate, output = tmp_path / "c.bam", tmp_path / "out.json"
    candidate.write_text("")
    result = compare_bam(str(tmp_path / "none.bam"), str(candidate), str(output), {"name": "bam"}, 10, "S1", "T", threads=1)
    assert result["status"] == "missing"
    assert os.path.exists(output)
