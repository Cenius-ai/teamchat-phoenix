defmodule TeamChat.JWT do
  @moduledoc """
  JWT token creation and verification using Joken.
  """

  @issuer "teamchat"

  @spec generate_token(String.t()) :: {:ok, String.t(), map()} | {:error, any()}
  def generate_token(user_id) do
    signer = Joken.Signer.create("HS256", secret())
    now = Joken.current_time()

    claims = %{
      "sub" => user_id,
      "iss" => @issuer,
      "iat" => now,
      "exp" => now + 86400 * 7
    }

    Joken.encode_and_sign(claims, signer)
  end

  @spec verify_and_validate(String.t()) :: {:ok, map()} | {:error, any()}
  def verify_and_validate(token) do
    signer = Joken.Signer.create("HS256", secret())

    with {:ok, %{"exp" => exp} = claims} <- Joken.verify(token, signer) do
      if exp > Joken.current_time() do
        {:ok, claims}
      else
        {:error, :token_expired}
      end
    end
  end

  defp secret do
    Application.get_env(:team_chat, :jwt_secret) ||
      "dev-jwt-secret-not-for-prod-use-32bytes"
  end
end
