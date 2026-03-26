defmodule Uuidv7Chrono do
  @moduledoc """
  Convert between dates/datetimes and UUIDv7 for time-based Ecto database queries.

  UUIDv7 encodes a Unix timestamp in its most significant bits, making primary keys
  naturally time-ordered. This library lets you generate UUIDv7 boundary values from
  dates or datetimes, so you can filter records by time using primary key comparisons
  — no extra `inserted_at` index needed:

      yesterday = Date.utc_today() |> Date.add(-1)

      from(u in User, where: u.id > ^Uuidv7Chrono.to_uuid(yesterday))

  It also extracts timestamps back out of existing UUIDv7 values.
  Both string UUIDs (`"019d2566-fe40-..."`) and raw 16-byte binary UUIDs are supported:

      Uuidv7Chrono.to_datetime("019d2566-fe40-7000-8000-000000000000")
      #=> ~U[2026-03-25 14:30:00.000Z]

  ## Database partitioning

  If your table is range-partitioned on a UUIDv7 primary key, these boundary
  values enable partition pruning — the database skips irrelevant partitions:

      from(o in Order,
        where: o.id >= ^Uuidv7Chrono.to_uuid(~D[2026-01-01])
          and o.id < ^Uuidv7Chrono.to_uuid(~D[2026-04-01])
      )

  ## Postgres-compatible aliases

  If you prefer names that mirror the `pg_uuidv7` Postgres extension:

      Uuidv7Chrono.uuid_generate_v7(~U[2026-03-25 14:30:00Z])
      Uuidv7Chrono.uuid_v7_to_timestamptz("019d2566-fe40-7000-8000-000000000000")
  """

  @doc """
  Converts a `Date` or `DateTime` to a UUIDv7 string.

  For `Date`, the time component is set to midnight UTC (00:00:00.000Z),
  producing the lowest possible UUIDv7 for that date.

  ## Examples

      iex> Uuidv7Chrono.to_uuid(~D[2026-03-25])
      "019d224a-7c00-7000-8000-000000000000"

      iex> Uuidv7Chrono.to_uuid(~U[2026-03-25 14:30:00.000Z])
      "019d2566-fe40-7000-8000-000000000000"
  """
  @spec to_uuid(Date.t() | DateTime.t()) :: String.t()
  def to_uuid(%Date{} = date) do
    date
    |> DateTime.new!(~T[00:00:00.000], "Etc/UTC")
    |> to_uuid()
  end

  def to_uuid(%DateTime{} = datetime) do
    datetime
    |> DateTime.to_unix(:millisecond)
    |> ms_to_uuid()
  end

  @doc """
  Extracts a `DateTime` from a UUIDv7 string or raw 16-byte binary.

  ## Examples

      iex> Uuidv7Chrono.to_datetime("019d2566-fe40-7000-8000-000000000000")
      ~U[2026-03-25 14:30:00.000Z]
  """
  @spec to_datetime(String.t() | <<_::128>>) :: DateTime.t()
  def to_datetime(uuid) when is_binary(uuid) do
    uuid
    |> uuid_to_ms()
    |> DateTime.from_unix!(:millisecond)
  end

  @doc """
  Extracts a `Date` from a UUIDv7 string or raw 16-byte binary.

  ## Examples

      iex> Uuidv7Chrono.to_date("019d2566-fe40-7000-8000-000000000000")
      ~D[2026-03-25]
  """
  @spec to_date(String.t() | <<_::128>>) :: Date.t()
  def to_date(uuid) when is_binary(uuid) do
    uuid
    |> to_datetime()
    |> DateTime.to_date()
  end

  @doc """
  Postgres-compatible alias for `to_uuid/1`.

  Mirrors the `uuid_generate_v7(timestamptz)` function from the `pg_uuidv7` extension.
  """
  @spec uuid_generate_v7(Date.t() | DateTime.t()) :: String.t()
  def uuid_generate_v7(date_or_datetime), do: to_uuid(date_or_datetime)

  @doc """
  Postgres-compatible alias for `to_datetime/1`.

  Mirrors the `uuid_v7_to_timestamptz(uuid)` function from the `pg_uuidv7` extension.
  """
  @spec uuid_v7_to_timestamptz(String.t() | <<_::128>>) :: DateTime.t()
  def uuid_v7_to_timestamptz(uuid), do: to_datetime(uuid)

  # -- Private --

  defp ms_to_uuid(ms) when is_integer(ms) do
    <<a::binary-size(4), b::binary-size(2)>> = <<ms::unsigned-big-48>>

    Base.encode16(a, case: :lower) <>
      "-" <>
      Base.encode16(b, case: :lower) <>
      "-7000-8000-000000000000"
  end

  # String UUID: "019d2566-fe40-7000-8000-000000000000" (36 bytes)
  defp uuid_to_ms(<<upper::binary-size(8), ?-, lower::binary-size(4), ?-, _::binary-size(22)>>) do
    <<ms::unsigned-big-48>> = Base.decode16!(upper <> lower, case: :mixed)
    ms
  end

  # Raw binary UUID: 16 bytes
  defp uuid_to_ms(<<ms::unsigned-big-48, _::binary-size(10)>>) do
    ms
  end
end
