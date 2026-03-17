local M = {}

function M.generate_xtid()
    -- Simple time-based ID for demonstration
    -- In production, something like a UUID or more robust timestamp would be used
    return tostring(os.time()) .. "-" .. tostring(math.random(1000, 9999))
end

function M.inject_tracing(request_handle)
    local xtid = M.generate_xtid()
    request_handle:headers():add("x-trace-id", xtid)
    return xtid
end

return M
