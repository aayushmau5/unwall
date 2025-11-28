defmodule Wallsplash.MixProject do
  use Mix.Project

  def project do
    [
      app: :wallsplash,
      version: "0.1.0",
      elixir: "~> 1.19",
      start_permanent: Mix.env() == :prod,
      deps: deps(),
      releases: [
        wallsplash: [
          vm_args: "rel/vm.args.eex",
          steps: [:assemble, :tar]
        ]
      ]
    ]
  end

  # Run "mix help compile.app" to learn about applications.
  def application do
    [
      mod: {Wallsplash.Application, []},
      extra_applications: [:logger]
    ]
  end

  # Run "mix help deps" to learn about dependencies.
  defp deps do
    [
      {:req, "~> 0.5"}
    ]
  end
end
