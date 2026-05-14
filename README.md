# my-website — Helm chart

This repository contains a Helm chart for deploying the `my-website` application to Kubernetes.

## What this is

- A Helm chart located in the `my-website/` directory.
- Chart metadata: `Chart.yaml` and default values in `values.yaml`.
- Kubernetes manifests are under `my-website/templates/` (Deployment, Service, Ingress, HPA, ConfigMap, etc.).

## Prerequisites

- Kubernetes cluster (v1.20+ recommended).
- Helm 3.x installed.
- `kubectl` configured to talk to the target cluster.

## Quick start

1. Lint the chart:

```bash
helm lint my-website
```

2. Render templates locally (useful for debugging):

```bash
helm template my-release my-website -f my-website/values.yaml
```

3. Install the chart into your cluster:

```bash
helm install (-debug --dry-run) my-release my-website (-f my-website/values.yaml)
```

4. Upgrade the release after changes:

```bash
helm upgrade my-release my-website (-f my-website/values.yaml)
```

5. Uninstall / cleanup:

```bash
helm uninstall my-release
```

## Run chart tests

This chart contains a test in `my-website/templates/tests/test-connection.yaml`.

After installing the release, run:

```bash
helm test my-release
```

To view test pods directly with kubectl:

```bash
kubectl get pods -l "helm.sh/chart=my-website" -n <namespace>
kubectl logs <test-pod-name>
```

## Important files

- `my-website/Chart.yaml` — chart metadata (name, version, appVersion).
- `my-website/values.yaml` — default values used by templates.
- `my-website/templates/deployment.yaml` — Deployment manifest.
- `my-website/templates/service.yaml` — Service manifest.
- `my-website/templates/ingress.yaml` — Ingress / HTTPRoute (if enabled).
- `my-website/templates/hpa.yaml` — HorizontalPodAutoscaler (if enabled).
- `my-website/templates/configmap.yaml` — ConfigMap for application configuration.
- `my-website/templates/serviceaccount.yaml` — ServiceAccount definition.
- `my-website/templates/NOTES.txt` — Notes displayed by Helm after install.
- `my-website/templates/tests/test-connection.yaml` — chart test harness.

## Values to consider customizing

Open `my-website/values.yaml` and adjust at least:

- `image.repository` and `image.tag` — point to your container image.
- `service.type` and `service.port` — how the application is exposed.
- `ingress.enabled` and `ingress.hosts` — configure hostnames if using Ingress.
- `resources` and `autoscaling` — tune resource requests/limits and HPA settings.

## Development & Contributing

- Make changes to the templates and update `values.yaml` for local testing.
- Use `helm lint` and `helm template` to validate changes before installing.
- If you add new templates, include documentation in this README and update `NOTES.txt` if helpful.

## Troubleshooting

- If a Pod fails to start, inspect logs and describe:

```bash
kubectl describe pod <pod-name> -n <namespace>
kubectl logs <pod-name> -n <namespace>
```

- Use `helm history <release>` and `helm rollback <release> <revision>` to revert if needed.

## License

This repository does not include an explicit license. Add a `LICENSE` file if you want to allow reuse.

---
If you'd like, I can also:
- Add a short `Makefile` with common Helm commands.
- Add a `values.example.yaml` with production-ready defaults.
- Add CI checks (lint + template) using GitHub Actions.

## Using the Makefile

A `Makefile` is included at the repository root to simplify common Helm workflows. It supports targets such as `lint`, `template`, `render-dir`, `dry-run`, `install`, `upgrade`, `uninstall`, `test`, and `port-forward`.

Basic examples (use from the repository root):

```bash
# lint the chart
make lint

# render templates to stdout
make template

# render templates into the ./rendered/ directory
make render-dir

# simulate an install (debug output, no changes to cluster)
make dry-run
```

Install / upgrade / uninstall examples (override `RELEASE` and `NAMESPACE` on the command line):

```bash
# install into the staging namespace with release name "my-test"
make install RELEASE=my-test NAMESPACE=staging

# upgrade the same release
make upgrade RELEASE=my-test NAMESPACE=staging

# uninstall the release
make uninstall RELEASE=my-test NAMESPACE=staging
```

Port-forward example:

```bash
# port-forward the first pod of the release to localhost:8080
make port-forward RELEASE=my-test NAMESPACE=staging
```

Notes:
- `RELEASE` defaults to `my-release` and `NAMESPACE` defaults to `default` if you don't override them.
- You can also export variables for a session: `export RELEASE=my-test NAMESPACE=staging` and then run `make install`.

Tell me which follow-up you'd like next.

# Prompt
Role: You are a Senior Cloud Architect and DevOps Expert, specializing in Kubernetes (GKE), WebRTC streaming, and GCP Enterprise Security (VPC Service Controls).

Context: I am a junior engineer tasked with deploying a highly secure, self-hosted Jitsi Meet environment on GKE. I am not very familiar with K8s, Helm, or WebRTC, so please explain the "why" behind your architectural decisions simply and clearly.

The Environment & Constraints:

Hosting: GCP GKE, entirely within a strict GCP Internal Perimeter (VPC Service Controls).

Access: Pure intranet. Accessible only by employees via the corporate network. No public inbound access.

Network Bottleneck: Our GCP Interconnect bandwidth to the on-prem network is highly limited. You MUST provide strategies to aggressively optimize/cap WebRTC traffic (e.g., video resolution limits, default audio-only, or channelLastN settings).

Authentication: We use a local, self-hosted Keycloak instance called "tSSO" for authentication.

Scale & Capacity: >     * Maximum load: 10,000 concurrent users across 1,000 meetings (up to 100 attendees per meeting).

Baseline load: 5% capacity (500 users, 50 meetings) to ensure baseline availability.

Scaling requirement: Must be able to expand from 5% to 100% capacity within 30 minutes.

The Task:
Please act as my mentor and provide a comprehensive architectural design and deployment strategy. Structure your response in the following phases:

Phase 1: Architecture & Network Security Design
Explain how Jitsi components (Web, Jicofo, Prosody, JVB) will interact inside a GCP Internal Perimeter. How do we handle internal Load Balancing and WebRTC UDP traffic without a public IP?

Phase 2: Bandwidth & Scaling Strategy
Provide the exact mathematical estimates for CPU/Memory/Bandwidth at the 5% baseline and 10,000-user peak. Detail the specific configurations required to survive the GCP Interconnect bottleneck, and explain how to configure GKE Autoscaling to meet the 30-minute expansion rule.

Phase 3: Step-by-Step Deployment Guide
Give me a high-level, step-by-step roadmap for deploying this using Helm, integrating "tSSO" (Keycloak), and configuring the custom values.yaml for our extreme network constraints.