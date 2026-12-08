return function(LIB)
LIB.define("Http", function(...)
local HttpService = game:GetService("HttpService")
local M = { cache = {}, inflight = {}, ttl = 60, stats = { hit = 0, net = 0, fail = 0 } }
local function pickRequest()
return request or http_request or (syn and syn.request) or (http and http.request)
or (fluxus and fluxus.request)
end
function M.once(url, opt)
opt = opt or {}
local req = pickRequest()
local status
if type(req) == "function" then
local ok, res = pcall(req, { Url = url, Method = opt.method or "GET", Headers = opt.headers, Body = opt.body })
if ok and type(res) == "table" then
status = tonumber(res.StatusCode or res.Status)
if status == 200 and type(res.Body) == "string" and #res.Body > 0 then
return res.Body, status
end
end
end
if (opt.method or "GET") == "GET" then
local ok, body = pcall(function() return game:HttpGet(url) end)
if ok and type(body) == "string" and #body > 0 then return body, 200 end
end
return nil, status
end
function M.get(url, opt)
opt = opt or {}
local ttl = (opt.ttl == nil) and M.ttl or opt.ttl
local hit = M.cache[url]
if hit and ttl > 0 and os.clock() - hit.t < ttl then
M.stats.hit += 1
return hit.body
end
local slot = M.inflight[url]
if slot then
local t0 = os.clock()
while slot.busy and os.clock() - t0 < 20 do task.wait() end
return slot.body
end
slot = { busy = true }
M.inflight[url] = slot
local retries = opt.retries or 2
local body, status
for attempt = 1, retries + 1 do
M.stats.net += 1
body, status = M.once(url, opt)
if body then break end
if status == 404 or status == 400 then break end
if attempt <= retries then task.wait((status == 429 and 1.2 or 0.35) * attempt) end
end
if not body then M.stats.fail += 1 end
slot.body, slot.busy = body, false
M.inflight[url] = nil
if body and ttl > 0 then M.cache[url] = { t = os.clock(), body = body } end
return body
end
function M.json(url, opt)
local body = M.get(url, opt)
if not body then return nil end
local ok, d = pcall(function() return HttpService:JSONDecode(body) end)
if ok and type(d) == "table" then return d end
end
function M.urlencode(s) return HttpService:UrlEncode(tostring(s)) end
function M.clear() table.clear(M.cache) end
function M.sweep()
local now = os.clock()
for k, v in pairs(M.cache) do
if now - v.t > math.max(M.ttl, 60) * 3 then M.cache[k] = nil end
end
end
return M
end)
LIB.define("CatalogAPI", function(...)
local Lib = ...
local Http = Lib.require("Http")
local MarketplaceService = game:GetService("MarketplaceService")
local M = { dcache = {} }
local AES
pcall(function() AES = game:GetService("AvatarEditorService") end)
M.AES = AES
M.SUB = {
Hat = 9, Face = 10, Shirt = 12, TShirt = 13, Pants = 14, Head = 15, Gear = 5,
HairAccessory = 20, FaceAccessory = 21, NeckAccessory = 22, ShoulderAccessory = 23,
FrontAccessory = 24, BackAccessory = 25, WaistAccessory = 26,
TShirtAccessory = 58, ShirtAccessory = 59, PantsAccessory = 60, JacketAccessory = 61,
SweaterAccessory = 62, ShortsAccessory = 63, DressSkirtAccessory = 65, DynamicHead = 66,
EyebrowAccessory = 54, EyelashAccessory = 54,
}
function M.categoryParams(types, bundle)
local SUB = M.SUB
if bundle then return "&Category=1&Subcategory=37" end
if types and #types == 1 and types[1] == "Gear" then return "&Category=11&Subcategory=5" end
if not types or #types == 0 then return "" end
if #types == 1 and SUB[types[1]] then return "&Subcategory=" .. SUB[types[1]] end
local hasAcc, hasCloth, hasBody = false, false, false
for _, n in ipairs(types) do
local id = SUB[n]
if id == 9 or (id and id >= 19 and id <= 26) or id == 54 then hasAcc = true
elseif id and ((id >= 12 and id <= 14) or (id >= 58 and id <= 65)) then hasCloth = true
elseif id == 15 or id == 66 or n == "Torso" or n == "LeftArm" or n == "RightArm"
or n == "LeftLeg" or n == "RightLeg" or n == "Head" then hasBody = true
end
end
if hasAcc and not hasCloth and not hasBody then return "&Category=11" end
if hasCloth and not hasAcc and not hasBody then return "&Category=3" end
if hasBody and not hasAcc and not hasCloth then return "&Category=4" end
return ""
end
function M.isLimited(list)
if type(list) ~= "table" then return false end
for _, r in ipairs(list) do
if tostring(r):lower():find("limited", 1, true) then return true end
end
return false
end
function M.search(spec)
local src, kw, cursor = spec.src or {}, spec.kw or "", spec.cursor
local sortCode = (src.sort == "RecentlyCreated") and 3 or (src.sort == "MostFavorited" and 1 or 2)
local url = "https://catalog.roblox.com/v1/search/items/details?Limit=30&SortType=" .. sortCode
if src.agg and (sortCode == 2 or sortCode == 1) then
url = url .. "&SortAggregation=" .. (src.agg == "PastDay" and 1 or src.agg == "PastWeek" and 3 or 4)
end
if src.sales == "Collectibles" then url = url .. "&salesTypeFilter=2" end
if src.filter == "CommunityCreations" or src.ugc then
url = url .. "&Subcategory=40"
elseif src.filter == "Featured" then
url = url .. "&Subcategory=0"
elseif src.filter == "Collectibles" then
url = url .. "&Subcategory=2"
else
url = url .. M.categoryParams(spec.types, spec.bundle)
end
if kw ~= "" then url = url .. "&Keyword=" .. Http.urlencode(kw) .. "&IncludeNotForSale=true" end
if src.creator then url = url .. "&CreatorName=" .. Http.urlencode(src.creator) end
if cursor then url = url .. "&cursor=" .. Http.urlencode(cursor) end
local d = Http.json(url, { ttl = 20 })
if not (d and type(d.data) == "table") then return nil end
local rows = {}
local viralMode = src.agg ~= nil and not src.limited
for _, it in ipairs(d.data) do
if tonumber(it.id) then
local lim = M.isLimited(it.itemRestrictions)
local cid = tonumber(it.creatorTargetId)
local free = (it.priceStatus == "Free" or it.price == 0 or it.price == nil)
local evergreen = viralMode and cid == 1 and free and not lim
local skip = (src.ugc and cid == 1) or (src.limited and not lim) or evergreen
if not skip then
rows[#rows + 1] = {
id = tonumber(it.id), itemType = tostring(it.itemType or "Asset"), name = it.name,
typeId = tonumber(it.assetType), price = it.price, limited = lim or nil,
offsale = (it.priceStatus == "Off Sale" or (it.price == nil and it.priceStatus ~= "Free")) or nil,
}
end
end
end
if viralMode and #rows < 8 and d.nextPageCursor and not cursor then
local s2 = {}
for k, v in pairs(spec) do s2[k] = v end
s2.cursor = d.nextPageCursor
local more, cur2 = M.search(s2)
if more then
for _, r in ipairs(more) do rows[#rows + 1] = r end
return rows, cur2
end
end
return rows, d.nextPageCursor
end
function M.typeId(at)
if typeof(at) == "EnumItem" then return at.Value end
if type(at) == "number" then return at end
if type(at) == "string" then
local ok, e = pcall(function() return Enum.AvatarAssetType[at] end)
if ok and e then return e.Value end
end
end
function M.typeLabel(name)
name = tostring(name or "")
return (name:gsub("(%l)(%u)", "%1 %2"))
end
local function absorb(out, d, itemType)
local i = tonumber(d.Id)
if not i then return end
local tn = (typeof(d.AssetType) == "EnumItem") and d.AssetType.Name or tostring(d.AssetType or "")
local info = {
id = i, itemType = itemType, name = d.Name, creator = d.CreatorName, price = d.Price,
typeId = M.typeId(d.AssetType), typeName = tn,
}
M.dcache[itemType .. i] = info
out[i] = info
end
function M.details(ids, itemType)
itemType = itemType or "Asset"
local out, need = {}, {}
for _, id in ipairs(ids) do
local c = M.dcache[itemType .. id]
if c then out[id] = c else need[#need + 1] = id end
end
if AES and #need > 0 then
local enumT = Enum.AvatarItemType[itemType]
for i = 1, #need, 40 do
local chunk = table.move(need, i, math.min(i + 39, #need), 1, {})
local ok, res = pcall(function() return AES:GetBatchItemDetails(chunk, enumT) end)
if ok and type(res) == "table" then
for _, d in ipairs(res) do absorb(out, d, itemType) end
end
end
end
for _, id in ipairs(need) do
if not out[id] then
local ok, d = pcall(function()
return MarketplaceService:GetProductInfo(id, itemType == "Bundle" and Enum.InfoType.Bundle or Enum.InfoType.Asset)
end)
if ok and type(d) == "table" then
local info = {
id = id, itemType = itemType, name = d.Name, creator = d.Creator and d.Creator.Name,
price = d.PriceInRobux, typeId = tonumber(d.AssetTypeId), typeName = "",
}
M.dcache[itemType .. id] = info
out[id] = info
end
end
end
return out
end
function M.bundleDetails(id)
local arr = Http.json("https://catalog.roblox.com/v1/bundles/details?bundleIds=" .. tostring(id), { ttl = 300 })
return type(arr) == "table" and type(arr[1]) == "table" and arr[1] or nil
end
function M.thumb(id, isBundle, size)
size = size or 150
return ("rbxthumb://type=%s&id=%d&w=%d&h=%d"):format(isBundle and "BundleThumbnail" or "Asset", id, size, size)
end
return M
end)
LIB.define("Rig", function(...)
local Lib = ...
local Players = game:GetService("Players")
local M = {}
M.ANIM = { R6 = "rbxassetid://180435571", R15 = "rbxassetid://507766388" }
local BODY = { "Head", "Torso", "LeftArm", "RightArm", "LeftLeg", "RightLeg" }
local LAYERED = {
TShirt = true, Shirt = true, Pants = true, Jacket = true, Sweater = true, Shorts = true,
DressSkirt = true, LeftShoe = true, RightShoe = true,
}
function M.rigOf(model)
local hum = model and model:FindFirstChildOfClass("Humanoid")
if not hum then return nil end
return hum.RigType == Enum.HumanoidRigType.R6 and "R6" or "R15"
end
local function enumRig(rig) return rig == "R6" and Enum.HumanoidRigType.R6 or Enum.HumanoidRigType.R15 end
function M.describe(model)
local hum = model and model:FindFirstChildOfClass("Humanoid")
local d
if hum then
local ok, r = pcall(function() return hum:GetAppliedDescription() end)
if ok and r then d = r end
end
if not d then
local ok, r = pcall(function() return Players:GetHumanoidDescriptionFromUserId(Players.LocalPlayer.UserId) end)
if ok and r then d = r end
end
return d
end
function M.adapt(desc, rig)
local d = desc:Clone()
if rig == "R6" then
for _, k in ipairs(BODY) do pcall(function() d[k] = 0 end) end
local okG, accs = pcall(function() return d:GetAccessories(true) end)
if okG and type(accs) == "table" then
local keep = {}
for _, a in ipairs(accs) do
local tn = a.AccessoryType and a.AccessoryType.Name
if not (a.IsLayered and LAYERED[tn]) then keep[#keep + 1] = a end
end
pcall(function() d:SetAccessories(keep, true) end)
end
for _, k in ipairs({ "HeightScale", "WidthScale", "DepthScale", "HeadScale", "BodyTypeScale", "ProportionScale" }) do
pcall(function() d[k] = 1 end)
end
end
return d
end
function M.build(desc, rig)
local r = enumRig(rig)
local ok, m = pcall(function() return Players:CreateHumanoidModelFromDescription(desc, r) end)
if ok and m then return m end
ok, m = pcall(function() return Players:CreateHumanoidModelFromDescriptionAsync(desc, r) end)
if ok and m then return m end
end
function M.extras(model, src)
local hum = model:FindFirstChildOfClass("Humanoid")
for _, c in ipairs(src:GetChildren()) do
if c:IsA("Accessory") and c:GetAttribute("INORHub") and hum then
local ok, cl = pcall(function() return c:Clone() end)
if ok and cl then pcall(function() hum:AddAccessory(cl) end) end
elseif c:IsA("Shirt") or c:IsA("Pants") or c:IsA("ShirtGraphic") or c:IsA("BodyColors") then
for _, o in ipairs(model:GetChildren()) do
if o.ClassName == c.ClassName then o:Destroy() end
end
local ok, cl = pcall(function() return c:Clone() end)
if ok and cl then cl.Parent = model end
end
end
end
function M.clean(model)
for _, d in ipairs(model:GetDescendants()) do
if d:IsA("BasePart") then
pcall(function() d.Anchored = false d.LocalTransparencyModifier = 0 end)
elseif d:IsA("LuaSourceContainer") or d:IsA("BillboardGui") or d:IsA("Sound") then
pcall(function() d:Destroy() end)
end
end
local hum = model:FindFirstChildOfClass("Humanoid")
if hum then pcall(function() hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None end) end
end
function M.idle(model, rig)
local hum = model:FindFirstChildOfClass("Humanoid")
if not hum then return nil end
local an = hum:FindFirstChildOfClass("Animator")
if not an then an = Instance.new("Animator") an.Parent = hum end
local a = Instance.new("Animation")
a.AnimationId = M.ANIM[rig or M.rigOf(model) or "R15"]
local ok, tr = pcall(function() return an:LoadAnimation(a) end)
if ok and tr then
pcall(function() tr.Looped = true tr:Play(0) end)
return tr
end
end
function M.itemIds(desc)
local out, seen = {}, {}
local function add(v)
v = tonumber(v)
if v and v > 0 and not seen[v] then seen[v] = true out[#out + 1] = v end
end
if not desc then return out end
for _, k in ipairs({ "Head", "Torso", "LeftArm", "RightArm", "LeftLeg", "RightLeg", "Face",
"Shirt", "Pants", "GraphicTShirt" }) do
local ok, v = pcall(function() return desc[k] end)
if ok then add(v) end
end
local okG, accs = pcall(function() return desc:GetAccessories(true) end)
if okG and type(accs) == "table" then
for _, a in ipairs(accs) do add(a.AssetId) end
end
return out
end
return M
end)
LIB.define("Preview", function(...)
local Lib = ...
local Rig = Lib.require("Rig")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Preview = {}
Preview.__index = Preview
function Preview.new(cfg)
local self = setmetatable({}, Preview)
self.cfg = cfg
self.vp = cfg.vp
self.cam = cfg.cam or self.vp.CurrentCamera
if not self.cam then
local c = Instance.new("Camera")
c.FieldOfView = cfg.fov or 40
c.Parent = self.vp
self.cam = c
end
self.vp.CurrentCamera = self.cam
pcall(function()
self.vp.Ambient = Color3.fromRGB(190, 196, 215)
self.vp.LightColor = Color3.fromRGB(255, 252, 245)
self.vp.LightDirection = Vector3.new(-0.6, -1, -0.8)
end)
self.mode = cfg.mode or "AUTO"
self.yaw, self.pitch, self.zoom = cfg.yaw or 0, 0.08, 1
self.tok, self.rtok, self.conns = 0, 0, {}
return self
end
local function visible(self)
local f = self.cfg.isVisible
if f then return f() end
return true
end
function Preview:source()
local cfg = self.cfg
local s = cfg.getSource and cfg.getSource()
if s and s.Parent then return s end
return cfg.getChar and cfg.getChar() or nil
end
function Preview:nativeRig() return Rig.rigOf(self:source()) or "R15" end
function Preview:activeRig()
if self.mode == "R6" or self.mode == "R15" then return self.mode end
return self:nativeRig()
end
function Preview:getMode() return self.mode end
function Preview:setMode(m)
if m ~= "R6" and m ~= "R15" then m = "AUTO" end
self.mode = m
if self.cfg.onMode then pcall(self.cfg.onMode, m, self:activeRig()) end
self:refresh(0)
end
function Preview:updateCam()
if not (self.cam and self.center) then return end
local base = self.base or 8
local d, c = base * (self.zoom or 1), self.center
if self.faceFocus and self.headPos then
c = self.headPos
d = math.max(3, base * 0.28)
end
self.cam.CFrame = CFrame.lookAt(c + Vector3.new(math.sin(self.yaw) * d, d * self.pitch, -math.cos(self.yaw) * d), c)
end
function Preview:setFace(on)
self.faceFocus = on and true or false
self:updateCam()
end
function Preview:resetView()
self.yaw, self.pitch, self.zoom, self.faceFocus = 0, 0.08, 1, false
self:updateCam()
end
local function safeClone(src)
local flipped = {}
for _, d in ipairs(src:GetDescendants()) do
if not d.Archivable then flipped[#flipped + 1] = d d.Archivable = true end
end
local rootArch = src.Archivable
src.Archivable = true
local ok, cl = pcall(function() return src:Clone() end)
src.Archivable = rootArch
for _, d in ipairs(flipped) do pcall(function() d.Archivable = false end) end
if ok then return cl end
end
function Preview:linkPose(model, src)
local motors = {}
for _, d in ipairs(model:GetDescendants()) do
if d:IsA("Motor6D") and not d:FindFirstAncestorOfClass("Accessory") then motors[#motors + 1] = d end
end
local live = {}
if #motors > 0 then
local function keyOf(m) return m.Name .. "|" .. (m.Part1 and m.Part1.Name or "") end
local map, mapName = {}, {}
for _, d in ipairs(src:GetDescendants()) do
if d:IsA("Motor6D") and not d:FindFirstAncestorOfClass("Accessory") then
map[keyOf(d)] = d
if not mapName[d.Name] then mapName[d.Name] = d end
end
end
for _, m in ipairs(motors) do
local sm = map[keyOf(m)] or mapName[m.Name]
if sm then live[#live + 1] = { m, sm } end
end
end
self.liveSrc = src
self.live = live
end
function Preview:mount(model, src, native, my)
if my ~= self.tok or not (self.vp and self.vp.Parent) then
model:Destroy()
return
end
local old = self.model
model.Name = "PV"
pcall(function() model:PivotTo(CFrame.new(0, 5, 0)) end)
model.Parent = self.vp
if old and old ~= model then old:Destroy() end
self.model = model
if self.anim then pcall(function() self.anim:Stop() end) self.anim = nil end
self.live = nil
local okB, cf, size = pcall(function() return model:GetBoundingBox() end)
if okB and cf then
self.center = cf.Position
local half = math.rad(self.cam.FieldOfView / 2)
self.base = math.max((size.Y / 2) / math.tan(half) + size.Z + 1, 4)
end
local hd = model:FindFirstChild("Head")
self.headPos = (hd and hd:IsA("BasePart")) and hd.Position or nil
if self.cfg.static then
for _, d in ipairs(model:GetDescendants()) do
if d:IsA("Motor6D") then pcall(function() d.Transform = CFrame.new() end) end
end
self.live = nil
elseif native then
self:linkPose(model, src)
else
self.anim = Rig.idle(model)
end
self:updateCam()
self.lastBuild = os.clock()
end
function Preview:buildClone(src, my)
local clone = safeClone(src)
if not clone then return end
Rig.clean(clone)
self:mount(clone, src, true, my)
end
function Preview:buildDescribed(src, rig, my)
local base = Rig.describe(src)
if not base then return end
local ad = Rig.adapt(base, rig)
local model = Rig.build(ad, rig)
pcall(function() ad:Destroy() base:Destroy() end)
if not model then return end
if my ~= self.tok then model:Destroy() return end
Rig.extras(model, src)
Rig.clean(model)
self:mount(model, src, false, my)
end
function Preview:build()
local src = self:source()
if not (self.vp and self.vp.Parent and src) then return end
if not visible(self) then return end
self.tok += 1
local my = self.tok
local want, native = self:activeRig(), Rig.rigOf(src)
if native == nil or want == native then
self:buildClone(src, my)
else
task.spawn(function() pcall(self.buildDescribed, self, src, want, my) end)
end
end
function Preview:refresh(delay)
if not visible(self) then return end
self.rtok += 1
local my = self.rtok
task.delay(delay or self.cfg.delay or 0.12, function()
if my == self.rtok and visible(self) then pcall(self.build, self) end
end)
end
function Preview:markDirty() self.dirty = os.clock() end
function Preview:step()
local lv = self.live
if not lv then return end
for i = #lv, 1, -1 do
local p = lv[i]
if p[1].Parent and p[2].Parent then
p[1].Transform = p[2].Transform
else
table.remove(lv, i)
end
end
if #lv < 3 and self.model and self.liveSrc and self.liveSrc.Parent then
local now = os.clock()
if not self._relinkAt or now - self._relinkAt > 0.8 then
self._relinkAt = now
pcall(function() self:linkPose(self.model, self.liveSrc) end)
end
end
end
function Preview:signature(src)
local t, n = {}, 0
for _, c in ipairs(src:GetChildren()) do
n = n + 1
local k = c.ClassName .. ":" .. c.Name
if c:IsA("Shirt") then k = k .. c.ShirtTemplate
elseif c:IsA("Pants") then k = k .. c.PantsTemplate
elseif c:IsA("ShirtGraphic") then k = k .. c.Graphic
elseif c:IsA("BodyColors") then
k = k .. tostring(c.HeadColor3) .. tostring(c.TorsoColor3) .. tostring(c.LeftArmColor3)
.. tostring(c.RightArmColor3) .. tostring(c.LeftLegColor3) .. tostring(c.RightLegColor3)
elseif c:IsA("MeshPart") then k = k .. c.MeshId .. tostring(c.Color) .. c.TextureID
elseif c:IsA("BasePart") then k = k .. tostring(c.Color)
elseif c:IsA("Accessory") then
local h = c:FindFirstChild("Handle")
if h then k = k .. (h:IsA("MeshPart") and h.MeshId or "") .. tostring(h.Transparency) end
end
t[n] = k
end
local head = src:FindFirstChild("Head")
local face = head and head:FindFirstChildOfClass("Decal")
if face then t[n + 1] = face.Texture end
return table.concat(t, "|")
end
function Preview:watchSrc(src)
for _, cn in ipairs(self.wconns or {}) do cn:Disconnect() end
self.wconns, self.watched = {}, src
if not src then return end
local function ping(d)
if d:IsA("Accessory") or d:IsA("Clothing") or d:IsA("ShirtGraphic") or d:IsA("BodyColors")
or d:IsA("CharacterMesh") or d:IsA("WrapLayer") or (d:IsA("BasePart") and d.Parent == src) then
if visible(self) then self.dirty = os.clock() end
end
end
self.wconns[1] = src.DescendantAdded:Connect(ping)
self.wconns[2] = src.DescendantRemoving:Connect(ping)
end
function Preview:start()
if self.running then return self end
self.running = true
local acc, sacc = 0, 0
local cfg = self.cfg
self.hb = RunService.Heartbeat:Connect(function(dt)
if not visible(self) then return end
acc = acc + dt
if acc >= 1 / (tonumber(cfg.hz) or 24) then
acc = 0
if not cfg.static then pcall(self.step, self) end
end
sacc = sacc + dt
if sacc >= (tonumber(cfg.watch) or 0.35) then
sacc = 0
local src = self:source()
if src ~= self.watched then
self:watchSrc(src)
self.dirty = os.clock()
end
if src then
local ok, s = pcall(self.signature, self, src)
if ok and s ~= self.sig then
if self.sig ~= nil then self.dirty = os.clock() end
self.sig = s
end
if cfg.autoBuild and not self.model and not self.dirty
and os.clock() - (self.tryAt or -1e9) > 1.5 then
self.tryAt = os.clock()
self.dirty = os.clock()
end
end
end
if self.dirty and os.clock() - self.dirty > (tonumber(cfg.debounce) or 0.2) then
if os.clock() - (self.lastBuild or -1e9) >= (tonumber(cfg.minGap) or 0) then
self.dirty = nil
pcall(self.build, self)
end
end
end)
if cfg.track then cfg.track(self.hb) end
if cfg.input ~= false then self:bindInput() end
return self
end
function Preview:bindInput()
local vp = self.vp
local function pressing(i)
return i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch
end
local c = self.conns
c[#c + 1] = vp.InputBegan:Connect(function(i)
if pressing(i) then
self.drag, self.lastX = i, i.Position.X
if i.UserInputType == Enum.UserInputType.Touch then self.touches = (self.touches or 0) + 1 end
end
end)
c[#c + 1] = UserInputService.InputChanged:Connect(function(i)
if self.drag == i or (self.drag and i.UserInputType == Enum.UserInputType.MouseMovement) then
local x = i.Position.X
self.yaw = self.yaw - (x - (self.lastX or x)) * 0.012
self.lastX = x
self:updateCam()
end
end)
c[#c + 1] = UserInputService.InputEnded:Connect(function(i)
if self.drag and pressing(i) then self.drag = nil end
if i.UserInputType == Enum.UserInputType.Touch then self.touches = math.max(0, (self.touches or 0) - 1) end
end)
pcall(function()
c[#c + 1] = vp.MouseWheelForward:Connect(function()
self.zoom = math.clamp(self.zoom * 0.9, 0.5, 1.8) self:updateCam()
end)
c[#c + 1] = vp.MouseWheelBackward:Connect(function()
self.zoom = math.clamp(self.zoom * 1.1, 0.5, 1.8) self:updateCam()
end)
end)
pcall(function()
c[#c + 1] = UserInputService.TouchPinch:Connect(function(_, scale, _, state)
if (self.touches or 0) < 1 then return end
if state == Enum.UserInputState.Begin then self.zoom0 = self.zoom end
if self.zoom0 then
self.zoom = math.clamp(self.zoom0 / math.max(scale, 0.1), 0.5, 1.8)
self:updateCam()
end
end)
end)
if self.cfg.track then for _, cn in ipairs(c) do self.cfg.track(cn) end end
end
function Preview:stop()
self.tok = self.tok + 1
self.rtok = self.rtok + 1
self.dirty, self.live, self.sig = nil, nil, nil
if self.anim then pcall(function() self.anim:Stop() end) self.anim = nil end
if self.model then pcall(function() self.model:Destroy() end) self.model = nil end
end
function Preview:destroy()
self:stop()
if self.hb then self.hb:Disconnect() self.hb = nil end
for _, cn in ipairs(self.conns) do cn:Disconnect() end
for _, cn in ipairs(self.wconns or {}) do cn:Disconnect() end
self.conns, self.wconns, self.running = {}, {}, false
end
return Preview
end)
LIB.define("BundleKit", function(...)
local Lib = ...
local API = Lib.require("CatalogAPI")
local Players = game:GetService("Players")
local M = { cache = {} }
local BODY_PROPS = { Head = true, Torso = true, LeftArm = true, RightArm = true, LeftLeg = true, RightLeg = true }
M.BODY_PROPS = BODY_PROPS
local COLOR_KEYS = { "HeadColor", "TorsoColor", "LeftArmColor", "RightArmColor", "LeftLegColor", "RightLegColor" }
local SCALE_KEYS = { "HeightScale", "WidthScale", "DepthScale", "HeadScale", "BodyTypeScale", "ProportionScale" }
local GRAY = { 163 / 255, 162 / 255, 165 / 255 }
local function isGray(c)
return math.abs(c.R - GRAY[1]) < 0.02 and math.abs(c.G - GRAY[2]) < 0.02 and math.abs(c.B - GRAY[3]) < 0.02
end
local function readItems(list)
local ids, outfit = {}, nil
if type(list) ~= "table" then return ids, outfit end
for _, it in ipairs(list) do
local ty = tostring(it.Type or it.type or it.ItemType or "Asset")
local iid = tonumber(it.Id or it.id)
if iid then
if ty == "Asset" then ids[#ids + 1] = iid
elseif ty == "UserOutfit" then outfit = iid end
end
end
return ids, outfit
end
function M.expand(id)
local c = M.cache[id]
if c then return c.ids, c.name, c.outfit, c.bundleType end
local ids, outfit, name, btype = {}, nil, nil, nil
local AES = API.AES
if AES then
for attempt = 1, 3 do
local ok, d = pcall(function() return AES:GetItemDetails(id, Enum.AvatarItemType.Bundle) end)
if ok and type(d) == "table" then
name = d.Name
btype = d.BundleType
ids, outfit = readItems(d.BundledItems or d.bundledItems or d.Items)
break
end
if attempt < 3 then task.wait(0.3) end
end
end
if #ids == 0 and not outfit then
local b0 = API.bundleDetails(id)
if b0 then
name = name or b0.name
btype = btype or b0.bundleType
ids, outfit = readItems(b0.bundledItems)
end
end
if #ids > 0 or outfit then M.cache[id] = { ids = ids, name = name, outfit = outfit, bundleType = btype } end
return ids, name, outfit, btype
end
function M.collect(id, propType, nameHint, rig, opts)
opts = opts or {}
local ids, bname, outfit = M.expand(id)
local B = {
name = nameHint or bname or "Bundle", assets = {}, outfit = outfit, accEntry = {},
dropped = 0, r15Only = false, rig = rig or "R15",
}
local seen = {}
local function add(v, hint)
local n = tonumber(v)
if n and n > 0 and not seen[n] then
seen[n] = true
B.assets[#B.assets + 1] = { id = n, hint = hint }
end
end
local function addIds() for _, aid in ipairs(ids or {}) do add(aid) end end
if opts.idsFirst then addIds() end
if outfit then
local okD, desc = pcall(function() return Players:GetHumanoidDescriptionFromOutfitId(outfit) end)
if okD and desc then
local hasBody = false
for prop, tid in pairs(propType or {}) do
local okP, v = pcall(function() return desc[prop] end)
if okP and tonumber(v) and tonumber(v) > 0 then
if BODY_PROPS[prop] then hasBody = true end
add(v, tid)
end
end
B.r15Only = hasBody
local okG, accs = pcall(function() return desc:GetAccessories(true) end)
if okG and type(accs) == "table" then
for _, a in ipairs(accs) do
if not (B.rig == "R6" and a.IsLayered) then
add(a.AssetId)
B.accEntry[tonumber(a.AssetId)] = a
else
B.dropped += 1
end
end
end
if B.rig ~= "R6" then B.desc = desc end
do
local colors = {}
for _, k in ipairs(COLOR_KEYS) do
local okC, v = pcall(function() return desc[k] end)
if okC and typeof(v) == "Color3" and not isGray(v) then colors[k] = v end
end
local scale = {}
for _, k in ipairs(SCALE_KEYS) do
local okS, v = pcall(function() return desc[k] end)
if okS and type(v) == "number" then scale[k] = v end
end
B.colors = colors
if B.rig ~= "R6" then B.scale = scale end
end
end
end
if not opts.idsFirst then addIds() end
return B
end
function M.note(B)
if B.dropped and B.dropped > 0 then
return (" (%d pakaian berlapis khusus R15 dilewati - karakter R6)"):format(B.dropped)
end
return ""
end
return M
end)
LIB.define("InspectSync", function(...)
local Lib = ...
local API = Lib.require("CatalogAPI")
local Rig = Lib.require("Rig")
local Players = game:GetService("Players")
local Player = Players.LocalPlayer
local M = { active = false, menus = {}, cards = {}, conns = {}, cfg = {}, items = {}, version = 0, rtok = 0, debug = false }
local CoreGui
pcall(function() CoreGui = game:GetService("CoreGui") end)
pcall(function() if getgenv and getgenv().KATALOG_DEBUG then M.debug = true end end)
local function log(...)
if M.debug then warn("[KATALOG:Inspect]", ...) end
end
local function guiChildren(c)
local out = {}
for _, k in ipairs(c:GetChildren()) do
if k:IsA("GuiObject") then out[#out + 1] = k end
end
return out
end
local function isImg(o) return o:IsA("ImageLabel") or o:IsA("ImageButton") end
local function isTxt(o) return o:IsA("TextLabel") or o:IsA("TextButton") end
local function rowLike(k)
local img, txt = false, false
for _, d in ipairs(k:GetDescendants()) do
if isImg(d) then img = true elseif isTxt(d) and d.Text ~= "" then txt = true end
if img and txt then return true end
end
return false
end
local function mentions(root, name)
for _, d in ipairs(root:GetDescendants()) do
if isTxt(d) and d.Text ~= "" and d.Text:find(name, 1, true) then return true end
end
return false
end
local function findContainer(lbl)
local p = lbl.Parent
for _ = 1, 8 do
if not p then return nil end
local best, bestN
for _, d in ipairs(p:GetDescendants()) do
if d:IsA("GuiObject") and (d:FindFirstChildOfClass("UIListLayout") or d:FindFirstChildOfClass("UIGridLayout")) then
local kids = guiChildren(d)
if #kids >= 2 then
local good = 0
for _, k in ipairs(kids) do
if rowLike(k) then good = good + 1 end
end
if good >= 2 and (not bestN or good > bestN) then best, bestN = d, good end
end
end
end
if best then return best end
if p:IsA("LayerCollector") then return nil end
p = p.Parent
end
end
local DOTS = { ["·"] = true, ["•"] = true, ["-"] = true, ["|"] = true }
local function analyze(tpl)
local desc = tpl:GetDescendants()
local texts, images = {}, {}
for i, d in ipairs(desc) do
if isTxt(d) and d.Text ~= "" and d.AbsoluteSize.X > 0 then
texts[#texts + 1] = { i = i, o = d, y = d.AbsolutePosition.Y, x = d.AbsolutePosition.X }
elseif isImg(d) and d.AbsoluteSize.X > 0 then
images[#images + 1] = { i = i, o = d, a = d.AbsoluteSize.X * d.AbsoluteSize.Y }
end
end
if #texts == 0 or #images == 0 then return nil end
table.sort(texts, function(a, b)
if a.y ~= b.y then return a.y < b.y end
return a.x < b.x
end)
local lines = {}
for _, t in ipairs(texts) do
local last = lines[#lines]
local tol = math.max(6, t.o.AbsoluteSize.Y * 0.5)
if last and math.abs(last.y - t.y) <= tol then
last[#last + 1] = t
else
lines[#lines + 1] = { t, y = t.y }
end
end
local function realOf(line)
local r = {}
if line then
for _, t in ipairs(line) do
if not DOTS[t.o.Text] then r[#r + 1] = t end
end
table.sort(r, function(a, b) return a.x < b.x end)
end
return r
end
local l1, l2 = realOf(lines[1]), realOf(lines[2])
local roles = { badges = {} }
local combo
if #l1 == 1 then
local tx = l1[1].o.Text
if tx:find("\194\183", 1, true) or tx:find("\226\128\162", 1, true) then combo = l1[1].i end
end
if combo or #l1 >= 2 then
roles.layout = "B"
if combo then roles.combo = combo else roles.type, roles.creator = l1[1].i, l1[#l1].i end
if #l2 >= 2 then
roles.cat, roles.name = l2[1].i, l2[#l2].i
elseif #l2 == 1 then
roles.name = l2[1].i
end
else
roles.layout = "A"
roles.name = lines[1][1].i
if #l2 >= 2 then
roles.type, roles.creator = l2[1].i, l2[#l2].i
elseif #l2 == 1 then
roles.creator = l2[1].i
end
end
table.sort(images, function(a, b) return a.a > b.a end)
roles.thumb = images[1].i
for k = 2, #images do
local im = images[k].o
if im.AbsoluteSize.X <= 34 and im.AbsoluteSize.Y <= 34 then roles.badges[#roles.badges + 1] = images[k].i end
end
return roles
end
local function esc(o, s)
s = tostring(s or "")
local rich = false
pcall(function() rich = o.RichText end)
if rich then s = s:gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;") end
return s
end
local function categoryOf(it)
local t = tostring(it.typeName or ""):lower()
if t:find("shirt") or t:find("pants") or t:find("jacket") or t:find("sweater")
or t:find("shorts") or t:find("skirt") or t:find("dress") then return "Clothing" end
if t:find("head") or t:find("face") or t:find("torso") or t:find("arm") or t:find("leg")
or t:find("body") or t:find("skin") then return "Body" end
return "Accessory"
end
local function fill(row, tplDesc, roles, it)
local d = row:GetDescendants()
local function at(i) return i and d[i] or nil end
local n = at(roles.name)
if n then n.Text = esc(n, it.name) end
local cr, ty = at(roles.creator), at(roles.type)
if cr then cr.Text = esc(cr, it.creator or "Roblox") end
if ty then ty.Text = esc(ty, it.typeName or "") end
local cb, ct = at(roles.combo), at(roles.cat)
if cb then
local tn = (it.typeName and it.typeName ~= "") and it.typeName or "Item"
cb.Text = esc(cb, tn .. " \194\183 " .. (it.creator or "Roblox"))
end
if ct then ct.Text = esc(ct, categoryOf(it)) end
local th = at(roles.thumb)
if th then
pcall(function()
th.Image = API.thumb(it.id, false, 150)
th.ImageRectOffset, th.ImageRectSize = Vector2.zero, Vector2.zero
end)
end
for _, bi in ipairs(roles.badges) do
local b = at(bi)
if b then b.Visible = false end
end
end
local function clearRows(menu)
for _, r in ipairs(menu.rows) do pcall(function() r:Destroy() end) end
menu.rows = {}
end
local function restore(menu)
clearRows(menu)
for k, v in pairs(menu.hidden) do
if k.Parent then pcall(function() k.Visible = v end) end
end
menu.hidden = {}
if menu.total and menu.total.Parent then menu.total.Text = menu.text0 end
end
local function sync(menu)
local c = menu.container
if not (c and c.Parent and menu.tpl and menu.tpl.Parent) then return false end
clearRows(menu)
local items = M.items
if #items == 0 then
restore(menu)
menu.version, menu.count = M.version, #guiChildren(c)
return true
end
local replace = (M.cfg.mode or "REPLACE") == "REPLACE"
for _, k in ipairs(guiChildren(c)) do
if replace and rowLike(k) and not k.Name:find("^~INOR_") then
if menu.hidden[k] == nil then menu.hidden[k] = k.Visible end
k.Visible = false
end
end
local tplDesc = menu.tpl:GetDescendants()
for i, it in ipairs(items) do
local ok, row = pcall(function() return menu.tpl:Clone() end)
if ok and row then
row.Name = ("~INOR_%03d"):format(i)
row.LayoutOrder = (replace and i or (100000 + i))
row.Visible = true
pcall(function() row:SetAttribute("INORInj", true) end)
pcall(fill, row, tplDesc, menu.roles, it)
row.Parent = c
menu.rows[#menu.rows + 1] = row
end
end
local total = replace and #items or (menu.baseN + #items)
if menu.total and menu.total.Parent then
menu.total.Text = (menu.text0:gsub("%d+", tostring(total), 1))
end
menu.version, menu.count = M.version, #guiChildren(c)
return true
end
local bindProfilePic
local function bindMenu(lbl, n, tries)
tries = tries or 1
if not (M.active and lbl.Parent) then return end
local mine, p = false, lbl.Parent
local myNames = { Player.Name }
if Player.DisplayName and Player.DisplayName ~= "" then
myNames[#myNames + 1] = Player.DisplayName
end
for _ = 1, 6 do
if not p then break end
for _, nm in ipairs(myNames) do
if mentions(p, nm) then mine = true break end
end
if mine then break end
if p:IsA("LayerCollector") then break end
p = p.Parent
end
if not mine then
if tries < 25 then task.delay(0.12, function() pcall(bindMenu, lbl, n, tries + 1) end) end
return
end
local c = findContainer(lbl)
local tpl, roles
if c then
for _, k in ipairs(guiChildren(c)) do
if rowLike(k) and not k:GetAttribute("INORInj") and not k.Name:find("^~INOR_") then
tpl = k
break
end
end
if tpl then roles = analyze(tpl) end
end
if not (c and tpl and roles) then
if tries < 25 then task.delay(0.12, function() pcall(bindMenu, lbl, n, tries + 1) end) end
return
end
if M.menus[c] then
local m = M.menus[c]
if m.total ~= lbl then m.total, m.text0 = lbl, lbl.Text end
if M.cfg.pic ~= false and not (m.pic and m.pic.vp and m.pic.vp.Parent) then
task.spawn(function() pcall(bindProfilePic, m, 4) end)
end
return
end
local menu = {
container = c, tpl = tpl, roles = roles, total = lbl, text0 = lbl.Text, baseN = n,
rows = {}, hidden = {}, version = -1, count = 0,
}
M.menus[c] = menu
log("menu terdeteksi:", c:GetFullName(), "baris:", #guiChildren(c))
task.spawn(function()
if M.sig == nil then
M.refresh()
task.wait(0.35)
end
if M.menus[c] then pcall(sync, menu) end
if M.menus[c] then pcall(bindProfilePic, menu) end
end)
end
local function isLayer(o)
return o:IsA("ImageLabel") or o:IsA("ImageButton") or o:IsA("ViewportFrame")
end
local function otherNames()
local mine = { [Player.Name:lower()] = true }
if Player.DisplayName and Player.DisplayName ~= "" then mine[Player.DisplayName:lower()] = true end
local set = {}
for _, pl in ipairs(Players:GetPlayers()) do
if pl ~= Player then
for _, s in ipairs({ pl.Name, "@" .. pl.Name, pl.DisplayName, "@" .. pl.DisplayName }) do
local l = tostring(s):lower()
local bare = l:gsub("^@", "")
if l ~= "" and not mine[l] and not mine[bare] then set[l] = true end
end
end
end
return set
end
local function isOtherText(t, others)
if others[t] then return true end
local base = t:gsub("%.%.%.$", ""):gsub("\226\128\166$", "")
if base ~= t and #base >= 3 then
for k in pairs(others) do
if k:sub(1, #base) == base then return true end
end
end
return false
end
local function layerOfOther(layers)
for _, d in ipairs(layers) do
if d:IsA("ImageLabel") or d:IsA("ImageButton") then
local im = tostring(d.Image)
for _, pl in ipairs(Players:GetPlayers()) do
if pl ~= Player and (im:find("id=" .. pl.UserId .. "&", 1, true) or im:find("id=" .. pl.UserId .. "$")
or im:find("userId=" .. pl.UserId, 1, true) or im:find("/" .. pl.UserId .. "/", 1, true)) then
return true
end
end
end
end
return false
end
local function hasText(root, pred)
for _, d in ipairs(root:GetDescendants()) do
if isTxt(d) then
local t = d.Text
if t ~= "" and #t < 100 and pred(t:lower()) then return true end
end
end
return false
end
local function layersIn(root, lbl, minY)
local out = {}
local rs = root:IsA("GuiObject") and root.AbsoluteSize or nil
for _, d in ipairs(root:GetDescendants()) do
if isLayer(d) and d.Name ~= "INOR_PV" and not d:FindFirstAncestor("INOR_PV") then
local s = d.AbsoluteSize
if s.Y >= minY and not d:IsAncestorOf(lbl)
and not (rs and rs.X > 0 and s.X >= rs.X * 0.98 and s.Y >= rs.Y * 0.98) then
out[#out + 1] = d
end
end
end
return out
end
local function findCard(lbl)
local others = otherNames()
local uname = Player.Name:lower()
local dname = (Player.DisplayName or ""):lower()
local function mineText(t)
return t == uname or t == "@" .. uname or t == "you"
or (dname ~= "" and (t == dname or t == "@" .. dname))
or t:sub(1, 1) == "@"
end
local function otherText(t) return isOtherText(t, others) end
for _, minY in ipairs({ 90, 55 }) do
local p = lbl.Parent
for _ = 1, 7 do
if not p then break end
if hasText(p, otherText) then break end
local layers = layersIn(p, lbl, minY)
if #layers > 0 then
if not hasText(p, mineText) then return nil, "foreign" end
if layerOfOther(layers) then return nil, "foreign" end
return p, layers
end
if p:IsA("LayerCollector") then break end
p = p.Parent
end
end
return nil, "retry"
end
local function pickMain(layers)
local best, ba = nil, -1
for _, d in ipairs(layers) do
local s = d.AbsoluteSize
local a = s.X * s.Y
if a > ba then best, ba = d, a end
end
return best
end
local function guardLayer(cd, o)
for _, g in ipairs(cd.guards) do
if g.o == o then return end
end
local g = { o = o, isVP = o:IsA("ViewportFrame"), conns = {} }
cd.guards[#cd.guards + 1] = g
if g.isVP then
g.vis = o.Visible
else
g.t, g.img = o.ImageTransparency, o.Image
end
g.apply = function()
if not (cd.alive and o.Parent) then return end
if g.isVP then
if o.Visible then
g.vis = true
o.Visible = false
end
else
if o.ImageTransparency < 1 then
g.t = o.ImageTransparency
o.ImageTransparency = 1
end
if o.Image ~= "" then
g.img = o.Image
o.Image = ""
end
end
end
if g.isVP then
g.conns[1] = o:GetPropertyChangedSignal("Visible"):Connect(g.apply)
else
g.conns[1] = o:GetPropertyChangedSignal("ImageTransparency"):Connect(g.apply)
g.conns[2] = o:GetPropertyChangedSignal("Image"):Connect(g.apply)
end
g.apply()
end
local function restoreLayer(g)
for _, cn in ipairs(g.conns) do pcall(function() cn:Disconnect() end) end
g.conns = {}
local o = g.o
if o and o.Parent then
pcall(function()
if g.isVP then
o.Visible = g.vis ~= false
else
o.ImageTransparency = g.t
o.Image = g.img
end
end)
end
end
local function detachCard(cd)
cd.alive = false
for _, cn in ipairs(cd.conns or {}) do pcall(function() cn:Disconnect() end) end
cd.conns = {}
pcall(function() if cd.prev then cd.prev:destroy() end end)
pcall(function() if cd.vp then cd.vp:Destroy() end end)
for _, g in ipairs(cd.guards or {}) do restoreLayer(g) end
cd.guards = {}
end
local function attachPreview(img, tag, extra)
if not (img and img.Parent) then return nil end
extra = extra or {}
local root = extra.root
for _, cd in ipairs(M.cards) do
if cd.alive and (cd.img == img or (root and cd.root == root)) then
return cd
end
end
local Preview = Lib.require("Preview")
local isVP = img:IsA("ViewportFrame")
local host = isVP and img.Parent or img
if not host then return nil end
for _, ch in ipairs(host:GetChildren()) do
if ch.Name == "INOR_PV" then pcall(function() ch:Destroy() end) end
end
if root then
for _, d in ipairs(root:GetDescendants()) do
if d.Name == "INOR_PV" and d:IsA("ViewportFrame") then pcall(function() d:Destroy() end) end
end
end
local vp = Instance.new("ViewportFrame")
vp.Name = "INOR_PV"
vp.BackgroundTransparency = 1
vp.BackgroundColor3 = Color3.fromRGB(16, 18, 27)
vp.ClipsDescendants = true
vp.ZIndex = math.max(img.ZIndex + 2, 10)
if isVP then
vp.AnchorPoint = img.AnchorPoint
vp.Position = img.Position
vp.Size = img.Size
vp.LayoutOrder = img.LayoutOrder
else
vp.Size = UDim2.fromScale(1, 1)
vp.Position = UDim2.fromScale(0, 0)
end
vp.Parent = host
local cd = {
img = img, vp = vp, isVP = isVP, tag = tag, root = root, alive = true, guards = {}, conns = {},
}
guardLayer(cd, img)
for _, o in ipairs(extra.others or {}) do
if o ~= img and not o:IsAncestorOf(img) then guardLayer(cd, o) end
end
if root then
cd.conns[#cd.conns + 1] = root.DescendantAdded:Connect(function(d)
if not (cd.alive and isLayer(d)) or d.Name == "INOR_PV" then return end
task.delay(0.25, function()
if not (cd.alive and d.Parent) then return end
if d == img or d:IsDescendantOf(vp) or d:IsAncestorOf(img) then return end
if extra.lbl and d:IsAncestorOf(extra.lbl) then return end
local okS, big = pcall(function()
local s = d.AbsoluteSize
if s.Y < math.max(55, img.AbsoluteSize.Y * 0.35) then return false end
local r = root.AbsoluteSize
return not (s.X >= r.X * 0.98 and s.Y >= r.Y * 0.98)
end)
if okS and big then guardLayer(cd, d) end
end)
end)
end
cd.prev = Preview.new({
vp = vp,
getChar = function() return Lib.UTIL.char() end,
getSource = function() return (M.cfg.getSource and M.cfg.getSource()) or Lib.UTIL.char() end,
isVisible = function() return vp.Parent ~= nil and vp.AbsoluteSize.Y > 0 end,
input = false, hz = 12, watch = 0.25, debounce = 0.1,
mode = "AUTO",
static = M.cfg.static ~= false,
minGap = 0.6,
autoBuild = true,
})
cd.prev:start()
cd.conns[#cd.conns + 1] = vp:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
if cd.alive and vp.AbsoluteSize.Y > 0 and not cd.prev.model then cd.prev:refresh(0) end
end)
cd.prev:refresh(0)
cd.guard = task.spawn(function()
while cd.alive and cd.vp and cd.vp.Parent and M.active do
for _, g in ipairs(cd.guards) do pcall(g.apply) end
task.wait(1)
end
end)
M.cards[#M.cards + 1] = cd
log("preview 3D terpasang (" .. tostring(tag) .. "):", img:GetFullName())
return cd
end
local function bindCard(lbl, tries)
if not M.cfg.card then return end
tries = tries or 1
if not (M.active and lbl.Parent) then return end
for _, cd in ipairs(M.cards) do
if cd.alive and cd.root and cd.root.Parent and cd.root:IsAncestorOf(lbl) then return end
end
local root, layers = findCard(lbl)
if not root then
if layers == "retry" and tries < 40 then
task.delay(tries <= 15 and 0 or 0.1, function() pcall(bindCard, lbl, tries + 1) end)
end
return
end
local main = pickMain(layers)
if not main then return end
local others = {}
for _, o in ipairs(layers) do
if o ~= main and not o:IsAncestorOf(main) then others[#others + 1] = o end
end
attachPreview(main, "kartu", { root = root, lbl = lbl, others = others })
end
local function findProfilePic(menu)
local c, lbl = menu.container, menu.total
if not (c and lbl and lbl.Parent) then return nil end
local gui = lbl:FindFirstAncestorWhichIsA("LayerCollector")
local sw = (gui and gui.AbsoluteSize.X > 0) and gui.AbsoluteSize.X or 1280
local sh = (gui and gui.AbsoluteSize.Y > 0) and gui.AbsoluteSize.Y or 720
local p = lbl.Parent
for _ = 1, 8 do
if not p then return nil end
local best, bestScore
for _, d in ipairs(p:GetDescendants()) do
if (isImg(d) or d:IsA("ViewportFrame")) and d.Name ~= "INOR_PV"
and not d:IsDescendantOf(c) and not d:FindFirstAncestor("INOR_PV") then
local s = d.AbsoluteSize
if d.Visible and s.X >= 60 and s.Y >= 60 and s.X <= sw * 0.55 and s.Y <= sh * 0.85
and s.X <= s.Y * 3 and s.Y <= s.X * 4 then
local score = s.X * s.Y
if d:IsA("ViewportFrame") then
score = score * 2
else
local im = tostring(d.Image):lower()
if im:find("thumb", 1, true) or im:find("avatar", 1, true) or im:find("headshot", 1, true) then
score = score * 3
end
end
if not bestScore or score > bestScore then best, bestScore = d, score end
end
end
end
if best then return best end
if p:IsA("LayerCollector") then return nil end
p = p.Parent
end
end
bindProfilePic = function(menu, tries)
if not (M.active and M.cfg.pic ~= false) then return end
if not (menu and menu.container and menu.container.Parent) then return end
tries = tries or 1
local img = findProfilePic(menu)
if not img then
if tries < 30 then task.delay(0.12, function() pcall(bindProfilePic, menu, tries + 1) end) end
return
end
menu.pic = attachPreview(img, "profil")
end
local function collectIds()
local ids, seen = {}, {}
local function add(v)
v = tonumber(v)
if v and v > 0 and not seen[v] then
seen[v] = true
ids[#ids + 1] = v
end
end
if M.cfg.getExtra then
local ok, extra = pcall(M.cfg.getExtra)
if ok and type(extra) == "table" then
for _, id in ipairs(extra) do add(id) end
end
end
local src = (M.cfg.getSource and M.cfg.getSource()) or Lib.UTIL.char()
if src then
local d = Rig.describe(src)
if d then
for _, id in ipairs(Rig.itemIds(d)) do add(id) end
pcall(function() d:Destroy() end)
end
for _, inst in ipairs(src:GetDescendants()) do
if inst:IsA("Accessory") then
local aid = inst:GetAttribute("AssetId") or inst:GetAttribute("INOR_AssetId")
add(aid)
local fromName = tostring(inst.Name):match("(%d%d%d%d%d+)$")
add(fromName)
elseif inst:IsA("Shirt") or inst:IsA("Pants") or inst:IsA("ShirtGraphic") then
local tpl = inst:IsA("Shirt") and inst.ShirtTemplate
or inst:IsA("Pants") and inst.PantsTemplate
or inst.Graphic
add(tostring(tpl or ""):match("%d+"))
end
end
end
return ids
end
function M.refresh()
M.rtok = M.rtok + 1
local my = M.rtok
for _, cd in ipairs(M.cards) do pcall(function() cd.prev:markDirty() end) end
task.spawn(function()
local ok, ids = pcall(collectIds)
if not ok then return end
local det = API.details(ids, "Asset")
if my ~= M.rtok then return end
local items = {}
for _, id in ipairs(ids) do
local d = det[id]
items[#items + 1] = {
id = id, name = (d and d.name) or ("Item " .. id), creator = d and d.creator,
typeName = (d and d.typeName and d.typeName ~= "") and API.typeLabel(d.typeName) or nil,
}
end
M.items = items
M.sig = table.concat(ids, ",")
M.version = M.version + 1
end)
end
local function examine(d)
if not (M.active and d.Parent) then return end
local t = d.Text
if t == "" or #t > 100 then return end
local uname = Player.Name
local dname = Player.DisplayName
if t == "@" .. uname or t == uname
or (dname and dname ~= "" and (t == dname or t == "@" .. dname))
or t:lower() == "you" then
bindCard(d)
return
end
if t:sub(1, 1) == "@" and M.cfg.card and not isOtherText(t:lower(), otherNames()) then
bindCard(d)
return
end
local n = t:match("%((%d+)%s+[Ii]tems?%)") or t:match("%((%d+)%s+%S+%)") or t:match("^(%d+)%s+[Ii]tems?")
if n then bindMenu(d, tonumber(n)) end
end
function M.reapply()
for i = #M.cards, 1, -1 do
detachCard(M.cards[i])
table.remove(M.cards, i)
end
for _, menu in pairs(M.menus) do
menu.pic, menu.picT = nil, nil
end
M.refresh()
end
function M.start(cfg)
M.cfg = cfg or M.cfg or {}
if M.active then M.reapply() return true end
if not CoreGui then return false end
M.active = true
M.conns[1] = CoreGui.DescendantAdded:Connect(function(d)
if d:IsA("TextLabel") then
task.defer(function() pcall(examine, d) end)
if d.Text == "" then
local cn
cn = d:GetPropertyChangedSignal("Text"):Connect(function()
if d.Text ~= "" then
cn:Disconnect()
pcall(examine, d)
end
end)
task.delay(3, function() cn:Disconnect() end)
task.delay(0.4, function() pcall(examine, d) end)
end
end
end)
task.spawn(function()
local n = 0
for _, d in ipairs(CoreGui:GetDescendants()) do
if not M.active then return end
if d:IsA("TextLabel") then pcall(examine, d) end
n = n + 1
if n % 300 == 0 then task.wait() end
end
end)
task.spawn(function()
local tick = 0
while M.active do
task.wait(0.5)
tick = tick + 1
for c, menu in pairs(M.menus) do
if not c.Parent then
M.menus[c] = nil
else
if menu.version ~= M.version or #guiChildren(c) ~= menu.count then
pcall(sync, menu)
end
if M.cfg.pic ~= false and not (menu.pic and menu.pic.vp and menu.pic.vp.Parent)
and os.clock() - (menu.picT or 0) > 3 then
menu.picT = os.clock()
pcall(bindProfilePic, menu, 5)
end
end
end
for i = #M.cards, 1, -1 do
local cd = M.cards[i]
if not (cd.img.Parent and cd.vp and cd.vp.Parent) then
detachCard(cd)
table.remove(M.cards, i)
end
end
if tick % 4 == 0 then
local ok, ids = pcall(collectIds)
if ok then
local sig = table.concat(ids, ",")
if sig ~= M.sig then M.refresh() end
end
end
if tick % 10 == 0 then
pcall(function()
for _, d in ipairs(CoreGui:GetDescendants()) do
if d:IsA("TextLabel") and d.Text ~= "" and #d.Text < 80 then
examine(d)
end
end
end)
end
end
end)
M.refresh()
return true
end
function M.stop()
if not M.active then return end
M.active = false
for _, cn in ipairs(M.conns) do cn:Disconnect() end
M.conns = {}
for c, menu in pairs(M.menus) do pcall(restore, menu) end
M.menus = {}
for _, cd in ipairs(M.cards) do detachCard(cd) end
M.cards = {}
end
return M
end)
end
