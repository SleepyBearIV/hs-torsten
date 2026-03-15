/*
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
    IMPORT MODULES / SUBWORKFLOWS / FUNCTIONS
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
*/
include { paramsSummaryMap       } from 'plugin/nf-schema'
include { softwareVersionsToYAML } from '../subworkflows/nf-core/utils_nfcore_pipeline'
include { FASTQC                 } from '../modules/nf-core/fastqc/main'
include { MULTIQC                } from '../modules/nf-core/multiqc/main'
include { TRIMGALORE             } from '../modules/nf-core/trimgalore/main'
include { STAR_ALIGN             } from '../modules/nf-core/star/align/main'
include { SALMON_QUANT           } from '../modules/nf-core/salmon/quant/main'
include { DUPRADAR               } from '../modules/nf-core/dupradar/main'
include { QUALIMAP_RNASEQ        } from '../modules/nf-core/qualimap/rnaseq/main'


/*
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
    RUN MAIN WORKFLOW
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
*/

workflow TORSTEN {


    take:
    ch_samplesheet

    main:

    ch_multiqc_files = channel.empty()

    // FastQC
    FASTQC(ch_samplesheet)
    ch_multiqc_files = ch_multiqc_files.mix(FASTQC.out.zip.collect{ it[1] })

    // TrimGalore
    TRIMGALORE(ch_samplesheet)
    ch_trimmed_reads = TRIMGALORE.out.reads

    ch_multiqc_files = ch_multiqc_files.mix(TRIMGALORE.out.zip.collect{ it[1] })
    ch_multiqc_files = ch_multiqc_files.mix(TRIMGALORE.out.log.collect{ it[1] })

    // STAR
    ch_star_index = channel.value(file(params.star_index, checkIfExists: true))
    ch_gtf = channel.value(file(params.gtf, checkIfExists: true))

    STAR_ALIGN(
        ch_trimmed_reads,
        ch_star_index.map { [ [:], it ] },
        ch_gtf.map { [ [:], it ] }, //explain why map and why not (SALMON_QUANT) look for path(gtf) or tuple val(meta), path(gtf)
        false
    )

    ch_multiqc_files = ch_multiqc_files.mix(STAR_ALIGN.out.log_final.collect{ it[1] })

    // Run SALMON quantification
    ch_salmon_index = channel.value(file(params.salmon_index, checkIfExists: true))
    ch_transcriptome = channel.value(file(params.transcriptome, checkIfExists: true))

    SALMON_QUANT(
        ch_trimmed_reads,
        ch_salmon_index,
        ch_gtf,
        ch_transcriptome,
        false,
        false
    )

    // SALMON output files
    ch_multiqc_files = ch_multiqc_files.mix(SALMON_QUANT.out.results.collect{ it[1] })


    // Run Qualimap RNA-seq
    QUALIMAP_RNASEQ(
        STAR_ALIGN.out.bam,
        ch_gtf.map { [ [:], it ] }
    )

    // Qualimap output files
    ch_multiqc_files = ch_multiqc_files.mix(QUALIMAP_RNASEQ.out.results.collect{ it[1] })

    // Run DupRadar
    DUPRADAR(
        STAR_ALIGN.out.bam,
        ch_gtf.map { [ [:], it ] }
    )

    // DupRadar output files
    ch_multiqc_files = ch_multiqc_files.mix(DUPRADAR.out.multiqc.collect{ it[1] })




    // Run MultiQC
    MULTIQC(
        ch_multiqc_files.collect(),
        [], [], [], [], []
    )

}

/*
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
    THE END
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
*/
