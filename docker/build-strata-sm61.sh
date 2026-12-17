#!/bin/sh
# Build the v0.2.32 image for sm61 (Pascal P40).
# CUDA 12 base (CUDA 13 dropped Pascal) + arch 61. The SM60 floor flag auto-enables.
# Run on the target (gpu01), from the strata_v0.2.32 source tree as context:
#   sh build-strata-v0.2.32-sm61.sh
set -e
cd "$(dirname "$0")/strata_v0.2.32"

docker build -t strata:sm61-0.2.32 \
    -f tools/docker/Dockerfile.src \
    --build-arg CUDA_IMAGE=nvidia/cuda:12.9.1-devel-ubuntu24.04 \
    --build-arg CUDA_ARCHITECTURES=61 \
    --build-arg BUILD_VISION=0 \
    --build-arg STRATA_COMMIT=5b5df5c206da229f3b68069034b8f85d7eff482b .

echo "Done. Image:"
docker images strata:sm61-0.2.32
