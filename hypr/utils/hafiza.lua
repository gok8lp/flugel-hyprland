-- 2026-11-13: uygulamanın özel alanda mı normal alanda mı olduğunu hatırlar (sınıf -> "special:ad" | "normal")
local dosya = os.getenv("HOME") .. "/.local/state/ozel-alan-hafiza"
local M = {}

local function oku()
    local t = {}
    local f = io.open(dosya, "r")
    if not f then return t end
    for satir in f:lines() do
        local sinif, yer = satir:match("^(.-)\t(.+)$")
        if sinif then t[sinif] = yer end
    end
    f:close()
    return t
end

function M.al(sinif)
    if not sinif or sinif == "" then return nil end
    return oku()[sinif]
end

function M.yaz(sinif, yer)
    if not sinif or sinif == "" then return end
    local t = oku()
    if t[sinif] == yer then return end
    t[sinif] = yer
    os.execute("mkdir -p '" .. os.getenv("HOME") .. "/.local/state'")
    local f = io.open(dosya, "w")
    if not f then return end
    for k, v in pairs(t) do f:write(k, "\t", v, "\n") end
    f:close()
end

-- çalışma alanı adını "special:x" ya da "normal" olarak sadeleştir
function M.yer(ad)
    ad = ad or ""
    if ad:find("^special:") then return ad end
    return "normal"
end

return M
