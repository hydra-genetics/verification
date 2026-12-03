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


def test_compare_table(tmp_path):
    from compare_table import compare_table
    reference, candidate, output = tmp_path / "r.tsv", tmp_path / "c.tsv", tmp_path / "out.json"
    reference.write_text("gene\tcn\nERBB2\t8.1\n")
    candidate.write_text("gene\tcn\nERBB2\t9.1\n")
    result = compare_table(str(reference), str(candidate), str(output), {"name": "t", "key": ["gene"]}, 10, "S1", "T")
    assert result["status"] == "different"
    assert result["differences"][0]["column"] == "cn"
