defmodule ChatWeb.ChatComponents do
  use Phoenix.Component

  @doc """
  Renders a scrollable list of chat messages in WhatsApp style.

  Messages from `current_user` appear on the right; others on the left.
  The list uses `phx-update="stream"` so the parent LiveView must maintain
  a stream named `:messages` with items containing `from`, `text`, and `timestamp`.

  ## Examples

      <.message_list streams={@streams} current_user={@user} />

  """
  attr :streams, :map, required: true
  attr :current_user, :string, required: true

  def message_list(assigns) do
    ~H"""
    <div
      id="messages"
      phx-update="stream"
      class="flex-1 min-h-0 overflow-y-auto flex flex-col-reverse gap-1 px-4 py-3"
    >
      <div
        :for={{id, msg} <- @streams.messages}
        id={id}
        class={["flex items-end gap-2 group", msg.from == @current_user && "flex-row-reverse"]}
      >
        <%!-- Avatar --%>
        <div class="w-7 h-7 rounded-full bg-base-300 flex items-center justify-center text-xs font-bold shrink-0 mb-1">
          {String.first(msg.from) |> String.upcase()}
        </div>
        <%!-- Bubble --%>
        <div class={[
          "max-w-[70%] rounded-2xl px-3 py-2 shadow-sm",
          msg.from == @current_user && "rounded-br-none bg-primary text-primary-content",
          msg.from != @current_user && "rounded-bl-none bg-base-200 text-base-content"
        ]}>
          <%= if msg.from != @current_user do %>
            <p class="text-xs font-semibold mb-1 opacity-70">{msg.from}</p>
          <% end %>
          <p class="text-sm leading-relaxed break-words">{msg.text}</p>
          <p class={[
            "text-xs mt-1 opacity-50 select-none",
            msg.from == @current_user && "text-right"
          ]}>
            {format_timestamp(msg.timestamp)}
          </p>
        </div>
      </div>
    </div>
    """
  end

  @doc """
  Renders the message input form bar.

  ## Examples

      <.message_input form={@form} />

  """
  attr :form, Phoenix.HTML.Form, required: true

  def message_input(assigns) do
    ~H"""
    <div class="shrink-0 px-4 py-3 border-t border-base-300 bg-base-100">
      <.form
        for={@form}
        id="message-form"
        phx-submit="send_message"
        phx-change="validate_message"
        autocomplete="off"
      >
        <div class="flex gap-2 items-center">
          <input
            type="text"
            id={@form[:message].id}
            name={@form[:message].name}
            value={@form[:message].value || ""}
            placeholder="Type a message..."
            class="input input-bordered flex-1"
            phx-debounce="150"
          />
          <button type="submit" class="btn btn-primary btn-square">
            <svg
              xmlns="http://www.w3.org/2000/svg"
              viewBox="0 0 24 24"
              fill="currentColor"
              class="w-5 h-5"
            >
              <path d="M3.478 2.405a.75.75 0 00-.926.94l2.432 7.905H13.5a.75.75 0 010 1.5H4.984l-2.432 7.905a.75.75 0 00.926.94 60.519 60.519 0 0018.445-8.986.75.75 0 000-1.218A60.517 60.517 0 003.478 2.405z" />
            </svg>
          </button>
        </div>
      </.form>
    </div>
    """
  end

  @doc """
  Renders a sidebar with the list of users currently connected to the room.

  ## Examples

      <.users_sidebar users={@users} current_user={@user} />

  """
  attr :users, :list, required: true
  attr :current_user, :string, required: true

  def users_sidebar(assigns) do
    ~H"""
    <aside class="w-56 shrink-0 flex flex-col border-r border-base-300 bg-base-100">
      <div class="px-4 py-3 border-b border-base-300">
        <h2 class="text-xs font-semibold uppercase tracking-wider text-base-content/50">
          Members — {length(@users)}
        </h2>
      </div>
      <ul class="flex-1 overflow-y-auto px-2 py-2 space-y-1">
        <li :for={user <- @users} class="flex items-center gap-2 px-2 py-1.5 rounded-lg hover:bg-base-200 transition-colors">
          <div class={[
            "w-7 h-7 rounded-full flex items-center justify-center text-xs font-bold shrink-0",
            user == @current_user && "bg-primary text-primary-content",
            user != @current_user && "bg-base-300 text-base-content"
          ]}>
            {String.first(user) |> String.upcase()}
          </div>
          <span class="text-sm truncate">
            {user}{if user == @current_user, do: " (you)"}
          </span>
          <span class="ml-auto w-2 h-2 rounded-full bg-success shrink-0" />
        </li>
      </ul>
    </aside>
    """
  end

  @spec format_timestamp(DateTime.t()) :: String.t()
  defp format_timestamp(%DateTime{} = dt) do
    Calendar.strftime(dt, "%b %d, %H:%M")
  end
end
