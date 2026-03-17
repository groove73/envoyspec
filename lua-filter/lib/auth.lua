local M = {}

-- Basic Base64 decoder for Lua
local b = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/'
function M.base64_decode(data)
    data = string.gsub(data, '[^'..b..'=]', '')
    return (data:gsub('.', function(x)
        if (x == '=') then return '' end
        local r,f='',(b:find(x)-1)
        for i=6,1,-1 do r=r..(f%2^i-f%2^(i-1)>0 and '1' or '0') end
        return r;
    end):gsub('%d%d%d%d%d%d%d%d', function(x)
        local c=0
        for i=1,8 do c=c+(x:sub(i,i)=='1' and 2^(8-i) or 0) end
        return string.char(c)
    end))
end

function M.validate_jwt(token)
    if not token then return false, "Missing token" end
    
    -- JWT is header.payload.signature
    local parts = {}
    for part in string.gmatch(token, "([^%.]+)") do
        table.insert(parts, part)
    end
    
    if #parts < 2 then return false, "Invalid JWT format" end
    
    local payload_raw = parts[2]
    -- Handle URL safe base64
    payload_raw = payload_raw:gsub("-", "+"):gsub("_", "/")
    while #payload_raw % 4 ~= 0 do
        payload_raw = payload_raw .. "="
    end
    
    local success, payload_json = pcall(M.base64_decode, payload_raw)
    if not success then return false, "Failed to decode payload" end
    
    -- Basic JSON check for exp
    -- Envoy Lua doesn't have a built-in JSON parser. 
    -- For this performance benchmark, we'll look for "exp": <timestamp>
    local exp = payload_json:match('"exp"%s*:%s*(%d+)')
    if not exp then return false, "No exp claim" end
    
    local now = os.time()
    if tonumber(exp) < now then
        return false, "Token expired"
    end
    
    return true, payload_json
end

return M
