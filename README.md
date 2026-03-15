# hs/torsten

## Introduction

**hs/torsten** is a bioinformatics RNA-seq pipeline that processes raw FASTQ reads through quality control, adapter trimming, alignment, quantification, and quality assessment. It accepts paired-end or single-end Illumina RNA-seq data and produces alignment files, transcript-level quantification results, duplication rate statistics, and a consolidated MultiQC report.

### Workflow Steps

The pipeline runs the following tools in order:

```
FASTQ reads
    │
    ▼
1. FastQC          — Raw read quality control
    │
    ▼
2. TrimGalore      — Adapter trimming and quality filtering
    │
    ├──────────────────────────────┐
    ▼                              ▼
3. STAR (align)    — Genome     4. Salmon (quant) — Transcript-level
   alignment to                    quantification (quasi-mapping
   reference genome                against transcriptome index)
    │
    ├──────────────────────────────┐
    ▼                              ▼
5. Qualimap        — BAM-level  6. DupRadar       — Duplication rate
   RNA-seq QC                      assessment
    │
    └──────────────────────────────┘
                    │
                    ▼
              7. MultiQC       — Aggregated QC report from all steps
```

---

## Dependencies

### Required Software

| Tool | Version | Purpose |
|------|---------|---------|
| [Nextflow](https://www.nextflow.io/) | ≥ 24.04 | Workflow engine |
| [Java](https://adoptium.net/) | ≥ 11 | Required by Nextflow |
| A container engine — one of: | | |
| &nbsp;&nbsp;[Docker](https://docs.docker.com/get-docker/) | any recent | Recommended for local runs |
| &nbsp;&nbsp;[Singularity](https://sylabs.io/singularity/) | ≥ 3.0 | Recommended for HPC clusters |
| &nbsp;&nbsp;[Conda / Mamba](https://conda.io/) | any recent | Alternative to containers |
| &nbsp;&nbsp;[Apptainer](https://apptainer.org/) | any recent | Alternative to Singularity |

### Installing Nextflow

```bash
# Download and install Nextflow
curl -s https://get.nextflow.io | bash

# Move to a directory on your PATH
sudo mv nextflow /usr/local/bin/

# Confirm installation
nextflow -version
```

> [!NOTE]
> Java 11 or higher must be installed and available on your `PATH` before installing Nextflow. Check with `java -version`.

### Tool Containers (Handled Automatically)

All bioinformatics tools are pulled automatically as containers when you run with `-profile docker` or `-profile singularity`. No separate installation of the tools below is required:

- **FastQC** 0.12.1 — `biocontainers/fastqc:0.12.1--hdfd78af_0`
- **TrimGalore** — `quay.io/biocontainers/trim-galore`
- **STAR** — `quay.io/biocontainers/star`
- **Salmon** — `quay.io/biocontainers/salmon`
- **Qualimap** — `quay.io/biocontainers/qualimap`
- **DupRadar** — `quay.io/biocontainers/bioconductor-dupradar`
- **MultiQC** — `quay.io/biocontainers/multiqc`

---

## Reference Genome Files

You must provide the following reference files for the organism you are analysing:

| Parameter | Description |
|-----------|-------------|
| `--fasta` | Path to genome FASTA file (`.fa` / `.fa.gz`) |
| `--gtf` | Path to genome annotation GTF file |
| `--transcriptome` | Path to transcriptome FASTA file (for Salmon) |
| `--star_index` | Path to pre-built STAR index directory |
| `--salmon_index` | Path to pre-built Salmon index directory |

### Building a STAR Index (if you don't have one)

```bash
STAR \
  --runMode genomeGenerate \
  --genomeDir /path/to/star_index \
  --genomeFastaFiles /path/to/genome.fa \
  --sjdbGTFfile /path/to/annotation.gtf \
  --runThreadN 8
```

### Building a Salmon Index (if you don't have one)

```bash
salmon index \
  -t /path/to/transcriptome.fa \
  -i /path/to/salmon_index
```

---

## Usage

### 1. Prepare a Samplesheet

Create a CSV file (e.g., `samplesheet.csv`) describing your samples. Each row is one sample.

**Paired-end example:**

```csv
sample,fastq_1,fastq_2,strandedness
SAMPLE_A,/path/to/SAMPLE_A_R1.fastq.gz,/path/to/SAMPLE_A_R2.fastq.gz,reverse
```

**Single-end example:**

```csv
sample,fastq_1,fastq_2,strandedness
SAMPLE_B,/path/to/SAMPLE_B_R1.fastq.gz,,reverse
```

| Column | Required | Description |
|--------|----------|-------------|
| `sample` | Yes | Unique sample name |
| `fastq_1` | Yes | Path or URL to R1 FASTQ (can be `.gz`) |
| `fastq_2` | No | Path or URL to R2 FASTQ — leave empty for single-end |
| `strandedness` | Yes | Library strandedness: `forward`, `reverse`, or `unstranded` |

### 2. Run the Pipeline

```bash
nextflow run hs/torsten \
   -profile docker \
   --input samplesheet.csv \
   --outdir results \
   --fasta /path/to/genome.fa \
   --gtf /path/to/annotation.gtf \
   --transcriptome /path/to/transcriptome.fa \
   --star_index /path/to/star_index \
   --salmon_index /path/to/salmon_index
```

Replace `-profile docker` with `-profile singularity` or `-profile conda` depending on your system.

### 3. Run the Test Profile (Quick Check)

To verify your Nextflow and container setup is working before using real data:

```bash
nextflow run hs/torsten -profile test,docker --outdir test_results
```

The test profile uses a small *Saccharomyces cerevisiae* (R64) dataset and runs all steps automatically — no extra parameters needed.

---

## Output

Results are written to the directory specified by `--outdir`. The structure is:

```
results/
├── fastqc/          # Raw read QC reports (.html, .zip)
├── trimgalore/      # Trimmed reads and trimming logs
├── star/            # Aligned BAM files and STAR alignment logs
├── salmon/          # Salmon quantification output per sample
├── qualimap/        # Qualimap RNA-seq QC reports
├── dupradar/        # DupRadar duplication rate plots and tables
├── multiqc/         # Aggregated MultiQC report (multiqc_report.html)
└── pipeline_info/   # Nextflow execution timeline, report, and trace
```

---

## Configuration Profiles

| Profile | Description |
|---------|-------------|
| `docker` | Run tools in Docker containers (recommended for laptops/workstations) |
| `singularity` | Run tools in Singularity containers (recommended for HPC) |
| `conda` | Use Conda environments instead of containers |
| `mamba` | Use Mamba (faster Conda) environments |
| `apptainer` | Use Apptainer containers |
| `test` | Minimal test run with *S. cerevisiae* test data |
| `test_full` | Full-size test run |

Profiles can be combined with a comma, e.g., `-profile test,singularity`.

---

## Credits

hs/torsten was originally written by Mattias and Raza.

This pipeline uses code and infrastructure developed and maintained by the [nf-core](https://nf-co.re) community, reused here under the [MIT license](https://github.com/nf-core/tools/blob/main/LICENSE).

> **The nf-core framework for community-curated bioinformatics pipelines.**
>
> Philip Ewels, Alexander Peltzer, Sven Fillinger, Harshil Patel, Johannes Alneberg, Andreas Wilm, Maxime Ulysse Garcia, Paolo Di Tommaso & Sven Nahnsen.
>
> _Nat Biotechnol._ 2020 Feb 13. doi: [10.1038/s41587-020-0439-x](https://dx.doi.org/10.1038/s41587-020-0439-x).
