#!/bin/bash

# Quick setup script for GPU Nextflow testing on Google Cloud

echo "========================================"
echo "GPU Nextflow Setup on Google Cloud"
echo "========================================"

# Check if gcloud is installed
if ! command -v gcloud &> /dev/null; then
    echo "❌ Google Cloud SDK not found. Please install it first:"
    echo "   https://cloud.google.com/sdk/docs/install"
    exit 1
fi

# Check if nextflow is installed
if ! command -v nextflow &> /dev/null; then
    echo "⚠️  Nextflow not found. Installing..."
    curl -s https://get.nextflow.io | bash
    chmod +x nextflow
    export PATH=$PATH:$(pwd)
fi

echo "✓ Prerequisites found"

# Get current GCP project
PROJECT_ID=$(gcloud config list --format 'value(core.project)')

if [ -z "$PROJECT_ID" ]; then
    echo "❌ No GCP project configured. Please run:"
    echo "   gcloud config set project YOUR_PROJECT_ID"
    exit 1
fi

echo "✓ Using GCP Project: $PROJECT_ID"

# Prompt for bucket creation
read -p "Do you want to create a GCS bucket for Nextflow? (y/n) " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    BUCKET_NAME="nextflow-${PROJECT_ID}-$(date +%s)"
    echo "Creating bucket: $BUCKET_NAME"
    gsutil mb -p $PROJECT_ID gs://$BUCKET_NAME/
    
    if [ $? -eq 0 ]; then
        echo "✓ Bucket created: gs://$BUCKET_NAME"
        echo ""
        echo "Add this to nextflow.config:"
        echo "  workDir = 'gs://$BUCKET_NAME/work'"
    fi
fi

# Update nextflow.config with project ID
echo ""
echo "Updating nextflow.config with your project ID..."
sed -i.bak "s/project = 'your-gcp-project-id'/project = '$PROJECT_ID'/g" nextflow.config

echo ""
echo "========================================"
echo "✓ Setup complete!"
echo "========================================"
echo ""
echo "Next steps:"
echo "1. Review and update nextflow.config with your preferred settings"
echo "2. Run the workflow:"
echo "   nextflow run main.nf -profile gcp_gpu"
echo ""
echo "For local testing first, use:"
echo "   nextflow run main.nf -profile local"
echo ""
