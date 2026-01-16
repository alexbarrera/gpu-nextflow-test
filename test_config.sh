#!/bin/bash

# This script helps test your Nextflow GPU configuration
# Run this BEFORE running the full workflow to verify setup

echo "========================================"
echo "Nextflow GPU Configuration Test"
echo "========================================"
echo ""

# Check 1: Google Cloud SDK
echo "1. Checking Google Cloud SDK..."
if command -v gcloud &> /dev/null; then
    echo "   ✓ gcloud found: $(gcloud --version | head -1)"
else
    echo "   ✗ gcloud not found"
    exit 1
fi

# Check 2: GCP Authentication
echo ""
echo "2. Checking GCP authentication..."
if gcloud auth list | grep -q "ACTIVE"; then
    ACTIVE_ACCOUNT=$(gcloud auth list --filter=status:ACTIVE --format="value(account)")
    echo "   ✓ Authenticated as: $ACTIVE_ACCOUNT"
else
    echo "   ✗ Not authenticated. Run: gcloud auth application-default login"
    exit 1
fi

# Check 3: Project Configuration
echo ""
echo "3. Checking GCP project..."
PROJECT_ID=$(gcloud config list --format 'value(core.project)')
if [ -z "$PROJECT_ID" ]; then
    echo "   ✗ No project configured"
    exit 1
else
    echo "   ✓ Project ID: $PROJECT_ID"
fi

# Check 4: GPU Quota
echo ""
echo "4. Checking GPU quotas..."
echo "   Fetching quota information (this may take a moment)..."
REGIONS="us-central1 us-west1 europe-west1"
for region in $REGIONS; do
    QUOTA=$(gcloud compute project-info describe --project=$PROJECT_ID --format="value(quotas[name:NVIDIA_T4_GPUS].usage/quotas[name:NVIDIA_T4_GPUS].limit)" 2>/dev/null | head -1)
    if [ ! -z "$QUOTA" ]; then
        echo "   Region: $region - T4 Quota: $QUOTA"
    fi
done

# Check 5: Nextflow
echo ""
echo "5. Checking Nextflow..."
if command -v nextflow &> /dev/null; then
    echo "   ✓ Nextflow found: $(nextflow -version | head -1)"
else
    echo "   ✗ Nextflow not found"
    echo "   Install with: curl -s https://get.nextflow.io | bash"
fi

# Check 6: Configuration file
echo ""
echo "6. Checking nextflow.config..."
if [ -f "nextflow.config" ]; then
    echo "   ✓ nextflow.config found"
    if grep -q "google {" nextflow.config; then
        echo "   ✓ Google configuration block found"
    else
        echo "   ✗ Google configuration block not found"
    fi
    
    if grep -q "your-gcp-project-id" nextflow.config; then
        echo "   ⚠️  Update: Replace 'your-gcp-project-id' with actual project ID"
    fi
else
    echo "   ✗ nextflow.config not found"
fi

echo ""
echo "========================================"
echo "✓ Configuration test complete!"
echo "========================================"
echo ""
echo "If all checks passed, you can now run:"
echo "  nextflow run main.nf -profile gcp_gpu"
echo ""
