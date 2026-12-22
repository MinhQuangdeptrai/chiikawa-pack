-- auto_all loader: xor+base64.  doi key => chay lai pack_chiikawa.py
local KEY = { 0x9E, 0x37, 0x79, 0xB4, 0x51, 0x2C, 0xE3, 0x08 }
local SRC = {
    "https://cdn.jsdelivr.net/gh/MinhQuangdeptrai/chiikawa-pack@main/auto_all.pack",
    "https://raw.githubusercontent.com/MinhQuangdeptrai/chiikawa-pack/main/auto_all.pack",
    "https://cdn.statically.io/gh/MinhQuangdeptrai/chiikawa-pack/main/auto_all.pack",
}

local stamp = tostring(tick()) .. "&r=" .. tostring(math.random(1, 1 << 30))

local B64
for i = 1, #SRC do
    local sep = if SRC[i]:find("?", 1, true) then "&v=" else "?v="
    local ok, body = pcall(function() return game:HttpGet(SRC[i] .. sep .. stamp) end)
    -- a dead or rate-limited host answers with HTML or a short error page; only a
    -- long, pure-base64 body is a real payload
    if ok and type(body) == "string" then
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
local plain = table.create(#raw)
for i = 1, #raw do
    plain[i] = string.char(bit32.bxor(string.byte(raw, i), KEY[(i - 1) % #KEY + 1]))
end

local chunk, err = loadstring(table.concat(plain), "=auto_all")
assert(chunk, "pack hong: " .. tostring(err))
chunk()
