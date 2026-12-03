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


def test_verification_html_report(tmp_path):
    from verification_html_report import verification_html_report
    summary = tmp_path / "s.json"
    summary.write_text(json.dumps({"metadata": {}, "verdict": "passed", "totals": {}, "files": [], "known_variants": []}))
    template, css, output = tmp_path / "t.html", tmp_path / "s.css", tmp_path / "r.html"
    template.write_text("{{ verdict }}{% for s in metadata.signatures %}<p>{{ s }}</p>{% endfor %}")
    css.write_text("")
    verification_html_report(str(summary), str(template), str(css), str(output), ["Reviewed by"])
    assert output.read_text() == "passed<p>Reviewed by</p>"
