# PowerShell 脚本：自动生成 Docsify 侧边栏菜单
# 使用方法：在 study-notes 目录下运行 .\Generate-Sidebar.ps1
# 兼容：Windows PowerShell 5.x

$ErrorActionPreference = "Stop"

# 设置控制台输出编码为 UTF-8，防止中文乱码
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$OutputEncoding = [System.Text.Encoding]::UTF8

# 配置
$rootPath = $PSScriptRoot
$sidebarPath = Join-Path $rootPath "_sidebar.md"

# 需要排除的文件（根目录下的特殊文件）
$excludeFiles = @(
    "README.md",
    "_sidebar.md",
    "index.html",
    "LICENSE",
    ".gitignore",
    ".nojekyll"
)

# 需要排除的目录
$excludeDirs = @(
    ".git",
    ".gitee",
    ".qoder",
    "Typora-Images",
    "node_modules",
    "img",
    "assets",
	"images",
    ".codebuddy"
)

# 全局计数器
$script:menuItemCount = 0

Write-Host "开始扫描目录结构并生成侧边栏菜单..." -ForegroundColor Green
Write-Host "根目录: $rootPath" -ForegroundColor Cyan
Write-Host ""

# 初始化侧边栏内容
$sidebarContent = New-Object System.Collections.ArrayList

# 添加首页链接
[void]$sidebarContent.Add("* [首页](README.md)")
[void]$sidebarContent.Add("")

# 检查路径是否需要尖角括号包裹（包含特殊字符）
function Needs-AngleBrackets {
    param([string]$path)
    # 检查路径中是否包含空格、括号、逗号等特殊字符
    # 使用转义方式匹配中英文括号和逗号
    return $path -match '[\s\(\),]'
}

# 格式化链接路径
function Format-Link {
    param(
        [string]$title,
        [string]$path
    )
    
    if (Needs-AngleBrackets -path $path) {
        return "[$title](<$path>)"
    } else {
        return "[$title]($path)"
    }
}

# 递归扫描目录并生成菜单
function Generate-Menu {
    param(
        [string]$path,
        [int]$level = 0
    )
    
    # 限制最大嵌套层级
    if ($level -gt 5) { return }
    
    # 缩进：一级目录不缩进，二级及以后每级缩进2个空格
    $indent = "  " * $level
    
    # 获取当前目录下的所有子目录（排除指定目录）
    $directories = Get-ChildItem -Path $path -Directory -ErrorAction SilentlyContinue |
        Where-Object { $excludeDirs -notcontains $_.Name } |
        Sort-Object Name
    
    # 获取当前目录下的所有 .md 文件
    $mdFiles = Get-ChildItem -Path $path -File -Filter "*.md" -ErrorAction SilentlyContinue |
        Where-Object { 
            # 只排除根目录下的特殊文件
            if ($path -eq $rootPath) {
                $excludeFiles -notcontains $_.Name
            } else {
                $true
            }
        } |
        Sort-Object Name
    
    # 先处理目录
    foreach ($dir in $directories) {
        $dirName = $dir.Name
        $relativePath = $dir.FullName.Replace($rootPath + "\", "").Replace("\", "/")
        
        # 检查目录下是否有 .md 文件或子目录
        $hasMdFiles = (Get-ChildItem -Path $dir.FullName -File -Filter "*.md" -ErrorAction SilentlyContinue).Count -gt 0
        $hasSubDirs = (Get-ChildItem -Path $dir.FullName -Directory -ErrorAction SilentlyContinue |
            Where-Object { $excludeDirs -notcontains $_.Name }).Count -gt 0
        
        # 添加目录标题（使用链接格式，使折叠插件可以响应点击）
        [void]$sidebarContent.Add("${indent}* [$dirName](#)")
        $script:menuItemCount++
        
        # 处理目录下的 .md 文件
        $subMdFiles = Get-ChildItem -Path $dir.FullName -File -Filter "*.md" -ErrorAction SilentlyContinue |
            Sort-Object Name
        
        foreach ($mdFile in $subMdFiles) {
            $fileRelativePath = $mdFile.FullName.Replace($rootPath + "\", "").Replace("\", "/")
            $fileName = $mdFile.BaseName
            
            $link = Format-Link -title $fileName -path $fileRelativePath
            [void]$sidebarContent.Add("$indent  * $link")
            $script:menuItemCount++
        }
        
        # 递归处理子目录
        Generate-Menu -path $dir.FullName -level ($level + 1)
    }
}

# 生成菜单
Generate-Menu -path $rootPath

# 写入文件（UTF-8 无 BOM）
$utf8NoBom = New-Object System.Text.UTF8Encoding $false
[System.IO.File]::WriteAllLines($sidebarPath, $sidebarContent, $utf8NoBom)

# 显示完成信息
Write-Host "======================================" -ForegroundColor Green
Write-Host "_sidebar.md 已生成！" -ForegroundColor Green
Write-Host "======================================" -ForegroundColor Green
Write-Host ""
Write-Host "文件路径: $sidebarPath" -ForegroundColor Cyan
Write-Host "生成时间: $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')" -ForegroundColor Cyan
Write-Host "菜单项数量: $script:menuItemCount" -ForegroundColor Yellow
Write-Host ""
