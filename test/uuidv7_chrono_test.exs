defmodule Uuidv7ChronoTest do
  use ExUnit.Case, async: true
  doctest Uuidv7Chrono

  describe "to_uuid/1" do
    test "converts a Date to UUIDv7 at midnight UTC" do
      uuid = Uuidv7Chrono.to_uuid(~D[2024-01-01])
      assert is_binary(uuid)
      assert String.length(uuid) == 36
      assert Uuidv7Chrono.to_date(uuid) == ~D[2024-01-01]
    end

    test "converts a DateTime to UUIDv7" do
      dt = ~U[2024-06-15 12:00:00.000Z]
      uuid = Uuidv7Chrono.to_uuid(dt)
      assert Uuidv7Chrono.to_datetime(uuid) == dt
    end

    test "preserves millisecond precision" do
      dt = ~U[2026-03-25 14:30:00.123Z]
      uuid = Uuidv7Chrono.to_uuid(dt)
      assert Uuidv7Chrono.to_datetime(uuid) == dt
    end

    test "Date produces the lowest UUIDv7 for that day" do
      date_uuid = Uuidv7Chrono.to_uuid(~D[2024-06-15])
      midnight_uuid = Uuidv7Chrono.to_uuid(~U[2024-06-15 00:00:00.000Z])
      assert date_uuid == midnight_uuid
    end
  end

  describe "to_datetime/1" do
    test "extracts DateTime from UUIDv7" do
      uuid = Uuidv7Chrono.to_uuid(~U[2024-01-01 00:00:00.000Z])
      assert Uuidv7Chrono.to_datetime(uuid) == ~U[2024-01-01 00:00:00.000Z]
    end
  end

  describe "to_date/1" do
    test "extracts Date from UUIDv7" do
      uuid = Uuidv7Chrono.to_uuid(~U[2024-06-15 23:59:59.999Z])
      assert Uuidv7Chrono.to_date(uuid) == ~D[2024-06-15]
    end
  end

  describe "ordering" do
    test "UUIDs for earlier times sort before later times" do
      earlier = Uuidv7Chrono.to_uuid(~U[2024-01-01 00:00:00.000Z])
      later = Uuidv7Chrono.to_uuid(~U[2024-12-31 23:59:59.999Z])
      assert earlier < later
    end

    test "date ordering matches UUID string ordering" do
      dates = [~D[2025-01-01], ~D[2024-06-15], ~D[2026-12-25], ~D[2024-01-01]]
      uuids = Enum.map(dates, &Uuidv7Chrono.to_uuid/1)
      assert Enum.sort(uuids) == Enum.map(Enum.sort(dates, Date), &Uuidv7Chrono.to_uuid/1)
    end
  end

  describe "binary (raw 16-byte) UUIDs" do
    test "to_datetime extracts from raw binary UUID" do
      dt = ~U[2024-06-15 12:00:00.000Z]
      string_uuid = Uuidv7Chrono.to_uuid(dt)
      raw = uuid_string_to_raw(string_uuid)
      assert Uuidv7Chrono.to_datetime(raw) == dt
    end

    test "to_date extracts from raw binary UUID" do
      string_uuid = Uuidv7Chrono.to_uuid(~D[2024-06-15])
      raw = uuid_string_to_raw(string_uuid)
      assert Uuidv7Chrono.to_date(raw) == ~D[2024-06-15]
    end
  end

  describe "postgres-compatible aliases" do
    test "uuid_generate_v7 delegates to to_uuid" do
      dt = ~U[2024-06-15 12:00:00.000Z]
      assert Uuidv7Chrono.uuid_generate_v7(dt) == Uuidv7Chrono.to_uuid(dt)
    end

    test "uuid_v7_to_timestamptz delegates to to_datetime" do
      uuid = Uuidv7Chrono.to_uuid(~U[2024-06-15 12:00:00.000Z])
      assert Uuidv7Chrono.uuid_v7_to_timestamptz(uuid) == Uuidv7Chrono.to_datetime(uuid)
    end
  end

  defp uuid_string_to_raw(uuid) do
    uuid
    |> String.replace("-", "")
    |> Base.decode16!(case: :mixed)
  end
end
