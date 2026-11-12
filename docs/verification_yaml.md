# verification.yaml and known variants

## Config

```yaml
verification:
  spec: "config/verification.yaml"            # files to compare (below)
  reference_directory: "/path/to/previous/results"   # never modified
  candidate_directory: ""                      # empty: the working directory
  known_variants: "config/known_variants.yaml" # optional
  pipeline: "GMS-Solid"                        # labels shown in the report
  reference_version: "v1.8.1"
  candidate_version: "v1.9.0"

verification_html_report:
  signatures: ["Reviewed by", "Approved by"]   # one sign-off row each
```

Reference files are passed to the rules as parameters, not as inputs, so that no rule (also no rule of a pipeline
that imports the module) can produce, overwrite or remove them. A missing reference file gives the status
`missing`. Candidate files are rule inputs: when the module is imported into a pipeline, the pipeline produces them.

## The spec file

```yaml
results: config/output_verification.yaml     # output list used to run the pipeline (shown in the report)
resources: config/resources_verification.yaml # resources used to run the pipeline (shown in the report)

files:
  - name: hard filtered vcf
    path: results/dna/{sample}_{type}/additional_files/vcf/{sample}_{type}.annotated.exon_only.filter.hard_filter.vcf
    header: false
    filter: "FORMAT:AF:0 < 0.011"   # reuse hydra's filter expressions
    columns:
      - chrom: "="                  # exact match
      - pos: "="
      - FORMAT:
          - AF: 0.01                # +/- 0.01 in AF is tolerated
      - INFO:
          - CALLERS: unordered
```

`config/verification.yaml` in this repository is a full example for the GMS-Solid pipeline.

!!! note
    A bare `=` (`chrom: =`) is read correctly by this module, but other YAML tools reject it; quote it (`"="`).
    Fields with one value per ALT allele (e.g. `FORMAT:AF`) need an index in filter expressions: `FORMAT:AF:0`.

### Every entry

| Key | Description |
|---|---|
| `name` | unique name; lower case with `_` for other characters it is used in file names |
| `path` | path relative to the result directories, with `{sample}` and `{type}`; without `{sample}` the file is compared once per run |
| `type` | `vcf`, `bam`, `cram`, `table`, `json`, `html` or `text`; default from the extension (`.vcf`, `.vcf.gz`, `.bam`, `.cram`, `.tsv`, `.csv`, `.json`, `.html`), required for other files such as `.txt` |
| `types` | unit types the file exists for, e.g. `[T]` or `[R]` |
| `sample_filter` | only samples with one of the given values in a `samples.tsv` column, e.g. `{analyskod: ["", GMS560]}` |

### Tolerances

| Value | Meaning |
|---|---|
| `=` or empty | exact |
| a number, e.g. `0.01` | absolute numeric tolerance |
| `"10%"` | relative numeric tolerance |
| `unordered` | lists separated by `,`, `&`, `|` or `;` may be in any order |
| `ignore` | not compared |

### VCF

| Key | Description |
|---|---|
| `columns` | `chrom`, `pos`, `id`, `ref`, `alt`, `qual`, `filter` and lists under `FORMAT:`, `INFO:` and `VEP:` (first transcript); default every field, exact |
| `filter` | hydra filter expression, matching variants are removed from both files |
| `sample` / `sample_name_regex` | the sample (index or name / regex) used for FORMAT fields; default the only sample |
| `header`, `header_ignore` | compare `##` header lines; dates, command lines, paths and versions are never compared |

Variants are matched on chrom, pos, ref and alt.

### BAM

| Key | Description |
|---|---|
| `sort` | accept records in another order (e.g. STAR output) |
| `tags` | compare optional tags (default true) |
| `header` | compare header lines; `@PG` and `@CO` are never compared |
| `reference_fasta` | needed for CRAM |

### Tables (delimited, JSON and HTML)

| Key | Description |
|---|---|
| `sep` | separator, default tab (files named `.csv` may be tab separated), or `whitespace` |
| `header` | the first line holds the column names (default true); otherwise columns are `0`, `1`, ... |
| `comment`, `skip_until`, `stop_at`, `ignore_lines`, `replace`, `rows` | skip comment lines, a preamble, a trailer, lines matching regexes, replace text, or limit the number of rows |
| `key` | columns identifying a row; without key rows are compared in order |
| `columns` | the columns to compare, with tolerances; default all columns, exact |
| `ignore_columns` | columns not compared |
| `records` | JSON: path to the records, e.g. `[*].callers[*].segments`; fields of the objects on the way are added as `<list name>.<field>` (`root.<field>` for a top level list); without `records` every value is compared as `path`/`value` rows |
| `table` | HTML: index or id of a `<table>` |
| `embedded_json` | HTML: `{pattern: "<regex with one group>"}` for JSON in the page, e.g. the CNV report data (base64 encoded gzip data is decoded automatically) |

Ragged files such as `TMB.txt` work with `header: false`, `rows: 2`, `key: [0]`, `columns: [{1: 0.5}]`.

### Text

`skip_until`, `stop_at`, `ignore_lines`, `replace` (`[regex, replacement]` pairs) and `sort`.

## Known variants

```yaml
known_variants:
  - sample: UP_VAL-12
    type: T
    variant_type: SNV
    description: KRAS G12D
    file: hard filtered vcf          # name of a files entry
    variant: {chrom: <chrom>, pos: <pos>, ref: <ref>, alt: <alt>}
    expression: "FORMAT:AF:0 > <min_af>"   # optional, must be true
  - sample: UP_VAL-15
    type: T
    variant_type: CNV
    file: cnv report validated
    match: {"gene(s)": {regex: "\\b<gene>\\b"}}
    expect: {copy_number: {min: <min_cn>}}
  - sample: GB_VAL-21
    type: T
    variant_type: MSI
    file: msi filtered
    expect: {"%": {min: <msi_high_cutoff>}}
  - sample: UP_VAL-16
    type: T
    variant_type: TMB
    file: tmb
    match: {0: "TMB:"}
    expect: {1: {min: <low>, max: <high>}}
  - sample: UP_VAL-28
    type: R
    variant_type: Fusion
    description: MET exon 14 skipping
    file: rna exon skipping
    match: {Gene: MET}
    expect: {fraction_skipped_reads: {min: <min_fraction>}}
```

VCF targets locate `variant` (chrom and pos, optionally ref and alt); table targets need a row matching `match`
(value or `{regex: ...}`) whose columns meet `expect` (`min`, `max`, `equals`, `regex`). Values in `<...>` are
placeholders: coordinates and thresholds have to be set by the lab.
