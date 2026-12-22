-- auto_all loader: xor+base64.  doi key => chay lai pack_chiikawa.py
local KEY = { 0x9E, 0x37, 0x79, 0xB4, 0x51, 0x2C, 0xE3, 0x08 }
local SRC = {
    "https://cdn.jsdelivr.net/gh/MinhQuangdeptrai/chiikawa-pack@main/auto_all.pack",
    "https://raw.githubusercontent.com/MinhQuangdeptrai/chiikawa-pack/main/auto_all.pack",
    "https://cdn.statically.io/gh/MinhQuangdeptrai/chiikawa-pack/main/auto_all.pack",
}

local stamp = tostring(os.time()) .. "-" .. tostring(math.random(1, 2147483647))

-- Prefer the executor's HTTP API: game:HttpGet breaks the bridge on some
-- executors (Solara) and some builds block it outright.
local function viaRequest(url)
    local r = (syn and syn.request) or (http and http.request) or http_request or request
    if type(r) ~= "function" then return nil end
    local ok, res = pcall(r, { Url = url, Method = "GET" })
    if ok and type(res) == "table" and type(res.Body) == "string" then return res.Body end
    if ok and type(res) == "string" then return res end
    return nil
end

local function fetchUrl(url)
    local body = viaRequest(url)
    if type(body) == "string" and #body > 0 then return body end
    -- one argument only: some executors define HttpGet(self, url) and throw on extras
    local ok, res = pcall(function() return game:HttpGet(url) end)
    if ok and type(res) == "string" then return res end
    return nil
end

local B64
for i = 1, #SRC do
    local sep = if SRC[i]:find("?", 1, true) then "&v=" else "?v="
    local body = fetchUrl(SRC[i] .. sep .. stamp)
    -- a dead or rate-limited host answers with HTML or a short error page; only a
    -- long, pure-base64 body is a real payload
    if type(body) == "string" then
        local clean = (body:gsub("%s+$", ""))
        if #clean > 1024 and #clean % 4 == 0 and clean:match("^[%w+/=]+$") then
            B64 = clean
            break
        end
    end
end
assert(B64, "khong tai duoc pack tu " .. tostring(#SRC) .. " nguon")

local map, B = {}, "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
for i = 1, #B do map[string.byte(B, i)] = i - 1 end

local out, acc, nbits, n = {}, 0, 0, 0
for i = 1, #B64 do
    local v = map[string.byte(B64, i)]
    if not v then break end
    acc = acc * 64 + v
    nbits = nbits + 6
    while nbits >= 8 do
        nbits = nbits - 8
        n = n + 1
        out[n] = string.char(math.floor(acc / 2 ^ nbits) % 256)
    end
    acc = acc % 2 ^ nbits
end

local raw = table.concat(out)
local bxor = (bit32 and bit32.bxor) or (bit and bit.bxor)
assert(bxor and #raw > 0, "executor thieu bit32/bit")
local plain = {}
for i = 1, #raw do
    plain[i] = string.char(bxor(string.byte(raw, i), KEY[(i - 1) % #KEY + 1]))
end

local chunk, err = loadstring(table.concat(plain), "=auto_all")
assert(chunk, "pack hong: " .. tostring(err))
chunk()
