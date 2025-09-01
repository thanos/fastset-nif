defmodule FastSetNifTest do
  use ExUnit.Case
  doctest FastSetNif

  # Helper function to check membership since we don't have member? yet
  defp contains?(set, element) do
    set.data |> Enum.member?(element)
  end

  test "new/0 creates a new set" do
    set = FastSetNif.new()
    assert is_map(set)
    assert Map.has_key?(set, :data)
    assert set.data == []
  end

  test "size/1 returns 0 for new set" do
    set = FastSetNif.new()
    assert FastSetNif.size(set) == 0
  end

  test "add/2 adds element to set and returns updated set" do
    set = FastSetNif.new()
    assert FastSetNif.size(set) == 0
    assert not contains?(set, "test")

    # Add element
    updated_set = FastSetNif.add(set, "test")
    assert is_map(updated_set)
    assert Map.has_key?(updated_set, :data)
    assert FastSetNif.size(updated_set) == 1
    assert contains?(updated_set, "test")

    # Verify original set is unchanged (immutable behavior)
    assert FastSetNif.size(set) == 0
    assert not contains?(set, "test")
  end

  test "add/2 handles multiple elements" do
    set = FastSetNif.new()

    # Add multiple elements
    set = FastSetNif.add(set, "first")
    set = FastSetNif.add(set, "second")
    set = FastSetNif.add(set, "third")

    assert FastSetNif.size(set) == 3
    assert contains?(set, "first")
    assert contains?(set, "second")
    assert contains?(set, "third")
    assert not contains?(set, "missing")
  end

  test "add/2 handles duplicate elements (no duplicates)" do
    set = FastSetNif.new()
    set = FastSetNif.add(set, "test")
    set = FastSetNif.add(set, "test")  # Add same element again

    assert FastSetNif.size(set) == 1
    assert contains?(set, "test")
  end

  test "to_list/1 converts set to list" do
    set = FastSetNif.new()
    set = FastSetNif.add(set, "first")
    set = FastSetNif.add(set, "second")

    list = FastSetNif.to_list(set)
    assert is_list(list)
    assert length(list) == 2
    assert "first" in list
    assert "second" in list
  end

  test "union/2 combines elements from both sets" do
    set1 = FastSetNif.new()
    set1 = FastSetNif.add(set1, "a")
    set1 = FastSetNif.add(set1, "b")

    set2 = FastSetNif.new()
    set2 = FastSetNif.add(set2, "b")
    set2 = FastSetNif.add(set2, "c")

    union_set = FastSetNif.union(set1, set2)
    assert is_map(union_set)
    assert Map.has_key?(union_set, :data)
    assert FastSetNif.size(union_set) == 3
    assert contains?(union_set, "a")
    assert contains?(union_set, "b")
    assert contains?(union_set, "c")
  end

  test "union/2 handles empty sets" do
    empty_set = FastSetNif.new()
    set_with_elements = FastSetNif.new()
    set_with_elements = FastSetNif.add(set_with_elements, "test")

    # Union with empty set
    result1 = FastSetNif.union(empty_set, set_with_elements)
    assert FastSetNif.size(result1) == 1
    assert contains?(result1, "test")

    # Union of two empty sets
    result2 = FastSetNif.union(empty_set, empty_set)
    assert FastSetNif.size(result2) == 0
  end

  test "intersection/2 finds common elements" do
    set1 = FastSetNif.new()
    set1 = FastSetNif.add(set1, "a")
    set1 = FastSetNif.add(set1, "b")
    set1 = FastSetNif.add(set1, "c")

    set2 = FastSetNif.new()
    set2 = FastSetNif.add(set2, "b")
    set2 = FastSetNif.add(set2, "c")
    set2 = FastSetNif.add(set2, "d")

    intersection_set = FastSetNif.intersection(set1, set2)
    assert is_map(intersection_set)
    assert Map.has_key?(intersection_set, :data)
    assert FastSetNif.size(intersection_set) == 2
    assert contains?(intersection_set, "b")
    assert contains?(intersection_set, "c")
    assert not contains?(intersection_set, "a")
    assert not contains?(intersection_set, "d")
  end

  test "intersection/2 handles no common elements" do
    set1 = FastSetNif.new()
    set1 = FastSetNif.add(set1, "a")
    set1 = FastSetNif.add(set1, "b")

    set2 = FastSetNif.new()
    set2 = FastSetNif.add(set2, "c")
    set2 = FastSetNif.add(set2, "d")

    intersection_set = FastSetNif.intersection(set1, set2)
    assert FastSetNif.size(intersection_set) == 0
  end

  test "difference/2 removes elements from first set" do
    set1 = FastSetNif.new()
    set1 = FastSetNif.add(set1, "a")
    set1 = FastSetNif.add(set1, "b")
    set1 = FastSetNif.add(set1, "c")

    set2 = FastSetNif.new()
    set2 = FastSetNif.add(set2, "b")
    set2 = FastSetNif.add(set2, "d")

    difference_set = FastSetNif.difference(set1, set2)
    assert is_map(difference_set)
    assert Map.has_key?(difference_set, :data)
    assert FastSetNif.size(difference_set) == 2
    assert contains?(difference_set, "a")
    assert contains?(difference_set, "c")
    assert not contains?(difference_set, "b")
    assert not contains?(difference_set, "d")
  end

  test "difference/2 handles empty second set" do
    set1 = FastSetNif.new()
    set1 = FastSetNif.add(set1, "a")
    set1 = FastSetNif.add(set1, "b")

    empty_set = FastSetNif.new()

    difference_set = FastSetNif.difference(set1, empty_set)
    assert FastSetNif.size(difference_set) == 2
    assert contains?(difference_set, "a")
    assert contains?(difference_set, "b")
  end

  test "set operations maintain immutability" do
    original_set = FastSetNif.new()
    original_set = FastSetNif.add(original_set, "test")

    # Test add immutability
    new_set = FastSetNif.add(original_set, "new")
    assert FastSetNif.size(original_set) == 1
    assert FastSetNif.size(new_set) == 2
    assert contains?(new_set, "new")

    # Test union immutability
    other_set = FastSetNif.new()
    other_set = FastSetNif.add(other_set, "other")

    union_set = FastSetNif.union(original_set, other_set)
    assert FastSetNif.size(original_set) == 1
    assert FastSetNif.size(other_set) == 1
    assert FastSetNif.size(union_set) == 2
  end

  test "set operations with large sets" do
    set1 = FastSetNif.new()
    set2 = FastSetNif.new()

    # Add many elements to set1
    set1 = Enum.reduce(1..100, set1, fn i, acc ->
      FastSetNif.add(acc, "element_#{i}")
    end)

    # Add some overlapping elements to set2
    set2 = Enum.reduce(50..150, set2, fn i, acc ->
      FastSetNif.add(acc, "element_#{i}")
    end)

    assert FastSetNif.size(set1) == 100
    assert FastSetNif.size(set2) == 101

    # Test union
    union_set = FastSetNif.union(set1, set2)
    assert FastSetNif.size(union_set) == 150

    # Test intersection
    intersection_set = FastSetNif.intersection(set1, set2)
    assert FastSetNif.size(intersection_set) == 51  # 50 to 100 inclusive

    # Test difference
    difference_set = FastSetNif.difference(set1, set2)
    assert FastSetNif.size(difference_set) == 49  # 1 to 49
  end

  test "set operations preserve element uniqueness" do
    set = FastSetNif.new()

    # Add same element multiple times
    set = FastSetNif.add(set, "duplicate")
    set = FastSetNif.add(set, "duplicate")
    set = FastSetNif.add(set, "duplicate")

    # Should only have one instance
    assert FastSetNif.size(set) == 1
    assert contains?(set, "duplicate")
  end
end
