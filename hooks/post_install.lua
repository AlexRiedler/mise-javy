local function shell_quote(value)
    return "'" .. value:gsub("'", "'\\\"'\\\"'") .. "'"
end

local function powershell_quote(value)
    return "'" .. value:gsub("'", "''") .. "'"
end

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

--- Moves mise's extracted Javy binary onto PATH.
--- @param ctx {rootPath: string, runtimeVersion: string, sdkInfo: table} Context
function PLUGIN:PostInstall(ctx)
    local sdk_info = ctx.sdkInfo[PLUGIN.name]
    local path = sdk_info.path
    local filename = "javy-" .. get_platform() .. "-v" .. sdk_info.version
    local source = path .. "/" .. filename .. ".gz"
    local is_windows = RUNTIME.osType:lower() == "windows"
    local destination = path .. "/bin/javy" .. (is_windows and ".exe" or "")
    local command

    if is_windows then
        command = 'powershell -NoProfile -NonInteractive -Command "New-Item -ItemType Directory -Force -Path '
            .. powershell_quote(path .. "/bin")
            .. " | Out-Null; $input = [IO.File]::OpenRead("
            .. powershell_quote(source)
            .. "); $output = [IO.File]::Create("
            .. powershell_quote(destination)
            .. '); $gzip = New-Object IO.Compression.GzipStream($input, [IO.Compression.CompressionMode]::Decompress); $gzip.CopyTo($output); $gzip.Dispose(); $output.Dispose(); $input.Dispose()"'
    else
        command = "mkdir -p "
            .. shell_quote(path .. "/bin")
            .. " && gzip -dc "
            .. shell_quote(source)
            .. " > "
            .. shell_quote(destination)
            .. " && chmod +x "
            .. shell_quote(destination)
    end

    local result = os.execute(command)
    if result ~= 0 then
        error("Failed to install Javy binary")
    end

    if not is_windows then
        local test_result = os.execute(shell_quote(destination) .. " --version > /dev/null 2>&1")
        if test_result ~= 0 then
            error("Javy installation appears to be broken")
        end
    end
end
