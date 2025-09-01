map_set_a = MapSet.new(1..10000 |> Enum.map(& "#{&1}"))
map_set_b = MapSet.new(5000..15_000 |> Enum.map(& "#{&1}"))
fastset_a = Enum.reduce(1..10000 , FastSetNif.new(), & FastSetNif.add(&2, "#{&1}"))
fastset_b = Enum.reduce(5000..15_000, FastSetNif.new(), & FastSetNif.add(&2, "#{&1}"))


Benchee.run(
  %{
    "MapSet.intersection" => fn  -> MapSet.intersection(map_set_a, map_set_b) end,
    "FastSetNif.intersection" => fn  -> FastSetNif.intersection(fastset_a, fastset_b) end,
  },
  warmup: 1,
  time: 5,
  memory_time: 2,
  reduction_time: 2
)
