#!/usr/bin/env bash
set -euo pipefail

# Build and push ascender-galaxy-proxy to a container registry

# Configuration (edit these or export as env vars) 
REGISTRY="${REGISTRY:-ghcr.io}"        # container registry FQDN (ghcr.io, quay.io, etc.)
USERNAME="${USERNAME:-ctrliq}"         # your account / org name on the registry
IMAGE_NAME="${IMAGE_NAME:-ascender-galaxy-proxy}"  # image name
TAG="${TAG:-latest}"                   # image tag

# Build Go binary from source 
cd src
go build -o ascender_galaxy_proxy ascender_galaxy_proxy.go
cd ..

# Build Docker image 
docker build -t "${REGISTRY}/${USERNAME}/${IMAGE_NAME}:${TAG}" -f Dockerfile .

# Tag for a different registry/tag 
# If you want a separate tag, run manually:
#  docker tag "${REGISTRY}/${USERNAME}/${IMAGE_NAME}:${TAG}" other-registry/...

# Push to the registry 
# Log in (this will use your local Docker config, env vars, or prompt for credentials)
docker login "${REGISTRY}"

# Push the image
docker push "${REGISTRY}/${USERNAME}/${IMAGE_NAME}:${TAG}"

echo "Image ${REGISTRY}/${USERNAME}/${IMAGE_NAME}:${TAG} pushed successfully"
