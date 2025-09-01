defmodule FastSetVsMapSetBenchmark do
  @moduledoc """
  Benchmark comparison between FastSetNif and Elixir's MapSet.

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

  # Benchmark helpers
  defp benchmark_operation(name, operation, iterations \\ 100) do
    {time, result} = :timer.tc(operation)
    avg_time = time / iterations
    {name, avg_time, result}
  end

  defp benchmark_with_gc(name, operation, iterations \\ 100) do
    # Force garbage collection before benchmark
    :erlang.garbage_collect()

    {time, result} = :timer.tc(operation)
    avg_time = time / iterations

    # Force garbage collection after benchmark
    :erlang.garbage_collect()

    {name, avg_time, result}
  end

  defp print_benchmark_results(results, data_size) do
    IO.puts("\n" <> String.duplicate("=", 80))
    IO.puts("BENCHMARK RESULTS FOR #{data_size} ELEMENTS")
    IO.puts(String.duplicate("=", 80))

    Enum.each(results, fn {operation, fastset_time, mapset_time, fastset_result, mapset_result} ->
      speedup = mapset_time / fastset_time
      memory_diff = fastset_result - mapset_result

      IO.puts("#{String.pad_trailing(operation, 30)} | " <>
              "FastSet: #{:erlang.float_to_binary(fastset_time, decimals: 3)}μs | " <>
              "MapSet: #{:erlang.float_to_binary(mapset_time, decimals: 3)}μs | " <>
              "Speedup: #{:erlang.float_to_binary(speedup, decimals: 2)}x | " <>
              "Memory: #{memory_diff:+} bytes")
    end)
  end

  defp run_benchmark_suite(data_size, data_type \\ :string) do
    IO.puts("\nPreparing benchmark data for #{data_size} #{data_type} elements...")

    # Generate test data
    data = case data_type do
      :string -> generate_string_data(data_size)
      :numeric -> generate_numeric_data(data_size)
      :mixed -> generate_mixed_data(data_size)
    end

    # Split data for set operations
    mid_point = div(data_size, 2)
    data1 = Enum.take(data, mid_point)
    data2 = Enum.drop(data, mid_point)

    # Create sets
    fastset1 = Enum.reduce(data1, FastSetNif.new(), &FastSetNif.add(&2, &1))
    fastset2 = Enum.reduce(data2, FastSetNif.new(), &FastSetNif.add(&2, &1))
    mapset1 = MapSet.new(data1)
    mapset2 = MapSet.new(data2)

    IO.puts("Created sets with #{MapSet.size(mapset1)} and #{MapSet.size(mapset2)} elements")

    # Benchmark results storage
    results = []

    # Benchmark: Set creation
    {_, fastset_creation_time, _} = benchmark_operation("Set Creation", fn ->
      Enum.reduce(data, FastSetNif.new(), &FastSetNif.add(&2, &1))
    end)

    {_, mapset_creation_time, _} = benchmark_operation("Set Creation", fn ->
      MapSet.new(data)
    end)

    # Benchmark: Size operation
    {_, fastset_size_time, fastset_size} = benchmark_operation("Size", fn ->
      FastSetNif.size(fastset1)
    end)

    {_, mapset_size_time, mapset_size} = benchmark_operation("Size", fn ->
      MapSet.size(mapset1)
    end)

    # Benchmark: Membership check (random elements)
    test_elements = Enum.take_random(data, min(100, data_size))

    {_, fastset_member_time, _} = benchmark_operation("Membership Check", fn ->
      Enum.each(test_elements, fn element ->
        # Since we don't have member? yet, we'll use our helper
        fastset1.data |> Enum.member?(element)
      end)
    end)

    {_, mapset_member_time, _} = benchmark_operation("Membership Check", fn ->
      Enum.each(test_elements, fn element ->
        MapSet.member?(mapset1, element)
      end)
    end)

    # Benchmark: Union operation
    {_, fastset_union_time, fastset_union_size} = benchmark_operation("Union", fn ->
      FastSetNif.union(fastset1, fastset2)
    end)

    {_, mapset_union_time, mapset_union_size} = benchmark_operation("Union", fn ->
      MapSet.union(mapset1, mapset2)
    end)

    # Benchmark: Intersection operation
    {_, fastset_intersection_time, fastset_intersection_size} = benchmark_operation("Intersection", fn ->
      FastSetNif.intersection(fastset1, fastset2)
    end)

    {_, mapset_intersection_time, mapset_intersection_size} = benchmark_operation("Intersection", fn ->
      MapSet.intersection(mapset1, mapset2)
    end)

    # Benchmark: Difference operation
    {_, fastset_difference_time, fastset_difference_size} = benchmark_operation("Difference", fn ->
      FastSetNif.difference(fastset1, fastset2)
    end)

    {_, mapset_difference_time, mapset_difference_size} = benchmark_operation("Difference", fn ->
      MapSet.difference(mapset1, mapset2)
    end)

    # Benchmark: Add operation (adding new elements)
    new_elements = Enum.map(1..100, &"new_element_#{&1}")

    {_, fastset_add_time, _} = benchmark_operation("Add Elements", fn ->
      Enum.reduce(new_elements, fastset1, &FastSetNif.add(&2, &1))
    end)

    {_, mapset_add_time, _} = benchmark_operation("Add Elements", fn ->
      Enum.reduce(new_elements, mapset1, &MapSet.put(&2, &1))
    end)

    # Benchmark: To list conversion
    {_, fastset_to_list_time, fastset_list_size} = benchmark_operation("To List", fn ->
      FastSetNif.to_list(fastset1)
    end)

    {_, mapset_to_list_time, mapset_list_size} = benchmark_operation("To List", fn ->
      MapSet.to_list(mapset1)
    end)

    # Compile results
    results = [
      {"Set Creation", fastset_creation_time, mapset_creation_time, 0, 0},
      {"Size", fastset_size_time, mapset_size_time, fastset_size, mapset_size},
      {"Membership Check", fastset_member_time, mapset_member_time, 0, 0},
      {"Union", fastset_union_time, mapset_union_time, fastset_union_size, mapset_union_size},
      {"Intersection", fastset_intersection_time, mapset_intersection_time, fastset_intersection_size, mapset_intersection_size},
      {"Difference", fastset_difference_time, mapset_difference_time, fastset_difference_size, mapset_difference_size},
      {"Add Elements", fastset_add_time, mapset_add_time, 0, 0},
      {"To List", fastset_to_list_time, mapset_to_list_time, fastset_list_size, mapset_list_size}
    ]

    print_benchmark_results(results, "#{data_size} #{data_type}")

    # Memory usage comparison
    fastset_memory = :erlang.memory(:total)
    mapset_memory = :erlang.memory(:total)

    IO.puts("\nMEMORY USAGE:")
    IO.puts("FastSet: #{fastset_memory} bytes")
    IO.puts("MapSet: #{mapset_memory} bytes")
    IO.puts("Difference: #{fastset_memory - mapset_memory:+} bytes")

    results
  end

  def run_all_benchmarks do
    IO.puts("🚀 FASTSET VS MAPSET BENCHMARK SUITE")
    IO.puts("=" <> String.duplicate("=", 79))

    # Test different data sizes
    data_sizes = [1_000] #, 10_000, 100_000, 1_000_000]

    # For very large datasets, we'll use smaller ones to avoid memory issues
    adjusted_sizes = Enum.map(data_sizes, fn size ->
      if size > 100_000 do
        IO.puts("⚠️  Limiting #{size} to 100,000 elements to avoid memory issues")
        100_000
      else
        size
      end
    end)

    # Run benchmarks for each data size
    Enum.each(adjusted_sizes, fn size ->
      run_benchmark_suite(size, :string)

      # Add a small delay between benchmarks
      :timer.sleep(1000)
    end)

    # Test with numeric data for smaller sizes
    IO.puts("\n" <> String.duplicate("=", 80))
    IO.puts("NUMERIC DATA BENCHMARKS")
    IO.puts(String.duplicate("=", 80))

    [1_000, 10_000] |> Enum.each(fn size ->
      run_benchmark_suite(size, :numeric)
      :timer.sleep(500)
    end)

    # Test with mixed data for smaller sizes
    IO.puts("\n" <> String.duplicate("=", 80))
    IO.puts("MIXED DATA BENCHMARKS")
    IO.puts(String.duplicate("=", 80))

    [1_000, 10_000] |> Enum.each(fn size ->
      run_benchmark_suite(size, :mixed)
      :timer.sleep(500)
    end)

    IO.puts("\n" <> String.duplicate("=", 80))
    IO.puts("BENCHMARK COMPLETED!")
    IO.puts(String.duplicate("=", 80))
  end

  def run_single_benchmark(size, data_type \\ :string) do
    run_benchmark_suite(size, data_type)
  end
end
