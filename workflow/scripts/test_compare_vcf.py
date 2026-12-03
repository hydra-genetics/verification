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

VCF = """##fileformat=VCFv4.2
##contig=<ID=chr1,length=1000>
##FORMAT=<ID=AF,Number=A,Type=Float,Description="AF">
#CHROM\tPOS\tID\tREF\tALT\tQUAL\tFILTER\tINFO\tFORMAT\tS1_T
chr1\t10\t.\tA\tT\t50\tPASS\t.\tAF\t{af}
"""


def test_compare_vcf(tmp_path):
    from compare_vcf import compare_vcf
    reference, candidate, output = tmp_path / "r.vcf", tmp_path / "c.vcf", tmp_path / "out.json"
    reference.write_text(VCF.format(af=0.10))
    candidate.write_text(VCF.format(af=0.105))
    settings = {"name": "vcf", "path": "{sample}_{type}.vcf", "columns": [{"pos": "="}, {"FORMAT": [{"AF": 0.01}]}]}
    result = compare_vcf(str(reference), str(candidate), str(output), settings, 10, "S1", "T")
    assert result["status"] == "within_tolerance"
    assert json.loads(output.read_text())["sample"] == "S1"
