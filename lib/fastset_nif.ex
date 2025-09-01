defmodule FastSetNif do
  use Rustler,
    otp_app: :fastset_nif,
    crate: :fastset_nif

  @moduledoc """
  FastSetNif is an Elixir module that provides fast set operations through Rust NIFs.

  This module uses Rust's standard library HashSet for high-performance set operations,
  providing a familiar API similar to Elixir's MapSet but with native performance.
  """

  @doc """
  Creates a new empty set.

  Returns a new FastSetNif.Set struct.
  """
  def new, do: FastSetNif.new()

  @doc """
  Adds an element to the set.

  ## Parameters
    - set: The FastSetNif.Set struct
    - element: The element to add (string)

  Returns the updated set.
  """
  def add(set, element), do: FastSetNif.add(set, element)

  # @doc """
  # Checks if an element exists in the set.

  # ## Parameters
  #   - set: The FastSetNif.Set struct
  #   - element: The element to check (string)

  # Returns `true` if the element exists, `false` otherwise.
  # """
  # def member?(set, element), do: FastSetNif.member(set, element)

  @doc """
  Gets the size of the set.

  ## Parameters
    - set: The FastSetNif.Set struct

  Returns the number of elements in the set.
  """
  def size(set), do: FastSetNif.size(set)

  @doc """
  Converts the set to a list.

  ## Parameters
    - set: The FastSetNif.Set struct

  Returns a list containing all elements in the set.
  """
  def to_list(set), do: FastSetNif.to_list(set)

  @doc """
  Performs a union of two sets.

  ## Parameters
    - set1: The first FastSetNif.Set struct
    - set2: The second FastSetNif.Set struct

  Returns a new set containing all elements from both sets.
  """
  def union(set1, set2), do: FastSetNif.union(set1, set2)

  @doc """
  Performs an intersection of two sets.

  ## Parameters
    - set1: The first FastSetNif.Set struct
    - set2: The second FastSetNif.Set struct

  Returns a new set containing only elements present in both sets.
  """
  def intersection(set1, set2), do: FastSetNif.intersection(set1, set2)

  @doc """
  Performs a difference of two sets (set1 - set2).

  ## Parameters
    - set1: The first FastSetNif.Set struct
    - set2: The second FastSetNif.Set struct

  Returns a new set containing elements from set1 that are not in set2.
  """
  def difference(set1, set2), do: FastSetNif.difference(set1, set2)
end
