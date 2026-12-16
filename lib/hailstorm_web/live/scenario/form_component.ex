defmodule HailstormWeb.ScenarioLive.FormComponent do
  @moduledoc false
  alias Hailstorm.Scenario

  use HailstormWeb, :live_component

  attr :title, :string, required: true
  # attr :action, :string, required: true
  attr :definition, :list, required: true
  # attr :patch, :string, required: true
  # attr :scope, Scope, required: true

  @impl LiveComponent
  def render(assigns) do
    ~H"""
    <div>
      <.header>
        {@title}
      </.header>

      <.simple_form
        for={@form}
        id="scenario-form"
        phx-target={@myself}
        phx-change="validate"
        phx-submit="start"
      >
        <%= for {name, field} <- @definition do %>
          <%= case field[:type] do %>
            <% :integer -> %>
              <.input field={@form[name]} type="number" label={field[:label] || name} />
            <% :positive_integer -> %>
              <.input field={@form[name]} type="number" label={field[:label] || name} />
            <% :non_neg_integer -> %>
              <.input field={@form[name]} type="number" label={field[:label] || name} />
            <% other -> %>
              No handler for {other}
          <% end %>
        <% end %>

        <:actions>
          <div class="flex">
            <.button
              phx-disable-with="Saving..."
              class={["float-right btn btn-primary"]}
            >
              Start {@title}
            </.button>
          </div>
        </:actions>
      </.simple_form>
    </div>
    """
  end

  @impl LiveComponent
  def update(%{definition: definition} = assigns, socket) do
    socket
    |> assign(assigns)
    |> assign_new(:form, fn ->
      definition_to_form(definition)
    end)
    |> ok()
  end

  @impl LiveComponent
  def handle_event("validate", %{"scenario" => _scenario_params}, socket) do
    # changeset =
    #   Communication.change_scenario(socket.assigns.scenario, scenario_params)

    # {:noreply, assign(socket, form: to_form(changeset, action: :validate))}
    socket
    |> noreply()
  end

  def handle_event("start", params, socket) do
    params = parse_values(params, socket.assigns.definition)

    notify_parent({:custom_scenario, socket.assigns.title, params})

    socket
    |> noreply()
  end

  defp notify_parent(msg), do: send(self(), {__MODULE__, msg})

  defp definition_to_form(definition) do
    definition
    |> Map.new(fn {name, field} ->
      {to_string(name), field[:default]}
    end)
    |> to_form()
  end

  defp parse_values(params, definition) do
    definition
    |> Map.new(fn {name, field} ->
      key = to_string(name)
      raw_value = params[key]

      value =
        case field[:type] do
          :non_neg_integer ->
            raw_value
            |> String.to_integer()
            |> round()
            |> max(0)

          :positive_integer ->
            raw_value
            |> String.to_integer()
            |> round()
            |> max(1)

          :integer ->
            raw_value
            |> String.to_integer()
            |> round()
        end

      {name, value}
    end)
  end
end
