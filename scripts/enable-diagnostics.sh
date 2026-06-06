#!/bin/bash

set -e

RESOURCE_GROUP="prasad-rg"
WORKSPACE_NAME="logs"

STORAGE_ACCOUNTS=(
  "labaccount434"
  "labaccount435"
)

echo "Getting Log Analytics Workspace ID..."

LAW_ID=$(az monitor log-analytics workspace show \
  --resource-group "$RESOURCE_GROUP" \
  --workspace-name "$WORKSPACE_NAME" \
  --query id -o tsv)

echo "Workspace ID: $LAW_ID"

for STORAGE in "${STORAGE_ACCOUNTS[@]}"
do

  echo "===================================="
  echo "Processing Storage Account: $STORAGE"
  echo "===================================="

  STORAGE_ID=$(az storage account show \
    --name "$STORAGE" \
    --resource-group "$RESOURCE_GROUP" \
    --query id -o tsv)

  echo "Storage ID: $STORAGE_ID"

  BLOB_ID="${STORAGE_ID}/blobServices/default"

  echo "Blob Service ID: $BLOB_ID"

  az monitor diagnostic-settings create \
    --name blob-diagnostics \
    --resource "$BLOB_ID" \
    --workspace "$LAW_ID" \
    --logs '[
      {
        "categoryGroup":"allLogs",
        "enabled":true
      }
    ]'

done

echo "Completed"