param (
    [Parameter(Mandatory)] [string]$BaseDir,
    [Parameter(Mandatory)] [string]$LogFile
)

# 脚本所在目录（clean_cache）
$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Definition

# 配置文件路径
$configFile    = Join-Path $scriptDir "delete_list.txt"
$whitelistFile = Join-Path $scriptDir "whitelist.txt"

# 要扫描的目录列表：只有 BaseDir
$dirs = @($BaseDir)

# 检查 delete_list.txt 是否存在
if (-not (Test-Path $configFile)) {
    "未找到 delete_list.txt" | Tee-Object -FilePath $LogFile
    exit
}

# 加载正则匹配模式和白名单
$patterns  = Get-Content $configFile | Where-Object { $_.Trim() -ne '' }
$whitelist = if (Test-Path $whitelistFile) { Get-Content $whitelistFile } else { @() }

# 准备集合
$toDeleteList  = [System.Collections.ArrayList]::new()
$toDeletePaths = [System.Collections.Generic.HashSet[string]]::new()

# 遍历 BaseDir 下所有项
foreach ($base in $dirs) {
    Get-ChildItem -Path $base -Recurse -Force -ErrorAction SilentlyContinue | ForEach-Object {
        $item = $_
        foreach ($pattern in $patterns) {
            if ($item.Name -match $pattern) {
                $fullPath = $item.FullName
                # 白名单排除
                $ignored = $false
                foreach ($white in $whitelist) {
                    if ($fullPath -like "*$white*") {
                        $ignored = $true
                        break
                    }
                }
                # 未排除且未添加过
                if (-not $ignored -and -not $toDeletePaths.Contains($fullPath)) {
                    $toDeletePaths.Add($fullPath) > $null
                    [void]$toDeleteList.Add($item)
                }
                break
            }
        }
    }
}

# 如果没有任何匹配
if ($toDeleteList.Count -eq 0) {
    "未找到符合删除条件的项目。" | Tee-Object -FilePath $LogFile
    exit
}

# 按路径长度降序，先删深层子项
$toDeleteList = $toDeleteList | Sort-Object { $_.FullName.Length } -Descending

# 列出并记录
"即将删除以下文件/文件夹：" | Tee-Object -FilePath $LogFile
$toDeleteList | ForEach-Object {
    $_.FullName | Tee-Object -FilePath $LogFile -Append
}

Write-Host ""
$confirm = Read-Host "是否继续删除以上文件/文件夹？输入 y 确认删除"
if ($confirm -notin @('y','Y')) {
    "用户取消删除操作。" | Tee-Object -FilePath $LogFile -Append
    exit
}

"开始删除..." | Tee-Object -FilePath $LogFile -Append
foreach ($item in $toDeleteList) {
    $path = $item.FullName
    if (-not (Test-Path $path)) { continue }
    try {
        if ($item.PSIsContainer) {
            Remove-Item -Recurse -Force -LiteralPath $path -ErrorAction SilentlyContinue
        } else {
            Remove-Item -Force -LiteralPath $path -ErrorAction SilentlyContinue
        }
        "已删除: $path" | Tee-Object -FilePath $LogFile -Append
    } catch {
        "[失败] $path 错误: $($_.Exception.Message)" | Tee-Object -FilePath $LogFile -Append
    }
}

"删除完成，时间: $(Get-Date)" | Tee-Object -FilePath $LogFile -Append
