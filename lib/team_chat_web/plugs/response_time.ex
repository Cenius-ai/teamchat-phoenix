defmodule TeamChatWeb.Plugs.ResponseTime do
  @moduledoc """
  Measures every request duration and adds an X-Response-Time header.
  Logs a warning for responses exceeding 200ms to surface SLA violations.
  """
  import Plug.Conn
  require Logger

  @warning_threshold_ms 200

  def init(opts), do: opts

  def call(conn, _opts) do
    start = System.monotonic_time(:millisecond)

    register_before_send(conn, fn conn ->
      elapsed = System.monotonic_time(:millisecond) - start
      conn = put_resp_header(conn, "x-response-time", "#{elapsed}ms")

      if elapsed > @warning_threshold_ms do
        Logger.warning(
          "Slow response: #{conn.method} #{conn.request_path} took #{elapsed}ms (threshold #{@warning_threshold_ms}ms)"
        )
      end

      conn
    end)
  end
end
