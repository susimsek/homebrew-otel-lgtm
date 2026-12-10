# Homebrew OTel LGTM

[![Homebrew CI](https://github.com/susimsek/homebrew-otel-lgtm/actions/workflows/validate.yml/badge.svg?branch=main)](https://github.com/susimsek/homebrew-otel-lgtm/actions/workflows/validate.yml)

Grafana OTel LGTM is a local observability stack for metrics, logs, traces, and profiles. This Homebrew tap packages its OpenTelemetry Collector, Prometheus for metrics, Tempo for traces, Loki for logs, Pyroscope for profiles, and Grafana as native macOS services.

![Overview of Grafana OTel LGTM's telemetry pipeline](img/ovr.png)

## Install

```sh
brew install susimsek/otel-lgtm/grafana-otel-lgtm
```

Or tap the repository and install the formula:

```sh
brew tap susimsek/otel-lgtm
brew install grafana-otel-lgtm
```

The formula supports Apple Silicon Macs.

## Services

Manage the background service with Homebrew Services:

```sh
brew services start grafana-otel-lgtm
brew services stop grafana-otel-lgtm
brew services restart grafana-otel-lgtm
```

The `grafana-otel-lgtm` command provides readiness and lifecycle helpers:

```sh
grafana-otel-lgtm status
grafana-otel-lgtm restart
grafana-otel-lgtm upgrade
grafana-otel-lgtm uninstall
```

Uninstalling stops the service and removes the formula while preserving its data. Remove the tap separately with `brew untap susimsek/otel-lgtm`.

## Grafana

Open Grafana at [http://127.0.0.1:3000](http://127.0.0.1:3000). Services bind to loopback. User data is stored in `~/Library/Application Support/grafana-otel-lgtm` and remains after uninstall.

## Documentation

- [Grafana OTel LGTM](https://github.com/grafana/docker-otel-lgtm)
- [Homebrew documentation](https://docs.brew.sh)
- [Contributing](CONTRIBUTING.md)

This is an independent Homebrew packaging project and is not affiliated with Grafana Labs. Bundled components remain subject to their respective licenses.
