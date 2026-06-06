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
  --resource-group $RESOURCE_GROUP \
  --workspace-name $WORKSPACE_NAME \
  --query id \
  -o tsv)

echo "Workspace ID:"
echo $LAW_ID

for STORAGE in "${STORAGE_ACCOUNTS[@]}"
do

  echo "===================================="
  echo "Processing Storage Account: $STORAGE"
  echo "===================================="

  # Blob Service
  BLOB_ID=$(az resource show \
    --resource-group $RESOURCE_GROUP \
    --namespace Microsoft.Storage \
    --resource-type storageAccounts/blobServices \
    --parent storageAccounts/$STORAGE \
    --name default \
    --query id -o tsv)

  az monitor diagnostic-settings create \
    --name blob-diagnostics \
    --resource $BLOB_ID \
    --workspace $LAW_ID \
    --logs '[
      {"category":"StorageRead","enabled":true},
      {"category":"StorageWrite","enabled":true},
      {"category":"StorageDelete","enabled":true}
    ]'

  # Queue Service
  QUEUE_ID=$(az resource show \
    --resource-group $RESOURCE_GROUP \
    --namespace Microsoft.Storage \
    --resource-type storageAccounts/queueServices \
    --parent storageAccounts/$STORAGE \
    --name default \
    --query id -o tsv)

  az monitor diagnostic-settings create \
    --name queue-diagnostics \
    --resource $QUEUE_ID \
    --workspace $LAW_ID \
    --logs '[
      {"category":"StorageRead","enabled":true},
      {"category":"StorageWrite","enabled":true},
      {"category":"StorageDelete","enabled":true}
    ]'

  # Table Service
  TABLE_ID=$(az resource show \
    --resource-group $RESOURCE_GROUP \
    --namespace Microsoft.Storage \
    --resource-type storageAccounts/tableServices \
    --parent storageAccounts/$STORAGE \
    --name default \
    --query id -o tsv)

  az monitor diagnostic-settings create \
    --name table-diagnostics \
    --resource $TABLE_ID \
    --workspace $LAW_ID \
    --logs '[
      {"category":"StorageRead","enabled":true},
      {"category":"StorageWrite","enabled":true},
      {"category":"StorageDelete","enabled":true}
    ]'

  # File Service
  FILE_ID=$(az resource show \
    --resource-group $RESOURCE_GROUP \
    --namespace Microsoft.Storage \
    --resource-type storageAccounts/fileServices \
    --parent storageAccounts/$STORAGE \
    --name default \
    --query id -o tsv)

  az monitor diagnostic-settings create \
    --name file-diagnostics \
    --resource $FILE_ID \
    --workspace $LAW_ID \
    --logs '[
      {"category":"StorageRead","enabled":true},
      {"category":"StorageWrite","enabled":true},
      {"category":"StorageDelete","enabled":true}
    ]'

done

echo "Diagnostics enabled successfully."