# Softwares used in the verification module

All rules use [hydra_genetics.utils.verification](https://hydra-genetics.readthedocs.io/en/latest/verification/) from the hydra-genetics python package.

## [check_known_variants](https://hydra-genetics.readthedocs.io/en/latest/verification/)
Checks known (true positive) variants of one sample in its candidate result files: a variant in a VCF (optionally with a hydra filter expression that must be true) or a row in a table whose values meet the expectations (min, max, equals, regex).

### :snake: Rule

#SNAKEMAKE_RULE_SOURCE__check_known_variants__check_known_variants#

#### :left_right_arrow: input / output files

#SNAKEMAKE_RULE_TABLE__check_known_variants__check_known_variants#

### :wrench: Configuration

#### Software settings (`config.yaml`)

#CONFIGSCHEMA__check_known_variants#

#### Resources settings (`resources.yaml`)

#RESOURCESSCHEMA__check_known_variants#

## [compare_bam](https://hydra-genetics.readthedocs.io/en/latest/verification/)
Compares one BAM (or CRAM) file between the reference and the candidate results, record by record. Header lines can be compared (`@PG` and `@CO` never are) and `sort: true` accepts records in another order.

### :snake: Rule

#SNAKEMAKE_RULE_SOURCE__compare__compare_bam#

#### :left_right_arrow: input / output files

#SNAKEMAKE_RULE_TABLE__compare__compare_bam#

### :wrench: Configuration

#### Software settings (`config.yaml`)

#CONFIGSCHEMA__compare_bam#

#### Resources settings (`resources.yaml`)

#RESOURCESSCHEMA__compare_bam#

## [compare_run_file](https://hydra-genetics.readthedocs.io/en/latest/verification/)
Compares files that exist once per run (no `{sample}` in the path), e.g. the sample mix-up reports, with the comparator chosen from the file type.

### :snake: Rule

#SNAKEMAKE_RULE_SOURCE__compare__compare_run_file#

#### :left_right_arrow: input / output files

#SNAKEMAKE_RULE_TABLE__compare__compare_run_file#

### :wrench: Configuration

#### Software settings (`config.yaml`)

#CONFIGSCHEMA__compare_run_file#

#### Resources settings (`resources.yaml`)

#RESOURCESSCHEMA__compare_run_file#

## [compare_table](https://hydra-genetics.readthedocs.io/en/latest/verification/)
Compares tables from delimited text, JSON or HTML files (tables or JSON embedded in the page, such as the CNV report data), matching rows on key columns and using numeric tolerances per column.

### :snake: Rule

#SNAKEMAKE_RULE_SOURCE__compare__compare_table#

#### :left_right_arrow: input / output files

#SNAKEMAKE_RULE_TABLE__compare__compare_table#

### :wrench: Configuration

#### Software settings (`config.yaml`)

#CONFIGSCHEMA__compare_table#

#### Resources settings (`resources.yaml`)

#RESOURCESSCHEMA__compare_table#

## [compare_text](https://hydra-genetics.readthedocs.io/en/latest/verification/)
Compares text files line by line, after skipping volatile parts such as command lines and dates.

### :snake: Rule

#SNAKEMAKE_RULE_SOURCE__compare__compare_text#

#### :left_right_arrow: input / output files

#SNAKEMAKE_RULE_TABLE__compare__compare_text#

### :wrench: Configuration

#### Software settings (`config.yaml`)

#CONFIGSCHEMA__compare_text#

#### Resources settings (`resources.yaml`)

#RESOURCESSCHEMA__compare_text#

## [compare_vcf](https://hydra-genetics.readthedocs.io/en/latest/verification/)
Compares one VCF file between the reference and the candidate results. Variants are matched on chrom, pos, ref and alt; a hydra filter expression can remove variants from both files and FORMAT, INFO and VEP fields are compared with tolerances.

### :snake: Rule

#SNAKEMAKE_RULE_SOURCE__compare__compare_vcf#

#### :left_right_arrow: input / output files

#SNAKEMAKE_RULE_TABLE__compare__compare_vcf#

### :wrench: Configuration

#### Software settings (`config.yaml`)

#CONFIGSCHEMA__compare_vcf#

#### Resources settings (`resources.yaml`)

#RESOURCESSCHEMA__compare_vcf#

## [verification_html_report](https://hydra-genetics.readthedocs.io/en/latest/verification/)
Writes a self-contained HTML report with the verdict, a file by sample status matrix, all differences, the known variant checks and a sign-off block, to be reviewed, signed and archived.

### :snake: Rule

#SNAKEMAKE_RULE_SOURCE__verification_report__verification_html_report#

#### :left_right_arrow: input / output files

#SNAKEMAKE_RULE_TABLE__verification_report__verification_html_report#

### :wrench: Configuration

#### Software settings (`config.yaml`)

#CONFIGSCHEMA__verification_html_report#

#### Resources settings (`resources.yaml`)

#RESOURCESSCHEMA__verification_html_report#

## [verification_summary](https://hydra-genetics.readthedocs.io/en/latest/verification/)
Combines all comparison and known variant results into one JSON and one TSV file with the verdict: passed when every file is identical or within tolerance and every known variant is found, otherwise review required.

### :snake: Rule

#SNAKEMAKE_RULE_SOURCE__verification_report__verification_summary#

#### :left_right_arrow: input / output files

#SNAKEMAKE_RULE_TABLE__verification_report__verification_summary#

### :wrench: Configuration

#### Software settings (`config.yaml`)

#CONFIGSCHEMA__verification_summary#

#### Resources settings (`resources.yaml`)

#RESOURCESSCHEMA__verification_summary#
