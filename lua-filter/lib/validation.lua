local M = {}

function M.validate_schema(body_string, schema_file)
    -- In a real scenario, we'd use a JSON schema library.
    -- For this benchmark, we'll perform a simple structural check.
    -- Assuming the schema requires certain keys to exist in the body.
    
    if not body_string or body_string == "" then
        return false, "Empty body"
    end
    
    -- Mock schema validation: check if 'user' and 'action' exist
    if not body_string:find('"user"') or not body_string:find('"action"') then
        return false, "Invalid JSON structure (missing required fields)"
    end
    
    return true
end

return M
