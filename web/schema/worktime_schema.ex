defmodule AutoserviceElixir.WorktimeSchema do
  @moduledoc """
    Треба написати якийсь текст
  """
  use Ecto.Schema
  import Ecto.Changeset
  import Ecto.Query, only: [from: 2]
  @schema_prefix :autorazborka
  @primary_key false
  # @schema_fields [{:autorazborka_id, :id, primary_key: true}, {:day, :id, primary_key: true}]

  schema "work_time" do
    field(:autorazborka_id, :integer)
    field(:day, :integer)
    field(:open, :string)
    field(:close, :string)
  end

  def changeset(work_time, params \\ %{}) do
    work_time
    |> cast(params, [:autorazborka_id, :day, :open, :close])
    |> validate_required([:autorazborka_id, :day])
    |> validate_inclusion(:day, 0..6)
  end

  def removeSelector(autorazborka_id) do
    from(
      u in "work_time",
      where: u.autorazborka_id == ^autorazborka_id
    )

    # select: {u.autorazborka_id, u.day, u.open, u.close}
  end
end
