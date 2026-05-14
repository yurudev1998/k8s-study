# Simple Makefile for working with the `my-website` Helm chart
# Usage: make <target> RELEASE=your-release NAMESPACE=your-namespace

CHART ?= my-website
VALUES ?= $(CHART)/values.yaml
RELEASE ?= my-release
NAMESPACE ?= default
HELM ?= helm
KUBECTL ?= kubectl

.PHONY: help lint template render-dir dry-run install upgrade uninstall test port-forward

help:
	@echo "Make targets: lint, template, render-dir, dry-run, install, upgrade, uninstall, test, port-forward"

lint:
	$(HELM) lint $(CHART)

template:
	# Render manifests to stdout (useful for inspection or CI)
	$(HELM) template $(RELEASE) $(CHART) -f $(VALUES)

render-dir:
	# Render manifests into ./rendered/ (creates directory per chart)
	$(HELM) template $(RELEASE) $(CHART) -f $(VALUES) --output-dir rendered

dry-run:
	# Simulate an install and show Helm debug/output (no cluster changes)
	$(HELM) install --debug --dry-run $(RELEASE) $(CHART) -f $(VALUES)

install:
	# Install the chart into the cluster (creates namespace if missing)
	$(HELM) install $(RELEASE) $(CHART) -f $(VALUES) --namespace $(NAMESPACE) --create-namespace

upgrade:
	$(HELM) upgrade $(RELEASE) $(CHART) -f $(VALUES) --namespace $(NAMESPACE)

uninstall:
	$(HELM) uninstall $(RELEASE) --namespace $(NAMESPACE)

test:
	# Run chart tests (templates with "helm.sh/hook: test")
	$(HELM) test $(RELEASE) --namespace $(NAMESPACE)

port-forward:
	# Port-forward the first pod for the release to localhost:8080
	@POD_NAME=$$($(KUBECTL) get pods -n $(NAMESPACE) -l "app.kubernetes.io/name=$(CHART),app.kubernetes.io/instance=$(RELEASE)" -o jsonpath='{.items[0].metadata.name}'); \
	if [ -z "$$POD_NAME" ]; then echo "No pod found for release=$(RELEASE) in namespace=$(NAMESPACE)"; exit 1; fi; \
	CONTAINER_PORT=$$($(KUBECTL) get pod -n $(NAMESPACE) $$POD_NAME -o jsonpath='{.spec.containers[0].ports[0].containerPort}'); \
	echo "Port-forwarding pod $$POD_NAME container port $$CONTAINER_PORT to localhost:8080"; \
	$(KUBECTL) port-forward -n $(NAMESPACE) $$POD_NAME 8080:$$CONTAINER_PORT
