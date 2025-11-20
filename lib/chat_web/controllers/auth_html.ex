defmodule ChatWeb.AuthHTML do
  @moduledoc """
  This module contains HTML rendered by AuthController.

  See the `auth_html` directory for all templates available.
  """
  use ChatWeb, :html

  embed_templates "auth_html/*"
end
