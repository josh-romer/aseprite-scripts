-- Replace a color across all selected layers, or all layers inside a
-- selected group. Works in RGB, Grayscale and Indexed sprites.

local sprite = app.sprite
if not sprite then
  app.alert("No active sprite.")
  return
end

-- Recursively flatten a list of layers into image (non-group) layers.
-- A selected group contributes all of its descendant image layers.
local function collectImageLayers(layers, out, seen)
  for _, layer in ipairs(layers) do
    if layer.isGroup then
      collectImageLayers(layer.layers, out, seen)
    elseif not seen[layer] then
      seen[layer] = true
      out[#out + 1] = layer
    end
  end
end

local targets = {}
do
  local seen = {}
  local selected = app.range.layers
  if selected and #selected > 0 then
    collectImageLayers(selected, targets, seen)
  end
  -- Fall back to the active layer if the range is empty.
  if #targets == 0 and app.layer then
    collectImageLayers({ app.layer }, targets, seen)
  end
end

if #targets == 0 then
  app.alert("No image layers selected. Select one or more layers or a group.")
  return
end

-- Compare two pixel values within a tolerance, per color mode.
local mode = sprite.colorMode
local pc = app.pixelColor

local function matches(value, target, tol)
  if mode == ColorMode.INDEXED then
    return value == target
  elseif mode == ColorMode.GRAY then
    if tol == 0 then return value == target end
    return math.abs(pc.grayaV(value) - pc.grayaV(target)) <= tol
  else -- RGB
    if tol == 0 then return value == target end
    return math.abs(pc.rgbaR(value) - pc.rgbaR(target)) <= tol
       and math.abs(pc.rgbaG(value) - pc.rgbaG(target)) <= tol
       and math.abs(pc.rgbaB(value) - pc.rgbaB(target)) <= tol
       and math.abs(pc.rgbaA(value) - pc.rgbaA(target)) <= tol
  end
end

-- Convert a Color object to a raw pixel value for the sprite's mode.
local function toPixel(color)
  if mode == ColorMode.INDEXED then
    return color.index
  elseif mode == ColorMode.GRAY then
    return pc.graya(color.gray, color.alpha)
  else
    return pc.rgba(color.red, color.green, color.blue, color.alpha)
  end
end

local dlg = Dialog("Replace Color in Layers")
dlg:color{ id = "from", label = "From:", color = app.fgColor }
   :color{ id = "to", label = "To:", color = app.bgColor }
   :slider{ id = "tolerance", label = "Tolerance:", min = 0, max = 255, value = 0 }
   :label{ label = "Layers:", text = tostring(#targets) .. " target layer(s)" }
   :button{ id = "ok", text = "Replace", focus = true }
   :button{ id = "cancel", text = "Cancel" }
   :show()

local data = dlg.data
if not data.ok then return end

local fromPixel = toPixel(data.from)
local toPixel_ = toPixel(data.to)
local tol = data.tolerance

local changedPixels = 0

app.transaction("Replace color in layers", function()
  for _, layer in ipairs(targets) do
    for _, cel in ipairs(layer.cels) do
      local img = cel.image
      local dirty = false
      for it in img:pixels() do
        if matches(it(), fromPixel, tol) then
          it(toPixel_)
          dirty = true
          changedPixels = changedPixels + 1
        end
      end
      if dirty then
        cel.image = img
      end
    end
  end
end)

app.refresh()
