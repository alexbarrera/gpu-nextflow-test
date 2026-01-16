#!/usr/bin/env nextflow

/*
 * Alternative minimal GPU workflow using containers
 * This version is more suitable for real ML/data processing tasks
 */

nextflow.enable.dsl = 2

params.output_dir = "results"

/*
 * GPU-accelerated process using CUDA container
 * You can replace the container with your own image
 */
process gpu_process {
    label 'gpu'
    container 'nvidia/cuda:11.8.0-devel-ubuntu22.04'
    
    input:
    tuple val(sample_id), val(data)
    
    output:
    tuple val(sample_id), path("${sample_id}_output.txt")
    
    script:
    """
    # Create output file
    echo "Processing sample: ${sample_id}" > ${sample_id}_output.txt
    echo "Input data: ${data}" >> ${sample_id}_output.txt
    echo "Processing timestamp: \$(date)" >> ${sample_id}_output.txt
    
    # Check GPU availability
    if command -v nvidia-smi &> /dev/null; then
        echo "" >> ${sample_id}_output.txt
        echo "GPU Information:" >> ${sample_id}_output.txt
        nvidia-smi >> ${sample_id}_output.txt 2>&1
    else
        echo "GPU tools not available in this environment" >> ${sample_id}_output.txt
    fi
    """
}

/*
 * Collect and report results
 */
process collect_results {
    publishDir "${params.output_dir}", mode: 'copy'
    
    input:
    path(results)
    
    output:
    path("all_results.txt")
    
    script:
    """
    echo "GPU Workflow Results" > all_results.txt
    echo "===================" >> all_results.txt
    echo "Completed at: \$(date)" >> all_results.txt
    echo "" >> all_results.txt
    cat ${results} >> all_results.txt
    """
}

workflow {
    channel.of(
        ['sample1', 'data1'],
        ['sample2', 'data2'],
        ['sample3', 'data3']
    ) | gpu_process | collect { it[1] } | collect_results
}
