defmodule AshVoucherPoc.Application do
  # See https://hexdocs.pm/elixir/Application.html
  # for more information on OTP Applications
  @moduledoc false

  use Application

  @impl true
  def start(_type, _args) do
    children = [
      AshVoucherPocWeb.Telemetry,
      AshVoucherPoc.Repo,
      {DNSCluster, query: Application.get_env(:ash_voucher_poc, :dns_cluster_query) || :ignore},
      {Phoenix.PubSub, name: AshVoucherPoc.PubSub},
      # Start a worker by calling: AshVoucherPoc.Worker.start_link(arg)
      # {AshVoucherPoc.Worker, arg},
      # Start to serve requests, typically the last entry
      AshVoucherPocWeb.Endpoint
    ]

    # See https://hexdocs.pm/elixir/Supervisor.html
    # for other strategies and supported options
    opts = [strategy: :one_for_one, name: AshVoucherPoc.Supervisor]
    Supervisor.start_link(children, opts)
  end

  # Tell Phoenix to update the endpoint configuration
  # whenever the application is updated.
  @impl true
  def config_change(changed, _new, removed) do
    AshVoucherPocWeb.Endpoint.config_change(changed, removed)
    :ok
  end
end
