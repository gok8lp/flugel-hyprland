-- sol-panel: Hyprland Lua özel döşeme düzeni. Pencereler GERÇEK döşenir (floating değil).
-- Hyprland 0.57.2'de layout geçişlerinde ctx.targets içinde aynı pencere birden fazla hedef olarak
-- gelebildiği için hedefler pencere adresine göre tekilleştirilir ve her hedefe kendi penceresinin
-- dikdörtgeni verilir.
-- Dikdörtgenler ctx.targets içindeki pencere sırasına (sira[i]) göre atanır: böylece Super+Shift+Ok
-- veya Super+Ctrl+Ok ile pencerelerin yeri değiştirildiğinde (swapTargets) pencereler düzen içinde
-- gerçekten yer değiştirir!
SOL_DUZEN = SOL_DUZEN or {}

local function tekil_pencereler(tg)
  local sira, grup = {}, {}
  for _, t in ipairs(tg) do
    local w = t.window
    local ad = w and tostring(w.address) or tostring(t)
    if not grup[ad] then
      grup[ad] = {}
      sira[#sira + 1] = ad
    end
    grup[ad][#grup[ad] + 1] = t
  end
  return sira, grup
end

local function yer_ver(hedefler, kutu)
  for _, t in ipairs(hedefler) do
    t:place(kutu)
  end
end

local function sol_izgara(ctx, sira, grup)
  local n = #sira
  if n == 0 then return end
  local c = math.ceil(math.sqrt(n))
  local r = math.ceil(n / c)
  local a = ctx.area
  local i, left = 1, n
  for row = 0, r - 1 do
    local k = math.min(c, left)
    for col = 0, k - 1 do
      yer_ver(grup[sira[i]], {
        x = math.floor(a.x + a.w * col / k),
        y = math.floor(a.h * row / r + a.y),
        w = math.floor(a.w / k),
        h = math.floor(a.h / r),
      })
      i = i + 1
    end
    left = left - k
  end
end

local function sol_saglayici() return {
  recalculate = function(ctx)
    local tg = ctx.targets
    if #tg == 0 then return end
    local sira, grup = tekil_pencereler(tg)
    local w1 = tg[1].window
    local ws = w1 and w1.workspace and w1.workspace.name
    local d = ws and SOL_DUZEN[ws]
    if not d or not d.rects or #d.rects ~= #sira then
      return sol_izgara(ctx, sira, grup)
    end
    -- İlk uygulamada (d.ilk == true) yerlesim.py'nin belirlediği sıra kullanılır;
    -- sonrasında kullanıcı pencereleri yer değiştirdiğinde ctx.targets sırası (sira) esas alınır.
    local kull_sira = sira
    if d.ilk and d.order and #d.order == #sira then
      local hepsi_var = true
      for _, ad in ipairs(d.order) do
        if not grup[tostring(ad)] then hepsi_var = false; break end
      end
      if hepsi_var then
        kull_sira = {}
        for i, ad in ipairs(d.order) do kull_sira[i] = tostring(ad) end
      end
      d.ilk = false
    end
    local a = ctx.area
    for i, ad in ipairs(kull_sira) do
      local f = d.rects[i]
      if f then
        yer_ver(grup[ad], {
          x = math.floor(a.x + a.w * f[1]),
          y = math.floor(a.y + a.h * f[2]),
          w = math.floor(a.w * f[3]),
          h = math.floor(a.h * f[4]),
        })
      else
        yer_ver(grup[ad], { x = a.x, y = a.y, w = a.w, h = a.h })
      end
    end
  end
} end

pcall(hl.layout.register, "sol-duzen4-a", sol_saglayici())
pcall(hl.layout.register, "sol-duzen4-b", sol_saglayici())
