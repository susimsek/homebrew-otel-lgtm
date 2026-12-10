# Grafana OTel LGTM for Homebrew

[![Homebrew CI](https://github.com/susimsek/homebrew-otel-lgtm/actions/workflows/validate.yml/badge.svg?branch=main)](https://github.com/susimsek/homebrew-otel-lgtm/actions/workflows/validate.yml)

A native macOS Homebrew formula for running Grafana's OpenTelemetry LGTM development stack without Docker.

This tap packages the macOS arm64 releases corresponding to Grafana's `grafana/otel-lgtm:0.42.0` image. It is intended for local development and the Spring Boot versus Go benchmark project.

## Install

```sh
brew install susimsek/otel-lgtm/grafana-otel-lgtm
# or:
brew tap susimsek/otel-lgtm
brew install grafana-otel-lgtm

brew services start grafana-otel-lgtm
grafana-otel-lgtm status
```

The fully qualified install command adds the tap automatically. The formula currently supports Apple Silicon Macs.

## Manage the stack

Homebrew Services is the standard service interface:

```sh
brew services start grafana-otel-lgtm
brew services stop grafana-otel-lgtm
brew services restart grafana-otel-lgtm
brew services info grafana-otel-lgtm
```

The installed `grafana-otel-lgtm` command adds readiness checks and a convenient update flow:

```sh
grafana-otel-lgtm status
grafana-otel-lgtm restart
grafana-otel-lgtm upgrade
grafana-otel-lgtm uninstall
```

`upgrade` runs `brew update` and upgrades this formula. If the stack was ready before the upgrade, the command restarts it and waits for the bundled components to become ready. To refresh only Homebrew's package metadata without upgrading, use `brew update`.

`uninstall` stops the service and removes the formula. It keeps the tap registered and preserves application data, following Homebrew's normal separation between package removal, tap management, and user data. Remove the tap separately with `brew untap susimsek/otel-lgtm` if desired.

## Included components

| Component | Version |
| --- | ---: |
| Grafana | 13.3.2 |
| Prometheus | 3.16.0 |
| Tempo | 3.1.1 |
| Loki | 3.7.11 |
| Pyroscope | 2.4.4 |
| OpenTelemetry Collector Contrib | 0.166.0 |

The optional OBI process from the upstream image is not included because its eBPF instrumentation is Linux-specific. Mimir is not part of the upstream image.

## Local endpoints

Grafana is available at [http://127.0.0.1:3000](http://127.0.0.1:3000). The initial login is `admin` / `admin`; change the password after first login. Services bind to loopback for local use.

The benchmark-oriented Prometheus configuration scrapes `127.0.0.1:18080/metrics` as `todo-api` every five seconds. The OpenTelemetry Collector accepts OTLP data on its configured local endpoints.

## Data and logs

Application data persists at:

```text
~/Library/Application Support/grafana-otel-lgtm
```

The service wrapper creates runtime configuration and component logs beneath this directory. Uninstalling the formula does not delete the data. Set `GRAFANA_OTEL_LGTM_DATA` in the service process environment to use a different data directory.

## Updating the formula

Homebrew checks this tap during `brew update`. After a formula update is published, upgrade with:

```sh
brew update
brew upgrade grafana-otel-lgtm
```

See [CONTRIBUTING.md](CONTRIBUTING.md) for the formula maintenance and review workflow.

## Scope and licensing

This is an independent native macOS packaging of Grafana's upstream development stack, not an official Grafana distribution and not a byte-for-byte replacement for the Docker image. Each bundled component remains subject to its own license. The formula therefore declares `:cannot_represent`; the repository's MIT license applies to this tap's original packaging code and documentation.


