#!/usr/bin/env elixir

# Run benchmarks comparing FastSetNif with MapSet using Benchee
# Usage: elixir run_benchmarks.exs [benchmark_name]
# Examples:
#   elixir run_benchmarks.exs                    # Run all benchmarks
#   elixir run_benchmarks.exs creation          # Run set creation benchmark
#   elixir run_benchmarks.exs basic             # Run basic operations benchmark
#   elixir run_benchmarks.exs operations        # Run set operations benchmark
#   elixir run_benchmarks.exs types             # Run data type comparison benchmark
#   elixir run_benchmarks.exs memory            # Run memory usage benchmark

# Load the benchmark module
Code.require_file("benchmark/fastset_vs_mapset_benchee.exs")

# Parse command line arguments
{benchmark_name} = case System.argv() do
  [] -> {nil}
  [name] -> {name}
  _ ->
    IO.puts("Usage: elixir run_benchmarks.exs [benchmark_name]")
    IO.puts("Examples:")
    IO.puts("  elixir run_benchmarks.exs                    # Run all benchmarks")
    IO.puts("  elixir run_benchmarks.exs creation          # Run set creation benchmark")
    IO.puts("  elixir run_benchmarks.exs basic             # Run basic operations benchmark")
    IO.puts("  elixir run_benchmarks.exs operations        # Run set operations benchmark")
    IO.puts("  elixir run_benchmarks.exs types             # Run data type comparison benchmark")
    IO.puts("  elixir run_benchmarks.exs memory            # Run memory usage benchmark")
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
