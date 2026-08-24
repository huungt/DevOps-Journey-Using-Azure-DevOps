#!/usr/bin/env bash

set -uo pipefail

RESOURCE_GROUP="${AZURE_RESOURCE_GROUP:-DevOps-Journey}"
AKS_NAME="${AKS_CLUSTER_NAME:-devopsjourney02e53b}"
ACR_NAME="${AZURE_CONTAINER_REGISTRY:-devopsjourney02e53bacr}"
KEY_VAULT_NAME="${AZURE_KEY_VAULT:-devopsjourney02e53b-kv}"
APP_INSIGHTS_NAME="${APPLICATION_INSIGHTS_NAME:-devopsjourney02e53b-appi}"
LOG_ANALYTICS_NAME="${LOG_ANALYTICS_WORKSPACE_NAME:-devopsjourney02e53b-law}"
RESULT_FILE="${TEST_RESULTS_FILE:-infrastructure-test-results.xml}"

PASSED=0
FAILED=0
TEST_RESULTS=()

record_test() {
  local test_name="$1"
  local expected="$2"
  local actual="$3"

  if [[ "$actual" == "$expected" ]]; then
    echo "PASS: $test_name"
    PASSED=$((PASSED + 1))
    TEST_RESULTS+=("<testcase classname=\"Infrastructure\" name=\"$test_name\"/>")
  else
    echo "FAIL: $test_name — expected '$expected', got '$actual'"
    FAILED=$((FAILED + 1))
    TEST_RESULTS+=(
      "<testcase classname=\"Infrastructure\" name=\"$test_name\"><failure message=\"Expected $expected, got $actual\"/></testcase>"
    )
  fi
}

record_contains_test() {
  local test_name="$1"
  local expected_part="$2"
  local actual="$3"

  if [[ "$actual" == *"$expected_part"* ]]; then
    echo "PASS: $test_name"
    PASSED=$((PASSED + 1))
    TEST_RESULTS+=("<testcase classname=\"Infrastructure\" name=\"$test_name\"/>")
  else
    echo "FAIL: $test_name — expected value containing '$expected_part', got '$actual'"
    FAILED=$((FAILED + 1))
    TEST_RESULTS+=(
      "<testcase classname=\"Infrastructure\" name=\"$test_name\"><failure message=\"Expected value containing $expected_part, got $actual\"/></testcase>"
    )
  fi
}

echo "Testing Azure infrastructure..."

AKS_STATE=$(az aks show \
  --resource-group "$RESOURCE_GROUP" \
  --name "$AKS_NAME" \
  --query provisioningState \
  --output tsv 2>/dev/null || true)

AKS_POWER=$(az aks show \
  --resource-group "$RESOURCE_GROUP" \
  --name "$AKS_NAME" \
  --query powerState.code \
  --output tsv 2>/dev/null || true)

ACR_SKU=$(az acr show \
  --resource-group "$RESOURCE_GROUP" \
  --name "$ACR_NAME" \
  --query sku.name \
  --output tsv 2>/dev/null || true)

ACR_ADMIN=$(az acr show \
  --resource-group "$RESOURCE_GROUP" \
  --name "$ACR_NAME" \
  --query adminUserEnabled \
  --output tsv 2>/dev/null || true)

KEY_VAULT_RBAC=$(az keyvault show \
  --resource-group "$RESOURCE_GROUP" \
  --name "$KEY_VAULT_NAME" \
  --query properties.enableRbacAuthorization \
  --output tsv 2>/dev/null || true)

APP_INSIGHTS_WORKSPACE=$(az resource show \
  --resource-group "$RESOURCE_GROUP" \
  --name "$APP_INSIGHTS_NAME" \
  --resource-type "Microsoft.Insights/components" \
  --query properties.WorkspaceResourceId \
  --output tsv 2>/dev/null || true)

record_test "AKS provisioning succeeded" "Succeeded" "$AKS_STATE"
record_test "AKS is running" "Running" "$AKS_POWER"
record_test "ACR uses Basic SKU" "Basic" "$ACR_SKU"
record_test "ACR admin user is disabled" "false" "$ACR_ADMIN"
record_test "Key Vault uses RBAC" "true" "$KEY_VAULT_RBAC"
record_contains_test \
  "Application Insights uses expected workspace" \
  "/workspaces/$LOG_ANALYTICS_NAME" \
  "$APP_INSIGHTS_WORKSPACE"

az aks get-credentials \
  --resource-group "$RESOURCE_GROUP" \
  --name "$AKS_NAME" \
  --admin \
  --overwrite-existing \
  >/dev/null

AVAILABLE_REPLICAS=$(kubectl get deployment devopsjourney-app \
  --output jsonpath='{.status.availableReplicas}' 2>/dev/null || true)

SERVICE_TYPE=$(kubectl get service devopsjourney-app \
  --output jsonpath='{.spec.type}' 2>/dev/null || true)

EXTERNAL_IP=$(kubectl get service devopsjourney-app \
  --output jsonpath='{.status.loadBalancer.ingress[0].ip}' 2>/dev/null || true)

HTTP_STATUS="unavailable"

if [[ -n "$EXTERNAL_IP" ]]; then
  HTTP_STATUS=$(curl \
    --silent \
    --output /dev/null \
    --max-time 20 \
    --write-out '%{http_code}' \
    "http://$EXTERNAL_IP/" || true)
fi

record_test "Application has one available replica" "1" "$AVAILABLE_REPLICAS"
record_test "Application service is a LoadBalancer" "LoadBalancer" "$SERVICE_TYPE"
record_test "Application endpoint returns HTTP 200" "200" "$HTTP_STATUS"

TOTAL=$((PASSED + FAILED))

{
  echo '<?xml version="1.0" encoding="UTF-8"?>'
  echo "<testsuites tests=\"$TOTAL\" failures=\"$FAILED\">"
  echo "  <testsuite name=\"Azure Infrastructure\" tests=\"$TOTAL\" failures=\"$FAILED\">"

  for result in "${TEST_RESULTS[@]}"; do
    echo "    $result"
  done

  echo "  </testsuite>"
  echo '</testsuites>'
} > "$RESULT_FILE"

echo
echo "Passed: $PASSED"
echo "Failed: $FAILED"
echo "Test report: $RESULT_FILE"

if [[ "$FAILED" -gt 0 ]]; then
  exit 1
fi