defmodule TeamChat.Accounts do
  import Ecto.Query, warn: false
  alias TeamChat.Repo
  alias TeamChat.Accounts.User

  @doc """
  Registers a new user. Returns {:ok, user} or {:error, changeset}.
  """
  def register_user(attrs) do
    %User{}
    |> User.registration_changeset(attrs)
    |> Repo.insert()
  end

  @doc """
  Authenticates a user by email and password.
  Returns {:ok, user} or {:error, reason}.
  """
  def authenticate_user(email, password) do
    user = Repo.get_by(User, email: email)

    cond do
      user && Bcrypt.verify_pass(password, user.password_hash) ->
        {:ok, user}

      user ->
        {:error, :invalid_password}

      true ->
        {:error, :not_found}
    end
  end

  @doc """
  Gets a user by id.
  """
  def get_user!(id), do: Repo.get!(User, id)

  @doc """
  Gets a user by id, returns nil if not found.
  """
  def get_user(id), do: Repo.get(User, id)
end
