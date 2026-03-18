# hs/torsten

## Introduction

## Overview

This pipeline processes RNA sequencing (RNA-seq) data from raw FASTQ
files to gene expression estimates. It performs quality control, read
trimming, alignment, quantification, and generates a summary report.

------------------------------------------------------------------------

## Pipeline Workflow

FASTQC → TRIMGALORE → STAR_ALIGN → SALMON_QUANT → DUPRADAR → QUALIMAP_RNASEQ → MULTIQC

------------------------------------------------------------------------

## Modules Used

-   FASTQC\
-   TRIMGALORE\
-   STAR_ALIGN\
-   SALMON_QUANT\
-   MULTIQC\
-   DUPRADAR\
-   QUALIMAP_RNASEQ

------------------------------------------------------------------------

## Input

Samplesheet: assets/samplesheet_seminar.csv

------------------------------------------------------------------------

## Reference Files

Configured in `conf/test.config`:

-   Reference genome (FASTA)\
-   Gene annotation (GTF)\
-   Transcriptome (FASTA)\
-   STAR index\
-   Salmon index

------------------------------------------------------------------------

## Running the Pipeline (HPC Server)

### Load environment

source /etc/profile.d/nextflow.sh\
module load nextflow\
module load singularity

### Use shared container cache

export NXF_SINGULARITY_CACHEDIR=/bio/containers/singularity_cache

### Run pipeline

nextflow run main.nf -profile test,singularity 

------------------------------------------------------------------------

## Resume Execution

nextflow run main.nf -profile test,singularity  -resume

------------------------------------------------------------------------

## Output

Results directory: results/

Key file: results/multiqc/multiqc_report.html

------------------------------------------------------------------------

## Disk Quota on University's Server (ibilinux) Fix (IMPORTANT)

The server has a 5 GB quota. To avoid failures:

Write bash then use this command:

source /etc/profile.d/nextflow.sh

------------------------------------------------------------------------

## Repository Structure

assets/ input samplesheet\
conf/ configuration files\
modules/ nf-core modules\
workflows/ pipeline workflow

------------------------------------------------------------------------

## Notes

-   Uses Singularity containers\
-   Designed for HPC execution\
-   Test profile included

------------------------------------------------------------------------

## Author

Group Project -- Bioinformatics Workflows (Spring 2026)