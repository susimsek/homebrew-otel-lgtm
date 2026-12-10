class GrafanaOtelLgtm < Formula
  desc "Native macOS bundle of Grafana's OpenTelemetry LGTM stack"
  homepage "https://github.com/grafana/docker-otel-lgtm"
  url "https://github.com/grafana/docker-otel-lgtm/archive/refs/tags/v0.42.0.tar.gz"
  sha256 "843b0f9d6e5748517ce0a6656a6fd6e2db8f872fc53e114c4d4556c47da697ec"
  revision 1
  license :cannot_represent
  depends_on arch: :arm64

  resource "grafana" do
    url "https://dl.grafana.com/grafana/release/13.3.2/grafana_13.3.2_44555861735_darwin_arm64.tar.gz"
    sha256 "2b049cca6ab20cb810026da011ed27427870401b12d217fda94230817a223deb"
  end

  resource "prometheus" do
    url "https://github.com/prometheus/prometheus/releases/download/v3.16.0/prometheus-3.16.0.darwin-arm64.tar.gz"
    sha256 "f7c71b553316f822bdd860a3ea527ebefb2f8e944e5b7dfd419ae2653cf3ba01"
  end

  resource "tempo" do
    url "https://github.com/grafana/tempo/releases/download/v3.1.1/tempo_3.1.1_darwin_arm64.tar.gz"
    sha256 "41fdfef960383fde3980f91bb850ab39573a3821e776cbc1c93bdb0fd122a75c"
  end

  resource "loki" do
    url "https://github.com/grafana/loki/releases/download/v3.7.11/loki-darwin-arm64.zip"
    sha256 "2d5330e71528e27b05e455f1436692f1619cffd5e66945c02c8c4a6c2e9b7c41"
  end

  resource "pyroscope" do
    url "https://github.com/grafana/pyroscope/releases/download/v2.4.4/pyroscope_2.4.4_darwin_arm64.tar.gz"
    sha256 "137e46bb48df9a6090dd92882de42d3d23eee63ebad280b937a41e8fa389f78d"
  end

  resource "otelcol-contrib" do
    url "https://github.com/open-telemetry/opentelemetry-collector-releases/releases/download/v0.166.0/otelcol-contrib_0.166.0_darwin_arm64.tar.gz"
    sha256 "b7d9e47c0a09572eebc314ddebcea8773608bd3910d06164c57eb46bbc09adad"
  end

  service do
    run [opt_bin/"grafana-otel-lgtm", "serve"]
    keep_alive true
    log_path var/"log/grafana-otel-lgtm.log"
    error_log_path var/"log/grafana-otel-lgtm-error.log"
  end

  def install
    resource("grafana").stage do
      grafana_binary = Dir["**/bin/grafana"].first
      odie "Grafana archive does not contain bin/grafana" unless grafana_binary

      grafana_root = Pathname(grafana_binary).dirname.dirname
      grafana_dir = libexec/"grafana"
      grafana_dir.mkpath
      grafana_root.children.each { |path| grafana_dir.install path }
    end

    install_resource_binary("prometheus", "prometheus", "prometheus")
    install_resource_binary("tempo", "tempo", "tempo")
    install_resource_binary("loki", "loki-darwin-arm64", "loki")
    install_resource_binary("pyroscope", "pyroscope", "pyroscope")
    install_resource_binary("otelcol-contrib", "otelcol-contrib", "otelcol-contrib")

    upstream_config = Dir[(buildpath/"**/docker/grafana-datasources.yaml").to_s].first
    odie "LGTM source archive does not contain its Docker configuration" unless upstream_config
    upstream = Pathname(upstream_config).dirname
    config_dir = share/"grafana-otel-lgtm"
    provisioning_dir = config_dir/"provisioning"
    (provisioning_dir/"datasources").mkpath
    (provisioning_dir/"dashboards").mkpath

    (provisioning_dir/"datasources"/"datasources.yaml").write((upstream/"grafana-datasources.yaml").read)
    dashboard_provisioning = (upstream/"grafana-dashboards.yaml").read
    dashboard_provisioning.gsub!("/otel-lgtm", config_dir.to_s)
    (provisioning_dir/"dashboards"/"dashboards.yaml").write(dashboard_provisioning)

    %w[grafana-dashboard-red-metrics-classic.json
       grafana-dashboard-red-metrics-native.json
       grafana-dashboard-jvm-metrics.json].each do |dashboard|
      (config_dir/dashboard).write((upstream/dashboard).read)
    end

    tempo_config = (upstream/"tempo-config.yaml").read.sub(
      "server:\n", "server:\n  http_listen_address: 127.0.0.1\n  grpc_listen_address: 127.0.0.1\n"
    )
    tempo_config << <<~YAML

      live_store:
        shutdown_marker_dir: /data/tempo/live-store/shutdown-marker
        wal:
          path: /data/tempo/live-store/wal

      backend_scheduler:
        local_work_path: /data/tempo/backend-scheduler
    YAML
    (config_dir/"tempo-config.yaml").write(tempo_config)
    loki_config = (upstream/"loki-config.yaml").read.sub(
      "server:\n",
      "server:\n  http_listen_address: 127.0.0.1\n  grpc_listen_address: 127.0.0.1\n",
    )
    (config_dir/"loki-config.yaml").write(loki_config)
    pyroscope_config = (upstream/"pyroscope-config.yaml").read.sub(
      "server:\n",
      "server:\n  http_listen_address: 127.0.0.1\n  grpc_listen_address: 127.0.0.1\n",
    )
    pyroscope_config.sub!(
      "segment_writer:\n  lifecycler:\n",
      "segment_writer:\n  lifecycler:\n    address: 127.0.0.1\n    port: 9097\n",
    )
    pyroscope_config << <<~YAML

      memberlist:
        bind_addr: [127.0.0.1]
        bind_port: 7946
        advertise_addr: 127.0.0.1
        advertise_port: 7946

      pyroscopedb:
        data_path: /data/pyroscope/blocks
    YAML
    (config_dir/"pyroscope-config.yaml").write(pyroscope_config)
    (config_dir/"otelcol-config.yaml").write((upstream/"otelcol-config.yaml").read.gsub("0.0.0.0", "127.0.0.1"))

    prometheus_config = (upstream/"prometheus.yaml").read
    prometheus_config << <<~YAML

      scrape_configs:
        - job_name: todo-api
          scrape_interval: 5s
          metrics_path: /metrics
          static_configs:
            - targets: ["127.0.0.1:18080"]
    YAML
    (config_dir/"prometheus.yaml").write(prometheus_config)

    manager = Pathname(__FILE__).dirname.parent/"bin/grafana-otel-lgtm"
    odie "Missing grafana-otel-lgtm command-line manager" unless manager.file?

    manager_copy = buildpath/"grafana-otel-lgtm"
    manager_copy.write(manager.read)
    bin.install manager_copy
    (bin/"grafana-otel-lgtm").chmod 0755
  end

  def caveats
    <<~EOS
      This native macOS bundle contains Grafana, Prometheus, Tempo, Loki, Pyroscope,
      and the OpenTelemetry Collector from grafana/otel-lgtm v0.42.0.

      Homebrew service commands:
        brew services start grafana-otel-lgtm
        brew services stop grafana-otel-lgtm
        brew services restart grafana-otel-lgtm

      Readiness and lifecycle helper:
        grafana-otel-lgtm status
        grafana-otel-lgtm restart
        grafana-otel-lgtm upgrade
        grafana-otel-lgtm uninstall

      Grafana is available at http://127.0.0.1:3000 (initial login: admin / admin).
      Data is retained under ~/Library/Application Support/grafana-otel-lgtm after uninstall.
    EOS
  end

  test do
    system bin/"grafana-otel-lgtm", "help"
  end

  private

  def install_resource_binary(resource_name, source_name, destination_name)
    resource(resource_name).stage do
      source = Dir["**/#{source_name}"].find { |path| File.file?(path) }
      odie "#{resource_name} archive does not contain #{source_name}" unless source

      (libexec/"bin").install source => destination_name
    end
  end
end
