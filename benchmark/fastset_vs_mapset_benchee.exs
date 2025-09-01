defmodule FastSetVsMapSetBenchee do
  @moduledoc """
  Benchmark comparison between FastSetNif and Elixir's MapSet using Benchee.

  Tests various operations with different data sizes:
  - 1K, 10K, 100K, and 1M elements
  - Basic operations: add, size, membership
  - Set operations: union, intersection, difference
  - Memory usage and performance characteristics
  """

  # Data generation helpers
  defp generate_string_data(size) do
    Enum.map(1..size, fn i ->
      "element_#{:crypto.strong_rand_bytes(8) |> Base.encode16(case: :lower)}_#{i}"
    end)
  end

  defp generate_numeric_data(size) do
    Enum.map(1..size, fn i ->
      :crypto.strong_rand_bytes(4) |> :binary.decode_unsigned()
    end)
  end

  defp generate_mixed_data(size) do
    Enum.map(1..size, fn i ->
      case rem(i, 3) do
        0 -> "string_#{i}"
        1 -> i
        2 -> {:tuple, i, "mixed"}
      end
    end)
  end

  # Benchmark configurations
  defp benchmark_config do
    [
      time: 10,           # Run for 10 seconds
      memory_time: 2,     # Memory measurement time
      warmup: 2,          # Warmup time
      inputs: %{
        "1K elements" => 1_000,
        "10K elements" => 10_000,
        "100K elements" => 100_000
      }
    ]
  end

  # Benchmark: Set creation
  def benchmark_set_creation do
    IO.puts("\n" <> String.duplicate("=", 80))
    IO.puts("SET CREATION BENCHMARK")
    IO.puts(String.duplicate("=", 80))

    Benchee.run(
      %{
        "FastSetNif.new() + add" => fn size ->
          data = generate_string_data(size)
          Enum.reduce(data, FastSetNif.new(), &FastSetNif.add(&2, &1))
        end,
        "MapSet.new()" => fn size ->
          data = generate_string_data(size)
          MapSet.new(data)
        end
      },
      benchmark_config()
    )
  end

  # Benchmark: Basic operations
  def benchmark_basic_operations do
    IO.puts("\n" <> String.duplicate("=", 80))
    IO.puts("BASIC OPERATIONS BENCHMARK")
    IO.puts(String.duplicate("=", 80))

    # Prepare test data
    data_1k = generate_string_data(1_000)
    data_10k = generate_string_data(10_000)
    data_100k = generate_string_data(100_000)

    fastset_1k = Enum.reduce(data_1k, FastSetNif.new(), &FastSetNif.add(&2, &1))
    fastset_10k = Enum.reduce(data_10k, FastSetNif.new(), &FastSetNif.add(&2, &1))
    fastset_100k = Enum.reduce(data_100k, FastSetNif.new(), &FastSetNif.add(&2, &1))

    mapset_1k = MapSet.new(data_1k)
    mapset_10k = MapSet.new(data_10k)
    mapset_100k = MapSet.new(data_100k)

    # Size operation benchmark
    IO.puts("\n--- Size Operation ---")
    Benchee.run(
      %{
        "FastSetNif.size (1K)" => fn -> FastSetNif.size(fastset_1k) end,
        "MapSet.size (1K)" => fn -> MapSet.size(mapset_1k) end,
        # "FastSetNif.size (10K)" => fn -> FastSetNif.size(fastset_10k) end,
        # "MapSet.size (10K)" => fn -> MapSet.size(mapset_10k) end,
        # "FastSetNif.size (100K)" => fn -> FastSetNif.size(fastset_100k) end,
        # "MapSet.size (100K)" => fn -> MapSet.size(mapset_100k) end
      },
      [time: 5, warmup: 1]
    )

    # Membership check benchmark
    IO.puts("\n--- Membership Check ---")
    test_elements_1k = Enum.take_random(data_1k, 100)
    test_elements_10k = Enum.take_random(data_10k, 100)
    test_elements_100k = Enum.take_random(data_100k, 100)

    Benchee.run(
      %{
        "FastSetNif.member? (1K)" => fn ->
          Enum.each(test_elements_1k, fn element ->
            fastset_1k.data |> Enum.member?(element)
          end)
        end,
        "MapSet.member? (1K)" => fn ->
          Enum.each(test_elements_1k, fn element ->
            MapSet.member?(mapset_1k, element)
          end)
        end,
        "FastSetNif.member? (10K)" => fn ->
          Enum.each(test_elements_10k, fn element ->
            fastset_10k.data |> Enum.member?(element)
          end)
        end,
        "MapSet.member? (10K)" => fn ->
          Enum.each(test_elements_10k, fn element ->
            MapSet.member?(mapset_10k, element)
          end)
        end,
        "FastSetNif.member? (100K)" => fn ->
          Enum.each(test_elements_100k, fn element ->
            fastset_100k.data |> Enum.member?(element)
          end)
        end,
        "MapSet.member? (100K)" => fn ->
          Enum.each(test_elements_100k, fn element ->
            MapSet.member?(mapset_100k, element)
          end)
        end
      },
      [time: 5, warmup: 1]
    )

    # Add operation benchmark
    IO.puts("\n--- Add Operation ---")
    new_elements = Enum.map(1..100, &"new_element_#{&1}")

    Benchee.run(
      %{
        "FastSetNif.add (1K)" => fn ->
          Enum.reduce(new_elements, fastset_1k, &FastSetNif.add(&2, &1))
        end,
        "MapSet.put (1K)" => fn ->
          Enum.reduce(new_elements, mapset_1k, &MapSet.put(&2, &1))
        end,
        "FastSetNif.add (10K)" => fn ->
          Enum.reduce(new_elements, fastset_10k, &FastSetNif.add(&2, &1))
        end,
        "MapSet.put (10K)" => fn ->
          Enum.reduce(new_elements, mapset_10k, &MapSet.put(&2, &1))
        end,
        "FastSetNif.add (100K)" => fn ->
          Enum.reduce(new_elements, fastset_100k, &FastSetNif.add(&2, &1))
        end,
        "MapSet.put (100K)" => fn ->
          Enum.reduce(new_elements, mapset_100k, &MapSet.put(&2, &1))
        end
      },
      [time: 5, warmup: 1]
    )

    # To list conversion benchmark
    IO.puts("\n--- To List Conversion ---")
    Benchee.run(
      %{
        "FastSetNif.to_list (1K)" => fn -> FastSetNif.to_list(fastset_1k) end,
        "MapSet.to_list (1K)" => fn -> MapSet.to_list(mapset_1k) end,
        "FastSetNif.to_list (10K)" => fn -> FastSetNif.to_list(fastset_10k) end,
        "MapSet.to_list (10K)" => fn -> MapSet.to_list(mapset_10k) end,
        "FastSetNif.to_list (100K)" => fn -> FastSetNif.to_list(fastset_100k) end,
        "MapSet.to_list (100K)" => fn -> MapSet.to_list(mapset_100k) end
      },
      [time: 5, warmup: 1]
    )

    {fastset_1k, fastset_10k, fastset_100k, mapset_1k, mapset_10k, mapset_100k}
  end

  # Benchmark: Set operations
  def benchmark_set_operations(fastset_1k, fastset_10k, fastset_100k, mapset_1k, mapset_10k, mapset_100k) do
    IO.puts("\n" <> String.duplicate("=", 80))
    IO.puts("SET OPERATIONS BENCHMARK")
    IO.puts(String.duplicate("=", 80))

    # Create second sets for operations
    data_1k_2 = generate_string_data(1_000)
    data_10k_2 = generate_string_data(10_000)
    data_100k_2 = generate_string_data(100_000)

    fastset_1k_2 = Enum.reduce(data_1k_2, FastSetNif.new(), &FastSetNif.add(&2, &1))
    fastset_10k_2 = Enum.reduce(data_10k_2, FastSetNif.new(), &FastSetNif.add(&2, &1))
    fastset_100k_2 = Enum.reduce(data_100k_2, FastSetNif.new(), &FastSetNif.add(&2, &1))

    mapset_1k_2 = MapSet.new(data_1k_2)
    mapset_10k_2 = MapSet.new(data_10k_2)
    mapset_100k_2 = MapSet.new(data_100k_2)

    # Union operation benchmark
    IO.puts("\n--- Union Operation ---")
    Benchee.run(
      %{
        "FastSetNif.union (1K)" => fn -> FastSetNif.union(fastset_1k, fastset_1k_2) end,
        "MapSet.union (1K)" => fn -> MapSet.union(mapset_1k, mapset_1k_2) end,
        "FastSetNif.union (10K)" => fn -> FastSetNif.union(fastset_10k, fastset_10k_2) end,
        "MapSet.union (10K)" => fn -> MapSet.union(mapset_10k, mapset_10k_2) end,
        "FastSetNif.union (100K)" => fn -> FastSetNif.union(fastset_100k, fastset_100k_2) end,
        "MapSet.union (100K)" => fn -> MapSet.union(mapset_100k, mapset_100k_2) end
      },
      [time: 5, warmup: 1]
    )

    # Intersection operation benchmark
    IO.puts("\n--- Intersection Operation ---")
    Benchee.run(
      %{
        "FastSetNif.intersection (1K)" => fn -> FastSetNif.intersection(fastset_1k, fastset_1k_2) end,
        "MapSet.intersection (1K)" => fn -> MapSet.intersection(mapset_1k, mapset_1k_2) end,
        "FastSetNif.intersection (10K)" => fn -> FastSetNif.intersection(fastset_10k, fastset_10k_2) end,
        "MapSet.intersection (10K)" => fn -> MapSet.intersection(mapset_10k, mapset_10k_2) end,
        "FastSetNif.intersection (100K)" => fn -> FastSetNif.intersection(fastset_100k, fastset_100k_2) end,
        "MapSet.intersection (100K)" => fn -> MapSet.intersection(mapset_100k, mapset_100k_2) end
      },
      [time: 5, warmup: 1]
    )

    # Difference operation benchmark
    IO.puts("\n--- Difference Operation ---")
    Benchee.run(
      %{
        "FastSetNif.difference (1K)" => fn -> FastSetNif.difference(fastset_1k, fastset_1k_2) end,
        "MapSet.difference (1K)" => fn -> MapSet.difference(mapset_1k, mapset_1k_2) end,
        "FastSetNif.difference (10K)" => fn -> FastSetNif.difference(fastset_10k, fastset_10k_2) end,
        "MapSet.difference (10K)" => fn -> MapSet.difference(mapset_10k, mapset_10k_2) end,
        "FastSetNif.difference (100K)" => fn -> FastSetNif.difference(fastset_100k, fastset_100k_2) end,
        "MapSet.difference (100K)" => fn -> MapSet.difference(mapset_100k, mapset_100k_2) end
      },
      [time: 5, warmup: 1]
    )
  end

  # Benchmark: Data type comparison
  def benchmark_data_types do
    IO.puts("\n" <> String.duplicate("=", 80))
    IO.puts("DATA TYPE COMPARISON BENCHMARK")
    IO.puts(String.duplicate("=", 80))

    # Test with different data types
    string_data = generate_string_data(10_000)
    numeric_data = generate_numeric_data(10_000)
    mixed_data = generate_mixed_data(10_000)

    IO.puts("\n--- String Data (10K elements) ---")
    Benchee.run(
      %{
        "FastSetNif (string)" => fn ->
          Enum.reduce(string_data, FastSetNif.new(), &FastSetNif.add(&2, &1))
        end,
        "MapSet (string)" => fn ->
          MapSet.new(string_data)
        end
      },
      [time: 5, warmup: 1]
    )

    IO.puts("\n--- Numeric Data (10K elements) ---")
    Benchee.run(
      %{
        "FastSetNif (numeric)" => fn ->
          Enum.reduce(numeric_data, FastSetNif.new(), &FastSetNif.add(&2, &1))
        end,
        "MapSet (numeric)" => fn ->
          MapSet.new(numeric_data)
        end
      },
      [time: 5, warmup: 1]
    )

    IO.puts("\n--- Mixed Data (10K elements) ---")
    Benchee.run(
      %{
        "FastSetNif (mixed)" => fn ->
          Enum.reduce(mixed_data, FastSetNif.new(), &FastSetNif.add(&2, &1))
        end,
        "MapSet (mixed)" => fn ->
          MapSet.new(mixed_data)
        end
      },
      [time: 5, warmup: 1]
    )
  end

  # Memory usage benchmark
  def benchmark_memory_usage do
    IO.puts("\n" <> String.duplicate("=", 80))
    IO.puts("MEMORY USAGE BENCHMARK")
    IO.puts(String.duplicate("=", 80))

    # Test memory usage with different sizes
    sizes = [1_000, 10_000, 100_000]

    Enum.each(sizes, fn size ->
      IO.puts("\n--- #{size} elements ---")

      data = generate_string_data(size)

      # Force garbage collection before measurement
      :erlang.garbage_collect()

      # Measure memory before
      memory_before = :erlang.memory(:total)

      # Create FastSetNif
      fastset = Enum.reduce(data, FastSetNif.new(), &FastSetNif.add(&2, &1))
      fastset_memory = :erlang.memory(:total) - memory_before

      # Force garbage collection
      :erlang.garbage_collect()

      # Measure memory before MapSet
      memory_before = :erlang.memory(:total)

      # Create MapSet
      mapset = MapSet.new(data)
      mapset_memory = :erlang.memory(:total) - memory_before

      # Force garbage collection
      :erlang.garbage_collect()

      IO.puts("FastSetNif: #{fastset_memory} bytes")
      IO.puts("MapSet: #{mapset_memory} bytes")
      diff = fastset_memory - mapset_memory
      sign = if diff >= 0, do: "+", else: ""
      IO.puts("Difference: #{sign}#{diff} bytes")
      ratio = fastset_memory / mapset_memory
      IO.puts("Ratio: #{Float.round(ratio, 2)}x")

      # Clean up
      fastset = nil
      mapset = nil
      :erlang.garbage_collect()
    end)
  end

  # Run all benchmarks
  def run_all_benchmarks do
    IO.puts("🚀 FASTSET VS MAPSET BENCHMARK SUITE (BENCHEE)")
    IO.puts(String.duplicate("=", 80))

    # Run benchmarks
    benchmark_set_creation()
    {fs1k, fs10k, fs100k, ms1k, ms10k, ms100k} = benchmark_basic_operations()
    benchmark_set_operations(fs1k, fs10k, fs100k, ms1k, ms10k, ms100k)
    benchmark_data_types()
    benchmark_memory_usage()

    IO.puts("\n" <> String.duplicate("=", 80))
    IO.puts("BENCHMARK COMPLETED!")
    IO.puts(String.duplicate("=", 80))
  end

  # Run specific benchmark
  def run_specific_benchmark(benchmark_name) do
    case benchmark_name do
      "creation" -> benchmark_set_creation()
      "basic" ->
        {fs1k, fs10k, fs100k, ms1k, ms10k, ms100k} = benchmark_basic_operations()
        {fs1k, fs10k, fs100k, ms1k, ms10k, ms100k}
      "operations" ->
        {fs1k, fs10k, fs100k, ms1k, ms10k, ms100k} = benchmark_basic_operations()
        benchmark_set_operations(fs1k, fs10k, fs100k, ms1k, ms10k, ms100k)
      "types" -> benchmark_data_types()
      "memory" -> benchmark_memory_usage()
      _ ->
        IO.puts("Unknown benchmark: #{benchmark_name}")
        IO.puts("Available benchmarks: creation, basic, operations, types, memory")
    end
  end
end
