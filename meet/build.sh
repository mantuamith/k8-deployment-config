#!/bin/bash

# List of all services
ALL_SERVICES=("conference-service" "prosody" "video-bridge")

# GitHub organization for GHCR
GITHUB_ORG="algoframe-private-limited"

# Defaults
PUSH_IMAGES=false
BUILD_IMAGES=true
SELECTED_SERVICES=("${ALL_SERVICES[@]}")
BASE_REGISTRY=""

# Help text
show_help() {
  echo ""
  echo "Usage: $0 [options]"
  echo ""
  echo "Options:"
  echo "  --push               Push Docker images to GitHub Container Registry"
  echo "  --build-only         Only build images (default)"
  echo "  --push-only          Only push existing images (skip build)"
  echo "  --service <name>     Target a specific service"
  echo "  --all                Target all services (default)"
  echo "  --registry <name>    Base image registry (REQUIRED, e.g. jitsi)"
  echo "  --help               Show this help message"
  echo ""
}

# Parse args
while [[ $# -gt 0 ]]; do
  case $1 in
    --push) PUSH_IMAGES=true; shift ;;
    --build-only) BUILD_IMAGES=true; PUSH_IMAGES=false; shift ;;
    --push-only) BUILD_IMAGES=false; PUSH_IMAGES=true; shift ;;
    --service)
      if [[ -n $2 ]]; then
        SELECTED_SERVICES=("$2")
        shift 2
      else
        echo "Missing service name after --service"
        exit 1
      fi ;;
    --all) SELECTED_SERVICES=("${ALL_SERVICES[@]}"); shift ;;
    --registry)
      if [[ -n $2 ]]; then
        BASE_REGISTRY="$2"
        shift 2
      else
        echo "Missing registry name after --registry"
        exit 1
      fi ;;
    --help) show_help; exit 0 ;;
    *) echo "Unknown option: $1"; show_help; exit 1 ;;
  esac
done

# Validate registry is provided
if [[ -z "$BASE_REGISTRY" ]]; then
  echo "ERROR: --registry <name> is required"
  show_help
  exit 1
fi

# Main
for SERVICE in "${SELECTED_SERVICES[@]}"; do
  echo "----------------------------"
  echo " Processing: $SERVICE"
  echo "----------------------------"

  if [[ ! -d "$SERVICE" ]]; then
    echo "ERROR: Service directory '$SERVICE' not found. Skipping."
    continue
  fi

  cd "$SERVICE" || exit 1

  if [ "$BUILD_IMAGES" = true ]; then
    LOCAL_IMAGE="$SERVICE:latest"
    echo "Building Docker image: $LOCAL_IMAGE (BASE_REGISTRY=$BASE_REGISTRY)"
    docker build \
      --build-arg BASE_REGISTRY="$BASE_REGISTRY" \
      -t "$LOCAL_IMAGE" .
  fi

  if [ "$PUSH_IMAGES" = true ]; then
    REMOTE_IMAGE="ghcr.io/$GITHUB_ORG/$SERVICE:latest"
    LOCAL_IMAGE="$SERVICE:latest"
    echo "Pushing: $REMOTE_IMAGE"
    docker tag "$LOCAL_IMAGE" "$REMOTE_IMAGE"
    docker push "$REMOTE_IMAGE" || { echo "ERROR: Push failed for $SERVICE"; exit 1; }
  fi

  cd ..
done
