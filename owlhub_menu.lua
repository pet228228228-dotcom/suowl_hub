-- owlhub_menu.lua
-- OwlHub UI Library + Half Punch Engine (Refined Corners, Tab Transitions & Ping HUD)
-- Runtime: Roblox Luau (Executor gethui/CoreGui + Studio PlayerGui dual-compatible)

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local Lighting = game:GetService("Lighting")
local CoreGui = game:GetService("CoreGui")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")
local Stats = game:GetService("Stats")
local MarketplaceService = game:GetService("MarketplaceService")

local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

local OWL_ENV = (type(getgenv) == "function" and getgenv()) or _G
if type(OWL_ENV.OwlHubUnload) == "function" then
	pcall(OWL_ENV.OwlHubUnload)
end

-- Purge any leftover OwlHub workspace objects from prior sessions
pcall(function()
	for _, desc in ipairs(workspace:GetDescendants()) do
		if desc.Name == "OwlHub_Hitbox" or desc.Name == "OwlHub_HitboxVisuals" or desc.Name == "OwlHub_RangeRing" then
			desc:Destroy()
		end
	end
end)

-- ============================================================================
-- Embedded OwlHub Logo (80x80 transparent white PNG, base64-encoded)
-- ============================================================================
local OWL_LOGO_B64 = table.concat({
	"iVBORw0KGgoAAAANSUhEUgAAAFAAAABQCAYAAACOEfKtAAAJK0lEQVR42u1ce4xWxRX/fTxWulpZ5CGiSNG0pYIigTWBFBAlAunSRQoYpEsabHykqVHjIwGjWMUHaam0sQZsBIt0F4IS2fAIj4jRWKVgo25BcQloFEUENoIi8fHzD8+n4/HMvXO/796v2/aeZLLfzjlnzplzZ+bOOXPmFkgih9KhQ26C3IC5AXMD5gbMITdgbsDcgLkBPbAZwPsAGv6P7DILwCEAa2MpSUaV8fw2rCfZJYbnv7mcQnKL6vO4KJ64EXia+n88gOMApv8PjroGAEcBXKLqa8qZwgVP/d8BbALQNaPOnAygF4C+AM4G0FvqsoAaAFsA/K0U5k4x+MPO7y8AnADwPfl/LIA2AFcAWFmi8j8CMALARQAuAHAOgDNiePYDaAXwCoBtAJ4HsKdE+dNlMLjwkXpYR8pZAwc5a8F7JAskV/O7sDbB2ngpycdIHmV6cJjkoyTHBOpwsqznGp4g2ZnkQaduQFRbIYJcOFXqJ3s6Mt3Tzlkk/0TyU2YPH5NcQPIMjy4NBs9nJOsF313hupRjQMjIK8J4p75AcpWhzDpHaG+SK2M6/CrJRSSvJjmKZD95UB0cWR2krr/QXENyMcmWmLabSPaRNqpJbjRoVqr+1ju4t+LsE2LAFU6Diwz85YZSn5NsjOjYMpJjSValsPWokgfbGGNICyYZ7T3q4B9Lw4BTnQZPeGiqST4ZMxreIDmTZMcM93FVJGeR3BOjyxMkT/K04UJ9GgbsqBq9IoJ2okfhFf+BTfFqz8yoi+CZqegLaRgQsigX4WgMbWeSawzlm2WkVsKbWGvIXx2wZBx36B8IkReqVLVSZnEAzxTPaJyWofGu9MicHMC7VPFUpWlAkLxFCbgqgKczyac8+8aqFA13kmdft0q9zX3lOsV3Q6jspIr+Swn6dSCfbzTWp2C8yQnesFa5VvG9lER+UmU7kDyiBDbKSAvZlFtr01MlRnhOiWivOvCNvcLwaJClAYuKv2kofmWZI2ZcAh3qyhzRMwzeffKQMzegTwGS3EqyZ+Da2Gzw3xnAO9fgWxO4v+wpOlowpRRblGK8QoBPe2sZb81lEfSNZbzVb4vR+VilDDhHCb5OuT9F2EtyWEB73UjuMt7Smk77sS1OcCOq1IpPS2Mr9htVd3MlDOjzMEbKIqzh4RI9hyYHt8pwxULaXGzoc4jkCE/bJ7I24IyAzWaTJ8RUF9C+nqI3GvvP5QHtTCL5iaFHY4CTMCVLAz7nCHrIwHdR4S8NG0j2iJGxLoK/OYa3F8lNEfz7PUGEvzo0m7MyoH5SAw2aLcY6Y8FvY2S1Gjy7Y3iu98jS67NloMGKpmMWBhzrCDjoWaxdmOFsoNd4Aqk/9sjqbtDXRBw77PKErIob6lkKN8Rox12/R2dhwN85Ap408Msc/NOeUNcxo6PzA7Y4Uz00C4322lTkvFieVaNS412f/fYsDOi6TfMMvOudXB7RzoMeL+Asg/ZCKbr+HJJvG+38PjAw3Grg74sZIGUbcKd6O2q8+9Y7L6atwZ6o8fQAPX7liXYPiuEb6NAfN/A3OvidoXZJklzUM+Y8+bMEbb0M4FwADxgH9vMi+P4AYImquwfADwG0JEgS+NTAVzm/T88iO8tNcehr4N3D7ZGBbe4w6mYDeNyoXwHgJqN+W6AsV6c3DPyZKjMiDEr0QJ6OcfLfC2xzf+Ceb30E3VuBst53eOYYeB1kSH0N1Iczlk/LBEeCjyj6PoY7t0Ta0VHms1XdQzGylin6rjH9y8SAOgIz0qCZr2g2SWddmn5GYGBBRGddWBqxhVlLsq/xttYj6z5D79GK5ngWBtxvuGUW3TMeB36X/NXwfMTbUoPeeG8zaA5KpOawJ15p6azdv7ezMOCLhkKDPbSPB+axNMW4VBbo7cqqQFm+JWVowENNxYCLDEEHIujHeIxOktvFNdQ8JxRdg7Hv+8Tg+5lx4FWEFySfxqfnAYPnL1kYcKZHwXUBYfTR4sqNED8XMZ6AHt0XKtxcTxs9ZG2eKH/jIj8bPH1qyMKA50ZMjzRSN1xP5noDf4Pyd7NI/ShC/6zigccihLYYb8HQ8ufALYQLC0uU1U9CYz74MMuA6nL1AlhqKPCIjNaQM+ZrPQ+lm2d6Wp29KiQJSN7gSzxnIyuTpLS5pZDwwvUlkpDt+pd3ALjLoG2VexY7AByQHOvTAPwEwE8lx9oHywH8UtU1ST521H2WrQB2yx2PTpJvPQxAHYAfGDy3i+/tGuFiAM9k4coVS5vztG5xDpT2sTzQOTT9Itbf5jJl7XEOlmY79UcqcSp3M7+dW+zipkluCRMkh98p2Q5QIS43JtdshPZPJXm3TONQ2K4OjQriliZOKip1Cn89cJ3f9wKYo/C95VLOxTJlu0v9UQD7ZFpvBvCCcZFnvYqQdALwplM3DsBGxTccwKUAauVeyfdlyfgAwGsytTfIlTUX7gdwW8C9mFSnsB6F5FfJ5Gmlqu1U09qNhL+copw+qg83ldJOoYyvdrQ5N5X+KZdl0oDhcnnGgloA21OS8xKAIU5fulX6uusvVMdmp9SxfwB40ah/LkXjzXWMp/tSkSlsHUiT5ISUptcQ4wVwfkpt1xv71pLbS0MhfTg0VOEvEkd/fsJ23WPIjQl5F8huQCc3DVO6tpbb/zQM2NUYLQM9WQavBeYPFoMQe+TErSaQp5dy03ZHBCQYmN2VuQEh00vDmIhzj/EZZOhPMOS8w28uOGo4Lw25aXZguCcHZq9nU/tgirIXemTs9eTM1KYlu5xtjAWDALyagP7fAEaL71oK9ADwLIABCXgGAHi9vX61owVAHwDvevA/Fw+kCAPFW7isBFkTABxUxtsMYFLERe1eaRovjW1MVLHOKoYaV8eiTst8ZX5EXkwt46+0playvrc2TXXETSC6zOjoDs+ZbbHUeIIV7vlKf4WbmmUfK3FrsppfZciP8ly+iTNIsYzzRFesSzWjRGbmlxvby/darCl9t4OflzCVrWIl7bdwOTARwBrDL6Z82cOFuqCvClUA2pMBIXHDrbIdsuAV2fa05R8fs+EQgPMBPGzg/ghgcHsyXnscgS5MBdAoUeIpAFa3RyXbswHdMDvz7weWsddH/gFG5F+wzCE3YG7A3IC5AXPIDZgyfAmp4gnqHqUqsAAAAABJRU5ErkJggg==",
})

-- ============================================================================
-- Utilities & Safe Environment Helpers
-- ============================================================================
local function hex(str)
	str = str:gsub("#", "")
	local r = tonumber(str:sub(1, 2), 16) or 0
	local g = tonumber(str:sub(3, 4), 16) or 0
	local b = tonumber(str:sub(5, 6), 16) or 0
	return Color3.fromRGB(r, g, b)
end

local function colorToHex(c)
	return string.format("#%02X%02X%02X", math.floor(c.R * 255 + 0.5), math.floor(c.G * 255 + 0.5), math.floor(c.B * 255 + 0.5))
end

local function base64Decode(data)
	if type(crypt) == "table" and type(crypt.base64decode) == "function" then
		local ok, res = pcall(crypt.base64decode, data)
		if ok and res then return res end
	end
	if type(base64_decode) == "function" then
		local ok, res = pcall(base64_decode, data)
		if ok and res then return res end
	end

	local alphabet = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
	local lookup = {}
	for i = 1, #alphabet do
		lookup[alphabet:sub(i, i)] = i - 1
	end
	data = data:gsub("[^%w%+/=]", "")
	local out = {}
	for i = 1, #data, 4 do
		local c1 = lookup[data:sub(i, i)] or 0
		local c2 = lookup[data:sub(i + 1, i + 1)] or 0
		local c3s = data:sub(i + 2, i + 2)
		local c4s = data:sub(i + 3, i + 3)
		local c3 = lookup[c3s] or 0
		local c4 = lookup[c4s] or 0
		local n = c1 * 262144 + c2 * 4096 + c3 * 64 + c4
		local b1 = math.floor(n / 65536) % 256
		local b2 = math.floor(n / 256) % 256
		local b3 = n % 256
		out[#out + 1] = string.char(b1)
		if c3s ~= "=" and c3s ~= "" then
			out[#out + 1] = string.char(b2)
		end
		if c4s ~= "=" and c4s ~= "" then
			out[#out + 1] = string.char(b3)
		end
	end
	return table.concat(out)
end

local function getGuiParent()
	if type(gethui) == "function" then
		local ok, hui = pcall(gethui)
		if ok and hui then return hui end
	end
	local okCore = pcall(function()
		return CoreGui.Name
	end)
	if okCore then
		local okTest, probe = pcall(function()
			local f = Instance.new("Folder")
			f.Parent = CoreGui
			f:Destroy()
			return true
		end)
		if okTest and probe then
			return CoreGui
		end
	end
	if LocalPlayer then
		return LocalPlayer:WaitForChild("PlayerGui")
	end
	return CoreGui
end

local function ensureOwlFolder()
	if type(isfolder) == "function" and type(makefolder) == "function" then
		if not isfolder("OwlHub") then
			makefolder("OwlHub")
		end
		if not isfolder("OwlHub/configs") then
			makefolder("OwlHub/configs")
		end
	end
end

local function resolveLogoAsset(customAssetId)
	if type(customAssetId) == "string" and customAssetId ~= "" then
		return customAssetId
	end
	if type(getcustomasset) == "function" and type(writefile) == "function" then
		local ok, asset = pcall(function()
			ensureOwlFolder()
			local path = "OwlHub/owl_logo.png"
			if type(isfile) ~= "function" or not isfile(path) then
				writefile(path, base64Decode(OWL_LOGO_B64))
			end
			return getcustomasset(path)
		end)
		if ok and type(asset) == "string" and asset ~= "" then
			return asset
		end
	end
	return nil
end

local function create(className, props, children)
	local inst = Instance.new(className)
	if className == "UIStroke" and (not props or props.ApplyStrokeMode == nil) then
		pcall(function()
			inst.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		end)
	end
	if props then
		for k, v in pairs(props) do
			inst[k] = v
		end
	end
	if children then
		for _, child in ipairs(children) do
			child.Parent = inst
		end
	end
	return inst
end

local function tween(inst, time, props, style, dir)
	local t = TweenService:Create(
		inst,
		TweenInfo.new(time or 0.18, style or Enum.EasingStyle.Quint, dir or Enum.EasingDirection.Out),
		props
	)
	t:Play()
	return t
end

local function roundToStep(value, minVal, maxVal, step)
	step = step or 1
	local snapped = math.floor(((value - minVal) / step) + 0.5) * step + minVal
	snapped = math.clamp(snapped, minVal, maxVal)
	local decimals = 0
	if step < 1 then
		local s = tostring(step)
		local dot = s:find("%.")
		if dot then
			decimals = #s - dot
		end
	end
	local factor = 10 ^ decimals
	return math.floor(snapped * factor + 0.5) / factor, decimals
end

local function formatKeyCode(key)
	if not key then return "None" end
	if typeof(key) == "EnumItem" then
		local name = key.Name
		local short = {
			RightShift = "RShift",
			LeftShift = "LShift",
			RightControl = "RCtrl",
			LeftControl = "LCtrl",
			RightAlt = "RAlt",
			LeftAlt = "LAlt",
			MouseButton1 = "MB1",
			MouseButton2 = "MB2",
			MouseButton3 = "MB3",
			Backquote = "`",
			CapsLock = "Caps",
		}
		return short[name] or name
	end
	return tostring(key)
end

-- ============================================================================
-- Smooth Anti-Aliased SDF Icon Renderer (Soft Glowing PNGs + Studio Fallback)
-- ============================================================================
local IconAssetCache = {}
local resolveGlowingIconAsset

do
local function u32be(n)
	return string.char(
		bit32.band(bit32.rshift(n, 24), 0xFF),
		bit32.band(bit32.rshift(n, 16), 0xFF),
		bit32.band(bit32.rshift(n, 8), 0xFF),
		bit32.band(n, 0xFF)
	)
end

local function u16le(n)
	return string.char(
		bit32.band(n, 0xFF),
		bit32.band(bit32.rshift(n, 8), 0xFF)
	)
end

local crcTable = nil
local function crc32(str)
	if not crcTable then
		crcTable = {}
		for i = 0, 255 do
			local c = i
			for _ = 1, 8 do
				if bit32.band(c, 1) ~= 0 then
					c = bit32.bxor(0xEDB88320, bit32.rshift(c, 1))
				else
					c = bit32.rshift(c, 1)
				end
			end
			crcTable[i] = c
		end
	end
	local crc = 0xFFFFFFFF
	for i = 1, #str do
		local b = string.byte(str, i)
		crc = bit32.bxor(crcTable[bit32.band(bit32.bxor(crc, b), 0xFF)], bit32.rshift(crc, 8))
	end
	return bit32.bxor(crc, 0xFFFFFFFF)
end

local function pngChunk(tag, data)
	return u32be(#data) .. tag .. data .. u32be(crc32(tag .. data))
end

local function sdSegment(px, py, ax, ay, bx, by)
	local pax, pay = px - ax, py - ay
	local bax, bay = bx - ax, by - ay
	local denom = bax * bax + bay * bay
	local h = denom > 0 and math.clamp((pax * bax + pay * bay) / denom, 0, 1) or 0
	local dx = pax - bax * h
	local dy = pay - bay * h
	return math.sqrt(dx * dx + dy * dy)
end

local function sdRoundBox(px, py, cx, cy, hw, hh, r)
	local qx = math.abs(px - cx) - hw + r
	local qy = math.abs(py - cy) - hh + r
	local ox = math.max(qx, 0)
	local oy = math.max(qy, 0)
	return math.sqrt(ox * ox + oy * oy) + math.min(math.max(qx, qy), 0) - r
end

local function sdCircle(px, py, cx, cy, r)
	local dx = px - cx
	local dy = py - cy
	return math.sqrt(dx * dx + dy * dy) - r
end

local function evaluateIconSDF(kind, x, y)
	local cx, cy = 23.5, 23.5
	if kind == "combat" then
		local b1 = sdSegment(x, y, 13.0, 34.0, 35.5, 11.5) - 1.65
		local g1 = sdSegment(x, y, 13.0, 26.5, 21.0, 34.5) - 1.45
		local p1 = sdCircle(x, y, 11.2, 35.8, 2.0)

		local b2 = sdSegment(x, y, 34.0, 34.0, 11.5, 11.5) - 1.65
		local g2 = sdSegment(x, y, 34.0, 26.5, 26.0, 34.5) - 1.45
		local p2 = sdCircle(x, y, 35.8, 35.8, 2.0)

		return math.min(b1, g1, p1, b2, g2, p2)
	elseif kind == "shield" then
		local dx = math.abs(x - cx)
		local dy = y - cy
		local topY = -13.2 + dx * 0.16
		local halfW = 11.4
		if dy > 0.5 then
			local t = math.clamp((dy - 0.5) / 14.2, 0, 1)
			halfW = 11.4 * math.cos(t * math.pi * 0.485)
		end
		local qx = dx - math.max(halfW, 0.4) + 1.5
		local qy = math.max(topY - dy, dy - 14.5) + 1.5
		local ox = math.max(qx, 0)
		local oy = math.max(qy, 0)
		local dFill = math.sqrt(ox * ox + oy * oy) + math.min(math.max(qx, qy), 0) - 1.5
		return math.abs(dFill) - 1.45
	elseif kind == "settings" then
		local dx = x - cx
		local dy = y - cy
		local r = math.sqrt(dx * dx + dy * dy)
		local ang = math.atan2(dy, dx)
		local tooth = math.clamp(math.cos(ang * 6) * 1.35, -1, 1) * 1.9
		local outerR = 11.8 + tooth
		local innerR = 5.0
		return math.max(r - outerR, innerR - r)
	elseif kind == "visuals" then
		local dx = (x - cx) / 1.06
		local dy = (y - cy) / 0.96
		local dOuter = math.sqrt(dx * dx + dy * dy) - 13.0
		local dNotch = sdCircle(x, y, 30.5, 30.5, 5.2)
		local dBody = math.max(dOuter, -dNotch)
		local dOutline = math.abs(dBody) - 1.4

		local dot1 = sdCircle(x, y, 17.2, 22.0, 1.85)
		local dot2 = sdCircle(x, y, 22.0, 16.8, 1.85)
		local dot3 = sdCircle(x, y, 28.0, 18.0, 1.85)
		return math.min(dOutline, dot1, dot2, dot3)
	elseif kind == "utility" then
		-- Sleek geometric lightning bolt (replaces stacked boxes)
		local s1 = sdSegment(x, y, 26.5, 11.0, 16.5, 24.5) - 1.55
		local s2 = sdSegment(x, y, 16.5, 24.5, 24.5, 24.5) - 1.55
		local s3 = sdSegment(x, y, 24.5, 24.5, 20.5, 36.0) - 1.55
		local s4 = sdSegment(x, y, 20.5, 36.0, 30.5, 22.5) - 1.55
		local s5 = sdSegment(x, y, 30.5, 22.5, 22.5, 22.5) - 1.55
		local s6 = sdSegment(x, y, 22.5, 22.5, 26.5, 11.0) - 1.55
		return math.min(s1, s2, s3, s4, s5, s6)
	elseif kind == "folder" then
		local dBox = sdRoundBox(x, y, cx, 25.5, 12.5, 8.4, 2.4)
		local dTab = sdRoundBox(x, y, 17.5, 16.5, 5.8, 3.0, 1.8)
		local dUnion = math.min(dBox, dTab)
		return math.abs(dUnion) - 1.4
	elseif kind == "movement" then
		local dx = x - cx
		local dy = y - cy
		local u = (dx - dy) * 0.70710678
		local v = (dx + dy) * 0.70710678
		local taper = math.max(u, 0) * 0.44
		local body = sdSegment(u, v, -7.5, 0, 7.0, 0) - math.max(4.4 - taper, 0.8)
		local finL = sdSegment(u, v, -6.0, -3.5, -10.5, -7.8) - 1.45
		local finR = sdSegment(u, v, -6.0, 3.5, -10.5, 7.8) - 1.45
		local dUnion = math.min(body, finL, finR)
		return math.abs(dUnion) - 1.3
	elseif kind == "search" then
		local lens = math.abs(sdCircle(x, y, 20.5, 20.5, 8.2)) - 1.5
		local handle = sdSegment(x, y, 26.5, 26.5, 34.5, 34.5) - 1.6
		return math.min(lens, handle)
	elseif kind == "keybind" then
		-- Minimalist keyboard (rounded frame + top key row + wide spacebar)
		local frame = math.abs(sdRoundBox(x, y, cx, cy, 14.5, 10.5, 2.8)) - 1.5
		local k1 = sdCircle(x, y, 16.0, 19.5, 1.75)
		local k2 = sdCircle(x, y, 23.5, 19.5, 1.75)
		local k3 = sdCircle(x, y, 31.0, 19.5, 1.75)
		local spacebar = sdSegment(x, y, 16.2, 27.4, 30.8, 27.4) - 1.55
		return math.min(frame, k1, k2, k3, spacebar)
	elseif kind == "info" then
		local ring = math.abs(sdCircle(x, y, cx, cy, 12.2)) - 1.45
		local dot = sdCircle(x, y, cx, 17.6, 1.55)
		local stem = sdSegment(x, y, cx, 22.0, cx, 29.5) - 1.5
		return math.min(ring, dot, stem)
	else
		return math.abs(sdRoundBox(x, y, cx, cy, 11.0, 11.0, 3.0)) - 1.4
	end
end

local function generateGlowingIconPNG(kind)
	local W, H = 48, 48
	local rawParts = {}
	local s1, s2 = 1, 0

	local function pushByte(b)
		rawParts[#rawParts + 1] = string.char(b)
		s1 = (s1 + b) % 65521
		s2 = (s2 + s1) % 65521
	end

	for y = 0, H - 1 do
		pushByte(0)
		for x = 0, W - 1 do
			local d = evaluateIconSDF(kind, x, y)
			local core = math.clamp(1.0 - (d + 0.35) / 1.35, 0, 1)
			local glow = (d > -0.5) and (math.exp(-math.max(d, 0) * 0.36) * 0.48) or 0
			local alpha = math.clamp(core + glow * (1 - core), 0, 1)
			local aByte = math.floor(alpha * 255 + 0.5)
			pushByte(255)
			pushByte(255)
			pushByte(255)
			pushByte(aByte)
		end
	end

	local rawData = table.concat(rawParts)
	local rawLen = #rawData
	local adler = bit32.bor(bit32.lshift(s2, 16), s1)

	local zlibStream = "\120\001\001" .. u16le(rawLen) .. u16le(bit32.bxor(rawLen, 0xFFFF)) .. rawData .. u32be(adler)
	local ihdr = u32be(W) .. u32be(H) .. "\008\006\000\000\000"

	return "\137PNG\r\n\026\n"
		.. pngChunk("IHDR", ihdr)
		.. pngChunk("IDAT", zlibStream)
		.. pngChunk("IEND", "")
end

resolveGlowingIconAsset = function(kind)
	if IconAssetCache[kind] ~= nil then
		return IconAssetCache[kind]
	end
	if type(getcustomasset) == "function" and type(writefile) == "function" then
		local ok, asset = pcall(function()
			ensureOwlFolder()
			if type(isfolder) == "function" and type(makefolder) == "function" then
				if not isfolder("OwlHub/icons") then
					makefolder("OwlHub/icons")
				end
			end
			local path = "OwlHub/icons/" .. kind .. "_glow_v5.png"
			if type(isfile) ~= "function" or not isfile(path) then
				writefile(path, generateGlowingIconPNG(kind))
			end
			return getcustomasset(path)
		end)
		if ok and type(asset) == "string" and asset ~= "" then
			IconAssetCache[kind] = asset
			return asset
		end
	end
	IconAssetCache[kind] = false
	return false
end
end

local function buildVectorIcon(kind, size, color)
	size = size or 18
	color = color or Color3.fromRGB(146, 129, 216)
	local container = create("Frame", {
		Name = "Icon_" .. kind,
		Size = UDim2.fromOffset(size, size),
		BackgroundTransparency = 1,
	})

	local iconScale = create("UIScale", { Scale = 1 })
	iconScale.Parent = container

	local asset = resolveGlowingIconAsset(kind)
	if asset then
		local pad = math.floor(size * 0.36)
		local img = create("ImageLabel", {
			Name = "GlowGlyph",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(size + pad, size + pad),
			BackgroundTransparency = 1,
			Image = asset,
			ImageColor3 = color,
			ScaleType = Enum.ScaleType.Fit,
		})
		img.Parent = container

		local function setColor(newColor, animated)
			if animated then
				tween(img, 0.16, { ImageColor3 = newColor })
			else
				img.ImageColor3 = newColor
			end
		end
		return container, setColor, iconScale
	end

	local glyphMap = {
		combat = "⚔",
		shield = "🛡",
		utility = "⚡",
		visuals = "◉",
		settings = "⚙",
		folder = "▤",
		movement = "➤",
		search = "⌕",
		keybind = "⌘",
		info = "✦",
	}
	local lbl = create("TextLabel", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Font = Enum.Font.GothamBold,
		Text = glyphMap[kind] or "•",
		TextColor3 = color,
		TextSize = size,
	})
	lbl.Parent = container

	local function setColor(newColor, animated)
		if animated then
			tween(lbl, 0.16, { TextColor3 = newColor })
		else
			lbl.TextColor3 = newColor
		end
	end
	return container, setColor, iconScale
end

local function buildChevronIcon(size, color)
	size = size or 12
	local holder = create("Frame", {
		Name = "ChevronIcon",
		Size = UDim2.fromOffset(size, size),
		BackgroundTransparency = 1,
	})
	local leftBar = create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.34, 0, 0.52, 0),
		Size = UDim2.new(0, 6, 0, 1.6),
		Rotation = 40,
		BackgroundColor3 = color,
		BorderSizePixel = 0,
	}, {
		create("UICorner", { CornerRadius = UDim.new(1, 0) }),
	})
	leftBar.Parent = holder

	local rightBar = create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.66, 0, 0.52, 0),
		Size = UDim2.new(0, 6, 0, 1.6),
		Rotation = -40,
		BackgroundColor3 = color,
		BorderSizePixel = 0,
	}, {
		create("UICorner", { CornerRadius = UDim.new(1, 0) }),
	})
	rightBar.Parent = holder

	local function setColor(c)
		leftBar.BackgroundColor3 = c
		rightBar.BackgroundColor3 = c
	end
	return holder, setColor
end

-- ============================================================================
-- Customizable Theme Tokens & Curated Presets
-- ============================================================================
local PING_GOOD_COLOR = hex("#4ADE80")
local PING_BAD_COLOR = hex("#F87171")

local DefaultThemeColors = {
	Accent = hex("#9281D8"),
	Outline = hex("#0C0D10"),
	Border = hex("#262830"),
	Window = hex("#15161A"),
	Header = hex("#131418"),
	Section = hex("#1A1B20"),
	Control = hex("#121317"),
	Text = hex("#ECECEF"),
	DimText = hex("#A5A8B6"),
	FaintText = hex("#6A6D7C"),
}

local ThemePresets = {
	["Owl Purple"] = {
		Accent = hex("#9281D8"),
		Outline = hex("#0C0D10"),
		Border = hex("#262830"),
		Window = hex("#15161A"),
		Header = hex("#131418"),
		Section = hex("#1A1B20"),
		Control = hex("#121317"),
		Text = hex("#ECECEF"),
		DimText = hex("#A5A8B6"),
		FaintText = hex("#6A6D7C"),
	},
	["Soft Lavender"] = {
		Accent = hex("#A896EB"),
		Outline = hex("#100F17"),
		Border = hex("#2C293B"),
		Window = hex("#17161F"),
		Header = hex("#14131B"),
		Section = hex("#1E1C28"),
		Control = hex("#13121A"),
		Text = hex("#F2F0FA"),
		DimText = hex("#B2AEC6"),
		FaintText = hex("#75718C"),
	},
	["Neon Orchid"] = {
		Accent = hex("#C874D9"),
		Outline = hex("#110C14"),
		Border = hex("#32243A"),
		Window = hex("#18131C"),
		Header = hex("#151019"),
		Section = hex("#201926"),
		Control = hex("#130F17"),
		Text = hex("#F5EFF8"),
		DimText = hex("#B9AAC2"),
		FaintText = hex("#7C6D85"),
	},
	["Midnight Violet"] = {
		Accent = hex("#7C74E0"),
		Outline = hex("#090A10"),
		Border = hex("#222536"),
		Window = hex("#11131C"),
		Header = hex("#0E1018"),
		Section = hex("#161924"),
		Control = hex("#0D0F16"),
		Text = hex("#EBEEFA"),
		DimText = hex("#9DA4C2"),
		FaintText = hex("#626987"),
	},
	["Crimson Dusk"] = {
		Accent = hex("#D96B8A"),
		Outline = hex("#120C0E"),
		Border = hex("#362329"),
		Window = hex("#191315"),
		Header = hex("#151012"),
		Section = hex("#21191C"),
		Control = hex("#130E10"),
		Text = hex("#F7EFF1"),
		DimText = hex("#BDA8AE"),
		FaintText = hex("#806B71"),
	},
	["Cyber Mint"] = {
		Accent = hex("#5EC7A6"),
		Outline = hex("#0B100F"),
		Border = hex("#21302C"),
		Window = hex("#121716"),
		Header = hex("#0F1413"),
		Section = hex("#18201E"),
		Control = hex("#0E1312"),
		Text = hex("#EDF5F2"),
		DimText = hex("#A3B8B2"),
		FaintText = hex("#667C76"),
	},
}

local Theme = {}
for k, v in pairs(DefaultThemeColors) do
	Theme[k] = v
end

local function getAccentTint()
	return Theme.Window:Lerp(Theme.Accent, 0.16)
end

local function getControlHover()
	return Theme.Control:Lerp(Theme.Text, 0.06)
end

local function getSwitchOff()
	return Theme.Control:Lerp(Theme.Text, 0.12)
end

-- ============================================================================
-- OwlHub Core UI Library
-- ============================================================================
local OwlHub = {
	Version = "v1.3",
	Flags = {},
	Controls = {},
	Connections = {},
	ThemeListeners = {},
	FontListeners = {},
	CleanupCallbacks = {},
	HudElements = {},
	Unloaded = false,
	CurrentFont = Enum.Font.GothamMedium,
}

local FontMap = {
	["Inter"] = Enum.Font.GothamMedium,
	["Gotham"] = Enum.Font.Gotham,
	["Ubuntu"] = Enum.Font.Ubuntu,
	["JetBrains Mono"] = Enum.Font.RobotoMono,
	["Source Sans"] = Enum.Font.SourceSansSemibold,
}

