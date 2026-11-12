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


def test_compare_text(tmp_path):
    from compare_text import compare_text
    reference, candidate, output = tmp_path / "r.txt", tmp_path / "c.txt", tmp_path / "out.json"
    reference.write_text("# date 1\nx\n")
    candidate.write_text("# date 2\nx\n")
    result = compare_text(str(reference), str(candidate), str(output), {"name": "t", "ignore_lines": ["^#"]})
    assert result["status"] == "identical"
