defmodule WallsplashTest do
  use ExUnit.Case
  doctest Wallsplash

  test "greets the world" do
    assert Wallsplash.hello() == :world
  end
end
