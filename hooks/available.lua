--- Returns stable Javy releases published on GitHub.
--- @param ctx {args: string[]} Context (args = user arguments)
--- @return table[] List of available versions
function PLUGIN:Available(ctx)
    local http = require("http")
    local json = require("json")
    local response, err = http.get({
        url = "https://api.github.com/repos/bytecodealliance/javy/releases?per_page=100",
    })

    if err ~= nil then
        error("Failed to fetch Javy releases: " .. err)
    end
    if response.status_code ~= 200 then
        error("GitHub API returned status " .. response.status_code .. ": " .. response.body)
    end

    local versions = {}
    for _, release in ipairs(json.decode(response.body)) do
        if not release.draft and not release.prerelease then
            table.insert(versions, {
                version = release.tag_name:gsub("^v", ""),
            })
        end
    end

    return versions
end
