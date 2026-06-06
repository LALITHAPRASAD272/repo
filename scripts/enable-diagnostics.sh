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

  # Blob Service
  BLOB_ID="${STORAGE_ID}/blobServices/default"

  az monitor diagnostic-settings create \
    --name blob-diagnostics \
    --resource "$BLOB_ID" \
    --workspace "$LAW_ID" \
    --logs '[{"categoryGroup":"allLogs","enabled":true}]'

  echo "Blob Diagnostics Enabled"

  # Queue Service
  QUEUE_ID="${STORAGE_ID}/queueServices/default"

  az monitor diagnostic-settings create \
    --name queue-diagnostics \
    --resource "$QUEUE_ID" \
    --workspace "$LAW_ID" \
    --logs '[{"categoryGroup":"allLogs","enabled":true}]'

  echo "Queue Diagnostics Enabled"

  # Table Service
  TABLE_ID="${STORAGE_ID}/tableServices/default"

  az monitor diagnostic-settings create \
    --name table-diagnostics \
    --resource "$TABLE_ID" \
    --workspace "$LAW_ID" \
    --logs '[{"categoryGroup":"allLogs","enabled":true}]'

  echo "Table Diagnostics Enabled"

  # File Service
  FILE_ID="${STORAGE_ID}/fileServices/default"

  az monitor diagnostic-settings create \
    --name file-diagnostics \
    --resource "$FILE_ID" \
    --workspace "$LAW_ID" \
    --logs '[{"categoryGroup":"allLogs","enabled":true}]'

  echo "File Diagnostics Enabled"

done

echo "All Diagnostics Enabled Successfully"