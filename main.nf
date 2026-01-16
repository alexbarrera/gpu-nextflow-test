#!/usr/bin/env nextflow

// Minimal GPU test workflow

nextflow.enable.dsl = 2

// Parameters
params.input_data = "test_input.txt"
params.output_dir = "results"

// Process 1: CPU task (basic preprocessing)
process prepare_data {
    input:
    val sample_id
    
    output:
    tuple val(sample_id), path("${sample_id}_prepared.txt")
    
    script:
    """
    echo "Preparing data for sample: ${sample_id}" > ${sample_id}_prepared.txt
    echo "Timestamp: \$(date)" >> ${sample_id}_prepared.txt
    """
}

// Process 2: GPU task (main GPU-accelerated work)
process gpu_task {
    label 'gpu'
    
    input:
    tuple val(sample_id), path(prepared_data)
    
    output:
    tuple val(sample_id), path("${sample_id}_gpu_result.txt")
    
    script:
    """
    echo "Running GPU-accelerated task on sample: ${sample_id}" > ${sample_id}_gpu_result.txt
    echo "Data input: \$(cat ${prepared_data})" >> ${sample_id}_gpu_result.txt
    
    # Check if NVIDIA tools are available
    which nvidia-smi >> ${sample_id}_gpu_result.txt 2>&1 || echo "nvidia-smi not found (expected in cloud environment)" >> ${sample_id}_gpu_result.txt
    
    # If NVIDIA tools are available, show GPU info
    if command -v nvidia-smi &> /dev/null; then
        echo "GPU Information:" >> ${sample_id}_gpu_result.txt
        nvidia-smi >> ${sample_id}_gpu_result.txt
    fi
    
    echo "GPU task completed at: \$(date)" >> ${sample_id}_gpu_result.txt
    """
}

// Process 3: Results aggregation (CPU task)
process aggregate_results {
    publishDir "${params.output_dir}", mode: 'copy'
    
    input:
    val(results)
    
    output:
    path("summary.txt")
    
    script:
    """
    echo "GPU Test Workflow Summary" > summary.txt
    echo "=========================" >> summary.txt
    echo "Processed samples: " >> summary.txt
    echo "${results}" >> summary.txt
    echo "Workflow completed at: \$(date)" >> summary.txt
    """
}

// Workflow definition
workflow {
    // Run prepare_data for all input samples
    prepared = prepare_data(Channel.from(1..3))
    
    // Run GPU task on prepared data
    gpu_results = gpu_task(prepared)
    
    // Collect results and aggregate
    gpu_results.collect().map { it[0] }.collect() | aggregate_results
    
    // Print summary
    println("================================")
    println("GPU Test Workflow Started")
    println("================================")
    println("Samples to process: 3")
    println("GPU Type: a2-highgpu-1g (configurable)")
    println("================================")
}
