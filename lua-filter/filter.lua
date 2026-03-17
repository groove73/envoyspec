-- Add lib to package path
package.path = package.path .. ";/var/lib/envoy/lua/lib/?.lua"

local tracing = require("tracing")
local auth = require("auth")
local validation = require("validation")
local routing = require("routing")

function envoy_on_request(request_handle)
    -- 1. Tracing
    tracing.inject_tracing(request_handle)
    
    local path = request_handle:headers():get(":path")
    
    -- 2. Authentication (only for secure routes)
    if path:find("^/api/secure") then
        local auth_header = request_handle:headers():get("Authorization")
        if not auth_header then
            request_handle:respond({[":status"] = "401"}, "Unauthorized")
            return
        end
        
        local token = auth_header:gsub("Bearer ", "")
        local ok, err = auth.validate_jwt(token)
        if not ok then
            request_handle:respond({[":status"] = "403"}, "Forbidden: " .. err)
            return
        end
        
        -- 3. Schema Validation for POST/PUT
        local method = request_handle:headers():get(":method")
        if method == "POST" or method == "PUT" then
            local body = request_handle:body()
            local body_str = ""
            if body then
                body_str = body:getBytes(0, body:length())
            end
            
            local valid, val_err = validation.validate_schema(body_str)
            if not valid then
                request_handle:respond({[":status"] = "400"}, "Bad Request: " .. val_err)
                return
            end
        end
    end
    
    -- 4. Dynamic Routing
    local cluster = routing.select_cluster(request_handle)
    request_handle:headers():add("x-envoy-upstream-cluster", cluster)
end
