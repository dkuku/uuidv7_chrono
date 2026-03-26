defmodule Uuidv7Chrono.MixProject do
  use Mix.Project

  @version "0.1.0"
  @source_url "https://github.com/youruser/uuidv7_chrono"

  def project do
    [
      app: :uuidv7_chrono,
      version: @version,
      elixir: "~> 1.19",
      start_permanent: Mix.env() == :prod,
      deps: deps(),
      name: "Uuidv7Chrono",
      description:
        "Convert between dates/datetimes and UUIDv7 for time-based Ecto database queries. " <>
          "Generate UUIDv7 boundary values to filter records by time using primary key comparisons.",
      package: package(),
      source_url: @source_url,
      docs: [main: "Uuidv7Chrono", source_ref: "v#{@version}"]
    ]
  end

  def application do
    [
      extra_applications: [:logger]
    ]
  end

  defp deps do
    [
      {:ex_doc, "~> 0.35", only: :dev, runtime: false}
    ]
  end

  defp package do
    [
      licenses: ["Apache-2.0"],
      links: %{"GitHub" => @source_url},
      files: ~w(lib mix.exs README.md LICENSE .formatter.exs)
    ]
  end
end
