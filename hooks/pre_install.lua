local function get_platform()
    local platforms = {
        darwin = { arm64 = "arm-macos", amd64 = "x86_64-macos" },
        linux = { arm64 = "arm-linux", amd64 = "x86_64-linux" },
        windows = { arm64 = "arm-windows", amd64 = "x86_64-windows" },
    }
    local os_platforms = platforms[RUNTIME.osType:lower()]

    if os_platforms == nil or os_platforms[RUNTIME.archType] == nil then
        error("Javy does not publish a release binary for " .. RUNTIME.osType .. "/" .. RUNTIME.archType)
    end

    return os_platforms[RUNTIME.archType]
end

--- Returns download information for a specific Javy version.
--- @param ctx {version: string, runtimeVersion: string} Context
--- @return table Version and download information
function PLUGIN:PreInstall(ctx)
    local http = require("http")
    local version = ctx.version:gsub("^v", "")
    local platform = get_platform()
    local filename = "javy-" .. platform .. "-v" .. version .. ".gz"
    local url = "https://github.com/bytecodealliance/javy/releases/download/v" .. version .. "/" .. filename
    local response, err = http.get({ url = url .. ".sha256" })

    if err ~= nil then
        error("Failed to fetch Javy checksum: " .. err)
    end
    if response.status_code ~= 200 then
        error("Failed to fetch Javy checksum: GitHub API returned status " .. response.status_code)
    end

    local sha256 = response.body:match("^(%x+)")
    if sha256 == nil or #sha256 ~= 64 then
        error("Javy checksum has an invalid format")
    end

    return {
        version = version,
        url = url,
        sha256 = sha256,
        note = "Downloading Javy " .. version,
    }
end
