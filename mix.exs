defmodule FastsetNif.MixProject do
  use Mix.Project

  def project do
    [
      app: :fastset_nif,
      version: "0.1.0",
      elixir: "~> 1.14",
      start_permanent: Mix.env() == :prod,
      deps: deps(),
      rustler_crates: rustler_crates()
    ]
  end

  def application do
    [
      extra_applications: [:logger]
    ]
  end

  defp deps do
    [
      {:rustler, "~> 0.36.2"},
      {:stream_data, "~> 0.6", only: :test},
      {:benchee, "~> 1.2", only: :dev}
    ]
  end

  defp rustler_crates do
    [
      fastset_nif: [
        path: "native/fastset_nif",
        mode: :release
      ]
    ]
  end
end
