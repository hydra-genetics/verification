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


def test_check_known_variants(tmp_path):
    from check_known_variants import check_known_variants
    table, output = tmp_path / "msi.tsv", tmp_path / "out.json"
    table.write_text("Total\t%\n100\t25.0\n")
    expectations = [{"sample": "S1", "type": "T", "variant_type": "MSI", "file": "msi", "expect": {"%": {"min": 20}}}]
    files = {"msi": {"path": str(table), "comparator": "table", "settings": {}}}
    results = check_known_variants(expectations, files, str(output))
    assert results[0]["status"] == "found"
    assert json.loads(output.read_text())[0]["status"] == "found"
