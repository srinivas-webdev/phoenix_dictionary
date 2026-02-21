defmodule ColorBucket do
  use Agent

  @doc """
  Starts a new bucket.

  All options are forwarded to `Agent.start_link/2`.
  """
  def start_link(initial_value) do
    Agent.start_link(fn -> initial_value end)
  end

  @doc """
  Gets a value from the `bucket` by `key`.
  """
  def get(pid) do
    Agent.get(pid, fn x -> x end)
  end

  @doc """
  Puts the `value` for the given `key` in the `bucket`.
  """
  def put(pid, value) do
    Agent.update(pid, fn _x -> value end)
  end
end
