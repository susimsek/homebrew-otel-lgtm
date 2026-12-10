# Contributing

## Updating component versions

1. Choose an upstream `grafana/otel-lgtm` release and confirm its component versions from that release's source archive.
2. Update the formula's upstream archive URL, SHA-256, and every resource URL/checksum together.
3. Confirm the macOS arm64 release asset names and checksums from each upstream project.
4. Keep the component table and scope notes in `README.md` synchronized with the formula.
5. Open a pull request with the upstream release tag and changed component versions in the description.

The formula's `version` tracks the upstream LGTM image tag. When packaging changes alter installed files or the helper without an upstream version change, increment Homebrew's `revision` (starting at 1). Remove the revision when moving to the next upstream version. This lets `brew upgrade` recognize same-version packaging updates.

Do not commit downloaded archives, installed binaries, local configuration, logs, or telemetry data.

## Local review

On an Apple Silicon Mac with Homebrew installed, run:

```sh
brew style Formula/grafana-otel-lgtm.rb
brew audit --strict --online --formula Formula/grafana-otel-lgtm.rb
brew test-bot --only-tap-syntax
brew install --build-from-source ./Formula/grafana-otel-lgtm.rb
brew test grafana-otel-lgtm
```

For a service smoke check, start the formula, run `grafana-otel-lgtm status`, and stop the service afterward. Confirm that all six component endpoints report ready.

GitHub Actions runs tap syntax, formula style and audit checks for pushes and pull requests. On pull requests it also runs Homebrew's formula test workflow. Before opening a pull request, run the local review commands above and include their results in the description.



