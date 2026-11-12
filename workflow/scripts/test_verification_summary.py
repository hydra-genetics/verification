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


def test_verification_summary(tmp_path):
    from verification_summary import verification_summary
    result = tmp_path / "r.json"
    result.write_text(json.dumps({"kind": "comparison", "name": "a", "status": "identical", "messages": []}))
    output_json, output_tsv = tmp_path / "s.json", tmp_path / "s.tsv"
    summary = verification_summary([str(result)], {"pipeline": "p"}, str(output_json), str(output_tsv))
    assert summary["verdict"] == "passed"
    assert len(output_tsv.read_text().splitlines()) == 2