local function trackConn(conn)
	OwlHub.Connections[#OwlHub.Connections + 1] = conn
	return conn
end

local function registerTheme(fn)
	OwlHub.ThemeListeners[#OwlHub.ThemeListeners + 1] = fn
	fn()
end

local function registerFont(lbl, isBold)
	OwlHub.FontListeners[#OwlHub.FontListeners + 1] = { Label = lbl, Bold = isBold == true }
	if isBold then
		lbl.Font = Enum.Font.GothamBold
	else
		lbl.Font = OwlHub.CurrentFont
	end
end

local function registerCleanup(fn)
	OwlHub.CleanupCallbacks[#OwlHub.CleanupCallbacks + 1] = fn
end

function OwlHub:RefreshTheme()
	for _, fn in ipairs(self.ThemeListeners) do
		pcall(fn)
	end
end

function OwlHub:SetThemeColor(key, color3)
	if Theme[key] ~= nil then
		Theme[key] = color3
		self:RefreshTheme()
	end
end

function OwlHub:ApplyThemePreset(presetName)
	local preset = ThemePresets[presetName]
	if not preset then return end
	for k, v in pairs(preset) do
		Theme[k] = v
	end
	self:RefreshTheme()
end

function OwlHub:ResetTheme()
	for k, v in pairs(DefaultThemeColors) do
		Theme[k] = v
	end
	if self.Controls._PreviewDropdown then
		self.Controls._PreviewDropdown:Set("Owl Purple", true)
	end
	self:RefreshTheme()
	self:Notify("Theme", "Reset to default OwlHub purple palette.", 2.2)
end

function OwlHub:SetFont(fontName)
	local chosen = FontMap[fontName]
	if not chosen then return end
	self.CurrentFont = chosen
	for _, entry in ipairs(self.FontListeners) do
		if entry.Label and entry.Label.Parent and not entry.Bold then
			entry.Label.Font = chosen
		end
	end
end

-- ============================================================================
-- Config System (Create, Delete, Load, Save, Autoload + In-Memory Fallback)
-- ============================================================================
local MemoryConfigs = {}
local AutoloadConfigName = "None"

local function loadAutoloadMeta()
	if type(readfile) == "function" and type(isfile) == "function" then
		local ok, name = pcall(function()
			if isfile("OwlHub/autoload.txt") then
				return readfile("OwlHub/autoload.txt")
			end
			return nil
		end)
		if ok and type(name) == "string" and name:gsub("%s+", "") ~= "" then
			AutoloadConfigName = name:gsub("^%s*(.-)%s*$", "%1")
		end
	end
end
loadAutoloadMeta()

function OwlHub:GetConfigList()
	local names = {}
	local seen = {}
	if type(listfiles) == "function" then
		pcall(function()
			ensureOwlFolder()
			for _, path in ipairs(listfiles("OwlHub/configs")) do
				local fileName = path:match("([^/\\]+)%.json$")
				if fileName and not seen[fileName] then
					seen[fileName] = true
					names[#names + 1] = fileName
				end
			end
		end)
	end
	for k in pairs(MemoryConfigs) do
		if not seen[k] and string.sub(k, 1, 2) ~= "__" then
			seen[k] = true
			names[#names + 1] = k
		end
	end
	table.sort(names)
	return names
end

function OwlHub:SerializeLayout()
	local layout = {}
	for key, obj in pairs(self.HudElements) do
		if obj and obj.Parent then
			local pos = obj.Position
			local entry = {
				xs = pos.X.Scale,
				xo = pos.X.Offset,
				ys = pos.Y.Scale,
				yo = pos.Y.Offset,
			}
			if key == "Main" then
				entry.w = obj.Size.X.Offset
				entry.h = obj.Size.Y.Offset
			end
			layout[key] = entry
		end
	end
	return layout
end

function OwlHub:ApplyLayout(layout)
	if type(layout) ~= "table" then return end
	for key, rec in pairs(layout) do
		local obj = self.HudElements[key]
		if obj and obj.Parent and type(rec) == "table" then
			if type(rec.xs) == "number" and type(rec.xo) == "number" and type(rec.ys) == "number" and type(rec.yo) == "number" then
				obj.Position = UDim2.new(rec.xs, rec.xo, rec.ys, rec.yo)
			end
			if key == "Main" and type(rec.w) == "number" and type(rec.h) == "number" and rec.w >= 480 and rec.h >= 300 then
				obj.Size = UDim2.fromOffset(rec.w, rec.h)
			end
		end
	end
end

function OwlHub:SaveLayout()
	local layout = self:SerializeLayout()
	MemoryConfigs.__OwlHubLastLayout = layout
	if type(writefile) == "function" then
		local ok, encoded = pcall(HttpService.JSONEncode, HttpService, layout)
		if ok then
			pcall(function()
				ensureOwlFolder()
				writefile("OwlHub/layout.json", encoded)
			end)
		end
	end
end

function OwlHub:LoadLayout()
	if type(readfile) == "function" and type(isfile) == "function" then
		if isfile("OwlHub/layout.json") then
			local okRead, raw = pcall(readfile, "OwlHub/layout.json")
			if okRead then
				local okDec, decoded = pcall(HttpService.JSONDecode, HttpService, raw)
				if okDec and type(decoded) == "table" then
					MemoryConfigs.__OwlHubLastLayout = decoded
					self:ApplyLayout(decoded)
					return true
				end
			end
		end
	end
	if type(MemoryConfigs.__OwlHubLastLayout) == "table" then
		self:ApplyLayout(MemoryConfigs.__OwlHubLastLayout)
		return true
	end
	return false
end

local function encodeEnumItem(item)
	if typeof(item) ~= "EnumItem" then return false end
	return { __enum = tostring(item.EnumType), name = item.Name }
end

local function decodeEnumItem(val)
	if type(val) ~= "table" or type(val.name) ~= "string" then return nil end
	local enumType = val.__enum
	if enumType == "KeyCode" or enumType == "Enum.KeyCode" then
		local ok, item = pcall(function() return Enum.KeyCode[val.name] end)
		return ok and item or nil
	elseif enumType == "UserInputType" or enumType == "Enum.UserInputType" then
		local ok, item = pcall(function() return Enum.UserInputType[val.name] end)
		return ok and item or nil
	end
	return nil
end

function OwlHub:SerializeKeybinds()
	local binds = {}
	for flag, ctrl in pairs(self.Controls) do
		if type(ctrl.GetKey) == "function" then
			binds[flag] = encodeEnumItem(ctrl:GetKey())
		elseif flag == "MenuToggleKey" and type(ctrl.Get) == "function" then
			binds[flag] = encodeEnumItem(ctrl:Get())
		end
	end
	return binds
end

function OwlHub:ApplyKeybinds(binds)
	if type(binds) ~= "table" then return end
	for flag, rawKey in pairs(binds) do
		local ctrl = self.Controls[flag]
		if ctrl then
			local resolved = decodeEnumItem(rawKey)
			if type(ctrl.SetKey) == "function" then
				ctrl.SetKey(resolved, true)
			elseif flag == "MenuToggleKey" and type(ctrl.Set) == "function" and resolved then
				ctrl:Set(resolved, false, true)
			end
		end
	end
end

function OwlHub:SaveKeybinds()
	local binds = self:SerializeKeybinds()
	MemoryConfigs.__OwlHubLastKeybinds = binds
	if type(writefile) == "function" then
		local ok, encoded = pcall(HttpService.JSONEncode, HttpService, binds)
		if ok then
			pcall(function()
				ensureOwlFolder()
				writefile("OwlHub/keybinds.json", encoded)
			end)
		end
	end
end

function OwlHub:LoadKeybinds()
	if type(readfile) == "function" and type(isfile) == "function" then
		if isfile("OwlHub/keybinds.json") then
			local okRead, raw = pcall(readfile, "OwlHub/keybinds.json")
			if okRead then
				local okDec, decoded = pcall(HttpService.JSONDecode, HttpService, raw)
				if okDec and type(decoded) == "table" then
					MemoryConfigs.__OwlHubLastKeybinds = decoded
					self:ApplyKeybinds(decoded)
					return true
				end
			end
		end
	end
	if type(MemoryConfigs.__OwlHubLastKeybinds) == "table" then
		self:ApplyKeybinds(MemoryConfigs.__OwlHubLastKeybinds)
		return true
	end
	return false
end

local AUTOLOAD_EXCLUDED_FLAGS = {
	RangeRing = true,
	RangeRingArrows = true,
	RangeRingSync = true,
}

function OwlHub:SerializeCurrentState()
	local payload = {
		__flags = {},
		__theme = {},
		__layout = self:SerializeLayout(),
		__keybinds = self:SerializeKeybinds(),
	}
	for k, v in pairs(self.Flags) do
		if not AUTOLOAD_EXCLUDED_FLAGS[k] then
			if typeof(v) == "EnumItem" then
				payload.__flags[k] = encodeEnumItem(v)
			else
				payload.__flags[k] = v
			end
		end
	end
	for k, c in pairs(Theme) do
		payload.__theme[k] = colorToHex(c)
	end
	return payload
end

function OwlHub:ApplySerializedState(decoded)
	if type(decoded) ~= "table" then return end
	local flagsData = decoded.__flags or decoded
	for k, v in pairs(flagsData) do
		if not AUTOLOAD_EXCLUDED_FLAGS[k] then
			local ctrl = self.Controls[k]
			if ctrl and type(ctrl.Set) == "function" then
				local resolved = decodeEnumItem(v)
				if resolved then
					ctrl:Set(resolved)
				else
					ctrl:Set(v)
				end
			end
		end
	end
	if type(decoded.__theme) == "table" then
		for k, hexStr in pairs(decoded.__theme) do
			if Theme[k] ~= nil and type(hexStr) == "string" then
				Theme[k] = hex(hexStr)
			end
		end
		self:RefreshTheme()
	end
	if type(decoded.__layout) == "table" then
		self:ApplyLayout(decoded.__layout)
		self:SaveLayout()
	end
	if type(decoded.__keybinds) == "table" then
		self:ApplyKeybinds(decoded.__keybinds)
		self:SaveKeybinds()
	end
end

function OwlHub:SaveConfig(configName)
	configName = (configName or ""):gsub("^%s*(.-)%s*$", "%1")
	if configName == "" then
		self:Notify("Configs", "Enter a config name first.", 2.4)
		return false
	end
	local payload = self:SerializeCurrentState()
	self:SaveLayout()
	self:SaveKeybinds()
	MemoryConfigs[configName] = payload

	if type(writefile) == "function" then
		local ok, encoded = pcall(HttpService.JSONEncode, HttpService, payload)
		if ok then
			pcall(function()
				ensureOwlFolder()
				writefile("OwlHub/configs/" .. configName .. ".json", encoded)
			end)
		end
	end
	self:Notify("Configs", "Saved '" .. configName .. "'.", 2.2)
	return true
end

function OwlHub:LoadConfig(configName)
	configName = (configName or ""):gsub("^%s*(.-)%s*$", "%1")
	if configName == "" then
		self:Notify("Configs", "Select or enter a config name.", 2.4)
		return false
	end
	if type(readfile) == "function" and type(isfile) == "function" then
		local path = "OwlHub/configs/" .. configName .. ".json"
		if isfile(path) then
			local okRead, raw = pcall(readfile, path)
			if okRead then
				local okDec, decoded = pcall(HttpService.JSONDecode, HttpService, raw)
				if okDec and type(decoded) == "table" then
					MemoryConfigs[configName] = decoded
					self:ApplySerializedState(decoded)
					self:Notify("Configs", "Loaded '" .. configName .. "'.", 2.2)
					return true
				end
			end
		end
	end
	if MemoryConfigs[configName] then
		self:ApplySerializedState(MemoryConfigs[configName])
		self:Notify("Configs", "Loaded '" .. configName .. "'.", 2.2)
		return true
	end
	self:Notify("Configs", "Config '" .. configName .. "' not found.", 2.5)
	return false
end

function OwlHub:DeleteConfig(configName)
	configName = (configName or ""):gsub("^%s*(.-)%s*$", "%1")
	if configName == "" then return false end
	MemoryConfigs[configName] = nil
	if type(delfile) == "function" and type(isfile) == "function" then
		pcall(function()
			local path = "OwlHub/configs/" .. configName .. ".json"
			if isfile(path) then
				delfile(path)
			end
		end)
	end
	if AutoloadConfigName == configName then
		self:RemoveAutoload()
	end
	self:Notify("Configs", "Deleted '" .. configName .. "'.", 2.2)
	return true
end

function OwlHub:SetAutoload(configName)
	configName = (configName or ""):gsub("^%s*(.-)%s*$", "%1")
	if configName == "" then
		self:Notify("Configs", "Select a config to set autoload.", 2.4)
		return false
	end
	AutoloadConfigName = configName
	if type(writefile) == "function" then
		pcall(function()
			ensureOwlFolder()
			writefile("OwlHub/autoload.txt", configName)
		end)
	end
	self:Notify("Configs", "Autoload set to '" .. configName .. "'.", 2.2)
	return true
end

function OwlHub:RemoveAutoload()
	AutoloadConfigName = "None"
	if type(delfile) == "function" and type(isfile) == "function" then
		pcall(function()
			if isfile("OwlHub/autoload.txt") then
				delfile("OwlHub/autoload.txt")
			end
		end)
	elseif type(writefile) == "function" then
		pcall(function()
			ensureOwlFolder()
			writefile("OwlHub/autoload.txt", "")
		end)
	end
	self:Notify("Configs", "Autoload cleared.", 2.0)
end

-- ============================================================================
-- Main Window Builder
-- ============================================================================
function OwlHub:CreateWindow(opts)
	opts = opts or {}
	local hubName = opts.Name or "OwlHub"
	local gameName = opts.Game or "Half Punch"
	local defaultSize = opts.Size or Vector2.new(710, 480)
	local minSize = opts.MinSize or Vector2.new(560, 380)
	local maxSize = opts.MaxSize or Vector2.new(1080, 760)
	local toggleKey = opts.ToggleKey or Enum.KeyCode.RightShift
	local logoAsset = resolveLogoAsset(opts.LogoAssetId)

	local guiParent = getGuiParent()
	local existing = guiParent:FindFirstChild("OwlHub_UI")
	if existing then
		existing:Destroy()
	end

	local ScreenGui = create("ScreenGui", {
		Name = "OwlHub_UI",
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		DisplayOrder = 100,
	})
	ScreenGui.Parent = guiParent

	-- ========================================================================
	-- Sleek Watermark HUD (OwlHub Logo + Game + FPS + Green/Red Ping Dot)
	-- ========================================================================
	local Watermark = create("Frame", {
		Name = "Watermark",
		Position = UDim2.fromOffset(18, 18),
		Size = UDim2.fromOffset(0, 32),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundColor3 = Theme.Header,
		BorderSizePixel = 0,
		Visible = false,
		ZIndex = 40,
	}, {
		create("UICorner", { CornerRadius = UDim.new(0, 8) }),
	})
	Watermark.Parent = ScreenGui
	local WmStroke = create("UIStroke", { Color = Theme.Border, Thickness = 1 })
	WmStroke.Parent = Watermark

	local WmContent = create("Frame", {
		Size = UDim2.new(0, 0, 1, 0),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
	}, {
		create("UIPadding", {
			PaddingLeft = UDim.new(0, 10),
			PaddingRight = UDim.new(0, 12),
		}),
		create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, 7),
		}),
	})
	WmContent.Parent = Watermark

	-- OwlHub Logo inside Watermark
	if logoAsset then
		local wmLogo = create("ImageLabel", {
			Name = "WmOwlLogo",
			Size = UDim2.fromOffset(18, 18),
			BackgroundTransparency = 1,
			Image = logoAsset,
			ImageColor3 = Theme.Accent,
			ScaleType = Enum.ScaleType.Fit,
			LayoutOrder = 1,
		})
		wmLogo.Parent = WmContent
		registerTheme(function()
			wmLogo.ImageColor3 = Theme.Accent
		end)
	else
		local wmBadgeLbl = create("TextLabel", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Font = Enum.Font.GothamBold,
			Text = "OH",
			TextColor3 = Theme.Accent,
			TextSize = 9,
		})
		local wmBadge = create("Frame", {
			Size = UDim2.fromOffset(18, 18),
			BackgroundColor3 = getAccentTint(),
			BorderSizePixel = 0,
			LayoutOrder = 1,
		}, {
			create("UICorner", { CornerRadius = UDim.new(0, 5) }),
			wmBadgeLbl,
		})
		wmBadge.Parent = WmContent
		registerTheme(function()
			wmBadge.BackgroundColor3 = getAccentTint()
			wmBadgeLbl.TextColor3 = Theme.Accent
		end)
	end

	local WmBrand = create("TextLabel", {
		Size = UDim2.new(0, 0, 1, 0),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		Font = Enum.Font.GothamBold,
		Text = hubName,
		TextColor3 = Theme.Text,
		TextSize = 11,
		LayoutOrder = 2,
	})
	WmBrand.Parent = WmContent
	registerFont(WmBrand, true)

	local WmText = create("TextLabel", {
		Size = UDim2.new(0, 0, 1, 0),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		Font = OwlHub.CurrentFont,
		Text = "•  " .. gameName .. "  •  60 FPS  •",
		TextColor3 = Theme.DimText,
		TextSize = 11,
		LayoutOrder = 3,
	})
	WmText.Parent = WmContent
	registerFont(WmText, false)

	-- Live Ping Status Dot (Green when normal, Red when high)
	local WmPingDot = create("Frame", {
		Name = "PingDot",
		Size = UDim2.fromOffset(7, 7),
		BackgroundColor3 = PING_GOOD_COLOR,
		BorderSizePixel = 0,
		LayoutOrder = 4,
	}, {
		create("UICorner", { CornerRadius = UDim.new(1, 0) }),
	})
	WmPingDot.Parent = WmContent

	local WmPingText = create("TextLabel", {
		Name = "PingText",
		Size = UDim2.new(0, 0, 1, 0),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		Font = OwlHub.CurrentFont,
		Text = "45 ms",
		TextColor3 = Theme.DimText,
		TextSize = 11,
		LayoutOrder = 5,
	})
	WmPingText.Parent = WmContent
	registerFont(WmPingText, false)

	-- ========================================================================
	-- Sleek Keybind List HUD
	-- ========================================================================
	local KeybindHud = create("Frame", {
		Name = "KeybindHud",
		Position = UDim2.fromOffset(18, 60),
		Size = UDim2.fromOffset(216, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = Theme.Section,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Visible = false,
		ZIndex = 40,
	}, {
		create("UICorner", { CornerRadius = UDim.new(0, 8) }),
		create("UIListLayout", {
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, 0),
		}),
	})
	KeybindHud.Parent = ScreenGui
	local KbHudStroke = create("UIStroke", { Color = Theme.Border, Thickness = 1 })
	KbHudStroke.Parent = KeybindHud

	local KbHeader = create("Frame", {
		Size = UDim2.new(1, 0, 0, 28),
		BackgroundColor3 = Theme.Header,
		BorderSizePixel = 0,
		LayoutOrder = 1,
	})
	KbHeader.Parent = KeybindHud

	local kbHeadIcon, setKbHeadIconColor = buildVectorIcon("keybind", 13, Theme.Accent)
	kbHeadIcon.AnchorPoint = Vector2.new(0, 0.5)
	kbHeadIcon.Position = UDim2.new(0, 10, 0.5, 0)
	kbHeadIcon.Parent = KbHeader

	local KbHudTitle = create("TextLabel", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 28, 0.5, 0),
		Size = UDim2.fromOffset(80, 16),
		BackgroundTransparency = 1,
		Font = Enum.Font.GothamBold,
		Text = "Keybinds",
		TextColor3 = Theme.Text,
		TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Left,
	})
	KbHudTitle.Parent = KbHeader
	registerFont(KbHudTitle, true)

	local KbActivePill = create("Frame", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -8, 0.5, 0),
		Size = UDim2.fromOffset(0, 16),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundColor3 = getAccentTint(),
		BorderSizePixel = 0,
	}, {
		create("UICorner", { CornerRadius = UDim.new(0, 4) }),
		create("UIPadding", { PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 6) }),
	})
	KbActivePill.Parent = KbHeader

	local KbActiveCountLbl = create("TextLabel", {
		Size = UDim2.new(0, 0, 1, 0),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		Font = OwlHub.CurrentFont,
		Text = "0 active",
		TextColor3 = Theme.Accent,
		TextSize = 10,
	})
	KbActiveCountLbl.Parent = KbActivePill
	registerFont(KbActiveCountLbl, false)

	local KbDivider = create("Frame", {
		Size = UDim2.new(1, 0, 0, 1),
		BackgroundColor3 = Theme.Outline,
		BorderSizePixel = 0,
		LayoutOrder = 2,
	})
	KbDivider.Parent = KeybindHud

	local KbBody = create("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		LayoutOrder = 3,
	}, {
		create("UIPadding", {
			PaddingTop = UDim.new(0, 8),
			PaddingBottom = UDim.new(0, 9),
			PaddingLeft = UDim.new(0, 10),
			PaddingRight = UDim.new(0, 10),
		}),
		create("UIListLayout", {
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, 6),
		}),
	})
	KbBody.Parent = KeybindHud

	local KbEmptyLbl = create("TextLabel", {
		Size = UDim2.new(1, 0, 0, 16),
		BackgroundTransparency = 1,
		Font = OwlHub.CurrentFont,
		Text = "No keybinds bound",
		TextColor3 = Theme.FaintText,
		TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Left,
		Visible = false,
	})
	KbEmptyLbl.Parent = KbBody
	registerFont(KbEmptyLbl, false)

	local KbHudRows = {}

	-- Floating Toggle Button HUD
	local TogglePillBtn = create("TextButton", {
		Name = "FloatingToggleBtn",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 16, 0.5, 0),
		Size = UDim2.fromOffset(42, 42),
		BackgroundColor3 = Theme.Section,
		BorderSizePixel = 0,
		Text = "",
		AutoButtonColor = false,
		Visible = false,
		ZIndex = 45,
	}, {
		create("UICorner", { CornerRadius = UDim.new(0, 11) }),
	})
	TogglePillBtn.Parent = ScreenGui
	local TogglePillStroke = create("UIStroke", { Color = Theme.Accent, Thickness = 1.2 })
	TogglePillStroke.Parent = TogglePillBtn

	if logoAsset then
		local tImg = create("ImageLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(26, 26),
			BackgroundTransparency = 1,
			Image = logoAsset,
			ImageColor3 = Theme.Accent,
			ScaleType = Enum.ScaleType.Fit,
		})
		tImg.Parent = TogglePillBtn
		registerTheme(function()
			tImg.ImageColor3 = Theme.Accent
		end)
	else
		local tLbl = create("TextLabel", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Font = Enum.Font.GothamBold,
			Text = "OH",
			TextColor3 = Theme.Accent,
			TextSize = 13,
		})
		tLbl.Parent = TogglePillBtn
		registerTheme(function()
			tLbl.TextColor3 = Theme.Accent
		end)
	end

	registerTheme(function()
		Watermark.BackgroundColor3 = Theme.Header
		WmStroke.Color = Theme.Border
		WmBrand.TextColor3 = Theme.Text
		WmText.TextColor3 = Theme.DimText
		WmPingText.TextColor3 = Theme.DimText

		KeybindHud.BackgroundColor3 = Theme.Section
		KbHudStroke.Color = Theme.Border
		KbHeader.BackgroundColor3 = Theme.Header
		setKbHeadIconColor(Theme.Accent, false)
		KbHudTitle.TextColor3 = Theme.Text
		KbActivePill.BackgroundColor3 = getAccentTint()
		KbActiveCountLbl.TextColor3 = Theme.Accent
		KbDivider.BackgroundColor3 = Theme.Outline
		KbEmptyLbl.TextColor3 = Theme.FaintText

		TogglePillBtn.BackgroundColor3 = Theme.Section
		TogglePillStroke.Color = Theme.Accent
	end)

	-- ========================================================================
	-- Sleek Animated Toast Notifications
	-- ========================================================================
	local NotifyHost = create("Frame", {
		Name = "Notifications",
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -18, 1, -18),
		Size = UDim2.fromOffset(296, 360),
		BackgroundTransparency = 1,
		ZIndex = 50,
	}, {
		create("UIListLayout", {
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Bottom,
			Padding = UDim.new(0, 8),
		}),
	})
	NotifyHost.Parent = ScreenGui

	local function resolveToastIconKind(title)
		local lower = string.lower(tostring(title or ""))
		if string.find(lower, "kill", 1, true) or string.find(lower, "combat", 1, true) then
			return "combat"
		elseif string.find(lower, "config", 1, true) then
			return "folder"
		elseif string.find(lower, "theme", 1, true) then
			return "visuals"
		end
		return "info"
	end

	function OwlHub:Notify(title, body, duration, iconOverride)
		if self.Unloaded then return end
		duration = duration or 2.5

		local slot = create("Frame", {
			Size = UDim2.new(1, 0, 0, 52),
			BackgroundTransparency = 1,
		})
		slot.Parent = NotifyHost

		local toast = create("Frame", {
			Position = UDim2.fromOffset(28, 0),
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = Theme.Section,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ClipsDescendants = true,
		}, {
			create("UICorner", { CornerRadius = UDim.new(0, 8) }),
		})
		toast.Parent = slot

		local toastStroke = create("UIStroke", {
			Color = Theme.Border,
			Thickness = 1,
			Transparency = 1,
		})
		toastStroke.Parent = toast

		local iconBadge = create("Frame", {
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 10, 0.5, -1),
			Size = UDim2.fromOffset(26, 26),
			BackgroundColor3 = getAccentTint(),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
		}, {
			create("UICorner", { CornerRadius = UDim.new(0, 6) }),
		})
		iconBadge.Parent = toast

		local badgeStroke = create("UIStroke", {
			Color = Theme.Accent,
			Thickness = 1,
			Transparency = 1,
		})
		badgeStroke.Parent = iconBadge

		local nIcon = buildVectorIcon(iconOverride or resolveToastIconKind(title), 14, Theme.Accent)
		nIcon.AnchorPoint = Vector2.new(0.5, 0.5)
		nIcon.Position = UDim2.fromScale(0.5, 0.5)
		nIcon.Parent = iconBadge

		local nGlyph = nIcon:FindFirstChild("GlowGlyph") or nIcon:FindFirstChildWhichIsA("ImageLabel") or nIcon:FindFirstChildWhichIsA("TextLabel")
		if nGlyph then
			if nGlyph:IsA("ImageLabel") then
				nGlyph.ImageTransparency = 1
			elseif nGlyph:IsA("TextLabel") then
				nGlyph.TextTransparency = 1
			end
		end

		local titleLbl = create("TextLabel", {
			Position = UDim2.fromOffset(44, 8),
			Size = UDim2.new(1, -54, 0, 15),
			BackgroundTransparency = 1,
			Font = Enum.Font.GothamBold,
			Text = title,
			TextColor3 = Theme.Text,
			TextSize = 12,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTransparency = 1,
		})
		titleLbl.Parent = toast

		local bodyLbl = create("TextLabel", {
			Position = UDim2.fromOffset(44, 25),
			Size = UDim2.new(1, -54, 0, 16),
			BackgroundTransparency = 1,
			Font = self.CurrentFont,
			Text = body,
			TextColor3 = Theme.DimText,
			TextSize = 11,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			TextTransparency = 1,
		})
		bodyLbl.Parent = toast

		local progFill = create("Frame", {
			AnchorPoint = Vector2.new(0, 1),
			Position = UDim2.fromOffset(8, 0) + UDim2.fromScale(0, 1),
			Size = UDim2.new(1, -16, 0, 2),
			BackgroundColor3 = Theme.Accent,
			BackgroundTransparency = 0.25,
			BorderSizePixel = 0,
		}, {
			create("UICorner", { CornerRadius = UDim.new(1, 0) }),
		})
		progFill.Parent = toast

		tween(toast, 0.24, { Position = UDim2.fromOffset(0, 0), BackgroundTransparency = 0.03 }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
		tween(toastStroke, 0.22, { Transparency = 0 })
		tween(iconBadge, 0.22, { BackgroundTransparency = 0 })
		tween(badgeStroke, 0.22, { Transparency = 0.55 })
		if nGlyph then
			if nGlyph:IsA("ImageLabel") then
				tween(nGlyph, 0.22, { ImageTransparency = 0 })
			elseif nGlyph:IsA("TextLabel") then
				tween(nGlyph, 0.22, { TextTransparency = 0 })
			end
		end
		tween(titleLbl, 0.22, { TextTransparency = 0 })
		tween(bodyLbl, 0.22, { TextTransparency = 0 })

		TweenService:Create(
			progFill,
			TweenInfo.new(duration, Enum.EasingStyle.Linear, Enum.EasingDirection.Out),
			{ Size = UDim2.new(0, 0, 0, 2) }
		):Play()

		task.delay(duration, function()
			if not slot or not slot.Parent then return end
			tween(toast, 0.22, { Position = UDim2.fromOffset(26, 0), BackgroundTransparency = 1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
			tween(toastStroke, 0.2, { Transparency = 1 })
			tween(iconBadge, 0.2, { BackgroundTransparency = 1 })
			tween(badgeStroke, 0.2, { Transparency = 1 })
			if nGlyph then
				if nGlyph:IsA("ImageLabel") then
					tween(nGlyph, 0.2, { ImageTransparency = 1 })
				elseif nGlyph:IsA("TextLabel") then
					tween(nGlyph, 0.2, { TextTransparency = 1 })
				end
			end
			tween(titleLbl, 0.2, { TextTransparency = 1 })
			tween(bodyLbl, 0.2, { TextTransparency = 1 })
			tween(progFill, 0.2, { BackgroundTransparency = 1 })
			task.delay(0.24, function()
				if slot and slot.Parent then
					slot:Destroy()
				end
			end)
		end)
	end

	-- ========================================================================
	-- Main Window Outer Frame (Zero Protruding Corners!)
	-- ========================================================================
	local CORNER_R = 10

	local Main = create("Frame", {
		Name = "MainWindow",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(defaultSize.X, defaultSize.Y),
		BackgroundColor3 = Theme.Window,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Visible = false,
	}, {
		create("UICorner", { CornerRadius = UDim.new(0, CORNER_R) }),
	})
	Main.Parent = ScreenGui

	local WindowScale = create("UIScale", { Scale = 0.94 })
	WindowScale.Parent = Main
	local baseScale = 1.0

	local MainStroke = create("UIStroke", {
		Color = Theme.Border,
		Thickness = 1,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	})
	MainStroke.Parent = Main

	-- ========================================================================
	-- Startup Splash Loader (Plays Once on Script Launch Before Opening Main)
	-- ========================================================================
	local LoaderCard = create("Frame", {
		Name = "OwlHub_StartupLoader",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(336, 160),
		BackgroundColor3 = Theme.Window,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		ZIndex = 120,
	}, {
		create("UICorner", { CornerRadius = UDim.new(0, 11) }),
	})
	LoaderCard.Parent = ScreenGui

	local LoaderScale = create("UIScale", { Scale = 0.9 })
	LoaderScale.Parent = LoaderCard
	tween(LoaderScale, 0.22, { Scale = 1.0 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)

	local LoaderStroke = create("UIStroke", {
		Color = Theme.Border,
		Thickness = 1,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	})
	LoaderStroke.Parent = LoaderCard

	local LoaderLogoImg = nil
	local LoaderBadge = nil
	local LoaderBadgeLbl = nil
	if logoAsset then
		LoaderLogoImg = create("ImageLabel", {
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.new(0.5, 0, 0, 20),
			Size = UDim2.fromOffset(38, 38),
			BackgroundTransparency = 1,
			Image = logoAsset,
			ImageColor3 = Theme.Accent,
			ScaleType = Enum.ScaleType.Fit,
			ZIndex = 122,
		})
		LoaderLogoImg.Parent = LoaderCard
	else
		LoaderBadgeLbl = create("TextLabel", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Font = Enum.Font.GothamBold,
			Text = "OH",
			TextColor3 = Theme.Accent,
			TextSize = 14,
			ZIndex = 123,
		})
		LoaderBadge = create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.new(0.5, 0, 0, 20),
			Size = UDim2.fromOffset(38, 38),
			BackgroundColor3 = getAccentTint(),
			BorderSizePixel = 0,
			ZIndex = 122,
		}, {
			create("UICorner", { CornerRadius = UDim.new(0, 9) }),
			LoaderBadgeLbl,
		})
		LoaderBadge.Parent = LoaderCard
	end

	local LoaderTitle = create("TextLabel", {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 64),
		Size = UDim2.new(1, -40, 0, 22),
		BackgroundTransparency = 1,
		Font = Enum.Font.GothamBold,
		Text = hubName,
		TextColor3 = Theme.Text,
		TextSize = 16,
		ZIndex = 122,
	})
	LoaderTitle.Parent = LoaderCard

	local LoaderStatus = create("TextLabel", {
		Position = UDim2.new(0, 26, 0, 102),
		Size = UDim2.new(1, -96, 0, 16),
		BackgroundTransparency = 1,
		Font = OwlHub.CurrentFont,
		Text = "Initializing interface...",
		TextColor3 = Theme.DimText,
		TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 122,
	})
	LoaderStatus.Parent = LoaderCard

	local LoaderPct = create("TextLabel", {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -26, 0, 102),
		Size = UDim2.fromOffset(44, 16),
		BackgroundTransparency = 1,
		Font = Enum.Font.GothamBold,
		Text = "12%",
		TextColor3 = Theme.Accent,
		TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Right,
		ZIndex = 122,
	})
	LoaderPct.Parent = LoaderCard

	local LoaderTrack = create("Frame", {
		Position = UDim2.new(0, 26, 0, 124),
		Size = UDim2.new(1, -52, 0, 6),
		BackgroundColor3 = Theme.Control,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		ZIndex = 122,
	}, {
		create("UICorner", { CornerRadius = UDim.new(1, 0) }),
	})
	LoaderTrack.Parent = LoaderCard

	local LoaderTrackStroke = create("UIStroke", {
		Color = Theme.Border,
		Thickness = 1,
	})
	LoaderTrackStroke.Parent = LoaderTrack

	local LoaderFill = create("Frame", {
		Size = UDim2.fromScale(0.12, 1),
		BackgroundColor3 = Theme.Accent,
		BorderSizePixel = 0,
		ZIndex = 123,
	}, {
		create("UICorner", { CornerRadius = UDim.new(1, 0) }),
	})
	LoaderFill.Parent = LoaderTrack

	registerTheme(function()
		if not LoaderCard or not LoaderCard.Parent then return end
		LoaderCard.BackgroundColor3 = Theme.Window
		LoaderStroke.Color = Theme.Border
		LoaderTitle.TextColor3 = Theme.Text
		LoaderStatus.TextColor3 = Theme.DimText
		LoaderPct.TextColor3 = Theme.Accent
		LoaderTrack.BackgroundColor3 = Theme.Control
		LoaderTrackStroke.Color = Theme.Border
		LoaderFill.BackgroundColor3 = Theme.Accent
		if LoaderLogoImg then LoaderLogoImg.ImageColor3 = Theme.Accent end
		if LoaderBadge then LoaderBadge.BackgroundColor3 = getAccentTint() end
		if LoaderBadgeLbl then LoaderBadgeLbl.TextColor3 = Theme.Accent end
	end)

	-- ========================================================================
	-- Left Icon Rail (Rounded Outer Left Corners, Flush Right Edge)
	-- ========================================================================
	local RAIL_W = 58
	local HEADER_H = 46
	local FOOTER_H = 30

	local LeftRail = create("Frame", {
		Name = "LeftRail",
		Position = UDim2.fromOffset(0, 0),
		Size = UDim2.new(0, RAIL_W, 1, -FOOTER_H),
		BackgroundColor3 = Theme.Header,
		BorderSizePixel = 0,
		ZIndex = 3,
	}, {
		create("UICorner", { CornerRadius = UDim.new(0, CORNER_R) }),
	})
	LeftRail.Parent = Main

	-- Square-off inner right edge of LeftRail so only top-left corner stays rounded
	local LeftRailRightPatch = create("Frame", {
		Name = "RightEdgePatch",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.fromScale(1, 0),
		Size = UDim2.new(0, CORNER_R, 1, 0),
		BackgroundColor3 = Theme.Header,
		BorderSizePixel = 0,
		ZIndex = 3,
	})
	LeftRailRightPatch.Parent = LeftRail

	local RailDivider = create("Frame", {
		Name = "RailDivider",
		Position = UDim2.fromOffset(RAIL_W, 0),
		Size = UDim2.new(0, 1, 1, -FOOTER_H),
		BackgroundColor3 = Theme.Outline,
		BorderSizePixel = 0,
		ZIndex = 5,
	})
	RailDivider.Parent = Main

	local LogoBox = create("Frame", {
		Name = "LogoBox",
		Position = UDim2.fromOffset(0, 0),
		Size = UDim2.fromOffset(RAIL_W, HEADER_H + 6),
		BackgroundTransparency = 1,
		ZIndex = 4,
	})
	LogoBox.Parent = LeftRail

	if logoAsset then
		local logoImg = create("ImageLabel", {
			Name = "OwlLogo",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.52),
			Size = UDim2.fromOffset(32, 32),
			BackgroundTransparency = 1,
			Image = logoAsset,
			ImageColor3 = Theme.Accent,
			ScaleType = Enum.ScaleType.Fit,
			ZIndex = 4,
		})
		logoImg.Parent = LogoBox
		registerTheme(function()
			logoImg.ImageColor3 = Theme.Accent
		end)
	else
		local badgeLbl = create("TextLabel", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Font = Enum.Font.GothamBold,
			Text = "OH",
			TextColor3 = Theme.Accent,
			TextSize = 12,
			ZIndex = 4,
		})
		local badge = create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.52),
			Size = UDim2.fromOffset(32, 32),
			BackgroundColor3 = getAccentTint(),
			BorderSizePixel = 0,
			ZIndex = 4,
		}, {
			create("UICorner", { CornerRadius = UDim.new(0, 8) }),
			badgeLbl,
		})
		badge.Parent = LogoBox
		registerTheme(function()
			badge.BackgroundColor3 = getAccentTint()
			badgeLbl.TextColor3 = Theme.Accent
		end)
	end

	local TabList = create("Frame", {
		Name = "TabList",
		Position = UDim2.fromOffset(0, HEADER_H + 14),
		Size = UDim2.new(1, 0, 1, -(HEADER_H + 22)),
		BackgroundTransparency = 1,
		ZIndex = 4,
	}, {
		create("UIListLayout", {
			SortOrder = Enum.SortOrder.LayoutOrder,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			Padding = UDim.new(0, 10),
		}),
	})
	TabList.Parent = LeftRail

	-- ========================================================================
	-- Top Header Bar (Rounded Top-Right Corner, Flush Left/Bottom Edges)
	-- ========================================================================
	local Header = create("Frame", {
		Name = "Header",
		Position = UDim2.fromOffset(RAIL_W + 1, 0),
		Size = UDim2.new(1, -(RAIL_W + 1), 0, HEADER_H),
		BackgroundColor3 = Theme.Header,
		BorderSizePixel = 0,
		ZIndex = 3,
	}, {
		create("UICorner", { CornerRadius = UDim.new(0, CORNER_R) }),
	})
	Header.Parent = Main

	local HeaderLeftPatch = create("Frame", {
		Name = "LeftEdgePatch",
		Position = UDim2.fromOffset(0, 0),
		Size = UDim2.new(0, CORNER_R, 1, 0),
		BackgroundColor3 = Theme.Header,
		BorderSizePixel = 0,
		ZIndex = 3,
	})
	HeaderLeftPatch.Parent = Header

	local HeaderBottomPatch = create("Frame", {
		Name = "BottomEdgePatch",
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromScale(0, 1),
		Size = UDim2.new(1, 0, 0, CORNER_R),
		BackgroundColor3 = Theme.Header,
		BorderSizePixel = 0,
		ZIndex = 3,
	})
	HeaderBottomPatch.Parent = Header

	local HeaderDivider = create("Frame", {
		Name = "HeaderDivider",
		Position = UDim2.fromOffset(RAIL_W + 1, HEADER_H),
		Size = UDim2.new(1, -(RAIL_W + 1), 0, 1),
		BackgroundColor3 = Theme.Outline,
		BorderSizePixel = 0,
		ZIndex = 5,
	})
	HeaderDivider.Parent = Main

	local HeaderIconHolder = create("Frame", {
		Name = "HeaderIconHolder",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 16, 0.5, 0),
		Size = UDim2.fromOffset(18, 18),
		BackgroundTransparency = 1,
		ZIndex = 4,
	})
	HeaderIconHolder.Parent = Header

	local currentHeaderIconSetter = nil
	registerTheme(function()
		if currentHeaderIconSetter then
			currentHeaderIconSetter(Theme.Accent, false)
		end
	end)

	local HeaderTitle = create("TextLabel", {
		Name = "HeaderTitle",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 42, 0.5, 0),
		Size = UDim2.new(0.4, 0, 0, 22),
		BackgroundTransparency = 1,
		Font = Enum.Font.GothamBold,
		Text = "Combat",
		TextColor3 = Theme.Text,
		TextSize = 14,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 4,
	})
	HeaderTitle.Parent = Header
	registerFont(HeaderTitle, true)

	local SearchBox = create("Frame", {
		Name = "SearchBox",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -14, 0.5, 0),
		Size = UDim2.fromOffset(195, 27),
		BackgroundColor3 = Theme.Control,
		BorderSizePixel = 0,
		ZIndex = 4,
	}, {
		create("UICorner", { CornerRadius = UDim.new(0, 6) }),
	})
	SearchBox.Parent = Header

	local SearchStroke = create("UIStroke", {
		Color = Theme.Border,
		Thickness = 1,
	})
	SearchStroke.Parent = SearchBox

	local searchIcon, setSearchIconColor = buildVectorIcon("search", 13, Theme.FaintText)
	searchIcon.AnchorPoint = Vector2.new(0, 0.5)
	searchIcon.Position = UDim2.new(0, 9, 0.5, 0)
	searchIcon.ZIndex = 4
	searchIcon.Parent = SearchBox

	local SearchInput = create("TextBox", {
		Name = "SearchInput",
		Position = UDim2.fromOffset(27, 0),
		Size = UDim2.new(1, -33, 1, 0),
		BackgroundTransparency = 1,
		Font = OwlHub.CurrentFont,
		PlaceholderText = "Search",
		PlaceholderColor3 = Theme.FaintText,
		Text = "",
		TextColor3 = Theme.Text,
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
		ClearTextOnFocus = false,
		ZIndex = 4,
	})
	SearchInput.Parent = SearchBox
	registerFont(SearchInput, false)

	local searchFocused = false
	trackConn(SearchInput.Focused:Connect(function()
		searchFocused = true
		tween(SearchStroke, 0.14, { Color = Theme.Accent })
		setSearchIconColor(Theme.Accent, true)
	end))
	trackConn(SearchInput.FocusLost:Connect(function()
		searchFocused = false
		tween(SearchStroke, 0.14, { Color = Theme.Border })
		setSearchIconColor(Theme.FaintText, true)
	end))

	-- ========================================================================
	-- Content Viewport
	-- ========================================================================
	local ContentHost = create("Frame", {
		Name = "ContentHost",
		Position = UDim2.fromOffset(RAIL_W + 1, HEADER_H + 1),
		Size = UDim2.new(1, -(RAIL_W + 1), 1, -(HEADER_H + FOOTER_H + 2)),
		BackgroundColor3 = Theme.Window,
		BorderSizePixel = 0,
		ClipsDescendants = true,
	})
	ContentHost.Parent = Main

	-- ========================================================================
	-- Bottom Footer Bar (Rounded Bottom Corners, Flush Top Edge) + Resize Grip
	-- ========================================================================
	local FooterDivider = create("Frame", {
		Name = "FooterDivider",
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 0, 1, -FOOTER_H),
		Size = UDim2.new(1, 0, 0, 1),
		BackgroundColor3 = Theme.Outline,
		BorderSizePixel = 0,
		ZIndex = 5,
	})
	FooterDivider.Parent = Main

	local Footer = create("Frame", {
		Name = "Footer",
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromScale(0, 1),
		Size = UDim2.new(1, 0, 0, FOOTER_H),
		BackgroundColor3 = Theme.Header,
		BorderSizePixel = 0,
		ZIndex = 3,
	}, {
		create("UICorner", { CornerRadius = UDim.new(0, CORNER_R) }),
	})
	Footer.Parent = Main

	local FooterTopPatch = create("Frame", {
		Name = "TopEdgePatch",
		Position = UDim2.fromOffset(0, 0),
		Size = UDim2.new(1, 0, 0, CORNER_R),
		BackgroundColor3 = Theme.Header,
		BorderSizePixel = 0,
		ZIndex = 3,
	})
	FooterTopPatch.Parent = Footer

	local FooterLeft = create("TextLabel", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 14, 0.5, 0),
		Size = UDim2.new(0.5, 0, 0, 16),
		BackgroundTransparency = 1,
		Font = OwlHub.CurrentFont,
		Text = string.lower(hubName) .. "  •  " .. gameName,
		TextColor3 = Theme.Accent,
		TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 4,
	})
	FooterLeft.Parent = Footer
	registerFont(FooterLeft, false)

	local FooterRight = create("TextLabel", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -26, 0.5, 0),
		Size = UDim2.new(0.45, 0, 0, 16),
		BackgroundTransparency = 1,
		Font = OwlHub.CurrentFont,
		Text = formatKeyCode(toggleKey),
		TextColor3 = Theme.FaintText,
		TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Right,
		ZIndex = 4,
	})
	FooterRight.Parent = Footer
	registerFont(FooterRight, false)

	local ResizeGrip = create("TextButton", {
		Name = "ResizeGrip",
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -5, 1, -5),
		Size = UDim2.fromOffset(15, 15),
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		ZIndex = 6,
	})
	ResizeGrip.Parent = Footer

	local gripDots = {}
	for _, xy in ipairs({
		{ 10, 3 },
		{ 6, 7 }, { 10, 7 },
		{ 2, 11 }, { 6, 11 }, { 10, 11 },
	}) do
		local d = create("Frame", {
			Position = UDim2.fromOffset(xy[1], xy[2]),
			Size = UDim2.fromOffset(2, 2),
			BackgroundColor3 = Theme.FaintText,
			BorderSizePixel = 0,
			ZIndex = 6,
		}, {
			create("UICorner", { CornerRadius = UDim.new(1, 0) }),
		})
		d.Parent = ResizeGrip
		gripDots[#gripDots + 1] = d
	end

	-- Bind global shell theme updates
	registerTheme(function()
		Main.BackgroundColor3 = Theme.Window
		MainStroke.Color = (OwlHub.Flags._PreviewGlow == true) and Theme.Accent or Theme.Border

		LeftRail.BackgroundColor3 = Theme.Header
		LeftRailRightPatch.BackgroundColor3 = Theme.Header
		RailDivider.BackgroundColor3 = Theme.Outline

		Header.BackgroundColor3 = Theme.Header
		HeaderLeftPatch.BackgroundColor3 = Theme.Header
		HeaderBottomPatch.BackgroundColor3 = Theme.Header
		HeaderDivider.BackgroundColor3 = Theme.Outline
		HeaderTitle.TextColor3 = Theme.Text

		SearchBox.BackgroundColor3 = Theme.Control
		SearchStroke.Color = searchFocused and Theme.Accent or Theme.Border
		SearchInput.PlaceholderColor3 = Theme.FaintText
		SearchInput.TextColor3 = Theme.Text
		setSearchIconColor(searchFocused and Theme.Accent or Theme.FaintText, false)

		ContentHost.BackgroundColor3 = Theme.Window

		FooterDivider.BackgroundColor3 = Theme.Outline
		Footer.BackgroundColor3 = Theme.Header
		FooterTopPatch.BackgroundColor3 = Theme.Header
		FooterLeft.TextColor3 = Theme.Accent
		FooterRight.TextColor3 = Theme.FaintText
		for _, d in ipairs(gripDots) do
			d.BackgroundColor3 = Theme.FaintText
		end
	end)

	-- ========================================================================
	-- Window & HUD Dragging + Resizing
	-- ========================================================================
	local function makeDraggable(dragHandle, moveTarget, onDraggedState)
		local isDragging = false
		local moved = false
		local startInput, startPos
		trackConn(dragHandle.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1
				or input.UserInputType == Enum.UserInputType.Touch then
				isDragging = true
				moved = false
				startInput = input.Position
				startPos = moveTarget.Position
			end
		end))
		trackConn(UserInputService.InputChanged:Connect(function(input)
			if isDragging and (input.UserInputType == Enum.UserInputType.MouseMovement
				or input.UserInputType == Enum.UserInputType.Touch) then
				local delta = input.Position - startInput
				if delta.Magnitude > 6 then
					moved = true
					if onDraggedState then onDraggedState(true) end
				end
				moveTarget.Position = UDim2.new(
					startPos.X.Scale,
					startPos.X.Offset + delta.X,
					startPos.Y.Scale,
					startPos.Y.Offset + delta.Y
				)
			end
		end))
		trackConn(UserInputService.InputEnded:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1
				or input.UserInputType == Enum.UserInputType.Touch then
				local wasDragging = isDragging
				isDragging = false
				if moved and wasDragging then
					OwlHub:SaveLayout()
				end
				if moved and onDraggedState then
					task.defer(function()
						onDraggedState(false)
					end)
				end
			end
		end))
	end

	OwlHub.HudElements = {
		Main = Main,
		Watermark = Watermark,
		KeybindHud = KeybindHud,
		TogglePill = TogglePillBtn,
	}

	local togglePillWasDragged = false
	makeDraggable(Header, Main)
	makeDraggable(LogoBox, Main)
	makeDraggable(Watermark, Watermark)
	makeDraggable(KbHeader, KeybindHud)
	makeDraggable(TogglePillBtn, TogglePillBtn, function(v)
		togglePillWasDragged = v
	end)

	local resizing = false
	local resizeStartMouse, resizeStartSize

	trackConn(ResizeGrip.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			resizing = true
			resizeStartMouse = input.Position
			resizeStartSize = Main.AbsoluteSize / math.max(WindowScale.Scale, 0.1)
		end
	end))

	trackConn(UserInputService.InputChanged:Connect(function(input)
		if resizing and (input.UserInputType == Enum.UserInputType.MouseMovement
			or input.UserInputType == Enum.UserInputType.Touch) then
			local delta = (input.Position - resizeStartMouse) / math.max(WindowScale.Scale, 0.1)
			local newW = math.clamp(resizeStartSize.X + delta.X, minSize.X, maxSize.X)
			local newH = math.clamp(resizeStartSize.Y + delta.Y, minSize.Y, maxSize.Y)
			Main.Size = UDim2.fromOffset(newW, newH)
		end
	end))

	trackConn(UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then
			if resizing then
				resizing = false
				OwlHub:SaveLayout()
			end
		end
	end))

	-- ========================================================================
	-- Window State, Smooth Inertial Mouse-Wheel Scrolling & Keybinds
	-- ========================================================================
	local Window = {
		ScreenGui = ScreenGui,
		Main = Main,
		Tabs = {},
		ActiveTab = nil,
		Visible = false,
		_loading = true,
		ToggleKey = toggleKey,
		KeybindEntries = {},
		ListeningControl = nil,
	}

	function Window:SetLoaderProgress(pct, statusText)
		if not LoaderCard or not LoaderCard.Parent then return end
		local clamped = math.clamp(pct or 0, 0, 1)
		if statusText then
			LoaderStatus.Text = statusText
		end
		LoaderPct.Text = string.format("%d%%", math.floor(clamped * 100 + 0.5))
		tween(LoaderFill, 0.38, { Size = UDim2.fromScale(clamped, 1) }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	end

	function Window:FinishLoader(onReady)
		task.spawn(function()
			if LoaderCard and LoaderCard.Parent then
				self:SetLoaderProgress(0.65, "Applying saved settings...")
				task.wait(0.55)
				if OwlHub.Unloaded then return end
				self:SetLoaderProgress(0.88, "Starting Half Punch engine...")
				task.wait(0.55)
				if OwlHub.Unloaded then return end
				self:SetLoaderProgress(1.0, "Ready")
				task.wait(0.55)
				if OwlHub.Unloaded then return end
				if LoaderCard and LoaderCard.Parent then
					tween(LoaderScale, 0.24, { Scale = 0.92 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
					tween(LoaderCard, 0.24, { BackgroundTransparency = 1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
					tween(LoaderStroke, 0.22, { Transparency = 1 })
					tween(LoaderTitle, 0.2, { TextTransparency = 1 })
					tween(LoaderStatus, 0.2, { TextTransparency = 1 })
					tween(LoaderPct, 0.2, { TextTransparency = 1 })
					tween(LoaderTrack, 0.2, { BackgroundTransparency = 1 })
					tween(LoaderTrackStroke, 0.2, { Transparency = 1 })
					tween(LoaderFill, 0.2, { BackgroundTransparency = 1 })
					if LoaderLogoImg then tween(LoaderLogoImg, 0.2, { ImageTransparency = 1 }) end
					if LoaderBadge then tween(LoaderBadge, 0.2, { BackgroundTransparency = 1 }) end
					if LoaderBadgeLbl then tween(LoaderBadgeLbl, 0.2, { TextTransparency = 1 }) end
					task.wait(0.25)
					if LoaderCard and LoaderCard.Parent then
						LoaderCard:Destroy()
					end
				end
			end
			if OwlHub.Unloaded then return end
			self._loading = false
			self:SetVisible(true)
			if type(onReady) == "function" then
				onReady()
			end
		end)
	end

	function Window:SetUIScale(s)
		baseScale = math.clamp(s, 0.75, 1.35)
		if self.Visible then
			tween(WindowScale, 0.18, { Scale = baseScale })
		end
	end

	function Window:SetToggleKey(newKey)
		self.ToggleKey = newKey
		FooterRight.Text = formatKeyCode(newKey)
	end

	function Window:SetVisible(state)
		if self.Visible == state then return end
		self.Visible = state
		if state then
			Main.Visible = true
			WindowScale.Scale = baseScale * 0.94
			tween(WindowScale, 0.2, { Scale = baseScale }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
		else
			tween(WindowScale, 0.15, { Scale = baseScale * 0.94 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
			task.delay(0.15, function()
				if not self.Visible then
					Main.Visible = false
				end
			end)
		end
	end

	function Window:Toggle()
		if self._loading then return end
		self:SetVisible(not self.Visible)
	end

	trackConn(TogglePillBtn.MouseButton1Click:Connect(function()
		if togglePillWasDragged then return end
		Window:Toggle()
	end))

	function Window:Unload()
		if OwlHub.Unloaded then return end
		OwlHub.Unloaded = true
		if OWL_ENV and OWL_ENV.OwlHubUnload == self._unloadFn then
			OWL_ENV.OwlHubUnload = nil
		end
		for _, fn in ipairs(OwlHub.CleanupCallbacks) do
			pcall(fn)
		end
		for _, conn in ipairs(OwlHub.Connections) do
			pcall(function() conn:Disconnect() end)
		end
		table.clear(OwlHub.Connections)
		table.clear(OwlHub.ThemeListeners)
		table.clear(OwlHub.FontListeners)
		table.clear(OwlHub.CleanupCallbacks)
		if ScreenGui and ScreenGui.Parent then
			ScreenGui:Destroy()
		end
	end
	Window._unloadFn = function()
		Window:Unload()
	end
	if OWL_ENV then
		OWL_ENV.OwlHubUnload = Window._unloadFn
	end

	local function refreshKeybindHud(instant)
		local boundCount = 0
		local activeCount = 0

		for idx, entry in ipairs(Window.KeybindEntries) do
			local rowData = KbHudRows[entry]
			if not rowData then
				local row = create("Frame", {
					Size = UDim2.new(1, 0, 0, 20),
					BackgroundTransparency = 1,
					LayoutOrder = idx,
				})
				row.Parent = KbBody

				local dot = create("Frame", {
					Name = "StatusDot",
					AnchorPoint = Vector2.new(0, 0.5),
					Position = UDim2.new(0, 0, 0.5, 0),
					Size = UDim2.fromOffset(6, 6),
					BackgroundColor3 = Theme.FaintText,
					BackgroundTransparency = 0.45,
					BorderSizePixel = 0,
				}, {
					create("UICorner", { CornerRadius = UDim.new(1, 0) }),
				})
				dot.Parent = row

				local nLbl = create("TextLabel", {
					Name = "Name",
					AnchorPoint = Vector2.new(0, 0.5),
					Position = UDim2.new(0, 13, 0.5, 0),
					Size = UDim2.new(1, -66, 1, 0),
					BackgroundTransparency = 1,
					Font = OwlHub.CurrentFont,
					Text = entry.Name,
					TextColor3 = Theme.DimText,
					TextSize = 11,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextTruncate = Enum.TextTruncate.AtEnd,
				})
				nLbl.Parent = row
				registerFont(nLbl, false)

				local cap = create("Frame", {
					Name = "KeyCap",
					AnchorPoint = Vector2.new(1, 0.5),
					Position = UDim2.new(1, 0, 0.5, 0),
					Size = UDim2.fromOffset(0, 18),
					AutomaticSize = Enum.AutomaticSize.X,
					BackgroundColor3 = Theme.Control,
					BorderSizePixel = 0,
				}, {
					create("UICorner", { CornerRadius = UDim.new(0, 4) }),
					create("UIPadding", { PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 6) }),
				})
				cap.Parent = row

				local capStroke = create("UIStroke", {
					Color = Theme.Border,
					Thickness = 1,
				})
				capStroke.Parent = cap

				local kLbl = create("TextLabel", {
					Name = "KeyText",
					Size = UDim2.new(0, 0, 1, 0),
					AutomaticSize = Enum.AutomaticSize.X,
					BackgroundTransparency = 1,
					Font = OwlHub.CurrentFont,
					Text = formatKeyCode(entry.Key),
					TextColor3 = Theme.DimText,
					TextSize = 10,
				})
				kLbl.Parent = cap
				registerFont(kLbl, false)

				rowData = {
					Row = row,
					Dot = dot,
					NameLbl = nLbl,
					Cap = cap,
					CapStroke = capStroke,
					KeyLbl = kLbl,
				}
				KbHudRows[entry] = rowData
			end

			local hasKey = entry.Key ~= nil
			rowData.Row.Visible = hasKey

			if hasKey then
				boundCount += 1
				local active = entry.GetState and entry.GetState()
				if active then
					activeCount += 1
				end

				rowData.KeyLbl.Text = formatKeyCode(entry.Key)
				if instant then
					rowData.Dot.BackgroundColor3 = active and Theme.Accent or Theme.FaintText
					rowData.Dot.BackgroundTransparency = active and 0 or 0.45
					rowData.NameLbl.TextColor3 = active and Theme.Text or Theme.DimText
					rowData.Cap.BackgroundColor3 = active and getAccentTint() or Theme.Control
					rowData.CapStroke.Color = active and Theme.Accent or Theme.Border
					rowData.KeyLbl.TextColor3 = active and Theme.Accent or Theme.DimText
				else
					tween(rowData.Dot, 0.16, {
						BackgroundColor3 = active and Theme.Accent or Theme.FaintText,
						BackgroundTransparency = active and 0 or 0.45,
					})
					tween(rowData.NameLbl, 0.16, {
						TextColor3 = active and Theme.Text or Theme.DimText,
					})
					tween(rowData.Cap, 0.16, {
						BackgroundColor3 = active and getAccentTint() or Theme.Control,
					})
					tween(rowData.CapStroke, 0.16, {
						Color = active and Theme.Accent or Theme.Border,
					})
					tween(rowData.KeyLbl, 0.16, {
						TextColor3 = active and Theme.Accent or Theme.DimText,
					})
				end
			end
		end

		KbEmptyLbl.Visible = (boundCount == 0)
		KbActiveCountLbl.Text = tostring(activeCount) .. " active"
	end

	-- Smooth Mouse-Wheel Inertial Scrolling Engine
	local pointerInsideMenu = false
	local pointerInsideSubScroll = false
	trackConn(Main.MouseEnter:Connect(function()
		pointerInsideMenu = true
	end))
	trackConn(Main.MouseLeave:Connect(function()
		pointerInsideMenu = false
	end))

	function Window:BindSubScroll(scrollFrame)
		trackConn(scrollFrame.MouseEnter:Connect(function()
			pointerInsideSubScroll = true
		end))
		trackConn(scrollFrame.MouseLeave:Connect(function()
			pointerInsideSubScroll = false
		end))
	end

	trackConn(UserInputService.InputChanged:Connect(function(input)
		if OwlHub.Unloaded or not Window.Visible then return end
		if input.UserInputType == Enum.UserInputType.MouseWheel and pointerInsideMenu and not pointerInsideSubScroll then
			local tab = Window.ActiveTab
			if tab and tab.Page then
				local step = -input.Position.Z * 56
				local maxY = math.max(0, tab.Page.CanvasSize.Y.Offset - tab.Page.AbsoluteWindowSize.Y)
				tab.TargetScrollY = math.clamp(tab.TargetScrollY + step, 0, maxY)
			end
		end
	end))

	trackConn(RunService.RenderStepped:Connect(function(dt)
		if OwlHub.Unloaded or not Window.Visible then return end
		local tab = Window.ActiveTab
		if tab and tab.Page then
			local maxY = math.max(0, tab.Page.CanvasSize.Y.Offset - tab.Page.AbsoluteWindowSize.Y)
			tab.TargetScrollY = math.clamp(tab.TargetScrollY, 0, maxY)
			local currentY = tab.Page.CanvasPosition.Y
			local diff = tab.TargetScrollY - currentY
			if math.abs(diff) > 0.25 then
				local factor = 1 - math.pow(0.0009, dt)
				tab.Page.CanvasPosition = Vector2.new(0, currentY + diff * factor)
			end
		end
	end))

	trackConn(UserInputService.InputBegan:Connect(function(input, gameProcessed)
		if OwlHub.Unloaded then return end

		if Window.ListeningControl then
			local listener = Window.ListeningControl
			if input.UserInputType == Enum.UserInputType.Keyboard then
				if input.KeyCode == Enum.KeyCode.Escape or input.KeyCode == Enum.KeyCode.Backspace then
					listener.SetKey(nil)
				elseif input.KeyCode ~= Enum.KeyCode.Unknown then
					listener.SetKey(input.KeyCode)
				end
				Window.ListeningControl = nil
				refreshKeybindHud()
				return
			elseif input.UserInputType == Enum.UserInputType.MouseButton2
				or input.UserInputType == Enum.UserInputType.MouseButton3 then
				listener.SetKey(input.UserInputType)
				Window.ListeningControl = nil
				refreshKeybindHud()
				return
			end
		end

		if gameProcessed then return end
		if UserInputService:GetFocusedTextBox() then return end

		if input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode == Window.ToggleKey then
			Window:Toggle()
			return
		end

		for _, entry in ipairs(Window.KeybindEntries) do
			if entry.Key then
				if (input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode == entry.Key)
					or (input.UserInputType == entry.Key) then
					entry.Fire()
					refreshKeybindHud()
				end
			end
		end
	end))

	-- ========================================================================
	-- Clean Live Search Filter
	-- ========================================================================
	local function animateItemReveal(item, delayIndex)
		local root = item.Root
		root.Visible = true
		if item.SlideContainer then
			item.SlideContainer.Position = UDim2.fromOffset(0, 5)
			task.delay(math.min(delayIndex * 0.02, 0.12), function()
				if item.SlideContainer and item.SlideContainer.Parent then
					tween(item.SlideContainer, 0.18, { Position = UDim2.fromOffset(0, 0) }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
				end
			end)
		end
	end

	local function applySearchFilter()
		local query = string.lower((SearchInput.Text or ""):gsub("^%s*(.-)%s*$", "%1"))

		local activeTab = Window.ActiveTab
		if not activeTab then return end

		if query ~= "" then
			local currentTabHasMatch = false
			for _, section in ipairs(activeTab.Sections) do
				if string.find(string.lower(section.Title), query, 1, true) then
					currentTabHasMatch = true
					break
				end
				for _, item in ipairs(section.Items) do
					if string.find(string.lower(item.SearchText), query, 1, true) then
						currentTabHasMatch = true
						break
					end
				end
				if currentTabHasMatch then break end
			end

			if not currentTabHasMatch then
				for _, tab in ipairs(Window.Tabs) do
					if tab ~= activeTab then
						local found = false
						for _, section in ipairs(tab.Sections) do
							if string.find(string.lower(section.Title), query, 1, true) then
								found = true
								break
							end
							for _, item in ipairs(section.Items) do
								if string.find(string.lower(item.SearchText), query, 1, true) then
									found = true
									break
								end
							end
							if found then break end
						end
						if found then
							tab.Activate()
							return
						end
					end
				end
			end
		end

		local revealIdx = 0
		for _, section in ipairs(activeTab.Sections) do
			if query == "" then
				section.Card.Visible = true
				for _, item in ipairs(section.Items) do
					if not item.Root.Visible then
						animateItemReveal(item, revealIdx)
						revealIdx += 1
					end
				end
			else
				local sectionMatches = string.find(string.lower(section.Title), query, 1, true) ~= nil
				local anyItemMatches = false
				for _, item in ipairs(section.Items) do
					local matched = sectionMatches or (string.find(string.lower(item.SearchText), query, 1, true) ~= nil)
					if matched then
						anyItemMatches = true
						if not item.Root.Visible then
							animateItemReveal(item, revealIdx)
							revealIdx += 1
						end
					else
						item.Root.Visible = false
					end
				end
				section.Card.Visible = anyItemMatches
				if anyItemMatches and section.Collapsed and section.SetCollapsed then
					section.SetCollapsed(false, true)
				end
			end
		end

		activeTab.TargetScrollY = 0
		activeTab:UpdateCanvas()
	end

	trackConn(SearchInput:GetPropertyChangedSignal("Text"):Connect(applySearchFilter))

	-- ========================================================================
	-- Tab Builder (Smooth Open & Close Tab Transitions + Icon Bounce)
	-- ========================================================================
	local tabSwitchToken = 0

	function Window:AddTab(tabOpts)
		local tabName = tabOpts.Name or "Tab"
		local iconKind = tabOpts.Icon or "combat"

		local Tab = {
			Name = tabName,
			IconKind = iconKind,
			Sections = {},
			TargetScrollY = 0,
		}

		local RailBtn = create("TextButton", {
			Name = "TabBtn_" .. tabName,
			Size = UDim2.fromOffset(40, 40),
			BackgroundColor3 = getAccentTint(),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Text = "",
			AutoButtonColor = false,
			ZIndex = 4,
		}, {
			create("UICorner", { CornerRadius = UDim.new(0, 9) }),
		})
		RailBtn.Parent = TabList

		local iconFrame, setIconColor, iconScale = buildVectorIcon(iconKind, 19, Theme.DimText)
		iconFrame.AnchorPoint = Vector2.new(0.5, 0.5)
		iconFrame.Position = UDim2.fromScale(0.5, 0.5)
		iconFrame.ZIndex = 4
		iconFrame.Parent = RailBtn

		-- Use CanvasGroup for smooth fade+slide open/close transitions (with Frame fallback)
		local isCanvasGroup = false
		local PageWrap
		local okCG, cg = pcall(function()
			return Instance.new("CanvasGroup")
		end)
		if okCG and cg then
			isCanvasGroup = true
			cg.Name = "PageWrap_" .. tabName
			cg.Position = UDim2.fromOffset(0, 0)
			cg.Size = UDim2.fromScale(1, 1)
			cg.BackgroundTransparency = 1
			cg.BorderSizePixel = 0
			cg.GroupTransparency = 1
			cg.Visible = false
			PageWrap = cg
		else
			PageWrap = create("Frame", {
				Name = "PageWrap_" .. tabName,
				Position = UDim2.fromOffset(0, 0),
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Visible = false,
			})
		end
		PageWrap.Parent = ContentHost

		local Page = create("ScrollingFrame", {
			Name = "Page_" .. tabName,
			Position = UDim2.fromOffset(0, 0),
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ScrollBarThickness = 3,
			ScrollBarImageColor3 = Theme.Accent,
			ScrollBarImageTransparency = 1,
			ScrollingEnabled = false,
			CanvasSize = UDim2.fromOffset(0, 0),
		})
		Page.Parent = PageWrap
		Tab.Page = Page

		registerTheme(function()
			Page.ScrollBarImageColor3 = Theme.Accent
			RailBtn.BackgroundColor3 = getAccentTint()
			if Window.ActiveTab == Tab then
				setIconColor(Theme.Accent, false)
			else
				setIconColor(Theme.DimText, false)
			end
		end)

		local PagePad = create("UIPadding", {
			PaddingTop = UDim.new(0, 12),
			PaddingBottom = UDim.new(0, 14),
			PaddingLeft = UDim.new(0, 12),
			PaddingRight = UDim.new(0, 14),
		})
		PagePad.Parent = Page

		local LeftCol = create("Frame", {
			Name = "LeftColumn",
			Position = UDim2.fromScale(0, 0),
			Size = UDim2.new(0.5, -5, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
		})
		LeftCol.Parent = Page

		local LeftLayout = create("UIListLayout", {
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, 10),
		})
		LeftLayout.Parent = LeftCol

		local RightCol = create("Frame", {
			Name = "RightColumn",
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.fromScale(1, 0),
			Size = UDim2.new(0.5, -5, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
		})
		RightCol.Parent = Page

		local RightLayout = create("UIListLayout", {
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, 10),
		})
		RightLayout.Parent = RightCol

		function Tab:UpdateCanvas()
			local maxY = math.max(LeftLayout.AbsoluteContentSize.Y, RightLayout.AbsoluteContentSize.Y)
			local contentH = maxY + 28
			Page.CanvasSize = UDim2.fromOffset(0, contentH)
			local viewH = Page.AbsoluteWindowSize.Y
			if viewH > 0 and contentH <= viewH + 2 then
				Page.ScrollBarImageTransparency = 1
			else
				Page.ScrollBarImageTransparency = 0.45
			end
		end

		trackConn(LeftLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
			Tab:UpdateCanvas()
		end))
		trackConn(RightLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
			Tab:UpdateCanvas()
		end))
		trackConn(Page:GetPropertyChangedSignal("AbsoluteWindowSize"):Connect(function()
			Tab:UpdateCanvas()
		end))

		local function setSelected(selected, token)
			if selected then
				-- Open Tab Animation (Slide in + Fade in + Icon spring)
				PageWrap.Visible = true
				PageWrap.Position = UDim2.fromOffset(18, 0)
				if isCanvasGroup then
					PageWrap.GroupTransparency = 1
					tween(PageWrap, 0.24, { Position = UDim2.fromOffset(0, 0), GroupTransparency = 0 }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
				else
					tween(PageWrap, 0.24, { Position = UDim2.fromOffset(0, 0) }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
				end

				tween(RailBtn, 0.16, { BackgroundTransparency = 0 })
				setIconColor(Theme.Accent, true)
				Tab:UpdateCanvas()

				iconScale.Scale = 0.90
				tween(iconScale, 0.25, { Scale = 1.15 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
			else
				-- Close Tab Animation (Slide out + Fade out)
				tween(RailBtn, 0.15, { BackgroundTransparency = 1 })
				setIconColor(Theme.DimText, true)
				tween(iconScale, 0.16, { Scale = 1.0 })

				if isCanvasGroup then
					tween(PageWrap, 0.16, { Position = UDim2.fromOffset(-16, 0), GroupTransparency = 1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
				else
					tween(PageWrap, 0.16, { Position = UDim2.fromOffset(-16, 0) }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
				end

				task.delay(0.17, function()
					if Window.ActiveTab ~= Tab and (not token or tabSwitchToken == token) then
						PageWrap.Visible = false
						PageWrap.Position = UDim2.fromOffset(0, 0)
						if isCanvasGroup then
							PageWrap.GroupTransparency = 1
						end
					end
				end)
			end
		end

		Tab.SetSelected = setSelected

		local function activateTab()
			if Window.ActiveTab == Tab then return end
			tabSwitchToken += 1
			local currentToken = tabSwitchToken
			if Window.ActiveTab then
				Window.ActiveTab.SetSelected(false, currentToken)
			end
			Window.ActiveTab = Tab
			Tab.SetSelected(true, currentToken)
			HeaderTitle.Text = tabName

			for _, child in ipairs(HeaderIconHolder:GetChildren()) do
				child:Destroy()
			end
			local hIcon, setHColor = buildVectorIcon(iconKind, 17, Theme.Accent)
			hIcon.ZIndex = 4
			hIcon.Parent = HeaderIconHolder
			currentHeaderIconSetter = setHColor

			applySearchFilter()
		end
		Tab.Activate = activateTab

		trackConn(RailBtn.MouseButton1Click:Connect(activateTab))
		trackConn(RailBtn.MouseEnter:Connect(function()
			if Window.ActiveTab ~= Tab then
				setIconColor(Theme.Text, true)
				tween(RailBtn, 0.14, { BackgroundTransparency = 0.65 })
				tween(iconScale, 0.16, { Scale = 1.08 })
			end
		end))
		trackConn(RailBtn.MouseLeave:Connect(function()
			if Window.ActiveTab ~= Tab then
				setIconColor(Theme.DimText, true)
				tween(RailBtn, 0.14, { BackgroundTransparency = 1 })
				tween(iconScale, 0.16, { Scale = 1.0 })
			end
		end))

		-- ====================================================================
		-- Section Card Builder (Smooth Animated Collapse & Expand)
		-- ====================================================================
		function Tab:AddSection(secOpts)
			local title = secOpts.Name or "Section"
			local side = string.lower(secOpts.Side or "left")
			local secIcon = secOpts.Icon or iconKind
			local targetCol = (side == "right") and RightCol or LeftCol

			local Section = {
				Title = title,
				Items = {},
				Collapsed = false,
			}

			local CardPad = create("UIPadding", {
				PaddingTop = UDim.new(0, 8),
				PaddingBottom = UDim.new(0, 10),
				PaddingLeft = UDim.new(0, 12),
				PaddingRight = UDim.new(0, 12),
			})

			local CardLayout = create("UIListLayout", {
				SortOrder = Enum.SortOrder.LayoutOrder,
				Padding = UDim.new(0, 8),
			})

			local Card = create("Frame", {
				Name = "Section_" .. title,
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundColor3 = Theme.Section,
				BorderSizePixel = 0,
				ClipsDescendants = true,
			}, {
				create("UICorner", { CornerRadius = UDim.new(0, 8) }),
				CardPad,
				CardLayout,
			})
			Card.Parent = targetCol
			Section.Card = Card

			local CardStroke = create("UIStroke", {
				Color = Theme.Border,
				Thickness = 1,
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			})
			CardStroke.Parent = Card

			local SecHeader = create("TextButton", {
				Name = "Header",
				Size = UDim2.new(1, 0, 0, 24),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Text = "",
				AutoButtonColor = false,
				LayoutOrder = 1,
			})
			SecHeader.Parent = Card

			local sIcon, setSIconColor = buildVectorIcon(secIcon, 16, Theme.Accent)
			sIcon.AnchorPoint = Vector2.new(0, 0.5)
			sIcon.Position = UDim2.new(0, 0, 0.5, 0)
			sIcon.Parent = SecHeader

			local SecTitleLbl = create("TextLabel", {
				AnchorPoint = Vector2.new(0, 0.5),
				Position = UDim2.new(0, 23, 0.5, 0),
				Size = UDim2.new(1, -44, 0, 18),
				BackgroundTransparency = 1,
				Font = Enum.Font.GothamBold,
				Text = title,
				TextColor3 = Theme.Text,
				TextSize = 13,
				TextXAlignment = Enum.TextXAlignment.Left,
			})
			SecTitleLbl.Parent = SecHeader
			registerFont(SecTitleLbl, true)

			local CollapseGlyph = create("TextLabel", {
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, 0, 0.5, 0),
				Size = UDim2.fromOffset(18, 18),
				BackgroundTransparency = 1,
				Font = Enum.Font.GothamBold,
				Text = "−",
				TextColor3 = Theme.DimText,
				TextSize = 15,
			})
			CollapseGlyph.Parent = SecHeader

			registerTheme(function()
				Card.BackgroundColor3 = Theme.Section
				CardStroke.Color = Theme.Border
				setSIconColor(Theme.Accent, false)
				SecTitleLbl.TextColor3 = Theme.Text
				CollapseGlyph.TextColor3 = Theme.DimText
			end)

			local BodyClip = create("Frame", {
				Name = "BodyClip",
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundTransparency = 1,
				ClipsDescendants = true,
				LayoutOrder = 2,
			})
			BodyClip.Parent = Card

			local BodyLayout = create("UIListLayout", {
				SortOrder = Enum.SortOrder.LayoutOrder,
				Padding = UDim.new(0, 8),
			})
			local Body = create("Frame", {
				Name = "Body",
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundTransparency = 1,
			}, {
				BodyLayout,
			})
			Body.Parent = BodyClip
			Section.Body = Body

			trackConn(BodyClip:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
				Tab:UpdateCanvas()
			end))

			local collapseAnimToken = 0
			local function setCollapsed(collapsed, animated)
				if Section.Collapsed == collapsed then return end
				Section.Collapsed = collapsed
				collapseAnimToken += 1
				local tok = collapseAnimToken

				CollapseGlyph.Text = collapsed and "+" or "−"
				CollapseGlyph.Rotation = collapsed and -90 or 90
				tween(CollapseGlyph, 0.2, { Rotation = 0 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)

				if not animated then
					BodyClip.AutomaticSize = collapsed and Enum.AutomaticSize.None or Enum.AutomaticSize.Y
					BodyClip.Size = UDim2.new(1, 0, 0, 0)
					BodyClip.Visible = not collapsed
					CardLayout.Padding = UDim.new(0, collapsed and 0 or 8)
					CardPad.PaddingBottom = UDim.new(0, collapsed and 8 or 10)
					Tab:UpdateCanvas()
					return
				end

				if collapsed then
					local startH = Body.AbsoluteSize.Y
					BodyClip.AutomaticSize = Enum.AutomaticSize.None
					BodyClip.Size = UDim2.new(1, 0, 0, startH)
					tween(BodyClip, 0.22, { Size = UDim2.new(1, 0, 0, 0) }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
					tween(CardLayout, 0.22, { Padding = UDim.new(0, 0) })
					tween(CardPad, 0.22, { PaddingBottom = UDim.new(0, 8) })
					task.delay(0.23, function()
						if Section.Collapsed and collapseAnimToken == tok then
							BodyClip.Visible = false
							Tab:UpdateCanvas()
						end
					end)
				else
					BodyClip.Visible = true
					BodyClip.AutomaticSize = Enum.AutomaticSize.None
					BodyClip.Size = UDim2.new(1, 0, 0, 0)
					local targetH = math.max(BodyLayout.AbsoluteContentSize.Y, Body.AbsoluteSize.Y, 1)
					tween(BodyClip, 0.24, { Size = UDim2.new(1, 0, 0, targetH) }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
					tween(CardLayout, 0.24, { Padding = UDim.new(0, 8) })
					tween(CardPad, 0.24, { PaddingBottom = UDim.new(0, 10) })
					task.delay(0.25, function()
						if not Section.Collapsed and collapseAnimToken == tok then
							BodyClip.AutomaticSize = Enum.AutomaticSize.Y
							BodyClip.Size = UDim2.new(1, 0, 0, 0)
							Tab:UpdateCanvas()
						end
					end)
				end
			end
			Section.SetCollapsed = setCollapsed

			trackConn(SecHeader.MouseButton1Click:Connect(function()
				setCollapsed(not Section.Collapsed, true)
			end))

			local function registerSearchItem(rootFrame, slideFrame, searchText)
				Section.Items[#Section.Items + 1] = {
					Root = rootFrame,
					SlideContainer = slideFrame,
					SearchText = searchText,
				}
			end

			-- ================================================================
			-- Control 1: Toggle Switch (with optional Keybind)
			-- ================================================================
			function Section:AddToggle(cOpts)
				local label = cOpts.Name or "Toggle"
				local flag = cOpts.Flag or label:gsub("%s+", "")
				local state = cOpts.Default == true
				local hasKeybind = cOpts.Keybind == true
				local keyVal = cOpts.DefaultKey or nil
				local callback = cOpts.Callback or function() end

				OwlHub.Flags[flag] = state

				local Row = create("Frame", {
					Name = "Toggle_" .. flag,
					Size = UDim2.new(1, 0, 0, 22),
					BackgroundTransparency = 1,
				})
				Row.Parent = Body

				local Inner = create("Frame", {
					Size = UDim2.fromScale(1, 1),
					BackgroundTransparency = 1,
				})
				Inner.Parent = Row

				local Lbl = create("TextLabel", {
					AnchorPoint = Vector2.new(0, 0.5),
					Position = UDim2.new(0, 0, 0.5, 0),
					Size = UDim2.new(1, hasKeybind and -102 or -48, 1, 0),
					BackgroundTransparency = 1,
					Font = OwlHub.CurrentFont,
					Text = label,
					TextColor3 = state and Theme.Text or Theme.DimText,
					TextSize = 12,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextTruncate = Enum.TextTruncate.AtEnd,
				})
				Lbl.Parent = Inner
				registerFont(Lbl, false)

				local Switch = create("TextButton", {
					Name = "Switch",
					AnchorPoint = Vector2.new(1, 0.5),
					Position = UDim2.new(1, 0, 0.5, 0),
					Size = UDim2.fromOffset(36, 19),
					BackgroundColor3 = state and Theme.Accent or getSwitchOff(),
					BorderSizePixel = 0,
					Text = "",
					AutoButtonColor = false,
				}, {
					create("UICorner", { CornerRadius = UDim.new(1, 0) }),
				})
				Switch.Parent = Inner

				local Knob = create("Frame", {
					Name = "Knob",
					AnchorPoint = Vector2.new(0, 0.5),
					Position = state and UDim2.new(1, -16, 0.5, 0) or UDim2.new(0, 3, 0.5, 0),
					Size = UDim2.fromOffset(13, 13),
					BackgroundColor3 = Theme.Text,
					BorderSizePixel = 0,
				}, {
					create("UICorner", { CornerRadius = UDim.new(1, 0) }),
				})
				Knob.Parent = Switch

				local function renderState(animated)
					local bg = state and Theme.Accent or getSwitchOff()
					local pos = state and UDim2.new(1, -16, 0.5, 0) or UDim2.new(0, 3, 0.5, 0)
					local tc = state and Theme.Text or Theme.DimText
					Knob.BackgroundColor3 = Theme.Text
					if animated then
						tween(Switch, 0.16, { BackgroundColor3 = bg })
						tween(Knob, 0.18, { Position = pos }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
						tween(Lbl, 0.16, { TextColor3 = tc })
					else
						Switch.BackgroundColor3 = bg
						Knob.Position = pos
						Lbl.TextColor3 = tc
					end
				end

				registerTheme(function()
					renderState(false)
				end)

				local Control = {}
				function Control:Set(newVal, silent)
					state = newVal == true
					OwlHub.Flags[flag] = state
					renderState(true)
					refreshKeybindHud()
					if not silent then
						task.spawn(callback, state)
					end
				end
				function Control:Get()
					return state
				end

				trackConn(Switch.MouseButton1Click:Connect(function()
					Control:Set(not state)
				end))

				if hasKeybind then
					local KeyBtn = create("TextButton", {
						Name = "Keybind",
						AnchorPoint = Vector2.new(1, 0.5),
						Position = UDim2.new(1, -44, 0.5, 0),
						Size = UDim2.fromOffset(48, 19),
						BackgroundColor3 = Theme.Control,
						BorderSizePixel = 0,
						Font = OwlHub.CurrentFont,
						Text = formatKeyCode(keyVal),
						TextColor3 = keyVal and Theme.Accent or Theme.DimText,
						TextSize = 11,
						AutoButtonColor = false,
					}, {
						create("UICorner", { CornerRadius = UDim.new(0, 5) }),
					})
					KeyBtn.Parent = Inner
					registerFont(KeyBtn, false)

					local KeyStroke = create("UIStroke", {
						Color = Theme.Border,
						Thickness = 1,
					})
					KeyStroke.Parent = KeyBtn

					registerTheme(function()
						KeyBtn.BackgroundColor3 = Theme.Control
						KeyStroke.Color = Theme.Border
						KeyBtn.TextColor3 = keyVal and Theme.Accent or Theme.DimText
					end)

					local kbEntry = {
						Name = label,
						Flag = flag,
						Key = keyVal,
						GetState = function()
							return state
						end,
						Fire = function()
							Control:Set(not state)
							OwlHub:Notify(label, state and "Enabled" or "Disabled", 1.8)
						end,
					}
					Window.KeybindEntries[#Window.KeybindEntries + 1] = kbEntry

					local function setKey(newKey, skipPersist)
						keyVal = newKey
						kbEntry.Key = newKey
						KeyBtn.Text = formatKeyCode(newKey)
						KeyBtn.TextColor3 = newKey and Theme.Accent or Theme.DimText
						tween(KeyStroke, 0.14, { Color = Theme.Border })
						refreshKeybindHud()
						if not skipPersist then
							OwlHub:SaveKeybinds()
						end
					end

					Control.SetKey = setKey
					Control.GetKey = function()
						return keyVal
					end

					trackConn(KeyBtn.MouseButton1Click:Connect(function()
						KeyBtn.Text = "..."
						KeyBtn.TextColor3 = Theme.Accent
						tween(KeyStroke, 0.14, { Color = Theme.Accent })
						Window.ListeningControl = { SetKey = setKey }
					end))
				end

				OwlHub.Controls[flag] = Control
				registerSearchItem(Row, Inner, label)
				return Control
			end

			-- ================================================================
			-- Control 2: Smooth Slider
			-- ================================================================
			function Section:AddSlider(cOpts)
				local label = cOpts.Name or "Slider"
				local flag = cOpts.Flag or label:gsub("%s+", "")
				local minVal = cOpts.Min or 0
				local maxVal = cOpts.Max or 100
				local step = cOpts.Step or 1
				local suffix = cOpts.Suffix or ""
				local callback = cOpts.Callback or function() end

				local val, decimals = roundToStep(cOpts.Default or minVal, minVal, maxVal, step)
				OwlHub.Flags[flag] = val

				local function formatVal(v)
					if decimals > 0 then
						return string.format("%." .. decimals .. "f%s", v, suffix)
					end
					return tostring(v) .. suffix
				end

				local Wrap = create("Frame", {
					Name = "Slider_" .. flag,
					Size = UDim2.new(1, 0, 0, 42),
					BackgroundTransparency = 1,
				})
				Wrap.Parent = Body

				local Inner = create("Frame", {
					Size = UDim2.fromScale(1, 1),
					BackgroundTransparency = 1,
				})
				Inner.Parent = Wrap

				local TitleLbl = create("TextLabel", {
					Position = UDim2.fromOffset(0, 0),
					Size = UDim2.new(1, 0, 0, 16),
					BackgroundTransparency = 1,
					Font = OwlHub.CurrentFont,
					Text = label,
					TextColor3 = Theme.DimText,
					TextSize = 12,
					TextXAlignment = Enum.TextXAlignment.Left,
				})
				TitleLbl.Parent = Inner
				registerFont(TitleLbl, false)

				local Track = create("TextButton", {
					Name = "Track",
					Position = UDim2.fromOffset(0, 20),
					Size = UDim2.new(1, 0, 0, 21),
					BackgroundColor3 = Theme.Control,
					BorderSizePixel = 0,
					Text = "",
					AutoButtonColor = false,
					ClipsDescendants = true,
				}, {
					create("UICorner", { CornerRadius = UDim.new(0, 5) }),
				})
				Track.Parent = Inner

				local TrackStroke = create("UIStroke", {
					Color = Theme.Border,
					Thickness = 1,
				})
				TrackStroke.Parent = Track

				local initialPct = (maxVal > minVal) and ((val - minVal) / (maxVal - minVal)) or 0
				local Fill = create("Frame", {
					Name = "Fill",
					Size = UDim2.fromScale(math.clamp(initialPct, 0, 1), 1),
					BackgroundColor3 = Theme.Accent,
					BorderSizePixel = 0,
				}, {
					create("UICorner", { CornerRadius = UDim.new(0, 5) }),
				})
				Fill.Parent = Track

				local ValueText = create("TextLabel", {
					Name = "ValueText",
					Size = UDim2.fromScale(1, 1),
					BackgroundTransparency = 1,
					Font = OwlHub.CurrentFont,
					Text = formatVal(val),
					TextColor3 = Theme.Text,
					TextSize = 11,
					ZIndex = 3,
				})
				ValueText.Parent = Track
				registerFont(ValueText, false)

				registerTheme(function()
					TitleLbl.TextColor3 = Theme.DimText
					Track.BackgroundColor3 = Theme.Control
					TrackStroke.Color = Theme.Border
					Fill.BackgroundColor3 = Theme.Accent
					ValueText.TextColor3 = Theme.Text
				end)

				local Control = {}
				function Control:Set(newVal, silent, instant)
					local snapped = roundToStep(tonumber(newVal) or minVal, minVal, maxVal, step)
					val = snapped
					OwlHub.Flags[flag] = val
					local pct = math.clamp((maxVal > minVal) and ((val - minVal) / (maxVal - minVal)) or 0, 0, 1)
					if instant then
						Fill.Size = UDim2.fromScale(pct, 1)
					else
						tween(Fill, 0.08, { Size = UDim2.fromScale(pct, 1) })
					end
					ValueText.Text = formatVal(val)
					if not silent then
						task.spawn(callback, val)
					end
				end
				function Control:Get()
					return val
				end

				local sliding = false
				local function updateFromX(mouseX)
					local absPos = Track.AbsolutePosition.X
					local absSize = math.max(Track.AbsoluteSize.X, 1)
					local alpha = math.clamp((mouseX - absPos) / absSize, 0, 1)
					local raw = minVal + (maxVal - minVal) * alpha
					Control:Set(raw, false, true)
				end

				trackConn(Track.InputBegan:Connect(function(input)
					if input.UserInputType == Enum.UserInputType.MouseButton1
						or input.UserInputType == Enum.UserInputType.Touch then
						sliding = true
						tween(TrackStroke, 0.12, { Color = Theme.Accent })
						updateFromX(input.Position.X)
					end
				end))
				trackConn(UserInputService.InputChanged:Connect(function(input)
					if sliding and (input.UserInputType == Enum.UserInputType.MouseMovement
						or input.UserInputType == Enum.UserInputType.Touch) then
						updateFromX(input.Position.X)
					end
				end))
				trackConn(UserInputService.InputEnded:Connect(function(input)
					if sliding and (input.UserInputType == Enum.UserInputType.MouseButton1
						or input.UserInputType == Enum.UserInputType.Touch) then
						sliding = false
						tween(TrackStroke, 0.14, { Color = Theme.Border })
					end
				end))

				OwlHub.Controls[flag] = Control
				registerSearchItem(Wrap, Inner, label)
				return Control
			end

			-- ================================================================
			-- Control 3: Dropdown Selector
			-- ================================================================
			function Section:AddDropdown(cOpts)
				local label = cOpts.Name or "Dropdown"
				local flag = cOpts.Flag or label:gsub("%s+", "")
				local options = cOpts.Options or { "Default" }
				local current = cOpts.Default or options[1]
				local callback = cOpts.Callback or function() end
				local open = false

				OwlHub.Flags[flag] = current

				local Wrap = create("Frame", {
					Name = "Dropdown_" .. flag,
					Size = UDim2.new(1, 0, 0, 0),
					AutomaticSize = Enum.AutomaticSize.Y,
					BackgroundTransparency = 1,
				})
				Wrap.Parent = Body

				local Inner = create("Frame", {
					Size = UDim2.new(1, 0, 0, 0),
					AutomaticSize = Enum.AutomaticSize.Y,
					BackgroundTransparency = 1,
				}, {
					create("UIListLayout", {
						SortOrder = Enum.SortOrder.LayoutOrder,
						Padding = UDim.new(0, 4),
					}),
				})
				Inner.Parent = Wrap

				local TitleLbl = create("TextLabel", {
					Size = UDim2.new(1, 0, 0, 16),
					BackgroundTransparency = 1,
					Font = OwlHub.CurrentFont,
					Text = label,
					TextColor3 = Theme.DimText,
					TextSize = 12,
					TextXAlignment = Enum.TextXAlignment.Left,
					LayoutOrder = 1,
				})
				TitleLbl.Parent = Inner
				registerFont(TitleLbl, false)

				local Trigger = create("TextButton", {
					Name = "Trigger",
					Size = UDim2.new(1, 0, 0, 28),
					BackgroundColor3 = Theme.Control,
					BorderSizePixel = 0,
					Text = "",
					AutoButtonColor = false,
					LayoutOrder = 2,
				}, {
					create("UICorner", { CornerRadius = UDim.new(0, 5) }),
				})
				Trigger.Parent = Inner

				local TriggerStroke = create("UIStroke", {
					Color = Theme.Border,
					Thickness = 1,
				})
				TriggerStroke.Parent = Trigger

				local SelectedLbl = create("TextLabel", {
					Position = UDim2.fromOffset(10, 0),
					Size = UDim2.new(1, -30, 1, 0),
					BackgroundTransparency = 1,
					Font = OwlHub.CurrentFont,
					Text = tostring(current),
					TextColor3 = Theme.Text,
					TextSize = 12,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextTruncate = Enum.TextTruncate.AtEnd,
				})
				SelectedLbl.Parent = Trigger
				registerFont(SelectedLbl, false)

				local Chevron, setChevronColor = buildChevronIcon(12, Theme.DimText)
				Chevron.AnchorPoint = Vector2.new(1, 0.5)
				Chevron.Position = UDim2.new(1, -10, 0.5, 0)
				Chevron.Parent = Trigger

				local ListFrame = create("Frame", {
					Name = "OptionList",
					Size = UDim2.new(1, 0, 0, 0),
					AutomaticSize = Enum.AutomaticSize.Y,
					BackgroundColor3 = Theme.Control,
					BorderSizePixel = 0,
					Visible = false,
					LayoutOrder = 3,
				}, {
					create("UICorner", { CornerRadius = UDim.new(0, 5) }),
					create("UIPadding", {
						PaddingTop = UDim.new(0, 4),
						PaddingBottom = UDim.new(0, 4),
						PaddingLeft = UDim.new(0, 4),
						PaddingRight = UDim.new(0, 4),
					}),
					create("UIListLayout", {
						SortOrder = Enum.SortOrder.LayoutOrder,
						Padding = UDim.new(0, 2),
					}),
				})
				ListFrame.Parent = Inner

				local ListStroke = create("UIStroke", {
					Color = Theme.Border,
					Thickness = 1,
				})
				ListStroke.Parent = ListFrame

				local optionButtons = {}

				local Control = {}
				local function refreshOptionStyles()
					for optName, btn in pairs(optionButtons) do
						local isSelected = (optName == current)
						btn.BackgroundColor3 = isSelected and getAccentTint() or Theme.Control
						btn.TextColor3 = isSelected and Theme.Accent or Theme.DimText
					end
				end

				registerTheme(function()
					TitleLbl.TextColor3 = Theme.DimText
					Trigger.BackgroundColor3 = Theme.Control
					TriggerStroke.Color = open and Theme.Accent or Theme.Border
					SelectedLbl.TextColor3 = Theme.Text
					setChevronColor(Theme.DimText)
					ListFrame.BackgroundColor3 = Theme.Control
					ListStroke.Color = Theme.Border
					refreshOptionStyles()
				end)

				function Control:Set(newVal, silent)
					current = newVal
					OwlHub.Flags[flag] = current
					SelectedLbl.Text = tostring(current)
					refreshOptionStyles()
					if not silent then
						task.spawn(callback, current)
					end
				end
				function Control:Get()
					return current
				end

				for idx, optName in ipairs(options) do
					local optBtn = create("TextButton", {
						Name = "Opt_" .. tostring(idx),
						Size = UDim2.new(1, 0, 0, 24),
						BackgroundColor3 = Theme.Control,
						BorderSizePixel = 0,
						Font = OwlHub.CurrentFont,
						Text = "  " .. tostring(optName),
						TextColor3 = Theme.DimText,
						TextSize = 12,
						TextXAlignment = Enum.TextXAlignment.Left,
						AutoButtonColor = false,
						LayoutOrder = idx,
					}, {
						create("UICorner", { CornerRadius = UDim.new(0, 4) }),
					})
					optBtn.Parent = ListFrame
					registerFont(optBtn, false)
					optionButtons[optName] = optBtn

					trackConn(optBtn.MouseEnter:Connect(function()
						if optName ~= current then
							tween(optBtn, 0.12, { BackgroundColor3 = getControlHover() })
						end
					end))
					trackConn(optBtn.MouseLeave:Connect(function()
						if optName ~= current then
							tween(optBtn, 0.12, { BackgroundColor3 = Theme.Control })
						end
					end))
					trackConn(optBtn.MouseButton1Click:Connect(function()
						Control:Set(optName)
						open = false
						ListFrame.Visible = false
						tween(Chevron, 0.15, { Rotation = 0 })
						tween(TriggerStroke, 0.15, { Color = Theme.Border })
						Tab:UpdateCanvas()
					end))
				end

				refreshOptionStyles()

				trackConn(Trigger.MouseButton1Click:Connect(function()
					open = not open
					ListFrame.Visible = open
					tween(Chevron, 0.16, { Rotation = open and 180 or 0 })
					tween(TriggerStroke, 0.16, { Color = open and Theme.Accent or Theme.Border })
					Tab:UpdateCanvas()
				end))

				OwlHub.Controls[flag] = Control
				registerSearchItem(Wrap, Inner, label)
				return Control
			end

			-- ================================================================
			-- Control 4: Action Button
			-- ================================================================
			function Section:AddButton(cOpts)
				local label = cOpts.Name or "Button"
				local callback = cOpts.Callback or function() end

				local Wrap = create("Frame", {
					Name = "BtnWrap_" .. label:gsub("%s+", ""),
					Size = UDim2.new(1, 0, 0, 27),
					BackgroundTransparency = 1,
				})
				Wrap.Parent = Body

				local Btn = create("TextButton", {
					Name = "Btn_" .. label:gsub("%s+", ""),
					Size = UDim2.fromScale(1, 1),
					BackgroundColor3 = Theme.Control,
					BorderSizePixel = 0,
					Font = OwlHub.CurrentFont,
					Text = label,
					TextColor3 = Theme.Text,
					TextSize = 12,
					AutoButtonColor = false,
				}, {
					create("UICorner", { CornerRadius = UDim.new(0, 5) }),
				})
				Btn.Parent = Wrap
				registerFont(Btn, false)

				local BtnStroke = create("UIStroke", {
					Color = Theme.Border,
					Thickness = 1,
				})
				BtnStroke.Parent = Btn

				registerTheme(function()
					Btn.BackgroundColor3 = Theme.Control
					BtnStroke.Color = Theme.Border
					Btn.TextColor3 = Theme.Text
				end)

				local hovered = false
				trackConn(Btn.MouseEnter:Connect(function()
					hovered = true
					tween(Btn, 0.14, { BackgroundColor3 = getControlHover() })
				end))
				trackConn(Btn.MouseLeave:Connect(function()
					hovered = false
					tween(Btn, 0.14, { BackgroundColor3 = Theme.Control })
				end))
				trackConn(Btn.MouseButton1Click:Connect(function()
					tween(Btn, 0.08, { BackgroundColor3 = getSwitchOff() })
					task.delay(0.11, function()
						if Btn and Btn.Parent then
							tween(Btn, 0.16, { BackgroundColor3 = hovered and getControlHover() or Theme.Control })
						end
					end)
					task.spawn(callback)
				end))

				registerSearchItem(Wrap, Btn, label)
				return Btn
			end

			-- ================================================================
			-- Control 5: Standalone Keybind Row
			-- ================================================================
			function Section:AddKeybind(cOpts)
				local label = cOpts.Name or "Keybind"
				local flag = cOpts.Flag or label:gsub("%s+", "")
				local keyVal = cOpts.Default or Enum.KeyCode.RightShift
				local callback = cOpts.Callback or function() end

				OwlHub.Flags[flag] = keyVal

				local Row = create("Frame", {
					Name = "KeybindRow_" .. flag,
					Size = UDim2.new(1, 0, 0, 22),
					BackgroundTransparency = 1,
				})
				Row.Parent = Body

				local Inner = create("Frame", {
					Size = UDim2.fromScale(1, 1),
					BackgroundTransparency = 1,
				})
				Inner.Parent = Row

				local Lbl = create("TextLabel", {
					AnchorPoint = Vector2.new(0, 0.5),
					Position = UDim2.new(0, 0, 0.5, 0),
					Size = UDim2.new(1, -76, 1, 0),
					BackgroundTransparency = 1,
					Font = OwlHub.CurrentFont,
					Text = label,
					TextColor3 = Theme.DimText,
					TextSize = 12,
					TextXAlignment = Enum.TextXAlignment.Left,
				})
				Lbl.Parent = Inner
				registerFont(Lbl, false)

				local KeyBtn = create("TextButton", {
					AnchorPoint = Vector2.new(1, 0.5),
					Position = UDim2.new(1, 0, 0.5, 0),
					Size = UDim2.fromOffset(64, 20),
					BackgroundColor3 = Theme.Control,
					BorderSizePixel = 0,
					Font = OwlHub.CurrentFont,
					Text = formatKeyCode(keyVal),
					TextColor3 = Theme.Text,
					TextSize = 11,
					AutoButtonColor = false,
				}, {
					create("UICorner", { CornerRadius = UDim.new(0, 5) }),
				})
				KeyBtn.Parent = Inner
				registerFont(KeyBtn, false)

				local KeyStroke = create("UIStroke", {
					Color = Theme.Border,
					Thickness = 1,
				})
				KeyStroke.Parent = KeyBtn

				registerTheme(function()
					Lbl.TextColor3 = Theme.DimText
					KeyBtn.BackgroundColor3 = Theme.Control
					KeyStroke.Color = Theme.Border
					KeyBtn.TextColor3 = Theme.Text
				end)

				local Control = {}
				function Control:Set(newKey, silent, skipPersist)
					keyVal = newKey or Enum.KeyCode.RightShift
					OwlHub.Flags[flag] = keyVal
					KeyBtn.Text = formatKeyCode(keyVal)
					tween(KeyStroke, 0.14, { Color = Theme.Border })
					if not skipPersist then
						OwlHub:SaveKeybinds()
					end
					if not silent then
						task.spawn(callback, keyVal)
					end
				end
				function Control:Get()
					return keyVal
				end

				trackConn(KeyBtn.MouseButton1Click:Connect(function()
					KeyBtn.Text = "..."
					tween(KeyStroke, 0.14, { Color = Theme.Accent })
					Window.ListeningControl = {
						SetKey = function(k)
							Control:Set(k or keyVal)
						end,
					}
				end))

				OwlHub.Controls[flag] = Control
				registerSearchItem(Row, Inner, label)
				return Control
			end

			-- ================================================================
			-- Control 6: Theme Color Row + Live Inline Color Picker
			-- ================================================================
			function Section:AddColorRow(cOpts)
				local label = cOpts.Name or "Color"
				local themeKey = cOpts.ThemeKey or "Accent"
				local openPicker = false

				local Wrap = create("Frame", {
					Name = "ColorRow_" .. themeKey,
					Size = UDim2.new(1, 0, 0, 0),
					AutomaticSize = Enum.AutomaticSize.Y,
					BackgroundTransparency = 1,
				})
				Wrap.Parent = Body

				local Inner = create("Frame", {
					Size = UDim2.new(1, 0, 0, 0),
					AutomaticSize = Enum.AutomaticSize.Y,
					BackgroundTransparency = 1,
				}, {
					create("UIListLayout", {
						SortOrder = Enum.SortOrder.LayoutOrder,
						Padding = UDim.new(0, 6),
					}),
				})
				Inner.Parent = Wrap

				local HeaderRow = create("Frame", {
					Size = UDim2.new(1, 0, 0, 22),
					BackgroundTransparency = 1,
					LayoutOrder = 1,
				})
				HeaderRow.Parent = Inner

				local Lbl = create("TextLabel", {
					AnchorPoint = Vector2.new(0, 0.5),
					Position = UDim2.new(0, 0, 0.5, 0),
					Size = UDim2.new(1, -50, 1, 0),
					BackgroundTransparency = 1,
					Font = OwlHub.CurrentFont,
					Text = label,
					TextColor3 = Theme.DimText,
					TextSize = 12,
					TextXAlignment = Enum.TextXAlignment.Left,
				})
				Lbl.Parent = HeaderRow
				registerFont(Lbl, false)

				local SwatchBtn = create("TextButton", {
					AnchorPoint = Vector2.new(1, 0.5),
					Position = UDim2.new(1, 0, 0.5, 0),
					Size = UDim2.fromOffset(36, 18),
					BackgroundColor3 = Theme[themeKey],
					BorderSizePixel = 0,
					Text = "",
					AutoButtonColor = false,
				}, {
					create("UICorner", { CornerRadius = UDim.new(0, 5) }),
				})
				SwatchBtn.Parent = HeaderRow

				local SwatchStroke = create("UIStroke", {
					Color = Theme.Border,
					Thickness = 1,
				})
				SwatchStroke.Parent = SwatchBtn

				local PickerBox = create("Frame", {
					Size = UDim2.new(1, 0, 0, 74),
					BackgroundColor3 = Theme.Control,
					BorderSizePixel = 0,
					Visible = false,
					LayoutOrder = 2,
				}, {
					create("UICorner", { CornerRadius = UDim.new(0, 6) }),
					create("UIPadding", {
						PaddingTop = UDim.new(0, 7),
						PaddingBottom = UDim.new(0, 7),
						PaddingLeft = UDim.new(0, 8),
						PaddingRight = UDim.new(0, 8),
					}),
				})
				PickerBox.Parent = Inner

				local PickerStroke = create("UIStroke", {
					Color = Theme.Border,
					Thickness = 1,
				})
				PickerStroke.Parent = PickerBox

				local h, s, v = Theme[themeKey]:ToHSV()

				local HueBar = create("TextButton", {
					Position = UDim2.fromOffset(0, 0),
					Size = UDim2.new(1, 0, 0, 14),
					BackgroundColor3 = Color3.new(1, 1, 1),
					BorderSizePixel = 0,
					Text = "",
					AutoButtonColor = false,
				}, {
					create("UICorner", { CornerRadius = UDim.new(0, 4) }),
					create("UIGradient", {
						Color = ColorSequence.new({
							ColorSequenceKeypoint.new(0.00, Color3.fromHSV(0.00, 0.75, 0.9)),
							ColorSequenceKeypoint.new(0.17, Color3.fromHSV(0.17, 0.75, 0.9)),
							ColorSequenceKeypoint.new(0.33, Color3.fromHSV(0.33, 0.75, 0.9)),
							ColorSequenceKeypoint.new(0.50, Color3.fromHSV(0.50, 0.75, 0.9)),
							ColorSequenceKeypoint.new(0.67, Color3.fromHSV(0.67, 0.75, 0.9)),
							ColorSequenceKeypoint.new(0.83, Color3.fromHSV(0.83, 0.75, 0.9)),
							ColorSequenceKeypoint.new(1.00, Color3.fromHSV(1.00, 0.75, 0.9)),
						}),
					}),
				})
				HueBar.Parent = PickerBox

				local HueCursor = create("Frame", {
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.new(h, 0, 0.5, 0),
					Size = UDim2.fromOffset(4, 16),
					BackgroundColor3 = Color3.new(1, 1, 1),
					BorderSizePixel = 0,
				}, {
					create("UICorner", { CornerRadius = UDim.new(1, 0) }),
				})
				HueCursor.Parent = HueBar

				local ValBar = create("TextButton", {
					Position = UDim2.fromOffset(0, 20),
					Size = UDim2.new(1, 0, 0, 14),
					BackgroundColor3 = Color3.new(1, 1, 1),
					BorderSizePixel = 0,
					Text = "",
					AutoButtonColor = false,
				}, {
					create("UICorner", { CornerRadius = UDim.new(0, 4) }),
				})
				ValBar.Parent = PickerBox

				local ValGrad = create("UIGradient", {
					Color = ColorSequence.new({
						ColorSequenceKeypoint.new(0, Color3.fromRGB(10, 10, 14)),
						ColorSequenceKeypoint.new(1, Color3.fromHSV(h, math.max(s, 0.35), 1)),
					}),
				})
				ValGrad.Parent = ValBar

				local ValCursor = create("Frame", {
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.new(v, 0, 0.5, 0),
					Size = UDim2.fromOffset(4, 16),
					BackgroundColor3 = Color3.new(1, 1, 1),
					BorderSizePixel = 0,
				}, {
					create("UICorner", { CornerRadius = UDim.new(1, 0) }),
				})
				ValCursor.Parent = ValBar

				local presetHexes = { "#9281D8", "#8B5CF6", "#A78BFA", "#6D28D9", "#15161A", "#1A1B20", "#ECECEF" }
				local PresetRow = create("Frame", {
					Position = UDim2.fromOffset(0, 41),
					Size = UDim2.new(1, 0, 0, 18),
					BackgroundTransparency = 1,
				}, {
					create("UIListLayout", {
						FillDirection = Enum.FillDirection.Horizontal,
						Padding = UDim.new(0, 6),
					}),
				})
				PresetRow.Parent = PickerBox

				local function applyHSV()
					local newCol = Color3.fromHSV(h, s, v)
					HueCursor.Position = UDim2.new(h, 0, 0.5, 0)
					ValCursor.Position = UDim2.new(v, 0, 0.5, 0)
					ValGrad.Color = ColorSequence.new({
						ColorSequenceKeypoint.new(0, Color3.fromRGB(10, 10, 14)),
						ColorSequenceKeypoint.new(1, Color3.fromHSV(h, math.max(s, 0.35), 1)),
					})
					OwlHub:SetThemeColor(themeKey, newCol)
				end

				local presetStrokes = {}
				for _, pHex in ipairs(presetHexes) do
					local pCol = hex(pHex)
					local pStroke = create("UIStroke", { Color = Theme.Border, Thickness = 1 })
					local pBtn = create("TextButton", {
						Size = UDim2.fromOffset(18, 18),
						BackgroundColor3 = pCol,
						BorderSizePixel = 0,
						Text = "",
						AutoButtonColor = false,
					}, {
						create("UICorner", { CornerRadius = UDim.new(0, 4) }),
						pStroke,
					})
					pBtn.Parent = PresetRow
					presetStrokes[#presetStrokes + 1] = pStroke
					trackConn(pBtn.MouseButton1Click:Connect(function()
						h, s, v = pCol:ToHSV()
						applyHSV()
					end))
				end

				local draggingHue = false
				local draggingVal = false

				trackConn(HueBar.InputBegan:Connect(function(input)
					if input.UserInputType == Enum.UserInputType.MouseButton1
						or input.UserInputType == Enum.UserInputType.Touch then
						draggingHue = true
						local alpha = math.clamp((input.Position.X - HueBar.AbsolutePosition.X) / math.max(HueBar.AbsoluteSize.X, 1), 0, 0.999)
						h = alpha
						if s < 0.25 then s = 0.45 end
						applyHSV()
					end
				end))
				trackConn(ValBar.InputBegan:Connect(function(input)
					if input.UserInputType == Enum.UserInputType.MouseButton1
						or input.UserInputType == Enum.UserInputType.Touch then
						draggingVal = true
						local alpha = math.clamp((input.Position.X - ValBar.AbsolutePosition.X) / math.max(ValBar.AbsoluteSize.X, 1), 0.03, 1)
						v = alpha
						applyHSV()
					end
				end))
				trackConn(UserInputService.InputChanged:Connect(function(input)
					if input.UserInputType == Enum.UserInputType.MouseMovement
						or input.UserInputType == Enum.UserInputType.Touch then
						if draggingHue then
							local alpha = math.clamp((input.Position.X - HueBar.AbsolutePosition.X) / math.max(HueBar.AbsoluteSize.X, 1), 0, 0.999)
							h = alpha
							applyHSV()
						elseif draggingVal then
							local alpha = math.clamp((input.Position.X - ValBar.AbsolutePosition.X) / math.max(ValBar.AbsoluteSize.X, 1), 0.03, 1)
							v = alpha
							applyHSV()
						end
					end
				end))
				trackConn(UserInputService.InputEnded:Connect(function(input)
					if input.UserInputType == Enum.UserInputType.MouseButton1
						or input.UserInputType == Enum.UserInputType.Touch then
						draggingHue = false
						draggingVal = false
					end
				end))

				trackConn(SwatchBtn.MouseButton1Click:Connect(function()
					openPicker = not openPicker
					PickerBox.Visible = openPicker
					h, s, v = Theme[themeKey]:ToHSV()
					HueCursor.Position = UDim2.new(h, 0, 0.5, 0)
					ValCursor.Position = UDim2.new(v, 0, 0.5, 0)
					ValGrad.Color = ColorSequence.new({
						ColorSequenceKeypoint.new(0, Color3.fromRGB(10, 10, 14)),
						ColorSequenceKeypoint.new(1, Color3.fromHSV(h, math.max(s, 0.35), 1)),
					})
					Tab:UpdateCanvas()
				end))

				registerTheme(function()
					Lbl.TextColor3 = Theme.DimText
					SwatchBtn.BackgroundColor3 = Theme[themeKey]
					SwatchStroke.Color = Theme.Border
					PickerBox.BackgroundColor3 = Theme.Control
					PickerStroke.Color = Theme.Border
					for _, ps in ipairs(presetStrokes) do
						ps.Color = Theme.Border
					end
				end)

				registerSearchItem(Wrap, Inner, label)
			end

			Tab.Sections[#Tab.Sections + 1] = Section
			return Section
		end

		Window.Tabs[#Window.Tabs + 1] = Tab
		if #Window.Tabs == 1 then
			activateTab()
		end
		return Tab
	end

	registerTheme(function()
		refreshKeybindHud(true)
	end)
	Window.RefreshKeybindHud = refreshKeybindHud
	Window.Main = Main
	return Window, Watermark, KeybindHud, TogglePillBtn, WmText, WmPingDot, WmPingText
end

-- ============================================================================
-- Build OwlHub — Half Punch Menu (4 Tabs)
-- ============================================================================
local Window, Watermark, KeybindHud, TogglePillBtn, WmText, WmPingDot, WmPingText = OwlHub:CreateWindow({
	Name = "OwlHub",
	Game = "Half Punch",
	Size = Vector2.new(710, 480),
	ToggleKey = Enum.KeyCode.RightShift,
	LogoAssetId = nil,
})

-- ----------------------------------------------------------------------------
-- TAB 1: COMBAT
-- ----------------------------------------------------------------------------
local spotCFrame = nil
local lastKillAuraSwing = 0
local lastAuraTargetModel = nil
local KillOnceTrigger = false

do
local CombatTab = Window:AddTab({
	Name = "Combat",
	Icon = "combat",
})

local KillAuraSec = CombatTab:AddSection({
	Name = "Kill Aura",
	Side = "left",
	Icon = "combat",
})

KillAuraSec:AddToggle({
	Name = "Kill Aura",
	Flag = "KillAura",
	Default = false,
	Keybind = true,
	Callback = function(on)
		if on then
			lastKillAuraSwing = 0
			lastAuraTargetModel = nil
			if OwlHub.Flags.NeverLeaveSpot then
				local char = LocalPlayer and LocalPlayer.Character
				local hrp = char and char:FindFirstChild("HumanoidRootPart")
				if hrp then
					spotCFrame = hrp.CFrame
				end
			end
		end
	end,
})

KillAuraSec:AddDropdown({
	Name = "Target",
	Flag = "KillAuraTarget",
	Options = { "Nearest", "Lowest HP", "Highest HP", "Random" },
	Default = "Nearest",
})

KillAuraSec:AddSlider({
	Name = "Range",
	Flag = "KillAuraRange",
	Min = 5,
	Max = 400,
	Step = 1,
	Default = 250,
	Suffix = " studs",
})

KillAuraSec:AddToggle({
	Name = "Hit NPCs",
	Flag = "HitNPCs",
	Default = true,
})

KillAuraSec:AddToggle({
	Name = "Never Leave Spot",
	Flag = "NeverLeaveSpot",
	Default = false,
	Callback = function(on)
		local char = LocalPlayer and LocalPlayer.Character
		local hrp = char and char:FindFirstChild("HumanoidRootPart")
		spotCFrame = (on and hrp) and hrp.CFrame or nil
	end,
})

KillAuraSec:AddButton({
	Name = "Kill Target Once",
	Callback = function()
		KillOnceTrigger = true
	end,
})

KillAuraSec:AddToggle({
	Name = "Hit Assist",
	Flag = "HitAssist",
	Default = false,
	Keybind = true,
})

KillAuraSec:AddSlider({
	Name = "Assist Reach",
	Flag = "AssistReach",
	Min = 1.0,
	Max = 15.0,
	Step = 0.5,
	Default = 5.0,
	Suffix = " studs",
})

local DamageSec = CombatTab:AddSection({
	Name = "Damage Boost",
	Side = "left",
	Icon = "combat",
})

DamageSec:AddToggle({
	Name = "Damage Boost",
	Flag = "DamageBoost",
	Default = false,
	Keybind = true,
})

DamageSec:AddSlider({
	Name = "Punch Power",
	Flag = "PunchPower",
	Min = 1.0,
	Max = 10.0,
	Step = 0.5,
	Default = 2.0,
	Suffix = "x",
})

local HitboxSec = CombatTab:AddSection({
	Name = "Hitbox Expander",
	Side = "left",
	Icon = "shield",
})

HitboxSec:AddToggle({
	Name = "Hitbox Expander",
	Flag = "HitboxExpander",
	Default = false,
	Keybind = true,
})

HitboxSec:AddSlider({
	Name = "Hitbox Size",
	Flag = "HitboxSize",
	Min = 2.0,
	Max = 25.0,
	Step = 0.5,
	Default = 8.0,
	Suffix = " studs",
})

local BodySec = CombatTab:AddSection({
	Name = "Body",
	Side = "right",
	Icon = "shield",
})

BodySec:AddToggle({ Name = "No Knockback", Flag = "NoKnockback", Default = false })
BodySec:AddToggle({ Name = "Never Go Limp", Flag = "NeverGoLimp", Default = false })
BodySec:AddToggle({ Name = "Infinite Stamina", Flag = "InfiniteStamina", Default = false })
BodySec:AddToggle({ Name = "Instant Respawn", Flag = "InstantRespawn", Default = false })
BodySec:AddToggle({ Name = "Anti Ragdoll", Flag = "AntiRagdoll", Default = false })

local MoveSec = CombatTab:AddSection({
	Name = "Movement",
	Side = "right",
	Icon = "movement",
})

MoveSec:AddSlider({
	Name = "Speed",
	Flag = "WalkSpeedMult",
	Min = 1.0,
	Max = 5.0,
	Step = 0.1,
	Default = 1.0,
	Suffix = "x",
})

MoveSec:AddSlider({
	Name = "Jump Power",
	Flag = "JumpPowerMult",
	Min = 1.0,
	Max = 5.0,
	Step = 0.1,
	Default = 1.0,
	Suffix = "x",
})

MoveSec:AddToggle({
	Name = "Fly",
	Flag = "FlyEnabled",
	Default = false,
	Keybind = true,
})

MoveSec:AddSlider({
	Name = "Fly Speed",
	Flag = "FlySpeed",
	Min = 10,
	Max = 150,
	Step = 1,
	Default = 30,
	Suffix = "",
})
end

-- ----------------------------------------------------------------------------
-- TAB 2: UTILITY
-- ----------------------------------------------------------------------------
local VA = {
	onVisualChanged = function() end,
	onShopChanged = function() end,
	step = function() end,
}

do
local UtilityTab = Window:AddTab({
	Name = "Utility",
	Icon = "utility",
})

local CharSec = UtilityTab:AddSection({
	Name = "Character",
	Side = "left",
	Icon = "shield",
})

CharSec:AddToggle({ Name = "Anti-AFK", Flag = "AntiAFK", Default = true })
CharSec:AddButton({
	Name = "Reset Character",
	Callback = function()
		local char = LocalPlayer and LocalPlayer.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if hum then
			hum.Health = 0
		end
	end,
})

local WorldSec = UtilityTab:AddSection({
	Name = "World",
	Side = "left",
	Icon = "utility",
})

WorldSec:AddToggle({ Name = "Fullbright", Flag = "Fullbright", Default = false })
WorldSec:AddToggle({ Name = "Remove Fog", Flag = "RemoveFog", Default = false })

local VisualSec = UtilityTab:AddSection({
	Name = "Visuals",
	Side = "right",
	Icon = "visuals",
})

VisualSec:AddToggle({
	Name = "Highlight Targets",
	Flag = "HighlightTargets",
	Default = false,
	Keybind = true,
})
VisualSec:AddToggle({ Name = "Show Distance", Flag = "ShowDistance", Default = false })
VisualSec:AddToggle({ Name = "Range Ring", Flag = "RangeRing", Default = false })
VisualSec:AddToggle({ Name = "Ring Lines", Flag = "RangeRingArrows", Default = true })
VisualSec:AddToggle({ Name = "Ring Lines", Flag = "RangeRingArrows", Default = false })
VisualSec:AddToggle({ Name = "Sync Aura Range", Flag = "RangeRingSync", Default = false })
VisualSec:AddSlider({
	Name = "Ring Radius",
	Flag = "RangeRingRadius",
	Min = 4,
	Max = 400,
	Step = 1,
	Default = 14,
	Suffix = " studs",
})
VisualSec:AddSlider({
	Name = "Ring Thickness",
	Flag = "RangeRingThick",
	Min = 0.05,
	Max = 1.5,
	Step = 0.05,
	Default = 0.16,
})
VisualSec:AddSlider({
	Name = "Ring Opacity",
	Flag = "RangeRingOpacity",
	Min = 0.1,
	Max = 1.0,
	Step = 0.05,
	Default = 0.85,
})
VisualSec:AddSlider({
	Name = "Ring Segments",
	Flag = "RangeRingSegments",
	Min = 12,
	Max = 72,
	Step = 4,
	Default = 48,
})
VisualSec:AddDropdown({
	Name = "Ring Color",
	Flag = "RangeRingColor",
	Options = { "Theme Accent", "White", "Red", "Orange", "Yellow", "Green", "Cyan", "Blue", "Pink", "Purple", "Rainbow" },
	Default = "Theme Accent",
})
VisualSec:AddToggle({ Name = "Ring On Top", Flag = "RangeRingOnTop", Default = true })

local AuraVisualSec = UtilityTab:AddSection({
	Name = "Visual Auras",
	Side = "left",
	Icon = "visuals",
})

AuraVisualSec:AddToggle({
	Name = "Unlock Aura Shop",
	Flag = "UnlockAuraShop",
	Default = true,
	Callback = function()
		VA.onShopChanged()
	end,
})
AuraVisualSec:AddToggle({
	Name = "Visual Aura",
	Flag = "VisualAura",
	Default = false,
	Keybind = true,
	Callback = function()
		VA.onVisualChanged()
	end,
})
AuraVisualSec:AddToggle({
	Name = "Aura Hands",
	Flag = "VisualAuraHands",
	Default = true,
	Callback = function(on)
		if not VA.updatingMode then
			VA.updatingMode = true
			if on and OwlHub.Flags.VisualAuraFullBody and OwlHub.Controls.VisualAuraFullBody then
				OwlHub.Controls.VisualAuraFullBody:Set(false, true)
			end
			VA.updatingMode = false
		end
		VA.onVisualChanged()
	end,
})
AuraVisualSec:AddToggle({
	Name = "Aura Feet",
	Flag = "VisualAuraFeet",
	Default = false,
	Callback = function(on)
		if not VA.updatingMode then
			VA.updatingMode = true
			if on and OwlHub.Flags.VisualAuraFullBody and OwlHub.Controls.VisualAuraFullBody then
				OwlHub.Controls.VisualAuraFullBody:Set(false, true)
			end
			VA.updatingMode = false
		end
		VA.onVisualChanged()
	end,
})
AuraVisualSec:AddToggle({
	Name = "Aura Full Body",
	Flag = "VisualAuraFullBody",
	Default = false,
	Callback = function(on)
		if not VA.updatingMode then
			VA.updatingMode = true
			if on then
				if OwlHub.Flags.VisualAuraHands and OwlHub.Controls.VisualAuraHands then
					OwlHub.Controls.VisualAuraHands:Set(false, true)
				end
				if OwlHub.Flags.VisualAuraFeet and OwlHub.Controls.VisualAuraFeet then
					OwlHub.Controls.VisualAuraFeet:Set(false, true)
				end
			end
			VA.updatingMode = false
		end
		VA.onVisualChanged()
	end,
})
AuraVisualSec:AddDropdown({
	Name = "Aura Color",
	Flag = "VisualAuraColor",
	Options = { "Fire", "Red", "Gold", "Green", "Cyan", "Blue", "Purple", "Pink", "White", "Black", "Theme Accent", "Rainbow" },
	Default = "Fire",
	Callback = function()
		VA.onVisualChanged()
	end,
})
AuraVisualSec:AddSlider({
	Name = "Aura Intensity",
	Flag = "VisualAuraIntensity",
	Min = 0.4,
	Max = 2.5,
	Step = 0.1,
	Default = 1.0,
	Suffix = "x",
	Callback = function()
		VA.onVisualChanged()
	end,
})
end

-- ----------------------------------------------------------------------------
-- TAB 3: THEME & WORKING LIVE PREVIEW
-- ----------------------------------------------------------------------------
do
local ThemeTab = Window:AddTab({
	Name = "Theme",
	Icon = "visuals",
})

local ThemeSec = ThemeTab:AddSection({
	Name = "Theme",
	Side = "left",
	Icon = "visuals",
})

ThemeSec:AddColorRow({ Name = "Accent", ThemeKey = "Accent" })
ThemeSec:AddColorRow({ Name = "Outline", ThemeKey = "Outline" })
ThemeSec:AddColorRow({ Name = "Border", ThemeKey = "Border" })
ThemeSec:AddColorRow({ Name = "Window", ThemeKey = "Window" })
ThemeSec:AddColorRow({ Name = "Header", ThemeKey = "Header" })
ThemeSec:AddColorRow({ Name = "Section", ThemeKey = "Section" })
ThemeSec:AddColorRow({ Name = "Control", ThemeKey = "Control" })
ThemeSec:AddColorRow({ Name = "Text", ThemeKey = "Text" })
ThemeSec:AddColorRow({ Name = "Dim Text", ThemeKey = "DimText" })
ThemeSec:AddColorRow({ Name = "Faint Text", ThemeKey = "FaintText" })

ThemeSec:AddButton({
	Name = "Reset Theme",
	Callback = function()
		OwlHub:ResetTheme()
	end,
})

local PreviewSec = ThemeTab:AddSection({
	Name = "Live Preview",
	Side = "right",
	Icon = "combat",
})

PreviewSec:AddDropdown({
	Name = "Theme Preset",
	Flag = "_PreviewDropdown",
	Options = { "Owl Purple", "Soft Lavender", "Neon Orchid", "Midnight Violet", "Crimson Dusk", "Cyber Mint" },
	Default = "Owl Purple",
	Callback = function(presetName)
		OwlHub:ApplyThemePreset(presetName)
		OwlHub:Notify("Theme", "Applied preset: " .. tostring(presetName), 2.0)
	end,
})

PreviewSec:AddToggle({
	Name = "Accent Border Glow",
	Flag = "_PreviewGlow",
	Default = false,
	Callback = function()
		OwlHub:RefreshTheme()
	end,
})

PreviewSec:AddSlider({
	Name = "Accent Vibrancy",
	Flag = "_PreviewSlider",
	Min = 15,
	Max = 100,
	Step = 1,
	Default = 41,
	Suffix = "%",
	Callback = function(pct)
		local h, _, v = Theme.Accent:ToHSV()
		OwlHub:SetThemeColor("Accent", Color3.fromHSV(h, math.clamp(pct / 100, 0.1, 1), math.max(v, 0.55)))
	end,
})

PreviewSec:AddButton({
	Name = "Test Notification",
	Callback = function()
		OwlHub:Notify("Theme Preview", "Accent " .. colorToHex(Theme.Accent) .. " active across OwlHub.", 2.4)
	end,
})
end

-- ----------------------------------------------------------------------------
-- TAB 4: SETTINGS (Configs Left + Menu Right)
-- ----------------------------------------------------------------------------
do
local SettingsTab = Window:AddTab({
	Name = "Settings",
	Icon = "settings",
})

local ConfigsSec = SettingsTab:AddSection({
	Name = "Configs",
	Side = "left",
	Icon = "folder",
})

local selectedConfigName = ""

local ConfigListBox = create("ScrollingFrame", {
	Name = "ConfigListBox",
	Size = UDim2.new(1, 0, 0, 148),
	BackgroundColor3 = Theme.Control,
	BorderSizePixel = 0,
	ScrollBarThickness = 3,
	ScrollBarImageColor3 = Theme.Accent,
	CanvasSize = UDim2.fromOffset(0, 0),
	AutomaticCanvasSize = Enum.AutomaticSize.Y,
	LayoutOrder = 1,
}, {
	create("UICorner", { CornerRadius = UDim.new(0, 6) }),
	create("UIPadding", {
		PaddingTop = UDim.new(0, 5),
		PaddingBottom = UDim.new(0, 5),
		PaddingLeft = UDim.new(0, 5),
		PaddingRight = UDim.new(0, 5),
	}),
	create("UIListLayout", {
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 3),
	}),
})
ConfigListBox.Parent = ConfigsSec.Body
Window:BindSubScroll(ConfigListBox)

local ConfigListStroke = create("UIStroke", {
	Color = Theme.Border,
	Thickness = 1,
})
ConfigListStroke.Parent = ConfigListBox

local ConfigNameInput = create("TextBox", {
	Name = "ConfigNameInput",
	Size = UDim2.new(1, 0, 0, 27),
	BackgroundColor3 = Theme.Control,
	BorderSizePixel = 0,
	Font = OwlHub.CurrentFont,
	PlaceholderText = "Config name",
	PlaceholderColor3 = Theme.FaintText,
	Text = "",
	TextColor3 = Theme.Text,
	TextSize = 12,
	TextXAlignment = Enum.TextXAlignment.Left,
	ClearTextOnFocus = false,
	LayoutOrder = 2,
}, {
	create("UICorner", { CornerRadius = UDim.new(0, 5) }),
	create("UIPadding", { PaddingLeft = UDim.new(0, 9), PaddingRight = UDim.new(0, 9) }),
})
ConfigNameInput.Parent = ConfigsSec.Body
registerFont(ConfigNameInput, false)

local ConfigInputStroke = create("UIStroke", {
	Color = Theme.Border,
	Thickness = 1,
})
ConfigInputStroke.Parent = ConfigNameInput

local AutoloadStatusLbl = create("TextLabel", {
	Size = UDim2.new(1, 0, 0, 16),
	BackgroundTransparency = 1,
	Font = OwlHub.CurrentFont,
	Text = "Autoload: " .. AutoloadConfigName,
	TextColor3 = Theme.DimText,
	TextSize = 11,
	TextXAlignment = Enum.TextXAlignment.Left,
	LayoutOrder = 6,
})
AutoloadStatusLbl.Parent = ConfigsSec.Body
registerFont(AutoloadStatusLbl, false)

local configRowButtons = {}
local configRowConns = {}
local rebuildConfigList

local function styleConfigList()
	for cfgName, rowBtn in pairs(configRowButtons) do
		if rowBtn and rowBtn.Parent then
			local isSel = (cfgName == selectedConfigName)
			rowBtn.BackgroundColor3 = isSel and getAccentTint() or Theme.Control
			rowBtn.TextColor3 = isSel and Theme.Accent or Theme.DimText
			rowBtn.Text = "  " .. cfgName .. (cfgName == AutoloadConfigName and "  [Auto]" or "")
		end
	end
	AutoloadStatusLbl.Text = "Autoload: " .. AutoloadConfigName
end

rebuildConfigList = function()
	for _, conn in ipairs(configRowConns) do
		pcall(function() conn:Disconnect() end)
	end
	table.clear(configRowConns)
	for _, child in ipairs(ConfigListBox:GetChildren()) do
		if child:IsA("TextButton") then
			child:Destroy()
		end
	end
	table.clear(configRowButtons)

	local list = OwlHub:GetConfigList()
	for idx, cfgName in ipairs(list) do
		local isSel = (cfgName == selectedConfigName)
		local rowBtn = create("TextButton", {
			Size = UDim2.new(1, 0, 0, 24),
			BackgroundColor3 = isSel and getAccentTint() or Theme.Control,
			BorderSizePixel = 0,
			Font = OwlHub.CurrentFont,
			Text = "  " .. cfgName .. (cfgName == AutoloadConfigName and "  [Auto]" or ""),
			TextColor3 = isSel and Theme.Accent or Theme.DimText,
			TextSize = 12,
			TextXAlignment = Enum.TextXAlignment.Left,
			AutoButtonColor = false,
			LayoutOrder = idx,
		}, {
			create("UICorner", { CornerRadius = UDim.new(0, 4) }),
		})
		rowBtn.Parent = ConfigListBox
		configRowButtons[cfgName] = rowBtn

		configRowConns[#configRowConns + 1] = rowBtn.MouseButton1Click:Connect(function()
			selectedConfigName = cfgName
			ConfigNameInput.Text = cfgName
			styleConfigList()
		end)
	end
	AutoloadStatusLbl.Text = "Autoload: " .. AutoloadConfigName
end

registerCleanup(function()
	for _, conn in ipairs(configRowConns) do
		pcall(function() conn:Disconnect() end)
	end
	table.clear(configRowConns)
end)

local function makeConfigBtnPair(order, leftText, leftFn, rightText, rightFn)
	local row = create("Frame", {
		Size = UDim2.new(1, 0, 0, 26),
		BackgroundTransparency = 1,
		LayoutOrder = order,
	})
	row.Parent = ConfigsSec.Body

	local function makeHalfBtn(xScale, anchorX, text, onClick)
		local btn = create("TextButton", {
			AnchorPoint = Vector2.new(anchorX, 0),
			Position = UDim2.fromScale(xScale, 0),
			Size = UDim2.new(0.5, -4, 1, 0),
			BackgroundColor3 = Theme.Control,
			BorderSizePixel = 0,
			Font = OwlHub.CurrentFont,
			Text = text,
			TextColor3 = Theme.Text,
			TextSize = 11,
			AutoButtonColor = false,
		}, {
			create("UICorner", { CornerRadius = UDim.new(0, 5) }),
		})
		btn.Parent = row
		registerFont(btn, false)
		local st = create("UIStroke", { Color = Theme.Border, Thickness = 1 })
		st.Parent = btn

		registerTheme(function()
			btn.BackgroundColor3 = Theme.Control
			st.Color = Theme.Border
			btn.TextColor3 = Theme.Text
		end)

		local hovered = false
		trackConn(btn.MouseEnter:Connect(function()
			hovered = true
			tween(btn, 0.14, { BackgroundColor3 = getControlHover() })
		end))
		trackConn(btn.MouseLeave:Connect(function()
			hovered = false
			tween(btn, 0.14, { BackgroundColor3 = Theme.Control })
		end))
		trackConn(btn.MouseButton1Click:Connect(function()
			tween(btn, 0.08, { BackgroundColor3 = getSwitchOff() })
			task.delay(0.1, function()
				if btn and btn.Parent then
					tween(btn, 0.14, { BackgroundColor3 = hovered and getControlHover() or Theme.Control })
				end
			end)
			onClick()
		end))
	end

	makeHalfBtn(0, 0, leftText, leftFn)
	makeHalfBtn(1, 1, rightText, rightFn)
end

makeConfigBtnPair(
	3,
	"Create",
	function()
		local name = ConfigNameInput.Text
		if OwlHub:SaveConfig(name) then
			selectedConfigName = name:gsub("^%s*(.-)%s*$", "%1")
			rebuildConfigList()
		end
	end,
	"Delete",
	function()
		local name = (ConfigNameInput.Text ~= "" and ConfigNameInput.Text) or selectedConfigName
		if OwlHub:DeleteConfig(name) then
			if selectedConfigName == name then selectedConfigName = "" end
			ConfigNameInput.Text = ""
			rebuildConfigList()
		end
	end
)

makeConfigBtnPair(
	4,
	"Load",
	function()
		local name = (ConfigNameInput.Text ~= "" and ConfigNameInput.Text) or selectedConfigName
		OwlHub:LoadConfig(name)
	end,
	"Save",
	function()
		local name = (ConfigNameInput.Text ~= "" and ConfigNameInput.Text) or selectedConfigName
		if OwlHub:SaveConfig(name) then
			selectedConfigName = name:gsub("^%s*(.-)%s*$", "%1")
			rebuildConfigList()
		end
	end
)

makeConfigBtnPair(
	5,
	"Set Autoload",
	function()
		local name = (ConfigNameInput.Text ~= "" and ConfigNameInput.Text) or selectedConfigName
		if OwlHub:SetAutoload(name) then
			rebuildConfigList()
		end
	end,
	"Remove Autoload",
	function()
		OwlHub:RemoveAutoload()
		rebuildConfigList()
	end
)

trackConn(ConfigNameInput.Focused:Connect(function()
	tween(ConfigInputStroke, 0.14, { Color = Theme.Accent })
end))
trackConn(ConfigNameInput.FocusLost:Connect(function()
	tween(ConfigInputStroke, 0.14, { Color = Theme.Border })
end))

registerTheme(function()
	ConfigListBox.BackgroundColor3 = Theme.Control
	ConfigListBox.ScrollBarImageColor3 = Theme.Accent
	ConfigListStroke.Color = Theme.Border
	ConfigNameInput.BackgroundColor3 = Theme.Control
	ConfigNameInput.PlaceholderColor3 = Theme.FaintText
	ConfigNameInput.TextColor3 = Theme.Text
	ConfigInputStroke.Color = Theme.Border
	AutoloadStatusLbl.TextColor3 = Theme.DimText
	styleConfigList()
end)

rebuildConfigList()

local MenuSec = SettingsTab:AddSection({
	Name = "Menu",
	Side = "right",
	Icon = "settings",
})

MenuSec:AddKeybind({
	Name = "Menu Key",
	Flag = "MenuToggleKey",
	Default = Enum.KeyCode.RightShift,
	Callback = function(newKey)
		Window:SetToggleKey(newKey)
		OwlHub:Notify("OwlHub", "Menu key set to " .. formatKeyCode(newKey), 2)
	end,
})

MenuSec:AddToggle({
	Name = "Watermark",
	Flag = "ShowWatermark",
	Default = false,
	Callback = function(on)
		Watermark.Visible = on
	end,
})

MenuSec:AddToggle({
	Name = "Keybind List",
	Flag = "ShowKeybindList",
	Default = false,
	Callback = function(on)
		KeybindHud.Visible = on
		if on then
			Window.RefreshKeybindHud()
		end
	end,
})

MenuSec:AddToggle({
	Name = "Toggle Button",
	Flag = "ShowToggleButton",
	Default = false,
	Callback = function(on)
		TogglePillBtn.Visible = on
	end,
})

MenuSec:AddDropdown({
	Name = "Font",
	Flag = "MenuFont",
	Options = { "Inter", "Gotham", "Ubuntu", "JetBrains Mono", "Source Sans" },
	Default = "Inter",
	Callback = function(fontName)
		OwlHub:SetFont(fontName)
	end,
})

MenuSec:AddSlider({
	Name = "Scale",
	Flag = "UIScale",
	Min = 80,
	Max = 125,
	Step = 5,
	Default = 100,
	Suffix = "%",
	Callback = function(pct)
		Window:SetUIScale(pct / 100)
	end,
})

MenuSec:AddButton({
	Name = "Unload",
	Callback = function()
		Window:Unload()
	end,
})
end

Window.RefreshKeybindHud()
OwlHub:LoadLayout()
OwlHub:LoadKeybinds()
Window.RefreshKeybindHud(true)
Window:SetLoaderProgress(0.4, "Loading workspace profile...")

if AutoloadConfigName ~= "None" and AutoloadConfigName ~= "" then
	task.defer(function()
		OwlHub:LoadConfig(AutoloadConfigName)
	end)
end

-- ============================================================================
-- Half Punch Native Engine (Remotes, HP_* Attributes, Controller Hooks & Hitbox)
-- ============================================================================
local HP = {
	Folder = nil,
	Remotes = nil,
	HitRemote = nil,
	HitRemoteSet = setmetatable({}, { __mode = "k" }),
	GiveUpRemote = nil,
	Config = nil,
	OrigThrustSpeed = nil,
	Controller = nil,
	ControllerChar = nil,
	PatchedControllers = setmetatable({}, { __mode = "k" }),
	NamecallHooked = false,
	OrigNamecall = nil,
	ArmHooked = false,
	OrigNewindex = nil,
	ReachParts = {},
	ReachChar = nil,
	FakeHitboxMap = setmetatable({}, { __mode = "k" }),
	ValidEnemyModels = setmetatable({}, { __mode = "k" }),
	AuraAimPos = nil,
	AimSped = false,
	BypassHook = false,
	HitTemplate = nil,
	LastNaturalHitTime = 0,
	OwnedAttrs = {},
	LastGiveUp = 0,
	RespawnLatched = false,
	LastCtrlScan = 0,
	HandToggle = false,
	AssistTouchCooldowns = setmetatable({}, { __mode = "k" }),
	AssistTouchBusy = setmetatable({}, { __mode = "k" }),
	SuppressGamepassUntil = 0,
}

local killOnceRunning = false

local function safeWriteTable(tbl, key, val)
	if type(tbl) ~= "table" then return false end
	if pcall(function() tbl[key] = val end) then
		return true
	end
	local unlock = setreadonly or make_writeable
	if type(unlock) == "function" then
		pcall(unlock, tbl, false)
		return pcall(function() tbl[key] = val end)
	end
	return false
end

local function refreshReachParts()
	local char = LocalPlayer and LocalPlayer.Character
	if char == HP.ReachChar and next(HP.ReachParts) then return end
	local map = {}
	if char then
		for _, handName in ipairs({ "LeftHand", "RightHand" }) do
			local hand = char:FindFirstChild(handName)
			local reach = hand and hand:FindFirstChild("HP_Reach")
			if reach then
				map[reach] = handName
			end
		end
	end
	HP.ReachParts = map
	HP.ReachChar = char
end

local function refreshHalfPunchRefs()
	if not HP.Folder or not HP.Folder.Parent then
		HP.Folder = ReplicatedStorage:FindFirstChild("HalfPunch")
	end
	if HP.Folder then
		if not HP.Remotes or not HP.Remotes.Parent then
			HP.Remotes = HP.Folder:FindFirstChild("Remotes")
		end
		if HP.Remotes then
			HP.HitRemote = HP.Remotes:FindFirstChild("Hit")
			HP.GiveUpRemote = HP.Remotes:FindFirstChild("GiveUp")
			if HP.HitRemote then
				HP.HitRemoteSet[HP.HitRemote] = true
			end
		end
		if not HP.Config then
			local cfgMod = HP.Folder:FindFirstChild("Config")
			if cfgMod and cfgMod:IsA("ModuleScript") then
				local ok, mod = pcall(require, cfgMod)
				if ok and type(mod) == "table" then
					HP.Config = mod
					if type(mod.ThrustSpeed) == "number" then
						HP.OrigThrustSpeed = mod.ThrustSpeed
					end
				end
			end
		end
	end
	HP.GrabRemoteSet = HP.GrabRemoteSet or setmetatable({}, { __mode = "k" })
	if not HP.HitRemote or not HP.HitRemote.Parent then
		for _, desc in ipairs(ReplicatedStorage:GetDescendants()) do
			if desc:IsA("RemoteEvent") then
				local lower = string.lower(desc.Name)
				if string.find(lower, "grab", 1, true) or string.find(lower, "hold", 1, true) or string.find(lower, "throw", 1, true) or string.find(lower, "carry", 1, true) then
					HP.GrabRemoteSet[desc] = true
				elseif lower == "hit" or lower == "punch" or lower == "damage" or lower == "attack" then
					HP.HitRemoteSet[desc] = true
					if not HP.HitRemote or lower == "hit" then
						HP.HitRemote = desc
						if desc.Parent then HP.Remotes = desc.Parent end
					end
				elseif desc.Name == "GiveUp" and not HP.GiveUpRemote then
					HP.GiveUpRemote = desc
				end
			end
		end
	elseif HP.Remotes and HP.Remotes.Parent then
		for _, child in ipairs(HP.Remotes:GetChildren()) do
			if child:IsA("RemoteEvent") then
				local lower = string.lower(child.Name)
				if string.find(lower, "grab", 1, true) or string.find(lower, "hold", 1, true) or string.find(lower, "throw", 1, true) or string.find(lower, "carry", 1, true) then
					HP.GrabRemoteSet[child] = true
				end
			end
		end
	end
	return HP.Folder ~= nil or HP.HitRemote ~= nil
end

refreshHalfPunchRefs()

local function getCharacterParts()
	local char = LocalPlayer and LocalPlayer.Character
	if not char then return nil, nil, nil end
	local hum = char:FindFirstChildOfClass("Humanoid")
	local hrp = char:FindFirstChild("HumanoidRootPart")
		or char:FindFirstChild("UpperTorso")
		or char:FindFirstChild("Torso")
	return char, hum, hrp
end

local function getStrikeLimbs(char)
	local rightLimb = char:FindFirstChild("RightHand")
		or char:FindFirstChild("RightLowerArm")
		or char:FindFirstChild("Right Arm")
	local leftLimb = char:FindFirstChild("LeftHand")
		or char:FindFirstChild("LeftLowerArm")
		or char:FindFirstChild("Left Arm")
	local fallback = char:FindFirstChild("HumanoidRootPart") or char:FindFirstChildOfClass("BasePart")
	return rightLimb or leftLimb or fallback, leftLimb or rightLimb or fallback
end

local function isSideGrabbing(sideName, inputOnly)
	local ctrl = HP.Controller
	local grabLeft, grabRight = false, false
	if ctrl then
		if not inputOnly and type(ctrl.grab) == "table" then
			grabLeft = ctrl.grab.Left ~= nil
			grabRight = ctrl.grab.Right ~= nil
		end
		if type(ctrl.input) == "table" then
			if ctrl.input.grabLeft or ctrl.input.grab or ctrl.input.holdLeft then
				grabLeft = true
			end
			if ctrl.input.grabRight or ctrl.input.grab or ctrl.input.holdRight then
				grabRight = true
			end
		end
	end
	if (HP.Folder ~= nil or HP.HitRemote ~= nil) and UserInputService and not UserInputService:GetFocusedTextBox() then
		if UserInputService:IsKeyDown(Enum.KeyCode.Q) then
			grabLeft = true
		end
		if UserInputService:IsKeyDown(Enum.KeyCode.E) then
			grabRight = true
		end
	end
	if sideName == "Left" then
		return grabLeft
	elseif sideName == "Right" then
		return grabRight
	end
	return grabLeft or grabRight
end

local function getArmSpeedMult(sideName)
	if sideName and isSideGrabbing(sideName, false) then
		return 1.0
	end
	if OwlHub.Flags.KillAura then
		return 1.25
	end
	return 1.0
end

local function computeBoostedHitSpeed(origSpeed, forceAuraFloor)
	local pwr = OwlHub.Flags.DamageBoost and math.clamp(OwlHub.Flags.PunchPower or 2.0, 1.0, 10.0) or 1.0
	local t = (pwr - 1.0) / 9.0
	local target = origSpeed
	if OwlHub.Flags.DamageBoost then
		local boostFloor = 150 + t * 60
		target = math.max(origSpeed * (1 + t * 0.9), boostFloor)
	end
	if forceAuraFloor then
		target = math.max(target, 180)
	end
	return math.clamp(target, 60, 210)
end

local function syncLimbVelocityForHit(limb, targetPart, impactVec)
	if typeof(limb) ~= "Instance" then return end
	local baseVel = Vector3.zero
	if typeof(targetPart) == "Instance" then
		pcall(function()
			local v = targetPart.AssemblyLinearVelocity
			if typeof(v) == "Vector3" then
				baseVel = v
			end
		end)
	end
	pcall(function()
		limb.AssemblyLinearVelocity = baseVel + impactVec
	end)
end

local function isDescendantPure(inst, ancestor)
	if not inst or not ancestor then return false end
	local cur = inst.Parent
	while cur do
		if cur == ancestor then
			return true
		end
		cur = cur.Parent
	end
	return false
end

local function isEnemyPartPure(inst, myChar)
	if not inst or inst == myChar then return false end
	local cur = inst.Parent
	while cur and cur ~= workspace do
		if cur ~= myChar and HP.ValidEnemyModels[cur] then
			return true
		end
		cur = cur.Parent
	end
	return false
end

local function learnHitTemplate(remoteObj, args, n, limbIdx, targetIdx, velIdx)
	if not remoteObj then return end
	HP.HitRemoteSet[remoteObj] = true
	if not HP.HitRemote or not HP.HitRemote.Parent then
		HP.HitRemote = remoteObj
	end
	if limbIdx and targetIdx and velIdx then
		local baseArgs = {}
		for i = 1, n do
			baseArgs[i] = args[i]
		end
		HP.HitTemplate = {
			Remote = remoteObj,
			N = n,
			Args = baseArgs,
			LimbIdx = limbIdx,
			TargetIdx = targetIdx,
			VelIdx = velIdx,
		}
	end
end

local function buildTemplateCallArgs(hitRemote, limb, targetPart, vec)
	local tmpl = HP.HitTemplate
	if tmpl and tmpl.Remote == hitRemote and tmpl.LimbIdx and tmpl.TargetIdx and tmpl.VelIdx then
		local callArgs = {}
		for i = 1, tmpl.N do
			callArgs[i] = tmpl.Args[i]
		end
		callArgs[tmpl.LimbIdx] = limb
		callArgs[tmpl.TargetIdx] = targetPart
		callArgs[tmpl.VelIdx] = vec
		return callArgs, tmpl.N, tmpl.LimbIdx
	end
	return { limb, targetPart, vec }, 3, 1
end

local function fireTemplateHit(hitRemote, limb, targetPart, vec)
	if not hitRemote or not hitRemote.Parent or not limb or not targetPart then return false end
	local callArgs, callN = buildTemplateCallArgs(hitRemote, limb, targetPart, vec)
	HP.BypassHook = true
	local ok = pcall(hitRemote.FireServer, hitRemote, table.unpack(callArgs, 1, callN))
	HP.BypassHook = false
	return ok
end

local function spawnDamageBoostBurst(hitRemote, args, n, limbIdx, limbArg, targetArg)
	if not OwlHub.Flags.DamageBoost or not hitRemote or not hitRemote.Parent or not targetArg then return end
	local pwr = math.clamp(OwlHub.Flags.PunchPower or 2.0, 1.0, 10.0)
	local extraHits = math.clamp(math.floor(pwr - 0.5), 0, 9)
	local burstNow = os.clock()
	if extraHits <= 0 or (burstNow - (HP.LastBoostBurstAt or 0)) < 0.14 then return end
	HP.LastBoostBurstAt = burstNow

	local burstArgs = {}
	for i = 1, n do
		burstArgs[i] = args[i]
	end
	task.spawn(function()
		for stepIdx = 1, extraHits do
			task.wait(stepIdx == 1 and 0.025 or 0.048)
			if OwlHub.Unloaded or not OwlHub.Flags.DamageBoost then break end
			if not hitRemote or not hitRemote.Parent or not targetArg or not targetArg.Parent then break end
			local c = LocalPlayer and LocalPlayer.Character
			local h = c and c:FindFirstChildOfClass("Humanoid")
			if not c or not c.Parent or not h or h.Health <= 0 then break end
			local tModel = targetArg:FindFirstAncestorOfClass("Model")
			local tHum = tModel and tModel:FindFirstChildOfClass("Humanoid")
			if tHum and tHum.Health <= 0 then break end

			local rLimb, lLimb = getStrikeLimbs(c)
			local useRight = (stepIdx % 2 == 1)
			if useRight and isSideGrabbing("Right", false) and not isSideGrabbing("Left", false) then
				useRight = false
			elseif (not useRight) and isSideGrabbing("Left", false) and not isSideGrabbing("Right", false) then
				useRight = true
			end
			local useLimb = (useRight and rLimb or lLimb) or limbArg
			if limbIdx and useLimb then
				burstArgs[limbIdx] = useLimb
			end
			HP.BypassHook = true
			pcall(hitRemote.FireServer, hitRemote, table.unpack(burstArgs, 1, n))
			HP.BypassHook = false
		end
	end)
end

-- ============================================================================
-- 1. Native Damage Boost, Arm Speed & Natural Hit Tracking (__namecall / __newindex)
-- ============================================================================
local function installNamecallHook()
	if HP.NamecallHooked then return end
	if type(hookmetamethod) ~= "function" or type(getnamecallmethod) ~= "function" then return end
	local wrap = (type(newcclosure) == "function") and newcclosure or function(f) return f end
	local isCaller = (type(checkcaller) == "function") and checkcaller or function() return false end

	local ok = pcall(function()
		local oldNamecall
		oldNamecall = hookmetamethod(game, "__namecall", wrap(function(self, ...)
			if not OwlHub.Unloaded and not HP.BypassHook and not isCaller() then
				local method = getnamecallmethod()
				if self == MarketplaceService and (method == "PromptGamePassPurchase" or method == "PromptProductPurchase") then
					if OwlHub.Flags.UnlockAuraShop and os.clock() <= (HP.SuppressGamepassUntil or 0) then
						return nil
					end
				end
				if method == "FireServer" then
					local n = select("#", ...)
					local args = { ... }
					local myChar = LocalPlayer and LocalPlayer.Character
					local isGrabRemote = HP.GrabRemoteSet and HP.GrabRemoteSet[self] == true
					local isHit = (not isGrabRemote) and (HP.HitRemoteSet[self] == true)
					local swapped = false
					local limbArg, targetArg, velArg = nil, nil, nil
					local limbIdx, targetIdx, velIdx = nil, nil, nil

					if isHit or n >= 2 then
						for i = 1, n do
							local v = args[i]
							local realPart = HP.FakeHitboxMap[v]
							if realPart and realPart.Parent then
								args[i] = realPart
								v = realPart
								swapped = true
							end
							if typeof(v) == "Vector3" then
								local mag = v.Magnitude
								local prevUnit = velArg and math.abs(velArg.Magnitude - 1.0) < 0.02
								local curUnit = math.abs(mag - 1.0) < 0.02
								if not velArg or (prevUnit and not curUnit) or ((not curUnit) and mag > velArg.Magnitude) then
									velArg = v
									velIdx = i
								end
							elseif typeof(v) == "Instance" then
								if myChar and isDescendantPure(v, myChar) then
									limbArg = v
									limbIdx = i
								elseif isEnemyPartPure(v, myChar) or (isHit and not isGrabRemote and not targetArg and v ~= myChar and v.Parent and v.Parent ~= game) then
									targetArg = v
									targetIdx = i
								end
							end
						end
					end

					if not isHit and not isGrabRemote and typeof(self) == "Instance" and self.ClassName == "RemoteEvent" then
						local rName = string.lower(self.Name)
						if string.find(rName, "grab", 1, true)
							or string.find(rName, "hold", 1, true)
							or string.find(rName, "throw", 1, true)
							or string.find(rName, "carry", 1, true)
							or string.find(rName, "drop", 1, true)
							or string.find(rName, "ragdoll", 1, true)
							or string.find(rName, "respawn", 1, true) then
							if HP.GrabRemoteSet then
								HP.GrabRemoteSet[self] = true
							end
							isGrabRemote = true
						elseif targetArg and (limbArg or velArg) and (
							string.find(rName, "hit", 1, true)
							or string.find(rName, "punch", 1, true)
							or string.find(rName, "damage", 1, true)
							or string.find(rName, "attack", 1, true)
						) then
							isHit = true
						end
					end

					if isHit and not isGrabRemote then
						local limbSide = nil
						if limbArg then
							local ln = limbArg.Name
							if string.find(ln, "Left", 1, true) then
								limbSide = "Left"
							elseif string.find(ln, "Right", 1, true) then
								limbSide = "Right"
							end
						end
						local grabbingHand = limbSide and isSideGrabbing(limbSide, false) or false

						local hitDist = 0
						if swapped and targetArg then
							local refPart = limbArg or (myChar and myChar.PrimaryPart)
							if refPart then
								local okD, d = pcall(function()
									return (refPart.Position - targetArg.Position).Magnitude
								end)
								hitDist = (okD and type(d) == "number") and d or 999
							else
								hitDist = 999
							end
						end

						if not swapped or hitDist <= 4.0 then
							HP.LastNaturalHitTime = os.clock()
							learnHitTemplate(self, args, n, limbIdx, targetIdx, velIdx)
						elseif OwlHub.Flags.HitboxExpander and not grabbingHand and (os.clock() - (HP.LastHitboxBlinkAt or 0)) >= 0.14 then
							local cur = targetArg.Parent
							local enemyModel = nil
							while cur and cur ~= workspace do
								if cur ~= myChar and HP.ValidEnemyModels[cur] then
									enemyModel = cur
									break
								end
								cur = cur.Parent
							end
							if enemyModel and type(HP.TriggerBlinkTarget) == "function" then
								HP.LastHitboxBlinkAt = os.clock()
								task.spawn(HP.TriggerBlinkTarget, enemyModel)
							end
						end

						local modified = swapped
						local finalVec = velArg
						local wantBoost = OwlHub.Flags.DamageBoost or OwlHub.Flags.KillAura or OwlHub.Flags.HitAssist
						if velArg and not grabbingHand and wantBoost then
							local flatV = Vector3.new(velArg.X, 0, velArg.Z)
							local dir
							if OwlHub.Flags.HitAssist and flatV.Magnitude > 0.01 then
								dir = (flatV.Unit + Vector3.new(0, 0.52, 0)).Unit
							elseif velArg.Magnitude > 0.01 then
								dir = velArg.Unit
							else
								dir = Vector3.new(0, OwlHub.Flags.HitAssist and 0.52 or 0.2, -1).Unit
							end
							local spd = computeBoostedHitSpeed(velArg.Magnitude, OwlHub.Flags.KillAura == true or OwlHub.Flags.HitAssist == true)
							if OwlHub.Flags.HitAssist then
								spd = math.max(spd, 210)
							end
							finalVec = dir * spd
							args[velIdx] = finalVec
							modified = true
						end

						if not OwlHub.Flags.KillAura and not grabbingHand and targetArg and (not swapped or hitDist <= 4.0) then
							if OwlHub.Flags.DamageBoost then
								spawnDamageBoostBurst(self, args, n, limbIdx, limbArg, targetArg)
							elseif OwlHub.Flags.HitAssist then
								local burstNow = os.clock()
								if (burstNow - (HP.LastBoostBurstAt or 0)) >= 0.16 then
									HP.LastBoostBurstAt = burstNow
									local launchRemote = self
									local launchN = n
									local launchArgs = {}
									for i = 1, n do
										launchArgs[i] = args[i]
									end
									local lLimbIdx = limbIdx
									local lLimb = limbArg
									local lTarget = targetArg
									task.spawn(function()
										for stepIdx = 1, 2 do
											task.wait(0.025)
											if OwlHub.Unloaded or not OwlHub.Flags.HitAssist then break end
											if not launchRemote or not launchRemote.Parent or not lTarget or not lTarget.Parent then break end
											local c = LocalPlayer and LocalPlayer.Character
											local h = c and c:FindFirstChildOfClass("Humanoid")
											if not c or not c.Parent or not h or h.Health <= 0 then break end
											local rLimb, lftLimb = getStrikeLimbs(c)
											local useLimb = ((stepIdx % 2 == 1) and rLimb or lftLimb) or lLimb
											if lLimbIdx and useLimb then
												launchArgs[lLimbIdx] = useLimb
											end
											HP.BypassHook = true
											pcall(launchRemote.FireServer, launchRemote, table.unpack(launchArgs, 1, launchN))
											HP.BypassHook = false
										end
									end)
								end
							end
						end

						if modified then
							return oldNamecall(self, table.unpack(args, 1, n))
						end
					elseif swapped then
						return oldNamecall(self, table.unpack(args, 1, n))
					end
				end
			end
			return oldNamecall(self, ...)
		end))
		HP.OrigNamecall = oldNamecall
		HP.NamecallHooked = true
	end)
	if not ok then
		HP.NamecallHooked = false
	end

	if not HP.ArmHooked then
		local okArm = pcall(function()
			local oldNewindex
			oldNewindex = hookmetamethod(game, "__newindex", wrap(function(self, prop, val)
				local reachHand = HP.ReachParts[self]
				if not OwlHub.Unloaded and not isCaller() and reachHand and type(val) == "number" then
					if prop == "MaxVelocity" or prop == "MaxForce" then
						local sideName = (reachHand == "LeftHand" and "Left") or (reachHand == "RightHand" and "Right") or nil
						local armMult = getArmSpeedMult(sideName)
						if armMult > 1.01 then
							local scaled = (prop == "MaxForce") and math.min(math.sqrt(armMult), 1.5) or armMult
							return oldNewindex(self, prop, val * scaled)
						end
					end
				end
				return oldNewindex(self, prop, val)
			end))
			HP.OrigNewindex = oldNewindex
			HP.ArmHooked = true
		end)
		if not okArm then
			HP.ArmHooked = false
		end
	end
end
installNamecallHook()

-- ============================================================================
-- 2. Native Fighter Controller Hook (Aim/Thrust, No Knockback, Never Go Limp, Anti Ragdoll)
-- ============================================================================
local function restoreControllerHooks()
	for ctrl, orig in pairs(HP.PatchedControllers) do
		pcall(function()
			rawset(ctrl, "step", orig.hadStep and orig.step or nil)
			rawset(ctrl, "receiveHit", orig.hadReceive and orig.receiveHit or nil)
			rawset(ctrl, "_detectBodyHits", orig.hadDetect and orig.detect or nil)
			rawset(ctrl, "OwlPatched", nil)
			if type(ctrl.input) == "table" then
				ctrl.input.aimTarget = nil
			end
			if type(ctrl.opts) == "table" and HP.AimSped then
				ctrl.opts.aimSpeedMult = nil
			end
		end)
	end
	HP.AimSped = false
	HP.AuraAimPos = nil
	table.clear(HP.PatchedControllers)
	HP.Controller = nil
	HP.ControllerChar = nil
end
registerCleanup(restoreControllerHooks)

local function applyControllerAim(ctrl, aimPos)
	if not ctrl or type(ctrl.input) ~= "table" or type(ctrl.parts) ~= "table" then return end
	local upperTorso = ctrl.parts.UpperTorso or (ctrl.char and ctrl.char:FindFirstChild("UpperTorso"))
	if not upperTorso then return end
	local rel = (CFrame.new(upperTorso.Position) * CFrame.Angles(0, ctrl.yaw or 0, 0)):VectorToObjectSpace(aimPos - upperTorso.Position)
	if rel.Magnitude < 0.01 then return end
	local aimRadius = (HP.Config and HP.Config.AimRadius) or 90
	local yawScale = (HP.Config and HP.Config.ArmYawScale) or 1.25
	local yawDeg = math.deg(math.atan2(rel.X, -rel.Z)) / yawScale
	local pitchDeg = math.deg(math.asin(math.clamp(rel.Unit.Y, -1, 1)))
	ctrl.input.aimTarget = Vector2.new(math.clamp(yawDeg, -aimRadius, aimRadius), math.clamp(pitchDeg, -aimRadius, aimRadius))
end

local function findAndPatchController(char)
	if not char or type(getgc) ~= "function" then return nil end
	if HP.Controller and HP.ControllerChar == char and not rawget(HP.Controller, "destroyed") then
		return HP.Controller
	end

	local found = nil
	local ok, gcList = pcall(getgc, true)
	if not ok or type(gcList) ~= "table" then return nil end

	for _, obj in ipairs(gcList) do
		if type(obj) == "table"
			and (rawget(obj, "char") == char or rawget(obj, "Character") == char)
			and not rawget(obj, "destroyed")
			and type(obj.receiveHit) == "function" then
			found = obj
			break
		end
	end

	if not found then return nil end
	HP.Controller = found
	HP.ControllerChar = char

	if not HP.PatchedControllers[found] and not rawget(found, "OwlPatched") then
		local hadStep = rawget(found, "step") ~= nil
		local hadReceive = rawget(found, "receiveHit") ~= nil
		local hadDetect = rawget(found, "_detectBodyHits") ~= nil
		local origStep = found.step
		local origReceiveHit = found.receiveHit
		local origDetectBodyHits = found._detectBodyHits

		local okPatch = pcall(function()
			rawset(found, "OwlPatched", true)

			if type(origStep) == "function" then
				rawset(found, "step", function(self, ...)
					if not OwlHub.Unloaded and self == found then
						local auraActive = HP.AuraAimPos and (OwlHub.Flags.KillAura or killOnceRunning)
						local aimPos = auraActive and HP.AuraAimPos or nil
						if aimPos and not self.driving and self.state ~= "dead" then
							if auraActive then
								local armMult = getArmSpeedMult()
								if type(self.opts) == "table" and armMult > 1.01 then
									self.opts.aimSpeedMult = armMult
									HP.AimSped = true
								end
							end
							HP.AimApplied = true
							applyControllerAim(self, aimPos)
						elseif HP.AimSped or HP.AimApplied then
							if type(self.opts) == "table" then self.opts.aimSpeedMult = nil end
							if type(self.input) == "table" then self.input.aimTarget = nil end
							HP.AimSped = false
							HP.AimApplied = false
						end
					end
					local res = origStep(self, ...)
					if not OwlHub.Unloaded and self == found and (OwlHub.Flags.NeverGoLimp or OwlHub.Flags.AntiRagdoll) then
						if self.state ~= "dead" and char:GetAttribute("Unconscious") ~= true and char:GetAttribute("HP_Respawning") ~= true then
							pcall(function()
								self.balanceLoss = 0
								self.getUpRate = 1
								self.koBlend = 0
								self.fallen = false
								self.fallenRate = 0
							end)
						end
					end
					return res
				end)
			end

			rawset(found, "receiveHit", function(self, ...)
				if not OwlHub.Unloaded and self == found and (OwlHub.Flags.NoKnockback or OwlHub.Flags.NeverGoLimp or OwlHub.Flags.AntiRagdoll) then
					local n = select("#", ...)
					local args = { ... }
					if OwlHub.Flags.NoKnockback then
						if typeof(args[2]) == "Vector3" then args[2] = Vector3.zero end
						if typeof(args[5]) == "Vector3" then args[5] = Vector3.zero end
					end
					if OwlHub.Flags.NeverGoLimp or OwlHub.Flags.AntiRagdoll then
						if n >= 3 then args[3] = 0 end
						if n >= 4 then args[4] = 0 end
					end
					return origReceiveHit(self, table.unpack(args, 1, n))
				end
				return origReceiveHit(self, ...)
			end)

			if type(origDetectBodyHits) == "function" then
				rawset(found, "_detectBodyHits", function(self, ...)
					if not OwlHub.Unloaded and self == found and (OwlHub.Flags.AntiRagdoll or OwlHub.Flags.NeverGoLimp) then
						return
					end
					return origDetectBodyHits(self, ...)
				end)
			end
		end)

		if okPatch then
			HP.PatchedControllers[found] = {
				hadStep = hadStep,
				step = origStep,
				hadReceive = hadReceive,
				receiveHit = origReceiveHit,
				hadDetect = hadDetect,
				detect = origDetectBodyHits,
			}
		end
	end

	return found
end

-- ============================================================================
-- 3. Native HP_* Character Attributes (Infinite Stamina, Speed, Jump, Fly)
-- ============================================================================
local MANAGED_ATTRS = {
	"HP_InfiniteStamina",
	"HP_SpeedMult",
	"HP_JumpMult",
	"HP_Fly",
}

local function setOwnedAttr(char, attrName, value)
	if not char then return end
	if value ~= nil then
		HP.OwnedAttrs[attrName] = true
		if char:GetAttribute(attrName) ~= value then
			char:SetAttribute(attrName, value)
		end
	elseif HP.OwnedAttrs[attrName] then
		HP.OwnedAttrs[attrName] = nil
		if char:GetAttribute(attrName) ~= nil then
			char:SetAttribute(attrName, nil)
		end
	end
end

local function restoreHalfPunchAttributes()
	local char = LocalPlayer and LocalPlayer.Character
	if char then
		for _, attrName in ipairs(MANAGED_ATTRS) do
			if HP.OwnedAttrs[attrName] then
				pcall(function() char:SetAttribute(attrName, nil) end)
			end
		end
	end
	table.clear(HP.OwnedAttrs)
	if HP.Config and HP.OrigThrustSpeed ~= nil then
		safeWriteTable(HP.Config, "ThrustSpeed", HP.OrigThrustSpeed)
	end
end
registerCleanup(restoreHalfPunchAttributes)

-- ============================================================================
-- 4. Target Scanner (Players + CollectionService HP_Fighter + HalfPunchNPCs)
-- ============================================================================
local cachedNPCs = {}
local lastNPCScan = 0

local function refreshNPCCache(now)
	if now - lastNPCScan < 0.2 then return end
	lastNPCScan = now
	table.clear(cachedNPCs)

	local seen = {}
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr.Character then
			seen[plr.Character] = true
		end
	end

	local function addCandidate(model)
		if not model or not model:IsA("Model") or seen[model] then return end
		local hum = model:FindFirstChildOfClass("Humanoid")
		if not hum or hum.Health <= 0 then return end
		local root = model:FindFirstChild("HumanoidRootPart")
			or model:FindFirstChild("UpperTorso")
			or model:FindFirstChild("Torso")
			or model.PrimaryPart
		if root and root:IsA("BasePart") then
			seen[model] = true
			cachedNPCs[#cachedNPCs + 1] = {
				Model = model,
				Humanoid = hum,
				Root = root,
			}
		end
	end

	pcall(function()
		for _, tagged in ipairs(CollectionService:GetTagged("HP_Fighter")) do
			addCandidate(tagged)
		end
	end)

	for _, folderName in ipairs({ "HalfPunchNPCs", "Dummies", "NPCs", "Bots" }) do
		local npcFolder = workspace:FindFirstChild(folderName)
		if npcFolder then
			for _, child in ipairs(npcFolder:GetChildren()) do
				addCandidate(child)
			end
		end
	end
end

local koImmuneUntil = setmetatable({}, { __mode = "k" })
local koHealthWatch = setmetatable({}, { __mode = "k" })

local function buildTargetEntry(model, hum, root, displayName, isNPC, dist)
	local headPart = model:FindFirstChild("Head")
	local torsoPart = model:FindFirstChild("UpperTorso") or model:FindFirstChild("Torso") or root
	local aimPart = (headPart and headPart:IsA("BasePart") and headPart)
		or (torsoPart and torsoPart:IsA("BasePart") and torsoPart)
		or root
	return {
		Model = model,
		Humanoid = hum,
		Root = root,
		HeadPart = (headPart and headPart:IsA("BasePart")) and headPart or aimPart,
		TorsoPart = (torsoPart and torsoPart:IsA("BasePart")) and torsoPart or aimPart,
		AimPart = aimPart,
		Distance = dist or 0,
		Name = displayName,
		IsNPC = isNPC,
		KO = model:GetAttribute("Unconscious") == true,
	}
end

local function getValidTargets(originPos, maxRange, includeNPCs, skipKO)
	local results = {}
	local seenModels = {}
	local myChar = LocalPlayer and LocalPlayer.Character
	local now = os.clock()
	if myChar then
		seenModels[myChar] = true
	end

	local function pushTarget(model, hum, root, displayName, isNPC)
		if not model or not model.Parent or seenModels[model] then return end
		if not hum or not hum.Parent or hum.Health <= 0 then return end
		if not root or not root.Parent then return end
		if model:FindFirstChildOfClass("ForceField") then return end

		local isKO = model:GetAttribute("Unconscious") == true
		if skipKO and isKO then return end
		if isKO and (koImmuneUntil[model] or 0) > now then return end

		seenModels[model] = true
		HP.ValidEnemyModels[model] = true
		local dist = (root.Position - originPos).Magnitude
		if dist <= maxRange then
			results[#results + 1] = buildTargetEntry(model, hum, root, displayName, isNPC, dist)
		end
	end

	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LocalPlayer and plr.Character then
			local model = plr.Character
			local hum = model:FindFirstChildOfClass("Humanoid")
			local root = model:FindFirstChild("HumanoidRootPart")
				or model:FindFirstChild("UpperTorso")
				or model:FindFirstChild("Torso")
			pushTarget(model, hum, root, plr.DisplayName or plr.Name, false)
		end
	end

	if includeNPCs then
		refreshNPCCache(now)
		for _, entry in ipairs(cachedNPCs) do
			pushTarget(entry.Model, entry.Humanoid, entry.Root, entry.Model.Name, true)
		end
	end

	return results
end

local lastRandomModel = nil
local lastRandomPickTime = 0

local function selectTarget(targets, mode)
	if #targets == 0 then return nil end
	if mode == "Random" then
		local now = os.clock()
		if lastRandomModel and (now - lastRandomPickTime < 0.5) then
			for _, t in ipairs(targets) do
				if t.Model == lastRandomModel then
					return t
				end
			end
		end
		local chosen = targets[math.random(1, #targets)]
		lastRandomModel = chosen.Model
		lastRandomPickTime = now
		return chosen
	end

	table.sort(targets, function(a, b)
		if a.KO ~= b.KO then
			return not a.KO
		end
		if mode == "Lowest HP" then
			if a.Humanoid.Health ~= b.Humanoid.Health then
				return a.Humanoid.Health < b.Humanoid.Health
			end
			return a.Distance < b.Distance
		elseif mode == "Highest HP" then
			if a.Humanoid.Health ~= b.Humanoid.Health then
				return a.Humanoid.Health > b.Humanoid.Health
			end
			return a.Distance < b.Distance
		else
			return a.Distance < b.Distance
		end
	end)
	return targets[1]
end

-- ============================================================================
-- 5. Native Half Punch Strike Execution (ReplicatedStorage.HalfPunch.Remotes.Hit)
-- ============================================================================
local function computeApproachCFrame(hrp, target, behindBlind)
	local targetRoot = target.Root
	local aimPart = (target.AimPart and target.AimPart.Parent) and target.AimPart or targetRoot
	local aimPos = aimPart.Position
	local rootPos = targetRoot.Position
	local flatLook = Vector3.new(targetRoot.CFrame.LookVector.X, 0, targetRoot.CFrame.LookVector.Z)
	local standDir
	local keepDist = 2.0
	if behindBlind and flatLook.Magnitude > 0.1 then
		standDir = -flatLook.Unit
		keepDist = 1.7
	else
		local toMe = Vector3.new(hrp.Position.X - rootPos.X, 0, hrp.Position.Z - rootPos.Z)
		local distXZ = toMe.Magnitude
		if distXZ > 0.15 then
			standDir = toMe.Unit
		else
			standDir = (flatLook.Magnitude > 0.1) and (-flatLook.Unit) or Vector3.new(0, 0, 1)
		end
		keepDist = (distXZ >= 1.4 and distXZ <= 2.9) and distXZ or 2.0
	end
	local standPos = Vector3.new(rootPos.X, math.max(rootPos.Y, aimPos.Y - 0.8), rootPos.Z) + standDir * keepDist
	return CFrame.lookAt(standPos, Vector3.new(aimPos.X, standPos.Y, aimPos.Z))
end

local LIMB_VEL_PARTS = {
	LeftHand = true,
	LeftLowerArm = true,
	LeftUpperArm = true,
	RightHand = true,
	RightLowerArm = true,
	RightUpperArm = true,
	["Left Arm"] = true,
	["Right Arm"] = true,
}

local function pivotCharacterTo(char, hrp, cf, keepLimbVel)
	if not char or not char.Parent or not hrp or not hrp.Parent then return false end
	pcall(char.PivotTo, char, cf)
	for _, part in ipairs(char:GetDescendants()) do
		if part:IsA("BasePart") then
			if not (keepLimbVel and LIMB_VEL_PARTS[part.Name]) then
				part.AssemblyLinearVelocity = Vector3.zero
			end
			part.AssemblyAngularVelocity = Vector3.zero
		end
	end
	return true
end

local function teleportNearTarget(char, hrp, target, keepLimbVel, behindBlind)
	if not hrp or not hrp.Parent or not target or not target.Root or not target.Root.Parent then return false end
	local approachCF = computeApproachCFrame(hrp, target, behindBlind)
	return pivotCharacterTo(char, hrp, approachCF, keepLimbVel)
end

local function updateKOHealthWatch(target)
	if not target or not target.Model or not target.Humanoid then return end
	if not target.KO then
		koHealthWatch[target.Model] = nil
		return
	end
	local now = os.clock()
	local hp = target.Humanoid.Health
	local rec = koHealthWatch[target.Model]
	if not rec then
		koHealthWatch[target.Model] = { hp = hp, t = now }
	elseif hp < rec.hp - 0.5 then
		rec.hp = hp
		rec.t = now
	elseif now - rec.t >= 0.25 then
		koImmuneUntil[target.Model] = now + 3.0
		koHealthWatch[target.Model] = nil
	end
end

local lastAutoMouseSwing = 0

local function triggerControllerSwing(char, target)
	local ctrl = HP.Controller
	if ctrl and HP.ControllerChar == char and type(ctrl.input) == "table" then
		if target and target.AimPart and target.AimPart.Parent then
			HP.AuraAimPos = target.AimPart.Position
			applyControllerAim(ctrl, target.AimPart.Position)
		end
		HP.HandToggle = not HP.HandToggle
		local grab = type(ctrl.grab) == "table" and ctrl.grab or {}
		local side = HP.HandToggle and "Right" or "Left"
		if grab[side] then
			side = (side == "Left") and "Right" or "Left"
		end
		if not grab[side] then
			ctrl.input["thrust" .. side] = true
		end
		return
	end

	-- Fallback physical click swing when Half Punch controller table is unavailable and UI is not hovered
	local now = os.clock()
	if now - lastAutoMouseSwing < 0.18 then return end
	if Window.Visible and Window.Main then
		local m = UserInputService:GetMouseLocation()
		local p = Window.Main.AbsolutePosition
		local s = Window.Main.AbsoluteSize
		if m.X >= p.X and m.X <= p.X + s.X and m.Y >= p.Y and m.Y <= p.Y + s.Y then
			return
		end
	end
	lastAutoMouseSwing = now
	if type(mouse1click) == "function" then
		pcall(mouse1click)
	else
		pcall(function()
			local vim = game:GetService("VirtualInputManager")
			local cam = workspace.CurrentCamera
			local cx = cam and (cam.ViewportSize.X * 0.5) or 500
			local cy = cam and (cam.ViewportSize.Y * 0.5) or 300
			vim:SendMouseButtonEvent(cx, cy, 0, true, game, 1)
			task.delay(0.04, function()
				vim:SendMouseButtonEvent(cx, cy, 0, false, game, 1)
			end)
		end)
	end
end

local auraBlinking = false
local auraStrikeBusy = false
local auraSwingIndex = 0

local function fireHalfPunchSynced(char, hrp, target, options)
	options = options or {}
	if not char or not char.Parent or not hrp or not hrp.Parent then return false end
	if not target or not target.AimPart or not target.AimPart.Parent then return false end
	refreshHalfPunchRefs()

	local hitRemote = HP.HitRemote
	local rightLimb, leftLimb = getStrikeLimbs(char)
	if not hitRemote or not rightLimb then return false end

	local origCF = options.OrigCF or hrp.CFrame
	local doTeleport = options.Teleport == true
	local returnToSpot = options.ReturnToSpot == true
	local isLaunch = options.Launch == true
	local isInstantKill = options.InstantKill == true
	local noSwing = options.NoSwing == true
	local noLimbVel = options.NoLimbVel == true
	local liftY = isLaunch and 0.52 or 0.2

	if target.Humanoid and target.Humanoid.Health <= 0 then
		auraBlinking = false
		return false
	end

	local aimPos = target.AimPart.Position
	local toTarget = aimPos - hrp.Position
	local flat = Vector3.new(toTarget.X, 0, toTarget.Z)
	local dir = (flat.Magnitude > 0.05) and (flat.Unit + Vector3.new(0, liftY, 0)).Unit or (hrp.CFrame.LookVector + Vector3.new(0, liftY, 0)).Unit

	local reqSpeed = options.Speed or (isInstantKill and 205 or 180)
	local hitSpeed = computeBoostedHitSpeed(reqSpeed, true)
	if isLaunch or isInstantKill then
		hitSpeed = math.max(hitSpeed, 205)
	end
	local vec = dir * hitSpeed

	auraSwingIndex += 1
	local grabState = (HP.Controller and type(HP.Controller.grab) == "table") and HP.Controller.grab or {}
	local useRight = (auraSwingIndex % 2 == 1)
	if useRight and grabState.Right and not grabState.Left then
		useRight = false
	elseif (not useRight) and grabState.Left and not grabState.Right then
		useRight = true
	end
	local limb = useRight and rightLimb or leftLimb
	local altLimb = useRight and leftLimb or rightLimb
	local headPart = (target.HeadPart and target.HeadPart.Parent) and target.HeadPart or target.AimPart
	local torsoPart = (target.TorsoPart and target.TorsoPart.Parent) and target.TorsoPart or target.AimPart
	local customPart = (typeof(options.EnemyPart) == "Instance" and options.EnemyPart.Parent and options.EnemyPart:IsA("BasePart")) and options.EnemyPart or nil
	local targetPart = customPart or (useRight and headPart or torsoPart)

	local sideKey = useRight and "Right" or "Left"
	if grabState[sideKey] then
		auraBlinking = false
		return false
	end

	if doTeleport then
		if returnToSpot then
			auraBlinking = true
		end
		teleportNearTarget(char, hrp, target, not noLimbVel, returnToSpot)
	end

	if OwlHub.Unloaded or not char.Parent or not hrp.Parent or not target.AimPart.Parent then
		if doTeleport and returnToSpot and char.Parent and hrp.Parent then
			pivotCharacterTo(char, hrp, spotCFrame or origCF, false)
		end
		auraBlinking = false
		return false
	end

	if not noSwing and not (doTeleport and returnToSpot) then
		triggerControllerSwing(char, target)
	end

	-- Recompute direction from blinked position and sync limb velocity in the same single physics tick
	local nowDelta = targetPart.Position - hrp.Position
	local nowFlat = Vector3.new(nowDelta.X, 0, nowDelta.Z)
	if nowFlat.Magnitude > 0.05 then
		vec = (nowFlat.Unit + Vector3.new(0, liftY, 0)).Unit * hitSpeed
	end
	local pwr = OwlHub.Flags.DamageBoost and math.clamp(OwlHub.Flags.PunchPower or 2.0, 1.0, 10.0) or 1.0
	local canOffhand = (isLaunch or isInstantKill or pwr >= 2.0) and altLimb and not grabState[useRight and "Left" or "Right"]
	local altPart = useRight and torsoPart or headPart
	if not noLimbVel then
		syncLimbVelocityForHit(limb, targetPart, vec)
		if canOffhand then
			syncLimbVelocityForHit(altLimb, altPart, vec)
		end
	end
	local preOk = false
	if (isLaunch or noLimbVel) and not OwlHub.Unloaded and hitRemote and hitRemote.Parent and targetPart and targetPart.Parent then
		preOk = fireTemplateHit(hitRemote, limb, targetPart, vec)
		if preOk and canOffhand then
			fireTemplateHit(hitRemote, altLimb, torsoPart, vec)
		end
	end
	local didWait = false
	if doTeleport or not noLimbVel then
		didWait = true
		RunService.Heartbeat:Wait()
	end

	local ok = preOk
	if not OwlHub.Unloaded and hitRemote and hitRemote.Parent and targetPart and targetPart.Parent then
		if didWait then
			local postOk = fireTemplateHit(hitRemote, limb, targetPart, vec)
			ok = ok or postOk
			if postOk then
				if isInstantKill then
					if canOffhand then
						fireTemplateHit(hitRemote, altLimb, altPart, vec)
					end
					fireTemplateHit(hitRemote, limb, headPart, vec)
					if canOffhand then
						fireTemplateHit(hitRemote, altLimb, torsoPart, vec)
					end
					if pwr >= 4.0 then
						fireTemplateHit(hitRemote, limb, torsoPart, vec)
						if canOffhand then
							fireTemplateHit(hitRemote, altLimb, headPart, vec)
						end
					end
				elseif canOffhand then
					fireTemplateHit(hitRemote, altLimb, altPart, vec)
					if isLaunch or pwr >= 5.0 then
						fireTemplateHit(hitRemote, limb, torsoPart, vec)
					end
				end
			end
		elseif preOk and canOffhand then
			fireTemplateHit(hitRemote, altLimb, altPart, vec)
			if isLaunch or pwr >= 5.0 then
				fireTemplateHit(hitRemote, limb, torsoPart, vec)
			end
		end
	end

	-- Clear residual impulse immediately so arm flailing & torso spinning stop right after impact
	if not noLimbVel then
		pcall(function()
			local baseVel = hrp.Parent and hrp.AssemblyLinearVelocity or Vector3.zero
			if hrp and hrp.Parent then
				hrp.AssemblyAngularVelocity = Vector3.zero
			end
			for _, usedLimb in ipairs({ limb, altLimb }) do
				if usedLimb and usedLimb.Parent then
					usedLimb.AssemblyLinearVelocity = baseVel
					usedLimb.AssemblyAngularVelocity = Vector3.zero
				end
			end
			for _, part in ipairs(char:GetDescendants()) do
				if part:IsA("BasePart") and LIMB_VEL_PARTS[part.Name] then
					part.AssemblyAngularVelocity = Vector3.zero
				end
			end
		end)
	end

	updateKOHealthWatch(target)

	if doTeleport and returnToSpot and char.Parent and hrp.Parent then
		pivotCharacterTo(char, hrp, spotCFrame or origCF, false)
	end
	auraBlinking = false

	return ok
end

local NPC_CONTAINER_NAMES = {
	HalfPunchNPCs = true,
	Dummies = true,
	NPCs = true,
	Bots = true,
}

local function resolveTouchedTarget(char, hrp, hitPart, includeNPCs)
	if not hitPart or not hitPart.Parent or hitPart:IsDescendantOf(char) then return nil end
	local model = hitPart:FindFirstAncestorOfClass("Model")
	while model and model ~= char and not model:FindFirstChildOfClass("Humanoid") do
		model = model.Parent and model.Parent:FindFirstAncestorOfClass("Model") or nil
	end
	if not model or model == char or not model.Parent then return nil end

	local hum = model:FindFirstChildOfClass("Humanoid")
	if not hum or hum.Health <= 0 then return nil end
	if model:FindFirstChildOfClass("ForceField") then return nil end

	local plr = Players:GetPlayerFromCharacter(model)
	local isNPC = (plr == nil)
	if isNPC then
		if not includeNPCs then return nil end
		local parentName = model.Parent and model.Parent.Name or ""
		local validNPC = HP.ValidEnemyModels[model] == true
			or NPC_CONTAINER_NAMES[parentName] == true
			or CollectionService:HasTag(model, "HP_Fighter")
		if not validNPC then return nil end
	end

	local now = os.clock()
	local isKO = model:GetAttribute("Unconscious") == true
	if isKO and (koImmuneUntil[model] or 0) > now then return nil end

	local root = model:FindFirstChild("HumanoidRootPart")
		or model:FindFirstChild("UpperTorso")
		or model:FindFirstChild("Torso")
		or model.PrimaryPart
	if not root or not root:IsA("BasePart") then return nil end

	HP.ValidEnemyModels[model] = true
	local dist = (root.Position - hrp.Position).Magnitude
	return buildTargetEntry(model, hum, root, plr and (plr.DisplayName or plr.Name) or model.Name, isNPC, dist)
end

local function triggerAssistContactLaunch(char, hrp, target, enemyPart)
	if not target or not target.Model or not target.Root or not target.Root.Parent then return end
	local model = target.Model
	local now = os.clock()
	HP.AssistTouchCooldowns = HP.AssistTouchCooldowns or setmetatable({}, { __mode = "k" })
	HP.AssistTouchBusy = HP.AssistTouchBusy or setmetatable({}, { __mode = "k" })
	if HP.AssistTouchBusy[model] or now < (HP.AssistTouchCooldowns[model] or 0) then return end

	HP.AssistTouchBusy[model] = true
	HP.AssistTouchCooldowns[model] = now + 0.065
	task.spawn(function()
		fireHalfPunchSynced(char, hrp, target, {
			Teleport = false,
			ReturnToSpot = false,
			Launch = true,
			NoSwing = true,
			NoLimbVel = true,
			Speed = 210,
			EnemyPart = enemyPart,
		})
		HP.AssistTouchBusy[model] = nil
		if model.Parent and target.Root and target.Root.Parent then
			local speedNow = target.Root.AssemblyLinearVelocity.Magnitude
			local knocked = model:GetAttribute("Unconscious") == true
			HP.AssistTouchCooldowns[model] = os.clock() + ((speedNow >= 22 or knocked) and 0.24 or 0.065)
		end
	end)
end

HP.TriggerBlinkTarget = function(targetModel)
	if OwlHub.Unloaded or not OwlHub.Flags.HitboxExpander then return end
	if not targetModel or not targetModel.Parent then return end
	local c, h, r = getCharacterParts()
	if not c or not h or not r or h.Health <= 0 then return end
	local tHum = targetModel:FindFirstChildOfClass("Humanoid")
	local tRoot = targetModel:FindFirstChild("HumanoidRootPart")
		or targetModel:FindFirstChild("UpperTorso")
		or targetModel:FindFirstChild("Torso")
		or targetModel.PrimaryPart
	if not tHum or tHum.Health <= 0 or not tRoot or not tRoot.Parent then return end
	if targetModel:FindFirstChildOfClass("ForceField") then return end
	local plr = Players:GetPlayerFromCharacter(targetModel)
	if not plr and OwlHub.Flags.HitNPCs ~= true then return end
	local displayName = plr and (plr.DisplayName or plr.Name) or targetModel.Name
	local entry = buildTargetEntry(targetModel, tHum, tRoot, displayName, plr == nil, (tRoot.Position - r.Position).Magnitude)
	fireHalfPunchSynced(c, r, entry, {
		Teleport = true,
		ReturnToSpot = true,
		OrigCF = r.CFrame,
		Speed = 185,
	})
end

local function rayIntersectsBox(rayOrigin, rayDir, boxCF, boxSize)
	local relOrigin = boxCF:PointToObjectSpace(rayOrigin)
	local relDir = boxCF:VectorToObjectSpace(rayDir)
	local half = boxSize * 0.5
	local tMin, tMax = -math.huge, math.huge

	for _, axis in ipairs({ "X", "Y", "Z" }) do
		local o = relOrigin[axis]
		local d = relDir[axis]
		local h = half[axis]
		if math.abs(d) < 1e-6 then
			if o < -h or o > h then
				return nil
			end
		else
			local t1 = (-h - o) / d
			local t2 = (h - o) / d
			if t1 > t2 then
				t1, t2 = t2, t1
			end
			if t1 > tMin then tMin = t1 end
			if t2 < tMax then tMax = t2 end
			if tMin > tMax then
				return nil
			end
		end
	end

	if tMax < 0 then return nil end
	return math.max(tMin, 0)
end

local function pickHitAssistTarget(hrp, reach, includeNPCs)
	local candidates = getValidTargets(hrp.Position, reach, includeNPCs, false)
	if #candidates == 0 then return nil end
	local cam = workspace.CurrentCamera
	local look = (cam and cam.CFrame.LookVector) or hrp.CFrame.LookVector
	local flatLook = Vector3.new(look.X, 0, look.Z)
	local aimDir = (flatLook.Magnitude > 0.05) and flatLook.Unit or Vector3.new(hrp.CFrame.LookVector.X, 0, hrp.CFrame.LookVector.Z).Unit

	local best, bestScore = nil, math.huge
	for _, t in ipairs(candidates) do
		local delta = t.Root.Position - hrp.Position
		local flat = Vector3.new(delta.X, 0, delta.Z)
		local dot = (flat.Magnitude > 0.1) and aimDir:Dot(flat.Unit) or 1
		if dot >= -0.15 or t.Distance <= 3.2 then
			local koPenalty = t.KO and 8.0 or 0
			local anglePenalty = (1 - dot) * 2.5
			local score = t.Distance + anglePenalty + koPenalty
			if score < bestScore then
				bestScore = score
				best = t
			end
		end
	end
	return best or candidates[1]
end

local hitboxEntries = {}

-- Hit Assist (smooth aim + clean reach completion ONLY when clicking LMB) + Hitbox Expander LMB Bridge
trackConn(UserInputService.InputBegan:Connect(function(input, gp)
	if gp or OwlHub.Unloaded then return end
	if input.UserInputType ~= Enum.UserInputType.MouseButton1 then return end

	local char, hum, hrp = getCharacterParts()
	if not char or not hum or not hrp or hum.Health <= 0 then return end
	if char:GetAttribute("Unconscious") == true then return end

	local includeNPCs = OwlHub.Flags.HitNPCs == true

	if OwlHub.Flags.HitAssist then
		local reach = math.clamp(OwlHub.Flags.AssistReach or 5.0, 1.0, 15.0)
		local target = pickHitAssistTarget(hrp, reach, includeNPCs)
		if target and target.AimPart and target.AimPart.Parent then
			local clickAt = os.clock()
			local clickCF = hrp.CFrame
			local dist = (target.Root.Position - hrp.Position).Magnitude
			if dist > 3.8 then
				task.spawn(function()
					fireHalfPunchSynced(char, hrp, target, {
						Teleport = true,
						ReturnToSpot = true,
						OrigCF = clickCF,
						Launch = true,
						NoSwing = true,
						NoLimbVel = true,
						Speed = 210,
					})
				end)
			else
				task.delay(0.038, function()
					if OwlHub.Unloaded or not OwlHub.Flags.HitAssist then return end
					if HP.LastNaturalHitTime >= clickAt then return end
					local c, h, r = getCharacterParts()
					if not c or not h or not r or h.Health <= 0 then return end
					if not target.Root or not target.Root.Parent or not target.Humanoid or target.Humanoid.Health <= 0 then return end
					local nowDist = (target.Root.Position - r.Position).Magnitude
					if nowDist > (reach + 2.0) then return end
					fireHalfPunchSynced(c, r, target, {
						Teleport = nowDist > 3.6,
						ReturnToSpot = nowDist > 3.6,
						OrigCF = r.CFrame,
						Launch = true,
						NoSwing = true,
						NoLimbVel = true,
						Speed = 210,
					})
				end)
			end
			return
		end
	end

	if OwlHub.Flags.HitboxExpander then
		local hbSize = OwlHub.Flags.HitboxSize or 8.0
		local maxCheckDist = hbSize * 1.15 + 12.0
		local candidates = getValidTargets(hrp.Position, maxCheckDist, includeNPCs, false)
		if #candidates == 0 then return end

		Camera = workspace.CurrentCamera
		local mousePos = UserInputService:GetMouseLocation()
		local ray = Camera and Camera:ViewportPointToRay(mousePos.X, mousePos.Y) or nil
		local centerRay = Camera and Camera:ViewportPointToRay(Camera.ViewportSize.X * 0.5, Camera.ViewportSize.Y * 0.5) or nil
		local camDir = Camera and Camera.CFrame.LookVector or hrp.CFrame.LookVector
		local flatCam = Vector3.new(camDir.X, 0, camDir.Z)
		local aimDir = (flatCam.Magnitude > 0.05) and flatCam.Unit or hrp.CFrame.LookVector
		local punchOrigin = hrp.Position + aimDir * 3.0

		local bestTarget = nil
		local bestScore = math.huge

		for _, t in ipairs(candidates) do
			local hbEntry = hitboxEntries and hitboxEntries[t.Model]
			local boxPart = (hbEntry and hbEntry.Fake and hbEntry.Fake.Parent) and hbEntry.Fake or t.Root
			if boxPart and boxPart.Parent then
				local boxSize = (boxPart == t.Root) and Vector3.new(hbSize, hbSize * 1.4, hbSize) or boxPart.Size
				local hitDist = nil
				if ray then
					hitDist = rayIntersectsBox(ray.Origin, ray.Direction, boxPart.CFrame, boxSize)
				end
				if not hitDist and centerRay then
					hitDist = rayIntersectsBox(centerRay.Origin, centerRay.Direction, boxPart.CFrame, boxSize)
				end
				local half = boxSize * 0.5 + Vector3.new(3.2, 3.2, 3.2)
				local offSwing = boxPart.CFrame:PointToObjectSpace(punchOrigin)
				local offBody = boxPart.CFrame:PointToObjectSpace(hrp.Position)
				local inSwingBox = (math.abs(offSwing.X) <= half.X and math.abs(offSwing.Y) <= half.Y and math.abs(offSwing.Z) <= half.Z)
					or (math.abs(offBody.X) <= half.X and math.abs(offBody.Y) <= half.Y and math.abs(offBody.Z) <= half.Z)

				if hitDist ~= nil or inSwingBox then
					local koPenalty = t.KO and 8.0 or 0
					local score = (hitDist or t.Distance) + koPenalty
					if score < bestScore then
						bestScore = score
						bestTarget = t
					end
				end
			end
		end

		if bestTarget then
			local clickTime = os.clock()
			local clickOriginCF = hrp.CFrame
			local dist = (bestTarget.Root.Position - hrp.Position).Magnitude
			if dist > 3.8 then
				if (clickTime - (HP.LastHitboxBlinkAt or 0)) >= 0.14 then
					HP.LastHitboxBlinkAt = clickTime
					task.spawn(function()
						fireHalfPunchSynced(char, hrp, bestTarget, {
							Teleport = true,
							ReturnToSpot = true,
							OrigCF = clickOriginCF,
							Speed = 185,
						})
					end)
				end
			else
				task.delay(0.038, function()
					if OwlHub.Unloaded or not OwlHub.Flags.HitboxExpander then return end
					if HP.LastNaturalHitTime < clickTime then
						local c, h, r = getCharacterParts()
						if c and h and r and h.Health > 0 and bestTarget.Root and bestTarget.Root.Parent then
							local nowDist = (bestTarget.Root.Position - r.Position).Magnitude
							local needBlink = nowDist > 3.8
							local nowOriginCF = r.CFrame
							task.spawn(function()
								fireHalfPunchSynced(c, r, bestTarget, {
									Teleport = needBlink,
									ReturnToSpot = needBlink,
									OrigCF = nowOriginCF,
									Speed = 185,
								})
							end)
						end
					end
				end)
			end
		end
	end
end))

-- ============================================================================
-- 6. Hitbox Expander (Fake Part + FakeHitboxMap Bridge, Cleanly Restored on Off)
-- ============================================================================
local hitboxVisualFolder = nil

local function ensureHitboxVisualFolder()
	if hitboxVisualFolder and hitboxVisualFolder.Parent then return hitboxVisualFolder end
	hitboxVisualFolder = Instance.new("Folder")
	hitboxVisualFolder.Name = "OwlHub_HitboxVisuals"
	hitboxVisualFolder.Parent = workspace
	return hitboxVisualFolder
end

local function removeHitboxEntry(model)
	local entry = hitboxEntries[model]
	if not entry then return end
	if entry.Fake then
		HP.FakeHitboxMap[entry.Fake] = nil
		pcall(function() entry.Fake:Destroy() end)
	end
	if entry.Box then
		pcall(function() entry.Box:Destroy() end)
	end
	hitboxEntries[model] = nil
end

local function restoreAllHitboxes()
	for model in pairs(hitboxEntries) do
		removeHitboxEntry(model)
	end
	table.clear(hitboxEntries)
	table.clear(HP.FakeHitboxMap)
	if hitboxVisualFolder then
		pcall(function() hitboxVisualFolder:Destroy() end)
		hitboxVisualFolder = nil
	end
end
registerCleanup(restoreAllHitboxes)

local flyVelocity = nil
local flyGyro = nil
local currentFlyVel = Vector3.zero

local function stopFallbackFlight()
	currentFlyVel = Vector3.zero
	if flyVelocity then
		pcall(function() flyVelocity:Destroy() end)
		flyVelocity = nil
	end
	if flyGyro then
		pcall(function() flyGyro:Destroy() end)
		flyGyro = nil
	end
end
registerCleanup(stopFallbackFlight)

local lastDeathCFrame = nil
local touchAssistConns = {}

local function clearTouchAssistConns()
	for _, conn in ipairs(touchAssistConns) do
		pcall(function() conn:Disconnect() end)
	end
	table.clear(touchAssistConns)
end
registerCleanup(clearTouchAssistConns)

local function bindTouchAssistPart(part, char, hum, hrp)
	if not part or not part:IsA("BasePart") then return end
	local conn = part.Touched:Connect(function(hitPart)
		if OwlHub.Unloaded or not OwlHub.Flags.HitAssist then return end
		if OwlHub.Flags.KillAura or killOnceRunning then return end
		if not char.Parent or not hrp.Parent or hum.Health <= 0 then return end
		if char:GetAttribute("Unconscious") == true or isSideGrabbing(nil, false) then return end
		local ct = resolveTouchedTarget(char, hrp, hitPart, OwlHub.Flags.HitNPCs == true)
		if ct then
			triggerAssistContactLaunch(char, hrp, ct, hitPart)
		end
	end)
	touchAssistConns[#touchAssistConns + 1] = conn
end

local function bindCharacterLifecycle(char)
	if OwlHub.Unloaded or not char then return end
	clearTouchAssistConns()
	local hum = char:WaitForChild("Humanoid", 5)
	local hrp = char:WaitForChild("HumanoidRootPart", 5)
	if OwlHub.Unloaded or not hum or not hrp then return end

	for _, desc in ipairs(char:GetDescendants()) do
		if desc:IsA("BasePart") then
			bindTouchAssistPart(desc, char, hum, hrp)
		end
	end
	touchAssistConns[#touchAssistConns + 1] = char.DescendantAdded:Connect(function(desc)
		if not OwlHub.Unloaded and desc:IsA("BasePart") then
			bindTouchAssistPart(desc, char, hum, hrp)
		end
	end)

	HP.Controller = nil
	HP.ControllerChar = nil
	HP.ReachParts = {}
	HP.ReachChar = nil
	HP.AuraAimPos = nil
	auraBlinking = false
	auraStrikeBusy = false
	killOnceRunning = false
	if OwlHub.Flags.NeverLeaveSpot and not spotCFrame then
		spotCFrame = hrp.CFrame
	end
	task.delay(0.35, function()
		if not OwlHub.Unloaded and char.Parent then
			local f = OwlHub.Flags
			if f.NoKnockback or f.NeverGoLimp or f.AntiRagdoll or f.KillAura or killOnceRunning or f.DamageBoost then
				findAndPatchController(char)
			end
		end
	end)

	trackConn(hum.Died:Connect(function()
		if OwlHub.Unloaded then return end
		if hrp and hrp.Parent then
			lastDeathCFrame = hrp.CFrame
		end
	end))
end

if LocalPlayer then
	if LocalPlayer.Character then
		task.spawn(bindCharacterLifecycle, LocalPlayer.Character)
	end
	trackConn(LocalPlayer.CharacterAdded:Connect(bindCharacterLifecycle))
end

-- ============================================================================
-- 7. Visuals (Highlight Targets, Show Distance & Range Ring)
-- ============================================================================
local espHighlights = setmetatable({}, { __mode = "k" })
local espBillboards = setmetatable({}, { __mode = "k" })

local function clearVisualESP()
	for _, hl in pairs(espHighlights) do
		if hl and hl.Parent then hl:Destroy() end
	end
	table.clear(espHighlights)
	for _, bb in pairs(espBillboards) do
		if bb and bb.Parent then bb:Destroy() end
	end
	table.clear(espBillboards)
end
registerCleanup(clearVisualESP)

local updateRangeRing, destroyAuraRing

do
	local DEFAULT_RING_SEGMENTS = 48
local MAX_RING_ARROWS = 20
local ringFolder = nil
local ringParts = {}
local ringAdorns = {}
local ringArrows = {}
local ringBuiltCount = 0
local ringRayParams = RaycastParams.new()
ringRayParams.FilterType = Enum.RaycastFilterType.Exclude

local RING_COLOR_PRESETS = {
	White = Color3.fromRGB(255, 255, 255),
	Red = Color3.fromRGB(255, 72, 88),
	Orange = Color3.fromRGB(255, 148, 56),
	Yellow = Color3.fromRGB(255, 224, 72),
	Green = Color3.fromRGB(74, 226, 134),
	Cyan = Color3.fromRGB(64, 218, 255),
	Blue = Color3.fromRGB(82, 146, 255),
	Pink = Color3.fromRGB(255, 108, 178),
	Purple = Color3.fromRGB(168, 118, 255),
}

local function resolveRangeRingColor()
	local choice = OwlHub.Flags.RangeRingColor or "Theme Accent"
	if choice == "Rainbow" then
		return Color3.fromHSV((os.clock() * 0.25) % 1, 0.85, 1)
	end
	return RING_COLOR_PRESETS[choice] or Theme.Accent
end

local function createRingPiece(boxName, ringColor, onTop)
	local part = Instance.new("Part")
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.Material = Enum.Material.SmoothPlastic
	part.Color = ringColor
	part.Transparency = 0.4
	part.Size = Vector3.new(0.16, 0.08, 1)
	part.Parent = ringFolder

	local box = Instance.new("BoxHandleAdornment")
	box.Name = boxName
	box.Adornee = part
	box.AlwaysOnTop = onTop
	box.ZIndex = 2
	box.Visible = true
	box.Color3 = ringColor
	box.Transparency = 0.15
	box.Size = part.Size
	box.Parent = ringFolder

	return part, box
end

local function applyRangeRingTheme()
	local ringColor = resolveRangeRingColor()
	for i = 1, #ringParts do
		local seg = ringParts[i]
		if seg and seg.Parent then
			seg.Color = ringColor
		end
		local adorn = ringAdorns[i]
		if adorn and adorn.Parent then
			adorn.Color3 = ringColor
		end
	end
	for i = 1, #ringArrows do
		local arrow = ringArrows[i]
		if arrow then
			for _, piece in ipairs(arrow) do
				if piece.Part and piece.Part.Parent then
					piece.Part.Color = ringColor
				end
				if piece.Box and piece.Box.Parent then
					piece.Box.Color3 = ringColor
				end
			end
		end
	end
end
registerTheme(applyRangeRingTheme)

local function ensureAuraRing(segCount)
	segCount = segCount or DEFAULT_RING_SEGMENTS
	if ringFolder and ringFolder.Parent and ringBuiltCount == segCount and #ringParts == segCount and #ringAdorns == segCount then
		return
	end
	if ringFolder then
		pcall(function() ringFolder:Destroy() end)
		ringFolder = nil
	end
	ringFolder = Instance.new("Folder")
	ringFolder.Name = "OwlHub_RangeRing"
	ringFolder.Parent = workspace
	table.clear(ringParts)
	table.clear(ringAdorns)
	table.clear(ringArrows)
	ringBuiltCount = segCount
	local ringColor = resolveRangeRingColor()
	local onTop = OwlHub.Flags.RangeRingOnTop ~= false
	for i = 1, segCount do
		local seg, box = createRingPiece("OwlHub_RangeSegVis", ringColor, onTop)
		ringParts[i] = seg
		ringAdorns[i] = box
	end
end

local function setArrowPieceTransform(piece, cf, size, ringColor, partTrans, adornTrans, onTop)
	if not piece or not piece.Part or not piece.Box then return end
	piece.Part.Color = ringColor
	piece.Part.Transparency = partTrans
	piece.Part.Size = size
	piece.Part.CFrame = cf
	piece.Box.Color3 = ringColor
	piece.Box.Transparency = adornTrans
	piece.Box.AlwaysOnTop = onTop
	piece.Box.Size = size
	piece.Box.Visible = true
end

local function ensureRingArrow(idx, ringColor, onTop)
	local arrow = ringArrows[idx]
	if arrow and arrow[1] and arrow[1].Part and arrow[1].Part.Parent then
		return arrow
	end
	if not ringFolder or not ringFolder.Parent then return nil end
	local p, b = createRingPiece("OwlHub_RangeLineVis", ringColor, onTop)
	arrow = { { Part = p, Box = b } }
	ringArrows[idx] = arrow
	return arrow
end

local function hideUnusedRingArrows(fromIdx)
	for i = fromIdx, #ringArrows do
		local arrow = ringArrows[i]
		if arrow then
			for _, piece in ipairs(arrow) do
				if piece.Part then
					piece.Part.Transparency = 1
					piece.Part.CFrame = CFrame.new(0, -9999, 0)
				end
				if piece.Box then
					piece.Box.Visible = false
				end
			end
		end
	end
end

	destroyAuraRing = function()
		if ringFolder then
			ringFolder:Destroy()
			ringFolder = nil
		end
		ringBuiltCount = 0
		table.clear(ringParts)
		table.clear(ringAdorns)
		table.clear(ringArrows)
	end
	registerCleanup(destroyAuraRing)

	updateRangeRing = function(char, hrp, range, includeNPCs)
		if not OwlHub.Flags.RangeRing then
			destroyAuraRing()
			return
		end
		local ringRadius = (OwlHub.Flags.RangeRingSync == true) and range or (OwlHub.Flags.RangeRingRadius or 14)
		local segCount = math.clamp(math.floor((OwlHub.Flags.RangeRingSegments or DEFAULT_RING_SEGMENTS) + 0.5), 12, 72)
		ensureAuraRing(segCount)
		ringRayParams.FilterDescendantsInstances = { char, ringFolder }
		local rayHit = workspace:Raycast(hrp.Position + Vector3.new(0, 2, 0), Vector3.new(0, -14, 0), ringRayParams)
		local floorY = rayHit and (rayHit.Position.Y + 0.12) or (hrp.Position.Y - 2.35)
		local center = Vector3.new(hrp.Position.X, floorY, hrp.Position.Z)
		local segLength = (2 * math.pi * ringRadius) / segCount
		local thick = math.clamp(OwlHub.Flags.RangeRingThick or 0.16, 0.05, 1.5)
		local height = math.max(0.06, thick * 0.45)
		local segSize = Vector3.new(thick, height, segLength * 1.05)
		local opacity = math.clamp(OwlHub.Flags.RangeRingOpacity or 0.85, 0.1, 1.0)
		local adornTrans = 1 - opacity
		local onTop = OwlHub.Flags.RangeRingOnTop ~= false
		local partTrans = onTop and math.clamp(adornTrans + 0.25, 0, 1) or adornTrans
		local ringColor = resolveRangeRingColor()
		for i = 1, segCount do
			local a1 = ((i - 1) / segCount) * math.pi * 2
			local a2 = (i / segCount) * math.pi * 2
			local p1 = center + Vector3.new(math.cos(a1) * ringRadius, 0, math.sin(a1) * ringRadius)
			local p2 = center + Vector3.new(math.cos(a2) * ringRadius, 0, math.sin(a2) * ringRadius)
			local mid = (p1 + p2) * 0.5
			local seg = ringParts[i]
			if seg then
				seg.Color = ringColor
				seg.Transparency = partTrans
				seg.Size = segSize
				seg.CFrame = CFrame.lookAt(mid, p2)
			end
			local adorn = ringAdorns[i]
			if adorn then
				adorn.Color3 = ringColor
				adorn.Transparency = adornTrans
				adorn.AlwaysOnTop = onTop
				adorn.Size = segSize
			end
		end

		local arrowUsed = 0
		if OwlHub.Flags.RangeRingArrows ~= false then
			local ringCandidates = getValidTargets(hrp.Position, ringRadius + 24, includeNPCs, false)
			table.sort(ringCandidates, function(a, b)
				return a.Distance < b.Distance
			end)
			local arrowThick = math.clamp(thick, 0.05, 0.35)
			local arrowHeight = math.max(0.05, arrowThick * 0.45)
			for _, rt in ipairs(ringCandidates) do
				if arrowUsed >= MAX_RING_ARROWS then break end
				if rt.Root and rt.Root.Parent then
					local tPos = rt.Root.Position
					local deltaXZ = Vector3.new(tPos.X - center.X, 0, tPos.Z - center.Z)
					local distXZ = deltaXZ.Magnitude
					if distXZ <= ringRadius and distXZ > 0.15 then
						local flatDir = deltaXZ.Unit
						local tFootY = (math.abs((tPos.Y - 1.5) - floorY) < 2.2) and floorY or (tPos.Y - 1.2)
						local targetAnchor = Vector3.new(tPos.X, tFootY, tPos.Z)
						local startPos = center + flatDir * math.min(0.8, distXZ * 0.2)
						local span = (targetAnchor - startPos).Magnitude
						if span >= 0.35 then
							arrowUsed += 1
							local arrow = ensureRingArrow(arrowUsed, ringColor, onTop)
							if arrow then
								local lineMid = (startPos + targetAnchor) * 0.5
								setArrowPieceTransform(
									arrow[1],
									CFrame.lookAt(lineMid, targetAnchor),
									Vector3.new(arrowThick, arrowHeight, span),
									ringColor,
									partTrans,
									adornTrans,
									onTop
								)
							end
						end
					end
				end
			end
		end
		hideUnusedRingArrows(arrowUsed + 1)
	end
end

-- ============================================================================
-- 7b. Client-Only Visual Flame Auras & In-Game Aura Shop Unlocker
-- ============================================================================
do
local AURA_PALETTES = {
	Fire = {
		c0 = Color3.fromRGB(255, 232, 130),
		c1 = Color3.fromRGB(255, 115, 22),
		c2 = Color3.fromRGB(205, 35, 10),
		light = Color3.fromRGB(255, 130, 35),
		emission = 0.85,
	},
	Red = {
		c0 = Color3.fromRGB(255, 130, 118),
		c1 = Color3.fromRGB(235, 28, 28),
		c2 = Color3.fromRGB(130, 10, 16),
		light = Color3.fromRGB(245, 45, 45),
		emission = 0.85,
	},
	Gold = {
		c0 = Color3.fromRGB(255, 248, 185),
		c1 = Color3.fromRGB(255, 196, 36),
		c2 = Color3.fromRGB(190, 115, 12),
		light = Color3.fromRGB(255, 200, 48),
		emission = 0.85,
	},
	Green = {
		c0 = Color3.fromRGB(170, 255, 145),
		c1 = Color3.fromRGB(45, 225, 78),
		c2 = Color3.fromRGB(12, 125, 38),
		light = Color3.fromRGB(55, 230, 85),
		emission = 0.85,
	},
	Cyan = {
		c0 = Color3.fromRGB(190, 255, 255),
		c1 = Color3.fromRGB(35, 225, 245),
		c2 = Color3.fromRGB(10, 135, 175),
		light = Color3.fromRGB(45, 230, 250),
		emission = 0.85,
	},
	Blue = {
		c0 = Color3.fromRGB(160, 215, 255),
		c1 = Color3.fromRGB(40, 115, 255),
		c2 = Color3.fromRGB(15, 45, 175),
		light = Color3.fromRGB(55, 130, 255),
		emission = 0.85,
	},
	Purple = {
		c0 = Color3.fromRGB(225, 165, 255),
		c1 = Color3.fromRGB(160, 55, 255),
		c2 = Color3.fromRGB(85, 15, 165),
		light = Color3.fromRGB(170, 70, 255),
		emission = 0.85,
	},
	Pink = {
		c0 = Color3.fromRGB(255, 195, 235),
		c1 = Color3.fromRGB(255, 65, 175),
		c2 = Color3.fromRGB(185, 20, 115),
		light = Color3.fromRGB(255, 80, 185),
		emission = 0.85,
	},
	White = {
		c0 = Color3.fromRGB(255, 255, 255),
		c1 = Color3.fromRGB(228, 238, 255),
		c2 = Color3.fromRGB(165, 178, 198),
		light = Color3.fromRGB(240, 245, 255),
		emission = 0.85,
	},
	Black = {
		c0 = Color3.fromRGB(64, 64, 78),
		c1 = Color3.fromRGB(22, 22, 28),
		c2 = Color3.fromRGB(6, 6, 8),
		light = Color3.fromRGB(95, 70, 135),
		lightBrightness = 0.45,
		emission = 0,
		influence = 0,
	},
}

local SHOP_COLOR_MAP = {
	FIRE = "Fire",
	RED = "Red",
	GOLD = "Gold",
	GREEN = "Green",
	CYAN = "Cyan",
	BLUE = "Blue",
	PURPLE = "Purple",
	PINK = "Pink",
	WHITE = "White",
	BLACK = "Black",
}

local visualAuraInstances = {}
local visualAuraEmitters = {}
local visualAuraLights = {}
local activeVisualAuraKey = ""
local activeVisualAuraChar = nil
local lastAuraColorUpdate = 0
local lastAuraShopScan = 0

local function clearVisualAura()
	for _, inst in ipairs(visualAuraInstances) do
		pcall(function()
			if inst and inst.Parent then
				inst:Destroy()
			end
		end)
	end
	table.clear(visualAuraInstances)
	table.clear(visualAuraEmitters)
	table.clear(visualAuraLights)
	activeVisualAuraKey = ""
	activeVisualAuraChar = nil
end
registerCleanup(clearVisualAura)

local function resolveVisualAuraPalette(colorName)
	if colorName == "Rainbow" then
		local h = (os.clock() * 0.25) % 1
		return {
			c0 = Color3.fromHSV((h + 0.06) % 1, 0.45, 1),
			c1 = Color3.fromHSV(h, 0.92, 1),
			c2 = Color3.fromHSV((h - 0.08) % 1, 0.95, 0.72),
			light = Color3.fromHSV(h, 0.9, 1),
			emission = 0.85,
		}
	elseif colorName == "Theme Accent" then
		local acc = Theme.Accent
		return {
			c0 = acc:Lerp(Color3.new(1, 1, 1), 0.45),
			c1 = acc,
			c2 = acc:Lerp(Color3.new(0, 0, 0), 0.45),
			light = acc,
			emission = 0.85,
		}
	end
	return AURA_PALETTES[colorName] or AURA_PALETTES.Fire
end

local function makePaletteSequence(pal)
	return ColorSequence.new({
		ColorSequenceKeypoint.new(0, pal.c0),
		ColorSequenceKeypoint.new(0.45, pal.c1),
		ColorSequenceKeypoint.new(1, pal.c2),
	})
end

local function attachFlameToPart(part, localOffset, scale, intensity, pal, withLight)
	if not part or not part.Parent or not part:IsA("BasePart") then return end
	local att = Instance.new("Attachment")
	att.Name = "OwlHub_AuraAttach"
	att.Position = localOffset
	att.Parent = part
	visualAuraInstances[#visualAuraInstances + 1] = att

	local isBlack = pal.emission == 0
	local s = scale * (0.75 + 0.32 * intensity)

	local flame = Instance.new("ParticleEmitter")
	flame.Name = "OwlHub_AuraFlame"
	flame.Texture = "rbxasset://textures/particles/fire_main.dds"
	flame.Color = makePaletteSequence(pal)
	flame.LightEmission = pal.emission or 0.85
	flame.LightInfluence = pal.influence ~= nil and pal.influence or 0.15
	flame.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.22 * s),
		NumberSequenceKeypoint.new(0.28, 0.68 * s),
		NumberSequenceKeypoint.new(0.7, 0.42 * s),
		NumberSequenceKeypoint.new(1, 0),
	})
	flame.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, isBlack and 0.1 or 0.18),
		NumberSequenceKeypoint.new(0.55, isBlack and 0.28 or 0.46),
		NumberSequenceKeypoint.new(1, 1),
	})
	flame.Lifetime = NumberRange.new(0.26, 0.48)
	flame.Rate = math.clamp(math.floor(26 * intensity * (0.7 + 0.3 * scale) + 0.5), 8, 80)
	flame.Speed = NumberRange.new(1.1 * scale, 3.4 * scale)
	flame.SpreadAngle = Vector2.new(30, 30)
	flame.Acceleration = Vector3.new(0, 6.2 * scale, 0)
	flame.Drag = 2.8
	flame.RotSpeed = NumberRange.new(-90, 90)
	flame.Rotation = NumberRange.new(0, 360)
	flame.LockedToPart = false
	flame.Parent = att
	visualAuraInstances[#visualAuraInstances + 1] = flame
	visualAuraEmitters[#visualAuraEmitters + 1] = flame

	local core = Instance.new("ParticleEmitter")
	core.Name = "OwlHub_AuraCore"
	core.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	core.Color = makePaletteSequence(pal)
	core.LightEmission = pal.emission or 0.85
	core.LightInfluence = pal.influence ~= nil and pal.influence or 0.1
	core.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.10 * s),
		NumberSequenceKeypoint.new(0.4, 0.30 * s),
		NumberSequenceKeypoint.new(1, 0),
	})
	core.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.15),
		NumberSequenceKeypoint.new(1, 1),
	})
	core.Lifetime = NumberRange.new(0.22, 0.40)
	core.Rate = math.clamp(math.floor(14 * intensity + 0.5), 5, 42)
	core.Speed = NumberRange.new(0.6, 2.0)
	core.SpreadAngle = Vector2.new(45, 45)
	core.Acceleration = Vector3.new(0, 4.2, 0)
	core.LockedToPart = true
	core.Parent = att
	visualAuraInstances[#visualAuraInstances + 1] = core
	visualAuraEmitters[#visualAuraEmitters + 1] = core

	local glow = Instance.new("ParticleEmitter")
	glow.Name = "OwlHub_AuraGlow"
	glow.Texture = "rbxasset://textures/particles/fire_main.dds"
	glow.Color = makePaletteSequence(pal)
	glow.LightEmission = pal.emission or 0.9
	glow.LightInfluence = pal.influence ~= nil and pal.influence or 0.05
	glow.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.32 * s),
		NumberSequenceKeypoint.new(0.5, 0.56 * s),
		NumberSequenceKeypoint.new(1, 0.15 * s),
	})
	glow.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, isBlack and 0.25 or 0.42),
		NumberSequenceKeypoint.new(0.5, isBlack and 0.45 or 0.62),
		NumberSequenceKeypoint.new(1, 1),
	})
	glow.Lifetime = NumberRange.new(0.18, 0.28)
	glow.Rate = math.clamp(math.floor(12 * intensity + 0.5), 5, 32)
	glow.Speed = NumberRange.new(0.15, 0.55)
	glow.SpreadAngle = Vector2.new(180, 180)
	glow.RotSpeed = NumberRange.new(-60, 60)
	glow.Rotation = NumberRange.new(0, 360)
	glow.LockedToPart = true
	glow.Parent = att
	visualAuraInstances[#visualAuraInstances + 1] = glow
	visualAuraEmitters[#visualAuraEmitters + 1] = glow

	if withLight then
		local light = Instance.new("PointLight")
		light.Name = "OwlHub_AuraLight"
		light.Color = pal.light
		light.Brightness = (pal.lightBrightness or 1.35) * math.clamp(intensity, 0.6, 1.5)
		light.Range = 8.5 * scale
		light.Parent = part
		visualAuraInstances[#visualAuraInstances + 1] = light
		visualAuraLights[#visualAuraLights + 1] = light
	end
end

local function computeVisualAuraKey(char)
	if not OwlHub.Flags.VisualAura or not char or not char.Parent then
		return ""
	end
	local hands = OwlHub.Flags.VisualAuraHands == true
	local feet = OwlHub.Flags.VisualAuraFeet == true
	local full = OwlHub.Flags.VisualAuraFullBody == true
	if not hands and not feet and not full then
		return "none"
	end
	local colorName = tostring(OwlHub.Flags.VisualAuraColor or "Fire")
	local intensity = math.clamp(OwlHub.Flags.VisualAuraIntensity or 1.0, 0.4, 2.5)
	return string.format("%s|%s|%s|%s|%.2f", tostring(hands), tostring(feet), tostring(full), colorName, intensity)
end

local function rebuildVisualAura(char)
	clearVisualAura()
	if OwlHub.Unloaded or not OwlHub.Flags.VisualAura or not char or not char.Parent then
		return
	end

	local hands = OwlHub.Flags.VisualAuraHands == true
	local feet = OwlHub.Flags.VisualAuraFeet == true
	local full = OwlHub.Flags.VisualAuraFullBody == true
	if not hands and not feet and not full then
		activeVisualAuraKey = "none"
		activeVisualAuraChar = char
		return
	end

	local colorName = tostring(OwlHub.Flags.VisualAuraColor or "Fire")
	local intensity = math.clamp(OwlHub.Flags.VisualAuraIntensity or 1.0, 0.4, 2.5)
	local pal = resolveVisualAuraPalette(colorName)
	local isR15 = char:FindFirstChild("UpperTorso") ~= nil

	local specs = {}
	if full then
		if isR15 then
			specs = {
				{ "UpperTorso", Vector3.zero, 1.25, true },
				{ "LowerTorso", Vector3.zero, 1.05, false },
				{ "RightHand", Vector3.zero, 0.85, false },
				{ "LeftHand", Vector3.zero, 0.85, false },
				{ "RightFoot", Vector3.zero, 0.85, false },
				{ "LeftFoot", Vector3.zero, 0.85, false },
				{ "Head", Vector3.new(0, -0.25, 0), 0.7, false },
			}
		else
			specs = {
				{ "Torso", Vector3.zero, 1.25, true },
				{ "Right Arm", Vector3.new(0, -0.45, 0), 0.85, false },
				{ "Left Arm", Vector3.new(0, -0.45, 0), 0.85, false },
				{ "Right Leg", Vector3.new(0, -0.45, 0), 0.85, false },
				{ "Left Leg", Vector3.new(0, -0.45, 0), 0.85, false },
				{ "Head", Vector3.new(0, -0.22, 0), 0.68, false },
			}
		end
	else
		if hands then
			if isR15 then
				specs[#specs + 1] = { "RightHand", Vector3.zero, 1.0, true }
				specs[#specs + 1] = { "LeftHand", Vector3.zero, 1.0, true }
				specs[#specs + 1] = { "RightLowerArm", Vector3.new(0, -0.15, 0), 0.55, false }
				specs[#specs + 1] = { "LeftLowerArm", Vector3.new(0, -0.15, 0), 0.55, false }
			else
				specs[#specs + 1] = { "Right Arm", Vector3.new(0, -0.75, 0), 1.0, true }
				specs[#specs + 1] = { "Left Arm", Vector3.new(0, -0.75, 0), 1.0, true }
			end
		end
		if feet then
			if isR15 then
				specs[#specs + 1] = { "RightFoot", Vector3.zero, 1.0, true }
				specs[#specs + 1] = { "LeftFoot", Vector3.zero, 1.0, true }
				specs[#specs + 1] = { "RightLowerLeg", Vector3.new(0, -0.2, 0), 0.55, false }
				specs[#specs + 1] = { "LeftLowerLeg", Vector3.new(0, -0.2, 0), 0.55, false }
			else
				specs[#specs + 1] = { "Right Leg", Vector3.new(0, -0.75, 0), 1.0, true }
				specs[#specs + 1] = { "Left Leg", Vector3.new(0, -0.75, 0), 1.0, true }
			end
		end
	end

	for _, sp in ipairs(specs) do
		local p = char:FindFirstChild(sp[1])
		if p and p:IsA("BasePart") then
			attachFlameToPart(p, sp[2], sp[3], intensity, pal, sp[4])
		end
	end

	activeVisualAuraKey = computeVisualAuraKey(char)
	activeVisualAuraChar = char
end

local hiddenShopOverlays = setmetatable({}, { __mode = "k" })
local hookedShopButtons = setmetatable({}, { __mode = "k" })
local savedShopTexts = setmetatable({}, { __mode = "k" })
local shopOverlayConns = {}
local shopCardRegistry = {
	Modes = {},
	Colors = {},
	PassButtons = {},
}
local shopSelStrokes = {}

local function cleanUpperTrim(s)
	if type(s) ~= "string" then return "" end
	local u = string.upper(s)
	u = u:gsub("^%s+", ""):gsub("%s+$", "")
	return u
end

local function clearShopSelectionStrokes()
	for _, st in ipairs(shopSelStrokes) do
		pcall(function()
			if st and st.Parent then st:Destroy() end
		end)
	end
	table.clear(shopSelStrokes)
end

local function restoreAuraShopOverlay()
	for _, conn in ipairs(shopOverlayConns) do
		pcall(function() conn:Disconnect() end)
	end
	table.clear(shopOverlayConns)
	for guiObj, wasVisible in pairs(hiddenShopOverlays) do
		pcall(function()
			if guiObj and guiObj.Parent then
				guiObj.Visible = wasVisible
			end
		end)
	end
	table.clear(hiddenShopOverlays)
	for txtObj, origTxt in pairs(savedShopTexts) do
		pcall(function()
			if txtObj and txtObj.Parent then
				txtObj.Text = origTxt
			end
		end)
	end
	table.clear(savedShopTexts)
	clearShopSelectionStrokes()
end
registerCleanup(restoreAuraShopOverlay)

local function refreshShopAuraCards()
	if not OwlHub.Flags.UnlockAuraShop then
		clearShopSelectionStrokes()
		return
	end

	local modeStates = {
		Hands = OwlHub.Flags.VisualAura == true and OwlHub.Flags.VisualAuraHands == true,
		Feet = OwlHub.Flags.VisualAura == true and OwlHub.Flags.VisualAuraFeet == true,
		FullBody = OwlHub.Flags.VisualAura == true and OwlHub.Flags.VisualAuraFullBody == true,
	}

	for modeName, entries in pairs(shopCardRegistry.Modes) do
		local isOn = modeStates[modeName] == true
		for i = #entries, 1, -1 do
			local rec = entries[i]
			if not rec.Btn or not rec.Btn.Parent then
				table.remove(entries, i)
			elseif rec.StatusLbl and rec.StatusLbl.Parent then
				rec.StatusLbl.Text = isOn and "ON" or "OFF"
			elseif rec.Label and rec.Label.Parent and (rec.HasInlineState == true) then
				local baseTitle = rec.BaseTitle or modeName:upper()
				rec.Label.Text = baseTitle .. "\n" .. (isOn and "ON" or "OFF")
			end
		end
	end

	clearShopSelectionStrokes()
	local activeColor = tostring(OwlHub.Flags.VisualAuraColor or "Fire")
	local activeActive = OwlHub.Flags.VisualAura == true

	for i = #shopCardRegistry.PassButtons, 1, -1 do
		local rec = shopCardRegistry.PassButtons[i]
		if not rec.Btn or not rec.Btn.Parent then
			table.remove(shopCardRegistry.PassButtons, i)
		elseif rec.BuyLabel and rec.BuyLabel.Parent then
			rec.BuyLabel.Text = activeActive and "FREE • ON" or "FREE • EQUIP"
		end
	end

	if activeActive then
		local list = shopCardRegistry.Colors[activeColor]
		if list then
			local pal = resolveVisualAuraPalette(activeColor)
			for i = #list, 1, -1 do
				local btn = list[i]
				if not btn or not btn.Parent then
					table.remove(list, i)
				else
					local st = Instance.new("UIStroke")
					st.Name = "OwlHub_ShopAuraStroke"
					st.Thickness = 2.5
					st.Color = (activeColor == "Black") and Color3.fromRGB(235, 235, 245) or pal.c1
					st.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
					st.Parent = btn
					shopSelStrokes[#shopSelStrokes + 1] = st
				end
			end
		end
	end
end

local function findShopCardButton(lbl, shopRoot)
	if lbl:IsA("GuiButton") then
		return lbl, lbl.Parent
	end
	local cur = lbl.Parent
	while cur and cur ~= shopRoot do
		if cur:IsA("GuiButton") then
			return cur, cur
		end
		local childBtn = cur:FindFirstChildWhichIsA("GuiButton")
		if childBtn then
			return childBtn, cur
		end
		cur = cur.Parent
	end
	return nil, lbl.Parent
end

local function parseShopButtonRole(lbl)
	local txt = cleanUpperTrim(lbl.Text)
	if #txt == 0 or #txt > 22 then return nil, nil, nil end
	local stripped = txt:gsub("%s+ON$", ""):gsub("%s+OFF$", ""):gsub("\nON$", ""):gsub("\nOFF$", ""):gsub("%s+$", "")
	if stripped == "HANDS" then
		return "Mode", "Hands", stripped ~= txt
	elseif stripped == "FEET" then
		return "Mode", "Feet", stripped ~= txt
	elseif stripped == "FULL BODY" then
		return "Mode", "FullBody", stripped ~= txt
	elseif SHOP_COLOR_MAP[txt] then
		return "Color", SHOP_COLOR_MAP[txt], false
	end
	return nil, nil, nil
end

local function isPaywallText(upperText)
	if upperText == "AURA PASS" then return true end
	if string.find(upperText, "UNLOCK FLAME AURAS", 1, true) then return true end
	if string.find(upperText, "BUY", 1, true) and (string.find(upperText, "R$", 1, true) or string.find(upperText, "160", 1, true)) then
		return true
	end
	return false
end

local function hideShopElement(guiObj)
	if not guiObj or not guiObj:IsA("GuiObject") then return end
	if hiddenShopOverlays[guiObj] == nil then
		hiddenShopOverlays[guiObj] = guiObj.Visible
		shopOverlayConns[#shopOverlayConns + 1] = guiObj:GetPropertyChangedSignal("Visible"):Connect(function()
			if not OwlHub.Unloaded and OwlHub.Flags.UnlockAuraShop and guiObj.Visible then
				guiObj.Visible = false
			end
		end)
	end
	guiObj.Visible = false
end

local function containerHasShopButtons(container)
	for _, d in ipairs(container:GetDescendants()) do
		if d:IsA("TextLabel") or d:IsA("TextButton") then
			local role = parseShopButtonRole(d)
			if role then return true end
		end
	end
	return false
end

local function isBuyButtonText(upperText)
	if upperText == "BUY" or upperText == "160" then return true end
	if string.find(upperText, "BUY", 1, true) and (string.find(upperText, "160", 1, true) or #upperText <= 12) then
		return true
	end
	return false
end

local function disableButtonGameConns(btn)
	if type(getconnections) == "function" then
		pcall(function()
			for _, sig in ipairs({ btn.MouseButton1Click, btn.MouseButton1Down, btn.Activated }) do
				for _, c in ipairs(getconnections(sig)) do
					pcall(c.Disable, c)
				end
			end
		end)
	end
end

local function saveAndSetShopText(txtObj, newText)
	if not txtObj or not (txtObj:IsA("TextLabel") or txtObj:IsA("TextButton")) then return end
	if savedShopTexts[txtObj] == nil then
		savedShopTexts[txtObj] = txtObj.Text
	end
	txtObj.Text = newText
end

local function wireGlowingFistsShopCard(gfCard)
	local hasBuy, hasContext = false, false
	local buyTriggerLbl, everyoneLbl = nil, nil
	for _, sub in ipairs(gfCard:GetDescendants()) do
		if sub:IsA("TextLabel") or sub:IsA("TextButton") then
			local cu = cleanUpperTrim(sub.Text)
			if cu == "AURAS" or cu == "10 COLORS" or cu == "FULL BODY" or cu == "EVERYONE SEES" then
				hasContext = true
			end
			if cu == "EVERYONE SEES" then
				everyoneLbl = sub
			elseif isBuyButtonText(cu) and (not buyTriggerLbl or string.find(cu, "BUY", 1, true)) then
				hasBuy = true
				buyTriggerLbl = sub
			end
		end
	end
	if not (hasBuy and hasContext and buyTriggerLbl) then return false end

	if everyoneLbl then
		saveAndSetShopText(everyoneLbl, "ONLY YOU")
	end

	local buyBtn = buyTriggerLbl:IsA("GuiButton") and buyTriggerLbl or nil
	if not buyBtn then
		local cur = buyTriggerLbl.Parent
		while cur and cur ~= gfCard do
			if cur:IsA("GuiButton") then
				buyBtn = cur
				break
			end
			cur = cur.Parent
		end
		if not buyBtn and buyTriggerLbl.Parent then
			buyBtn = buyTriggerLbl.Parent:FindFirstChildWhichIsA("GuiButton")
		end
	end
	if not buyBtn then return false end

	if not hookedShopButtons[buyBtn] then
		hookedShopButtons[buyBtn] = true
		disableButtonGameConns(buyBtn)

		local buyLabel = (buyBtn:IsA("TextButton") and string.find(cleanUpperTrim(buyBtn.Text), "BUY", 1, true)) and buyBtn or nil
		for _, sub in ipairs(buyBtn:GetDescendants()) do
			if sub:IsA("ImageLabel") or sub:IsA("ImageButton") then
				hideShopElement(sub)
			elseif sub:IsA("TextLabel") or sub:IsA("TextButton") then
				local cu = cleanUpperTrim(sub.Text)
				if string.find(cu, "BUY", 1, true) and not buyLabel then
					buyLabel = sub
				elseif cu == "160" or string.find(cu, "R$", 1, true) then
					hideShopElement(sub)
				end
			end
		end
		if not buyLabel and buyTriggerLbl then
			buyLabel = buyTriggerLbl
		end
		if buyLabel and savedShopTexts[buyLabel] == nil then
			savedShopTexts[buyLabel] = buyLabel.Text
		end

		shopCardRegistry.PassButtons[#shopCardRegistry.PassButtons + 1] = {
			Btn = buyBtn,
			BuyLabel = buyLabel,
		}

		trackConn(buyBtn.Activated:Connect(function()
			if OwlHub.Unloaded or not OwlHub.Flags.UnlockAuraShop then return end
			HP.SuppressGamepassUntil = os.clock() + 0.65
			VA.updatingMode = true
			local nextOn = not (OwlHub.Flags.VisualAura == true)
			if nextOn and not (OwlHub.Flags.VisualAuraHands or OwlHub.Flags.VisualAuraFeet or OwlHub.Flags.VisualAuraFullBody) then
				if OwlHub.Controls.VisualAuraHands then
					OwlHub.Controls.VisualAuraHands:Set(true, true)
				end
			end
			if OwlHub.Controls.VisualAura then
				OwlHub.Controls.VisualAura:Set(nextOn, true)
			end
			VA.updatingMode = false
			VA.onVisualChanged()
		end))
	end
	return true
end

local function syncInGameAuraShop()
	if OwlHub.Unloaded or not OwlHub.Flags.UnlockAuraShop then
		restoreAuraShopOverlay()
		return
	end
	local pg = LocalPlayer and LocalPlayer:FindFirstChild("PlayerGui")
	if not pg then return end

	local owlGuiRoot = Window and Window.Main and Window.Main.Parent
	local touchedAnyShop = false
	for _, desc in ipairs(pg:GetDescendants()) do
		if (desc:IsA("TextLabel") or desc:IsA("TextButton")) and not (owlGuiRoot and desc:IsDescendantOf(owlGuiRoot)) then
			local u = cleanUpperTrim(desc.Text)
			if u == "GLOWING FISTS" then
				local cur = desc.Parent
				for _ = 1, 4 do
					if not cur or cur == pg then break end
					if wireGlowingFistsShopCard(cur) then
						touchedAnyShop = true
						break
					end
					cur = cur.Parent
				end
			elseif u == "AURA PASS" or string.find(u, "UNLOCK FLAME AURAS", 1, true) then
				local shopRoot = nil
				local cur = desc.Parent
				for _ = 1, 5 do
					if not cur or cur == pg then break end
					local count = 0
					for _, sub in ipairs(cur:GetDescendants()) do
						if sub:IsA("TextLabel") or sub:IsA("TextButton") then
							if parseShopButtonRole(sub) then
								count += 1
								if count >= 4 then break end
							end
						end
					end
					if count >= 4 then
						shopRoot = cur
						break
					end
					cur = cur.Parent
				end

				if shopRoot then
					-- Hide only the paywall overlay / elements without hiding shop buttons
					for _, sub in ipairs(shopRoot:GetDescendants()) do
						if sub:IsA("TextLabel") or sub:IsA("TextButton") then
							if isPaywallText(cleanUpperTrim(sub.Text)) then
								local candidate = sub
								local walk = sub.Parent
								while walk and walk ~= shopRoot and walk:IsA("GuiObject") do
									if containerHasShopButtons(walk) then
										break
									end
									candidate = walk
									walk = walk.Parent
								end
								hideShopElement(candidate)
							end
						end
					end

					-- Wire all underlying mode + color buttons
					for _, sub in ipairs(shopRoot:GetDescendants()) do
						if sub:IsA("TextLabel") or sub:IsA("TextButton") then
							local role, key, inlineState = parseShopButtonRole(sub)
							if role and key then
								local btn, cardContainer = findShopCardButton(sub, shopRoot)
								if btn and not hookedShopButtons[btn] then
									hookedShopButtons[btn] = true
									disableButtonGameConns(btn)

									local statusLbl = nil
									if cardContainer then
										for _, cs in ipairs(cardContainer:GetDescendants()) do
											if (cs:IsA("TextLabel") or cs:IsA("TextButton")) and cs ~= sub then
												local cu = cleanUpperTrim(cs.Text)
												if cu == "ON" or cu == "OFF" then
													statusLbl = cs
													break
												end
											end
										end
									end

									if role == "Mode" then
										shopCardRegistry.Modes[key] = shopCardRegistry.Modes[key] or {}
										shopCardRegistry.Modes[key][#shopCardRegistry.Modes[key] + 1] = {
											Btn = btn,
											Label = sub,
											StatusLbl = statusLbl,
											HasInlineState = inlineState,
											BaseTitle = (key == "FullBody") and "FULL BODY" or key:upper(),
										}
									elseif role == "Color" then
										shopCardRegistry.Colors[key] = shopCardRegistry.Colors[key] or {}
										shopCardRegistry.Colors[key][#shopCardRegistry.Colors[key] + 1] = btn
									end

									trackConn(btn.Activated:Connect(function()
										if OwlHub.Unloaded or not OwlHub.Flags.UnlockAuraShop then return end
										HP.SuppressGamepassUntil = os.clock() + 0.65
										VA.updatingMode = true
										if role == "Mode" then
											local wasAuraOn = OwlHub.Flags.VisualAura == true
											local ctrlName = "VisualAura" .. key
											local nextVal = not (wasAuraOn and OwlHub.Flags[ctrlName] == true)
											if not wasAuraOn then
												if OwlHub.Controls.VisualAuraHands then OwlHub.Controls.VisualAuraHands:Set(false, true) end
												if OwlHub.Controls.VisualAuraFeet then OwlHub.Controls.VisualAuraFeet:Set(false, true) end
												if OwlHub.Controls.VisualAuraFullBody then OwlHub.Controls.VisualAuraFullBody:Set(false, true) end
											end
											if key == "FullBody" then
												if OwlHub.Controls.VisualAuraFullBody then OwlHub.Controls.VisualAuraFullBody:Set(nextVal, true) end
												if nextVal then
													if OwlHub.Controls.VisualAuraHands then OwlHub.Controls.VisualAuraHands:Set(false, true) end
													if OwlHub.Controls.VisualAuraFeet then OwlHub.Controls.VisualAuraFeet:Set(false, true) end
												end
											else
												if OwlHub.Controls[ctrlName] then OwlHub.Controls[ctrlName]:Set(nextVal, true) end
												if nextVal and OwlHub.Controls.VisualAuraFullBody then
													OwlHub.Controls.VisualAuraFullBody:Set(false, true)
												end
											end
											local anyMode = (OwlHub.Flags.VisualAuraHands == true)
												or (OwlHub.Flags.VisualAuraFeet == true)
												or (OwlHub.Flags.VisualAuraFullBody == true)
											if OwlHub.Controls.VisualAura then
												OwlHub.Controls.VisualAura:Set(anyMode, true)
											end
										elseif role == "Color" then
											if OwlHub.Controls.VisualAuraColor then
												OwlHub.Controls.VisualAuraColor:Set(key, true)
											end
											if not OwlHub.Flags.VisualAura then
												if not (OwlHub.Flags.VisualAuraHands or OwlHub.Flags.VisualAuraFeet or OwlHub.Flags.VisualAuraFullBody) then
													if OwlHub.Controls.VisualAuraHands then OwlHub.Controls.VisualAuraHands:Set(true, true) end
												end
												if OwlHub.Controls.VisualAura then OwlHub.Controls.VisualAura:Set(true, true) end
											end
										end
										VA.updatingMode = false
										VA.onVisualChanged()
									end))
								end
							end
						end
					end
					touchedAnyShop = true
				end
			end
		end
	end
	if touchedAnyShop then
		refreshShopAuraCards()
	end
end

VA.onVisualChanged = function()
	local char = LocalPlayer and LocalPlayer.Character
	rebuildVisualAura(char)
	refreshShopAuraCards()
end

VA.onShopChanged = function()
	if OwlHub.Flags.UnlockAuraShop then
		syncInGameAuraShop()
	else
		restoreAuraShopOverlay()
	end
end

VA.step = function(char, now)
	local desiredAuraKey = computeVisualAuraKey(char)
	if desiredAuraKey ~= activeVisualAuraKey or (desiredAuraKey ~= "" and activeVisualAuraChar ~= char) then
		rebuildVisualAura(char)
		refreshShopAuraCards()
	elseif desiredAuraKey ~= "" and desiredAuraKey ~= "none" and (now - lastAuraColorUpdate >= 0.05) then
		local cname = OwlHub.Flags.VisualAuraColor
		if cname == "Rainbow" or cname == "Theme Accent" then
			lastAuraColorUpdate = now
			local pal = resolveVisualAuraPalette(cname)
			local seq = makePaletteSequence(pal)
			for _, em in ipairs(visualAuraEmitters) do
				if em and em.Parent then em.Color = seq end
			end
			for _, lt in ipairs(visualAuraLights) do
				if lt and lt.Parent then lt.Color = pal.light end
			end
		end
	end

	if OwlHub.Flags.UnlockAuraShop and (now - lastAuraShopScan >= 0.25) then
		lastAuraShopScan = now
		syncInGameAuraShop()
	end
end

task.defer(syncInGameAuraShop)
end

-- ============================================================================
-- 8. Environment Restoration (State-Tracked: Never Clobbers Lighting When OFF)
-- ============================================================================
local syncEnvironment

do
local origLighting = nil
local fullbrightApplied = false
local removeFogApplied = false
local origFogEnd = Lighting.FogEnd
local origAtmosphereDensity = setmetatable({}, { __mode = "k" })

local function snapshotLighting()
	origLighting = {
		Brightness = Lighting.Brightness,
		ClockTime = Lighting.ClockTime,
		GlobalShadows = Lighting.GlobalShadows,
		Ambient = Lighting.Ambient,
		OutdoorAmbient = Lighting.OutdoorAmbient,
	}
end

local function restoreFullbright()
	if not fullbrightApplied or not origLighting then return end
	fullbrightApplied = false
	Lighting.Brightness = origLighting.Brightness
	Lighting.ClockTime = origLighting.ClockTime
	Lighting.GlobalShadows = origLighting.GlobalShadows
	Lighting.Ambient = origLighting.Ambient
	Lighting.OutdoorAmbient = origLighting.OutdoorAmbient
end

local function restoreFog()
	if not removeFogApplied then return end
	removeFogApplied = false
	Lighting.FogEnd = origFogEnd
	for atm, dens in pairs(origAtmosphereDensity) do
		if atm and atm.Parent then
			atm.Density = dens
		end
	end
	table.clear(origAtmosphereDensity)
end

local function restoreEnvironment()
	restoreFullbright()
	restoreFog()
end
registerCleanup(restoreEnvironment)

syncEnvironment = function(useFullbright, useRemoveFog)
	if useFullbright then
		if not fullbrightApplied then
			snapshotLighting()
			fullbrightApplied = true
		end
		Lighting.Brightness = 2.2
		Lighting.ClockTime = 14
		Lighting.GlobalShadows = false
		Lighting.Ambient = Color3.fromRGB(165, 165, 180)
		Lighting.OutdoorAmbient = Color3.fromRGB(165, 165, 180)
	elseif fullbrightApplied then
		restoreFullbright()
	end

	if useRemoveFog then
		if not removeFogApplied then
			origFogEnd = Lighting.FogEnd
			removeFogApplied = true
		end
		Lighting.FogEnd = 100000
		for _, child in ipairs(Lighting:GetChildren()) do
			if child:IsA("Atmosphere") then
				if origAtmosphereDensity[child] == nil then
					origAtmosphereDensity[child] = child.Density
				end
				child.Density = 0
			end
		end
	elseif removeFogApplied then
		restoreFog()
	end
end
end

-- Anti-AFK
if LocalPlayer then
	trackConn(LocalPlayer.Idled:Connect(function()
		if OwlHub.Flags.AntiAFK then
			pcall(function()
				local vu = game:GetService("VirtualUser")
				vu:CaptureController()
				vu:ClickButton2(Vector2.new())
			end)
		end
	end))
end

-- ============================================================================
-- 9. Main Heartbeat Loop (Includes FPS + Live Ping with Green/Red Indicator)
-- ============================================================================
local lastTouchScan = 0
local lastVisualUpdate = 0
local lastWmUpdate = 0
local frameCounter = 0
local currentTarget = nil
local walkSpeedOverridden = false
local jumpPowerOverridden = false
local ragdollStatesOverridden = false
local lastGroundedAt = 0
local lastJumpBoostAt = 0

local function restoreHumanoidStates(hum)
	if not hum or not hum.Parent or not ragdollStatesOverridden then return end
	ragdollStatesOverridden = false
	pcall(function()
		hum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, true)
		hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, true)
	end)
end

local function getNetworkPingMs()
	local pingMs = 0
	pcall(function()
		if LocalPlayer and type(LocalPlayer.GetNetworkPing) == "function" then
			pingMs = math.floor(LocalPlayer:GetNetworkPing() * 1000 + 0.5)
		end
	end)
	if pingMs <= 0 then
		pcall(function()
			local net = Stats:FindFirstChild("Network")
			local serverStats = net and net:FindFirstChild("ServerStatsItem")
			local dataPing = serverStats and serverStats:FindFirstChild("Data Ping")
			if dataPing then
				pingMs = math.floor(dataPing:GetValue() + 0.5)
			end
		end)
	end
	return math.max(pingMs, 0)
end

trackConn(RunService.Heartbeat:Connect(function(dt)
	if OwlHub.Unloaded then return end

	dt = math.clamp(dt or 0.016, 0.001, 0.1)
	local now = os.clock()
	frameCounter += 1

	-- Update Watermark FPS + Live Ping (Green dot if <= 120ms, Red dot if > 120ms)
	if Watermark.Visible and (now - lastWmUpdate >= 0.5) then
		local fps = math.floor(frameCounter / (now - lastWmUpdate) + 0.5)
		frameCounter = 0
		lastWmUpdate = now

		local pingMs = getNetworkPingMs()
		WmText.Text = string.format("•  Half Punch  •  %d FPS  •", fps)
		WmPingText.Text = string.format("%d ms", pingMs)

		local isGoodPing = pingMs <= 120
		tween(WmPingDot, 0.2, {
			BackgroundColor3 = isGoodPing and PING_GOOD_COLOR or PING_BAD_COLOR,
		})
	elseif not Watermark.Visible then
		frameCounter = 0
		lastWmUpdate = now
	end

	-- Environment controls
	syncEnvironment(OwlHub.Flags.Fullbright == true, OwlHub.Flags.RemoveFog == true)

	local inHalfPunch = refreshHalfPunchRefs()
	local char, hum, hrp = getCharacterParts()

	-- Instant Respawn (rising-edge + 1.5s cooldown so GiveUp never double-fires onto new character)
	if char and OwlHub.Flags.InstantRespawn then
		local isRespawning = char:GetAttribute("HP_Respawning") == true
		if isRespawning then
			if not HP.RespawnLatched and (now - HP.LastGiveUp >= 1.5) then
				if HP.GiveUpRemote then
					HP.RespawnLatched = true
					HP.LastGiveUp = now
					pcall(HP.GiveUpRemote.FireServer, HP.GiveUpRemote)
				end
			end
		elseif HP.RespawnLatched then
			HP.RespawnLatched = false
		end
	else
		HP.RespawnLatched = false
	end

	if not char or not hum or not hrp or hum.Health <= 0 then
		stopFallbackFlight()
		destroyAuraRing()
		return
	end

	-- Keep Half Punch fighter controller hooked + Humanoid physics fallbacks for Combat/Body features
	local wantsNoLimp = OwlHub.Flags.NeverGoLimp == true
	local wantsAntiRagdoll = OwlHub.Flags.AntiRagdoll == true
	local wantsNoKB = OwlHub.Flags.NoKnockback == true
	local wantsController = wantsNoKB or wantsNoLimp or wantsAntiRagdoll or OwlHub.Flags.KillAura or killOnceRunning or OwlHub.Flags.DamageBoost

	if inHalfPunch and (OwlHub.Flags.KillAura or OwlHub.Flags.DamageBoost) then
		refreshReachParts()
	end

	if inHalfPunch and wantsController then
		if (not HP.Controller or HP.ControllerChar ~= char) and (now - HP.LastCtrlScan >= 0.8) then
			HP.LastCtrlScan = now
			findAndPatchController(char)
		end
	elseif HP.Controller then
		restoreControllerHooks()
	end

	-- Never touch BallSocketConstraints/Motor6Ds in Half Punch (its active ragdoll uses them for limbs);
	-- Half Punch protections run natively through the Fighter controller hooks above.
	if not inHalfPunch and (wantsNoLimp or wantsAntiRagdoll) then
		ragdollStatesOverridden = true
		pcall(function()
			hum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false)
			hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
		end)
		if hum.PlatformStand then hum.PlatformStand = false end
		if hum.Sit then hum.Sit = false end
		for _, desc in ipairs(char:GetDescendants()) do
			if desc:IsA("Motor6D") and not desc.Enabled then
				desc.Enabled = true
			elseif desc:IsA("BallSocketConstraint") and desc.Enabled then
				desc.Enabled = false
			end
		end
	elseif ragdollStatesOverridden then
		restoreHumanoidStates(hum)
	end

	if not inHalfPunch and wantsNoKB then
		hrp.AssemblyAngularVelocity = Vector3.zero
		for _, mover in ipairs(hrp:GetChildren()) do
			if mover.Name ~= "OwlHub_FlyVel" and mover.Name ~= "OwlHub_FlyGyro" then
				if mover:IsA("BodyVelocity") or mover:IsA("BodyForce") or mover:IsA("BodyThrust") or mover:IsA("LinearVelocity") or mover:IsA("VectorForce") then
					pcall(function() mover:Destroy() end)
				end
			end
		end
	end

	if OwlHub.Flags.InfiniteStamina then
		local ctrl = HP.Controller
		if ctrl and HP.ControllerChar == char then
			pcall(function()
				if type(ctrl.stamina) == "number" then
					ctrl.stamina = ctrl.maxStamina or 100
				end
			end)
		end
		for _, attrName in ipairs({ "Stamina", "Energy" }) do
			if type(char:GetAttribute(attrName)) == "number" then
				char:SetAttribute(attrName, 100)
			end
			local valObj = char:FindFirstChild(attrName)
			if valObj and (valObj:IsA("NumberValue") or valObj:IsA("IntValue")) then
				valObj.Value = 100
			end
		end
	end

	-- Anti-Knockback impulse guard (safe velocity damping without deleting physics constraints)
	local speedMult = OwlHub.Flags.WalkSpeedMult or 1.0
	local jumpMult = OwlHub.Flags.JumpPowerMult or 1.0
	local flyOn = OwlHub.Flags.FlyEnabled == true
	local flySpeed = OwlHub.Flags.FlySpeed or 30

	if wantsNoKB and not flyOn and not OwlHub.Flags.KillAura and not killOnceRunning and not auraBlinking then
		local v = hrp.AssemblyLinearVelocity
		local horiz = Vector3.new(v.X, 0, v.Z)
		local maxAllowed = 16 * speedMult + 26
		if horiz.Magnitude > maxAllowed then
			local clampedH = horiz.Unit * maxAllowed
			hrp.AssemblyLinearVelocity = Vector3.new(clampedH.X, math.clamp(v.Y, -80, 48), clampedH.Z)
		end
	end

	-- ThrustSpeed boost only when Kill Aura is active (keeps manual Damage Boost swings steady & natural)
	if HP.Config and HP.OrigThrustSpeed ~= nil then
		if OwlHub.Flags.KillAura then
			local mult = 1.25
			if HP.Config.ThrustSpeed ~= HP.OrigThrustSpeed * mult then
				safeWriteTable(HP.Config, "ThrustSpeed", HP.OrigThrustSpeed * mult)
			end
		elseif HP.Config.ThrustSpeed ~= HP.OrigThrustSpeed then
			safeWriteTable(HP.Config, "ThrustSpeed", HP.OrigThrustSpeed)
		end
	end

	-- Hybrid Movement (Half Punch HP_* Attributes + Physics Fallback so Speed / Jump / Fly Always Work)
	if inHalfPunch then
		setOwnedAttr(char, "HP_InfiniteStamina", OwlHub.Flags.InfiniteStamina and true or nil)
		setOwnedAttr(char, "HP_JumpMult", (math.abs(jumpMult - 1.0) > 0.01) and jumpMult or nil)
		setOwnedAttr(char, "HP_Fly", flyOn and true or nil)
		if flyOn then
			setOwnedAttr(char, "HP_SpeedMult", math.clamp(flySpeed / 15, 0.5, 2.5))
		elseif math.abs(speedMult - 1.0) > 0.01 then
			setOwnedAttr(char, "HP_SpeedMult", math.clamp(speedMult, 0.5, 2.5))
		else
			setOwnedAttr(char, "HP_SpeedMult", nil)
		end
	end

	if math.abs(speedMult - 1.0) > 0.01 then
		walkSpeedOverridden = true
		hum.WalkSpeed = 16 * speedMult
		if not flyOn and not OwlHub.Flags.KillAura and not killOnceRunning and hum.MoveDirection.Magnitude > 0.05 then
			local v = hrp.AssemblyLinearVelocity
			local curH = Vector3.new(v.X, 0, v.Z)
			local desiredH = hum.MoveDirection.Unit * (16 * speedMult)
			if curH.Magnitude < desiredH.Magnitude - 0.5 then
				local speedAlpha = 1 - math.exp(-dt * 8.5)
				local nextH = curH:Lerp(desiredH, speedAlpha)
				hrp.AssemblyLinearVelocity = Vector3.new(nextH.X, v.Y, nextH.Z)
			end
		end
	elseif walkSpeedOverridden then
		walkSpeedOverridden = false
		hum.WalkSpeed = 16
	end

	local isGrounded = hum.FloorMaterial ~= Enum.Material.Air
	if isGrounded then
		lastGroundedAt = now
	end

	if math.abs(jumpMult - 1.0) > 0.01 then
		if not inHalfPunch then
			jumpPowerOverridden = true
			if hum.UseJumpPower then
				hum.JumpPower = 50 * math.sqrt(math.max(jumpMult, 0.25))
			else
				hum.JumpHeight = 7.2 * jumpMult
			end
		end
		if hum.Jump and (now - lastGroundedAt <= 0.14) and (now - lastJumpBoostAt >= 0.45) then
			lastJumpBoostAt = now
			local curV = hrp.AssemblyLinearVelocity
			local desiredVy = 36 * math.sqrt(math.max(jumpMult, 1.0))
			if curV.Y < desiredVy then
				hrp.AssemblyLinearVelocity = Vector3.new(curV.X, desiredVy, curV.Z)
			elseif curV.Y > desiredVy * 1.15 then
				hrp.AssemblyLinearVelocity = Vector3.new(curV.X, desiredVy, curV.Z)
			end
		end
	elseif jumpPowerOverridden then
		jumpPowerOverridden = false
		if hum.UseJumpPower then
			hum.JumpPower = 50
		else
			hum.JumpHeight = 7.2
		end
	end

	if flyOn then
		if not flyVelocity or not flyVelocity.Parent or flyVelocity.Parent ~= hrp then
			stopFallbackFlight()
			currentFlyVel = hrp.AssemblyLinearVelocity
			flyVelocity = Instance.new("BodyVelocity")
			flyVelocity.Name = "OwlHub_FlyVel"
			flyVelocity.MaxForce = Vector3.new(4.5e4, 4.5e4, 4.5e4)
			flyVelocity.P = 3200
			flyVelocity.Velocity = currentFlyVel
			flyVelocity.Parent = hrp
			flyGyro = Instance.new("BodyGyro")
			flyGyro.Name = "OwlHub_FlyGyro"
			flyGyro.MaxTorque = Vector3.new(2.2e4, 2.2e4, 2.2e4)
			flyGyro.P = 3000
			flyGyro.D = 450
			flyGyro.Parent = hrp
		end
		Camera = workspace.CurrentCamera
		local camCF = Camera and Camera.CFrame or hrp.CFrame
		local moveDir = Vector3.zero
		if not UserInputService:GetFocusedTextBox() then
			if UserInputService:IsKeyDown(Enum.KeyCode.W) then moveDir += camCF.LookVector end
			if UserInputService:IsKeyDown(Enum.KeyCode.S) then moveDir -= camCF.LookVector end
			if UserInputService:IsKeyDown(Enum.KeyCode.D) then moveDir += camCF.RightVector end
			if UserInputService:IsKeyDown(Enum.KeyCode.A) then moveDir -= camCF.RightVector end
			if UserInputService:IsKeyDown(Enum.KeyCode.Space) then moveDir += Vector3.yAxis end
			if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then moveDir -= Vector3.yAxis end
		end
		local targetVel = (moveDir.Magnitude > 0) and (moveDir.Unit * flySpeed) or Vector3.zero
		local flyAlpha = 1 - math.exp(-dt * 7.5)
		currentFlyVel = currentFlyVel:Lerp(targetVel, flyAlpha)
		flyVelocity.Velocity = currentFlyVel

		local flatLook = Vector3.new(camCF.LookVector.X, 0, camCF.LookVector.Z)
		local yawDir = (flatLook.Magnitude > 0.01) and flatLook.Unit or Vector3.new(0, 0, -1)
		flyGyro.CFrame = CFrame.lookAt(hrp.Position, hrp.Position + yawDir)
	else
		stopFallbackFlight()
	end

	-- Target acquisition (keep ValidEnemyModels populated globally for __namecall Hit matching)
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LocalPlayer and plr.Character and plr.Character ~= char then
			HP.ValidEnemyModels[plr.Character] = true
		end
	end
	local range = OwlHub.Flags.KillAuraRange or 250
	local includeNPCs = OwlHub.Flags.HitNPCs == true
	local targets = getValidTargets(hrp.Position, range, includeNPCs, false)
	currentTarget = selectTarget(targets, OwlHub.Flags.KillAuraTarget or "Nearest")

	-- Never Leave Spot anchor (pauses briefly while KillOnce or KillAura blink strike is replicating)
	if OwlHub.Flags.NeverLeaveSpot and spotCFrame and not killOnceRunning and not auraBlinking then
		hrp.CFrame = CFrame.new(spotCFrame.Position) * hrp.CFrame.Rotation
		hrp.AssemblyLinearVelocity = Vector3.zero
	end

	-- Hit Assist Contact Launch: immediate .Touched + fast close-range backup scan
	if OwlHub.Flags.HitAssist and not OwlHub.Flags.KillAura and not killOnceRunning and (now - lastTouchScan >= 0.02) and char:GetAttribute("Unconscious") ~= true and not isSideGrabbing(nil, false) then
		lastTouchScan = now
		local touchTargets = getValidTargets(hrp.Position, 3.8, includeNPCs, false)
		for _, ct in ipairs(touchTargets) do
			local torsoDist = (ct.Root.Position - hrp.Position).Magnitude
			local aimDist = (ct.AimPart.Position - hrp.Position).Magnitude
			if math.min(torsoDist, aimDist) <= 3.45 then
				triggerAssistContactLaunch(char, hrp, ct, ct.AimPart)
			end
		end
	end

	-- Kill Target Once (Replicated Teleport + Velocity Sync + Controller Swing + Lethal Hit)
	if KillOnceTrigger then
		KillOnceTrigger = false
		if currentTarget and not killOnceRunning then
			local locked = currentTarget
			killOnceRunning = true
			HP.AuraAimPos = locked.AimPart and locked.AimPart.Position or locked.Root.Position
			OwlHub:Notify("Kill Aura", "Eliminating " .. locked.Name, 1.8)
			task.spawn(function()
				local startT = os.clock()
				while not OwlHub.Unloaded and (os.clock() - startT < 2.6) do
					local c, h, r = getCharacterParts()
					if not c or not h or not r or h.Health <= 0 then break end
					if not locked.Humanoid or not locked.Humanoid.Parent or locked.Humanoid.Health <= 0 then break end
					if not locked.Root or not locked.Root.Parent then break end
					if (koImmuneUntil[locked.Model] or 0) > os.clock() then break end
					HP.AuraAimPos = locked.AimPart and locked.AimPart.Position or locked.Root.Position
					fireHalfPunchSynced(c, r, locked, {
						Teleport = true,
						ReturnToSpot = OwlHub.Flags.NeverLeaveSpot == true,
						InstantKill = true,
						Speed = 205,
					})
					task.wait(0.025)
				end
				HP.AuraAimPos = nil
				killOnceRunning = false
			end)
		elseif not currentTarget then
			OwlHub:Notify("Kill Aura", "No active target within " .. tostring(range) .. " studs.", 2)
		end
	elseif OwlHub.Flags.KillAura and currentTarget and not killOnceRunning then
		if currentTarget.Model ~= lastAuraTargetModel then
			lastAuraTargetModel = currentTarget.Model
			lastKillAuraSwing = 0
		end
		HP.AuraAimPos = currentTarget.AimPart and currentTarget.AimPart.Position or currentTarget.Root.Position
		if not OwlHub.Flags.NeverLeaveSpot then
			local rPos = currentTarget.Root.Position
			local flatDist = Vector3.new(hrp.Position.X - rPos.X, 0, hrp.Position.Z - rPos.Z).Magnitude
			local dy = math.abs(hrp.Position.Y - rPos.Y)
			if flatDist > 2.4 or dy > 3.0 then
				teleportNearTarget(char, hrp, currentTarget, false)
			else
				local faceTarget = Vector3.new(HP.AuraAimPos.X, hrp.Position.Y, HP.AuraAimPos.Z)
				if (faceTarget - hrp.Position).Magnitude > 0.2 then
					hrp.CFrame = CFrame.lookAt(hrp.Position, faceTarget)
					hrp.AssemblyAngularVelocity = Vector3.zero
				end
			end
		end
		local swingInterval = (OwlHub.Flags.NeverLeaveSpot == true) and 0.055 or 0.03
		if not auraStrikeBusy and (now - lastKillAuraSwing >= swingInterval) then
			lastKillAuraSwing = now
			auraStrikeBusy = true
			local targetSnapshot = currentTarget
			task.spawn(function()
				pcall(fireHalfPunchSynced, char, hrp, targetSnapshot, {
					Teleport = OwlHub.Flags.NeverLeaveSpot == true,
					ReturnToSpot = OwlHub.Flags.NeverLeaveSpot == true,
					InstantKill = true,
					Speed = 205,
				})
				auraBlinking = false
				auraStrikeBusy = false
			end)
		end
	elseif not killOnceRunning then
		HP.AuraAimPos = nil
		lastAuraTargetModel = nil
	end

	-- Functional Hitbox Expander (Fake Part + FakeHitboxMap Bridge)
	if OwlHub.Flags.HitboxExpander then
		local hbSize = OwlHub.Flags.HitboxSize or 8.0
		local boxVec = Vector3.new(hbSize, hbSize * 1.4, hbSize)
		local visFolder = ensureHitboxVisualFolder()
		local expandTargets = getValidTargets(hrp.Position, math.max(range, 250), includeNPCs, false)
		local activeModels = {}

		for _, t in ipairs(expandTargets) do
			local model = t.Model
			local realPart = t.TorsoPart or t.Root
			if model and model.Parent and realPart and realPart.Parent then
				activeModels[model] = true
				local entry = hitboxEntries[model]
				if not entry or not entry.Fake or entry.Fake.Parent ~= model then
					removeHitboxEntry(model)
					local fake = Instance.new("Part")
					fake.Name = "OwlHub_Hitbox"
					fake.Anchored = true
					fake.CanCollide = false
					fake.CanQuery = HP.NamecallHooked == true
					fake.CanTouch = HP.NamecallHooked == true
					fake.Massless = true
					fake.Transparency = 1
					fake.Size = boxVec
					fake.CFrame = realPart.CFrame
					fake.Parent = model

					local box = Instance.new("BoxHandleAdornment")
					box.Name = "OwlHub_HitboxVis"
					box.Adornee = fake
					box.AlwaysOnTop = true
					box.ZIndex = 1
					box.Color3 = Theme.Accent
					box.Transparency = 0.78
					box.Size = boxVec
					box.Parent = visFolder

					entry = { Fake = fake, Box = box, RealPart = realPart }
					hitboxEntries[model] = entry
				else
					entry.RealPart = realPart
					if entry.Fake.Size ~= boxVec then
						entry.Fake.Size = boxVec
					end
					if entry.Box then
						if entry.Box.Size ~= boxVec then entry.Box.Size = boxVec end
						entry.Box.Color3 = Theme.Accent
					end
				end
				entry.Fake.CFrame = realPart.CFrame
				HP.FakeHitboxMap[entry.Fake] = realPart
			end
		end

		for model in pairs(hitboxEntries) do
			if not activeModels[model] then
				removeHitboxEntry(model)
			end
		end
	elseif next(hitboxEntries) ~= nil then
		restoreAllHitboxes()
	end

	-- Range Ring (customizable radius, thickness, opacity, segments, color, and AlwaysOnTop)
	updateRangeRing(char, hrp, range, includeNPCs)

	-- Highlight Targets & Distance Tags
	if (OwlHub.Flags.HighlightTargets or OwlHub.Flags.ShowDistance) and (now - lastVisualUpdate >= 0.15) then
		lastVisualUpdate = now
		local visTargets = getValidTargets(hrp.Position, 450, includeNPCs, false)
		table.sort(visTargets, function(a, b)
			return a.Distance < b.Distance
		end)
		local seen = {}
		local hlCount = 0
		local maxHl = 30

		for _, t in ipairs(visTargets) do
			local model = t.Model
			seen[model] = true

			if OwlHub.Flags.HighlightTargets and hlCount < maxHl then
				hlCount += 1
				local hl = espHighlights[model]
				if not hl or not hl.Parent then
					hl = Instance.new("Highlight")
					hl.Name = "OwlHub_Highlight"
					hl.FillTransparency = 0.65
					hl.OutlineTransparency = 0.15
					hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
					hl.Parent = model
					espHighlights[model] = hl
				end
				hl.FillColor = t.KO and Theme.FaintText or Theme.Accent
				hl.OutlineColor = Theme.Text
			elseif espHighlights[model] then
				espHighlights[model]:Destroy()
				espHighlights[model] = nil
			end

			if OwlHub.Flags.ShowDistance then
				local bb = espBillboards[model]
				if not bb or not bb.Parent then
					bb = Instance.new("BillboardGui")
					bb.Name = "OwlHub_DistanceTag"
					bb.Size = UDim2.fromOffset(170, 36)
					bb.StudsOffset = Vector3.new(0, 3.2, 0)
					bb.AlwaysOnTop = true
					bb.Adornee = t.Root
					bb.Parent = t.Root

					local lbl = Instance.new("TextLabel")
					lbl.Name = "Info"
					lbl.Size = UDim2.fromScale(1, 1)
					lbl.BackgroundTransparency = 1
					lbl.Font = Enum.Font.GothamBold
					lbl.TextSize = 11
					lbl.TextColor3 = Theme.Text
					lbl.TextStrokeTransparency = 0.35
					lbl.Parent = bb
					espBillboards[model] = bb
				end
				local lbl = bb:FindFirstChild("Info")
				if lbl then
					local tagSuffix = t.KO and " [KO]" or ""
					lbl.Text = string.format("%s%s\n%d HP • %d studs", t.Name, tagSuffix, math.floor(t.Humanoid.Health), math.floor(t.Distance))
					lbl.TextColor3 = (currentTarget and currentTarget.Model == model) and Theme.Accent or Theme.Text
				end
			elseif espBillboards[model] then
				espBillboards[model]:Destroy()
				espBillboards[model] = nil
			end
		end

		for model, hl in pairs(espHighlights) do
			if not seen[model] then
				if hl and hl.Parent then hl:Destroy() end
				espHighlights[model] = nil
			end
		end
		for model, bb in pairs(espBillboards) do
			if not seen[model] then
				if bb and bb.Parent then bb:Destroy() end
				espBillboards[model] = nil
			end
		end
	elseif not OwlHub.Flags.HighlightTargets and not OwlHub.Flags.ShowDistance then
		if next(espHighlights) ~= nil or next(espBillboards) ~= nil then
			clearVisualESP()
		end
	end

	-- Visual Flame Aura sync (handles respawn, silent config loads & Rainbow/Accent colors)
	VA.step(char, now)
end))

registerCleanup(function()
	local _, hum = getCharacterParts()
	if hum and hum.Parent then
		restoreHumanoidStates(hum)
		if walkSpeedOverridden then
			hum.WalkSpeed = 16
		end
		if jumpPowerOverridden then
			if hum.UseJumpPower then
				hum.JumpPower = 50
			else
				hum.JumpHeight = 7.2
			end
		end
	end
end)

Window:FinishLoader(function()
	OwlHub:Notify("OwlHub", "Loaded for Half Punch • Press " .. formatKeyCode(Window.ToggleKey) .. " to toggle.", 3.2)
end)

return OwlHub
