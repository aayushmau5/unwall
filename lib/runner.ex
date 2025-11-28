defmodule Wallsplash.Runner do
  @moduledoc """
  Change your wallpaper periodically fetched from unsplash(using unsplash's API).
  """

  use GenServer
  require Logger

  @searches [
    "space",
    "cloudy sky",
    "rainy sky",
    "forest",
    "dark forest",
    "cozy room",
    "rainy forest",
    "foggy city",
    "neon",
    "moon",
    "mysterious moon",
    "blur",
    "rainy window",
    "sunny day",
    "tree in sun",
    "nature"
  ]
  @storage_dir "/Users/aayushmau5/Unwall"

  def start_link(_) do
    GenServer.start_link(__MODULE__, nil)
  end

  @impl true
  def init(_) do
    Logger.info("Wallsplash Runner started")
    Process.send_after(self(), :change_wallpaper, 1000)
    {:ok, %{num_calls: 0}}
  end

  @impl true
  def handle_info(:change_wallpaper, state) do
    case get_image_and_set_wallpaper() do
      {:ok, _} ->
        Logger.info("Wallpaper set successfully")

      {:error, reason} ->
        Logger.error("Failed to set wallpaper: #{inspect(reason)}")
    end

    # Every 30 minutes
    Process.send_after(self(), :change_wallpaper, 1_800_000)
    {:noreply, Map.update(state, :num_calls, 0, &(&1 + 1))}
  end

  def get_image_and_set_wallpaper() do
    with {:ok, {image_path, download_link}} <- get_image_path_and_download_link(),
         {:ok, _} <- download_image(download_link, image_path),
         {:ok, _} <- set_wallpaper(image_path) do
      {:ok, nil}
    else
      {:error, reason} ->
        {:error, reason}
    end
  end

  def get_image_path_and_download_link() do
    access_key = ""
    query = Enum.random(@searches)

    Logger.debug("Fetching image for query: #{query}")

    response =
      Req.get(
        "https://api.unsplash.com/search/photos?query=#{URI.encode(query)}&per_page=2&orientation=landscape&client_id=#{access_key}"
      )

    case response do
      {:ok, %Req.Response{status: 200, body: %{"results" => []}}} ->
        Logger.warning("No images found for query: #{query}")
        {:error, :no_images_found}

      {:ok, %Req.Response{status: 200, body: %{"results" => results}}} ->
        image_details = Enum.random(results)
        image_id = image_details["id"]
        image_path = "#{@storage_dir}/#{image_id}.jpg"
        download_link = image_details["links"]["download"]

        Logger.debug("Selected image: #{image_id}")
        {:ok, {image_path, download_link}}

      {:ok, %Req.Response{status: 429}} ->
        Logger.warning("Rate limit exceeded")
        {:error, :rate_limit}

      {:ok, %Req.Response{status: status} = response} when status in [401, 403] ->
        Logger.error("Authentication error: #{status} - #{inspect(response.body)}")
        {:error, :auth_error}

      {:ok, %Req.Response{status: status} = response} ->
        Logger.error("Unexpected API response: #{status} - #{inspect(response.body)}")
        {:error, {:api_error, status}}

      {:error, %Req.TransportError{reason: reason}} ->
        Logger.error("Network error: #{inspect(reason)}")
        {:error, {:network_error, reason}}

      {:error, reason} ->
        Logger.error("Request failed: #{inspect(reason)}")
        {:error, reason}
    end
  end

  def download_image(link, image_path) do
    Logger.debug("Downloading image to: #{image_path}")

    case Req.get(link, into: File.stream!(image_path)) do
      {:ok, %Req.Response{status: 200}} ->
        Logger.debug("Image downloaded successfully")
        {:ok, nil}

      {:ok, %Req.Response{status: status}} ->
        # Clean up partial file
        File.rm(image_path)
        Logger.error("Download failed with status: #{status}")
        {:error, {:download_error, status}}

      {:error, reason} ->
        # Clean up partial file
        File.rm(image_path)
        Logger.error("Download failed: #{inspect(reason)}")
        {:error, reason}
    end
  end

  @doc """
  The actual script that'll change the wallpaper. Pass in the absoulte path of the image.
  """
  def set_wallpaper(image_path) do
    # We are using `osascript` to change the wallpaper
    # Here's the exact command: osascript -e 'tell application "System Events" to set picture of every desktop to "/path/to/image.jpg"'
    command =
      System.cmd("osascript", [
        "-e",
        ~s(tell application "System Events" to set picture of every desktop to "#{image_path}")
      ])

    case command do
      {_, 0} -> {:ok, nil}
      {_, _} -> {:error, "Failed to set wallpaper"}
    end
  end
end
