#!/bin/bash
# Renders the chart with each example and checks the result.
set -e
cd "$(dirname "$0")"

# has <pattern> <helm template args...>
has() {
  local pattern=$1
  shift
  helm template r chart "$@" 2>&1 | grep -q -- "$pattern" || { echo "FAIL: '$*' has no '$pattern'"; exit 1; }
}

# lacks <pattern> <helm template args...>
lacks() {
  local pattern=$1
  shift
  ! helm template r chart "$@" 2>&1 | grep -q -- "$pattern" || { echo "FAIL: '$*' has '$pattern'"; exit 1; }
}

has "emptyDir: {}"
has "kind: Service$"

has "value: debug" -f examples/step1.yaml
lacks "kind: Service$" -f examples/step1.yaml

has "name: log-shipper" -f examples/using.yaml
has "path: /var/cache/app" -f examples/using.yaml
lacks "role: app" -f examples/using.yaml

has "memory: 1Gi" -f examples/replace.yaml
lacks "cpu: 100m" -f examples/replace.yaml

lacks "kind: Service$" --set manifests.service=false
lacks "kind: Deployment" --set manifests.deployment.enabled=false
has "replicas: 3" --set-file manifests.deployment.patch=examples/deployment-patch.yaml

has "name: r-extra" -f examples/extra.yaml

has "manifests.deployment.patch: error converting YAML" -f examples/broken.yaml

has "port: http" -f examples/servicemonitor.yaml
has "interval: 10s" -f examples/servicemonitor.yaml
lacks "port: http" -f examples/servicemonitor.yaml --set smp.patch_schema=""

echo "all checks passed"
