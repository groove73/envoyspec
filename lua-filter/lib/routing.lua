local M = {}

function M.select_cluster(request_handle)
    local path = request_handle:headers():get(":path")
    
    if path:find("^/api/secure") then
        return "secure_cluster"
    elseif path:find("^/api/public") then
        return "public_cluster"
    else
        return "default_cluster"
    end
end

return M
