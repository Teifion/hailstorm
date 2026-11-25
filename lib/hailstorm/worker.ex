defmodule Hailstorm.Worker do

  @enforce_keys [:name]
  defstruct [
    :name
  ]

  defmacro __using__(opts) do
    quote location: :keep, bind_quoted: [opts: opts] do
      @behaviour Hailstorm.Worker

      alias Hailstorm.Worker

    end
  end
end
