-- swayimg 5.x config (Lua)
-- Fix: EXIF orientation + panah untuk next/prev (default panah = pan)

swayimg.exif_orientation = true

-- next/prev pakai panah kiri/kanan
swayimg.viewer.on_key("Right", function()
  swayimg.viewer.open("next")
end)
swayimg.viewer.on_key("Left", function()
  swayimg.viewer.open("prev")
end)

-- zoom pakai panah atas/bawah
swayimg.viewer.on_key("Up", function()
  swayimg.viewer.scale = swayimg.viewer.scale + swayimg.viewer.scale / 10
end)
swayimg.viewer.on_key("Down", function()
  swayimg.viewer.scale = swayimg.viewer.scale - swayimg.viewer.scale / 10
end)

-- tetap dukung PgDn/PgUp
swayimg.viewer.on_key("Next", function()
  swayimg.viewer.open("next")
end)
swayimg.viewer.on_key("Prior", function()
  swayimg.viewer.open("prev")
end)
