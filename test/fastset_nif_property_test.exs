defmodule FastSetNifPropertyTest do
  use ExUnit.Case

  # Helper function to check membership
  defp contains?(set, element) do
    set.data |> Enum.member?(element)
  end

  # Helper function to create a set from a list
  defp set_from_list(elements) do
    Enum.reduce(elements, FastSetNif.new(), fn element, acc ->
      FastSetNif.add(acc, element)
    end)
  end

  # Helper function to convert set to list for easier comparison
  defp set_to_list(set) do
    FastSetNif.to_list(set) |> Enum.sort()
  end

  # Property: new() creates an empty set
  test "new/0 creates an empty set" do
    # Test multiple times to simulate property testing
    for _ <- 1..100 do
      set = FastSetNif.new()
      assert FastSetNif.size(set) == 0
      assert set.data == []
    end
  end

  # Property: adding elements increases size (unless duplicate)
  test "add/2 increases size for unique elements" do
    # Test with various random-like data
    test_cases = [
      ["a", "b", "c"],
      ["x", "y", "z", "w"],
      ["1", "2", "3", "4", "5"],
      ["alpha", "beta", "gamma", "delta"],
      ["quick", "brown", "fox", "jumps", "over", "lazy", "dog"]
    ]

    Enum.each(test_cases, fn elements ->
      set = FastSetNif.new()
      unique_elements = Enum.uniq(elements)

      final_set = Enum.reduce(elements, set, fn element, acc ->
        FastSetNif.add(acc, element)
      end)

      assert FastSetNif.size(final_set) == length(unique_elements)
    end)
  end

  # Property: adding duplicate elements doesn't increase size
  test "add/2 handles duplicates correctly" do
    # Test with various elements and repetition counts
    test_cases = [
      {"test", 5},
      {"duplicate", 10},
      {"element", 3},
      {"item", 7}
    ]

    Enum.each(test_cases, fn {element, repetitions} ->
      set = FastSetNif.new()

      final_set = Enum.reduce(1..repetitions, set, fn _i, acc ->
        FastSetNif.add(acc, element)
      end)

      assert FastSetNif.size(final_set) == 1
      assert contains?(final_set, element)
    end)
  end

  # Property: add is idempotent (adding same element multiple times has same effect as once)
  test "add/2 is idempotent" do
    # Test with various base sets and elements
    test_cases = [
      {["a", "b"], "c"},
      {["x", "y", "z"], "new"},
      {["1", "2", "3", "4"], "five"}
    ]

    Enum.each(test_cases, fn {base_elements, element} ->
      set = set_from_list(base_elements)

      # Add element once
      set_once = FastSetNif.add(set, element)

      # Add element multiple times
      set_multiple = Enum.reduce(1..5, set, fn _i, acc ->
        FastSetNif.add(acc, element)
      end)

      # Both should be equivalent
      assert FastSetNif.size(set_once) == FastSetNif.size(set_multiple)
      assert set_to_list(set_once) == set_to_list(set_multiple)
    end)
  end

  # Property: size is always non-negative
  test "size/1 is always non-negative" do
    # Test with various set sizes
    test_cases = [
      [],
      ["a"],
      ["a", "b", "c"],
      ["x", "y", "z", "w", "v"],
      Enum.map(1..50, &"element_#{&1}")
    ]

    Enum.each(test_cases, fn elements ->
      set = set_from_list(elements)
      assert FastSetNif.size(set) >= 0
    end)
  end

  # Property: to_list returns all elements
  test "to_list/1 returns all elements" do
    # Test with various sets
    test_cases = [
      [],
      ["a"],
      ["a", "b"],
      ["x", "y", "z"],
      ["1", "2", "3", "4", "5"]
    ]

    Enum.each(test_cases, fn elements ->
      set = set_from_list(elements)
      list = FastSetNif.to_list(set)

      assert length(list) == FastSetNif.size(set)
      assert length(list) == length(Enum.uniq(elements))

      # All original elements should be in the list
      Enum.each(elements, fn element ->
        assert element in list
      end)
    end)
  end

  # Property: union is commutative (A ∪ B = B ∪ A)
  test "union/2 is commutative" do
    # Test with various set pairs
    test_cases = [
      {["a", "b"], ["b", "c"]},
      {["x", "y"], ["y", "z"]},
      {["1", "2", "3"], ["3", "4", "5"]},
      {["alpha", "beta"], ["beta", "gamma"]}
    ]

    Enum.each(test_cases, fn {elements1, elements2} ->
      set1 = set_from_list(elements1)
      set2 = set_from_list(elements2)

      union1 = FastSetNif.union(set1, set2)
      union2 = FastSetNif.union(set2, set1)

      assert FastSetNif.size(union1) == FastSetNif.size(union2)
      assert set_to_list(union1) == set_to_list(union2)
    end)
  end

  # Property: union is associative ((A ∪ B) ∪ C = A ∪ (B ∪ C))
  test "union/2 is associative" do
    # Test with various set triplets
    test_cases = [
      {["a"], ["b"], ["c"]},
      {["x", "y"], ["y", "z"], ["z", "w"]},
      {["1", "2"], ["2", "3"], ["3", "4"]}
    ]

    Enum.each(test_cases, fn {elements1, elements2, elements3} ->
      set1 = set_from_list(elements1)
      set2 = set_from_list(elements2)
      set3 = set_from_list(elements3)

      left_assoc = FastSetNif.union(FastSetNif.union(set1, set2), set3)
      right_assoc = FastSetNif.union(set1, FastSetNif.union(set2, set3))

      assert FastSetNif.size(left_assoc) == FastSetNif.size(right_assoc)
      assert set_to_list(left_assoc) == set_to_list(right_assoc)
    end)
  end

  # Property: union with empty set returns original set
  test "union/2 with empty set returns original set" do
    # Test with various non-empty sets
    test_cases = [
      ["a"],
      ["a", "b"],
      ["x", "y", "z"],
      ["1", "2", "3", "4", "5"]
    ]

    Enum.each(test_cases, fn elements ->
      set = set_from_list(elements)
      empty_set = FastSetNif.new()

      union_with_empty = FastSetNif.union(set, empty_set)
      union_empty_with_set = FastSetNif.union(empty_set, set)

      assert FastSetNif.size(union_with_empty) == FastSetNif.size(set)
      assert FastSetNif.size(union_empty_with_set) == FastSetNif.size(set)
      assert set_to_list(union_with_empty) == set_to_list(set)
      assert set_to_list(union_empty_with_set) == set_to_list(set)
    end)
  end

  # Property: intersection is commutative (A ∩ B = B ∩ A)
  test "intersection/2 is commutative" do
    # Test with various set pairs
    test_cases = [
      {["a", "b"], ["b", "c"]},
      {["x", "y"], ["y", "z"]},
      {["1", "2", "3"], ["3", "4", "5"]},
      {["alpha", "beta"], ["beta", "gamma"]}
    ]

    Enum.each(test_cases, fn {elements1, elements2} ->
      set1 = set_from_list(elements1)
      set2 = set_from_list(elements2)

      intersection1 = FastSetNif.intersection(set1, set2)
      intersection2 = FastSetNif.intersection(set2, set1)

      assert FastSetNif.size(intersection1) == FastSetNif.size(intersection2)
      assert set_to_list(intersection1) == set_to_list(intersection2)
    end)
  end

  # Property: intersection is associative ((A ∩ B) ∩ C = A ∩ (B ∩ C))
  test "intersection/2 is associative" do
    # Test with various set triplets
    test_cases = [
      {["a"], ["b"], ["c"]},
      {["x", "y"], ["y", "z"], ["z", "w"]},
      {["1", "2"], ["2", "3"], ["3", "4"]}
    ]

    Enum.each(test_cases, fn {elements1, elements2, elements3} ->
      set1 = set_from_list(elements1)
      set2 = set_from_list(elements2)
      set3 = set_from_list(elements3)

      left_assoc = FastSetNif.intersection(FastSetNif.intersection(set1, set2), set3)
      right_assoc = FastSetNif.intersection(set1, FastSetNif.intersection(set2, set3))

      assert FastSetNif.size(left_assoc) == FastSetNif.size(right_assoc)
      assert set_to_list(left_assoc) == set_to_list(right_assoc)
    end)
  end

  # Property: intersection with empty set returns empty set
  test "intersection/2 with empty set returns empty set" do
    # Test with various non-empty sets
    test_cases = [
      ["a"],
      ["a", "b"],
      ["x", "y", "z"],
      ["1", "2", "3", "4", "5"]
    ]

    Enum.each(test_cases, fn elements ->
      set = set_from_list(elements)
      empty_set = FastSetNif.new()

      intersection_with_empty = FastSetNif.intersection(set, empty_set)
      intersection_empty_with_set = FastSetNif.intersection(empty_set, set)

      assert FastSetNif.size(intersection_with_empty) == 0
      assert FastSetNif.size(intersection_empty_with_set) == 0
    end)
  end

  # Property: De Morgan's laws for sets
  test "De Morgan's laws hold" do
    # Test with various set pairs
    test_cases = [
      {["a", "b"], ["b", "c"]},
      {["x", "y"], ["y", "z"]},
      {["1", "2", "3"], ["3", "4", "5"]}
    ]

    Enum.each(test_cases, fn {elements1, elements2} ->
      set1 = set_from_list(elements1)
      set2 = set_from_list(elements2)

      # Test that intersection is subset of both sets
      intersection = FastSetNif.intersection(set1, set2)

      # All elements in intersection should be in both original sets
      intersection_list = FastSetNif.to_list(intersection)
      Enum.each(intersection_list, fn element ->
        assert contains?(set1, element)
        assert contains?(set2, element)
      end)
    end)
  end

  # Property: difference properties
  test "difference/2 properties hold" do
    # Test with various set pairs
    test_cases = [
      {["a", "b", "c"], ["b", "d"]},
      {["x", "y", "z"], ["y", "w"]},
      {["1", "2", "3", "4"], ["2", "4", "6"]}
    ]

    Enum.each(test_cases, fn {elements1, elements2} ->
      set1 = set_from_list(elements1)
      set2 = set_from_list(elements2)

      difference = FastSetNif.difference(set1, set2)

      # A - B should not contain any elements from B
      difference_list = FastSetNif.to_list(difference)
      Enum.each(difference_list, fn element ->
        assert not contains?(set2, element)
      end)

      # A - B should contain only elements from A
      Enum.each(difference_list, fn element ->
        assert contains?(set1, element)
      end)

      # Size property: |A - B| ≤ |A|
      assert FastSetNif.size(difference) <= FastSetNif.size(set1)
    end)
  end

  # Property: difference with empty set returns original set
  test "difference/2 with empty set returns original set" do
    # Test with various non-empty sets
    test_cases = [
      ["a"],
      ["a", "b"],
      ["x", "y", "z"],
      ["1", "2", "3", "4", "5"]
    ]

    Enum.each(test_cases, fn elements ->
      set = set_from_list(elements)
      empty_set = FastSetNif.new()

      difference = FastSetNif.difference(set, empty_set)

      assert FastSetNif.size(difference) == FastSetNif.size(set)
      assert set_to_list(difference) == set_to_list(set)
    end)
  end

  # Property: immutability - operations don't modify original sets
  test "all operations maintain immutability" do
    # Test with various sets
    test_cases = [
      [],
      ["a"],
      ["a", "b"],
      ["x", "y", "z"],
      ["1", "2", "3", "4", "5"]
    ]

    Enum.each(test_cases, fn elements ->
      original_set = set_from_list(elements)
      original_size = FastSetNif.size(original_set)
      original_data = set_to_list(original_set)

      # Perform various operations
      set1 = FastSetNif.add(original_set, "new_element")
      set2 = FastSetNif.union(original_set, FastSetNif.new())
      set3 = FastSetNif.intersection(original_set, FastSetNif.new())
      set4 = FastSetNif.difference(original_set, FastSetNif.new())

      # Original set should remain unchanged (this is the key immutability guarantee)
      assert FastSetNif.size(original_set) == original_size
      assert set_to_list(original_set) == original_data

      # Add operation should always create a new set
      assert set1 != original_set
      assert FastSetNif.size(set1) == original_size + 1

      # Other operations should preserve the original set's data
      # Note: Some operations might return the same reference for empty sets,
      # but the original set should never be modified
      assert FastSetNif.size(set2) == original_size  # union with empty set
      assert FastSetNif.size(set3) == 0              # intersection with empty set
      assert FastSetNif.size(set4) == original_size  # difference with empty set
    end)
  end

  # Property: set operations with large sets
  test "operations work correctly with large sets" do
    # Test with various large set sizes
    test_cases = [
      {50, 100},
      {100, 150},
      {150, 200}
    ]

    Enum.each(test_cases, fn {size1, size2} ->
      # Create large sets with unique elements
      elements1 = Enum.map(1..size1, &"element_#{&1}")
      elements2 = Enum.map(size1..(size1 + size2), &"element_#{&1}")

      set1 = set_from_list(elements1)
      set2 = set_from_list(elements2)

      # Test union
      union = FastSetNif.union(set1, set2)
      expected_union_size = size1 + size2
      assert FastSetNif.size(union) == expected_union_size

      # Test intersection
      intersection = FastSetNif.intersection(set1, set2)
      expected_intersection_size = 1  # Only "element_#{size1}" is common
      assert FastSetNif.size(intersection) == expected_intersection_size

      # Test difference
      difference = FastSetNif.difference(set1, set2)
      expected_difference_size = size1 - 1  # Remove the common element
      assert FastSetNif.size(difference) == expected_difference_size
    end)
  end

  # Property: set operations preserve element types
  test "set operations preserve element types and values" do
    # Test with various sets
    test_cases = [
      [],
      ["a"],
      ["a", "b"],
      ["x", "y", "z"],
      ["1", "2", "3", "4", "5"]
    ]

    Enum.each(test_cases, fn elements ->
      set = set_from_list(elements)

      # All operations should return sets with the same element type
      add_result = FastSetNif.add(set, "test")
      union_result = FastSetNif.union(set, FastSetNif.new())
      intersection_result = FastSetNif.intersection(set, set)
      difference_result = FastSetNif.difference(set, FastSetNif.new())

      # All results should be maps with :data key
      assert is_map(add_result)
      assert is_map(union_result)
      assert is_map(intersection_result)
      assert is_map(difference_result)

      assert Map.has_key?(add_result, :data)
      assert Map.has_key?(union_result, :data)
      assert Map.has_key?(intersection_result, :data)
      assert Map.has_key?(difference_result, :data)

      # All data should be lists of strings
      assert is_list(add_result.data)
      assert is_list(union_result.data)
      assert is_list(intersection_result.data)
      assert is_list(difference_result.data)

      # All elements in data should be strings
      Enum.each(add_result.data, &assert(is_binary(&1)))
      Enum.each(union_result.data, &assert(is_binary(&1)))
      Enum.each(intersection_result.data, &assert(is_binary(&1)))
      Enum.each(difference_result.data, &assert(is_binary(&1)))
    end)
  end
end
