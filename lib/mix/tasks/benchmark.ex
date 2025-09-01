defmodule Mix.Tasks.Benchmark do
  use Mix.Task

  @shortdoc "Run benchmarks comparing FastSetNif with MapSet"
  @moduledoc """
  Run benchmarks comparing FastSetNif with Elixir's MapSet.

  ## Usage

      mix benchmark                    # Run all benchmarks
      mix benchmark creation          # Run set creation benchmark
      mix benchmark basic             # Run basic operations benchmark
      mix benchmark operations        # Run set operations benchmark
      mix benchmark types             # Run data type comparison benchmark
      mix benchmark memory            # Run memory usage benchmark

  ## Examples

      mix benchmark
      mix benchmark creation
      mix benchmark basic
      mix benchmark operations
      mix benchmark types
      mix benchmark memory
  """

  @impl Mix.Task
  def run(args) do
    # Ensure the app is compiled
    Mix.Task.run("compile")

    # Load the benchmark module
    Code.require_file("benchmark/fastset_vs_mapset_benchee.exs")

    # Parse arguments
    {benchmark_name} = case args do
      [] -> {nil}
      [name] -> {name}
      _ ->
        IO.puts("Usage: mix benchmark [benchmark_name]")
        IO.puts("Examples:")
        IO.puts("  mix benchmark                    # Run all benchmarks")
        IO.puts("  mix benchmark creation          # Run set creation benchmark")
        IO.puts("  mix benchmark basic             # Run basic operations benchmark")
        IO.puts("  mix benchmark operations        # Run set operations benchmark")
        IO.puts("  mix benchmark types             # Run data type comparison benchmark")
        IO.puts("  mix benchmark memory            # Run memory usage benchmark")
        System.halt(1)
    end

    # Run benchmarks
    if benchmark_name do
      IO.puts("Running #{benchmark_name} benchmark...")
      FastSetVsMapSetBenchee.run_specific_benchmark(benchmark_name)
    else
      IO.puts("Running full benchmark suite...")
      FastSetVsMapSetBenchee.run_all_benchmarks()
    end
  end
end
