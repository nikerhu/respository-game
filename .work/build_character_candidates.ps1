param(
    [string]$MaleSource = 'C:\Users\16979\.codex\generated_images\01a0af61-a8d4-7d12-b263-de2362308e4e\exec-4579b44c-e533-46ae-9c05-552770d472dc.png',
    [string]$FemaleSource = 'C:\Users\16979\.codex\generated_images\01a0af61-a8d4-7d12-b263-de2362308e4e\exec-04b8841e-64d7-4856-a933-3cdd543c7638.png',
    [string]$OutputRoot = 'E:\游戏开发\Chinese_Rural_Village_Game_v0.4\scratch\character_candidate_20260918'
)

Add-Type -AssemblyName System.Drawing

function Save-Png([System.Drawing.Bitmap]$Bitmap, [string]$Path) {
    $stream = New-Object System.IO.MemoryStream
    try {
        $Bitmap.Save($stream, [System.Drawing.Imaging.ImageFormat]::Png)
        [System.IO.File]::WriteAllBytes($Path, $stream.ToArray())
    } finally {
        $stream.Dispose()
    }
}

function Prepare-Source([string]$Path, [bool]$RemoveCheckerboard) {
    $loaded = [System.Drawing.Bitmap]::FromFile($Path)
    $bitmap = New-Object System.Drawing.Bitmap($loaded.Width, $loaded.Height, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $graphics = [System.Drawing.Graphics]::FromImage($bitmap)
    $graphics.DrawImageUnscaled($loaded, 0, 0)
    $graphics.Dispose()
    $loaded.Dispose()

    if ($RemoveCheckerboard) {
        for ($y = 0; $y -lt $bitmap.Height; $y++) {
            for ($x = 0; $x -lt $bitmap.Width; $x++) {
                $color = $bitmap.GetPixel($x, $y)
                $maxChannel = [Math]::Max($color.R, [Math]::Max($color.G, $color.B))
                $minChannel = [Math]::Min($color.R, [Math]::Min($color.G, $color.B))
                if (($maxChannel - $minChannel) -le 13 -and $minChannel -ge 145) {
                    $bitmap.SetPixel($x, $y, [System.Drawing.Color]::Transparent)
                }
            }
        }
    }
    return $bitmap
}

function Get-CellBounds([System.Drawing.Bitmap]$Bitmap, [int]$Column, [int]$Row) {
    $left = [int][Math]::Round($Column * $Bitmap.Width / 4.0)
    $right = [int][Math]::Round(($Column + 1) * $Bitmap.Width / 4.0) - 1
    $top = [int][Math]::Round($Row * $Bitmap.Height / 4.0)
    $bottom = [int][Math]::Round(($Row + 1) * $Bitmap.Height / 4.0) - 1

    $minX = $right
    $minY = $bottom
    $maxX = $left
    $maxY = $top
    $found = $false
    for ($y = $top; $y -le $bottom; $y++) {
        for ($x = $left; $x -le $right; $x++) {
            if ($Bitmap.GetPixel($x, $y).A -gt 24) {
                $found = $true
                $minX = [Math]::Min($minX, $x)
                $minY = [Math]::Min($minY, $y)
                $maxX = [Math]::Max($maxX, $x)
                $maxY = [Math]::Max($maxY, $y)
            }
        }
    }
    if (-not $found) {
        throw "No visible sprite pixels found in row $Row column $Column"
    }
    return [System.Drawing.Rectangle]::new(
        [int]$minX,
        [int]$minY,
        [int]($maxX - $minX + 1),
        [int]($maxY - $minY + 1)
    )
}

function Build-Character([string]$SourcePath, [string]$CharacterName, [bool]$RemoveCheckerboard, [int]$TargetHeight) {
    $source = Prepare-Source $SourcePath $RemoveCheckerboard
    try {
        $bounds = @()
        $maxHeight = 1
        $maxWidth = 1
        for ($row = 0; $row -lt 4; $row++) {
            for ($column = 0; $column -lt 4; $column++) {
                $rect = Get-CellBounds $source $column $row
                $bounds += $rect
                $maxHeight = [Math]::Max($maxHeight, $rect.Height)
                $maxWidth = [Math]::Max($maxWidth, $rect.Width)
            }
        }

        $scale = [Math]::Min($TargetHeight / [double]$maxHeight, 27.0 / [double]$maxWidth)
        $sheet = New-Object System.Drawing.Bitmap(128, 128, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
        $sheetGraphics = [System.Drawing.Graphics]::FromImage($sheet)
        $sheetGraphics.Clear([System.Drawing.Color]::Transparent)
        $sheetGraphics.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::NearestNeighbor
        $sheetGraphics.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::Half
        $sheetGraphics.CompositingMode = [System.Drawing.Drawing2D.CompositingMode]::SourceOver

        for ($row = 0; $row -lt 4; $row++) {
            for ($column = 0; $column -lt 4; $column++) {
                $rect = $bounds[$row * 4 + $column]
                $drawWidth = [Math]::Max(1, [int][Math]::Round($rect.Width * $scale))
                $drawHeight = [Math]::Max(1, [int][Math]::Round($rect.Height * $scale))
                $drawX = $column * 32 + [int][Math]::Floor((32 - $drawWidth) / 2.0)
                $drawY = $row * 32 + (32 - $drawHeight)
                $destination = [System.Drawing.Rectangle]::new($drawX, $drawY, $drawWidth, $drawHeight)
                $sheetGraphics.DrawImage($source, $destination, $rect, [System.Drawing.GraphicsUnit]::Pixel)
            }
        }
        $sheetGraphics.Dispose()

        if ($CharacterName -eq 'female_1') {
            # 清除生成图边缘偶发的蓝/绿/纯红杂点，避免游戏内出现彩边。
            for ($y = 0; $y -lt $sheet.Height; $y++) {
                for ($x = 0; $x -lt $sheet.Width; $x++) {
                    $color = $sheet.GetPixel($x, $y)
                    $isBlueSpeck = $color.B -gt ($color.R + 35) -and $color.B -gt ($color.G + 20)
                    $isGreenSpeck = $color.G -gt ($color.R + 35) -and $color.G -gt ($color.B + 20)
                    $isRedSpeck = $color.R -gt 180 -and $color.G -lt 75 -and $color.B -lt 75
                    if ($isBlueSpeck -or $isGreenSpeck -or $isRedSpeck) {
                        $sheet.SetPixel($x, $y, [System.Drawing.Color]::Transparent)
                    }
                }
            }

            # 裙摆下固定露出两段小腿，再衔接短靴；每帧都保持两条腿可辨识。
            $legColor = [System.Drawing.Color]::FromArgb(255, 244, 178, 151)
            for ($column = 0; $column -lt 4; $column++) {
                $baseX = $column * 32
                foreach ($x in @(13, 14, 17, 18)) {
                    $sheet.SetPixel($baseX + $x, 26, $legColor)
                    $sheet.SetPixel($baseX + $x, 3 * 32 + 26, $legColor)
                }
                foreach ($x in @(10, 11, 18, 19)) {
                    $sheet.SetPixel($baseX + $x, 1 * 32 + 26, $legColor)
                }
                foreach ($x in @(12, 13, 19, 20)) {
                    $sheet.SetPixel($baseX + $x, 2 * 32 + 26, $legColor)
                }
            }
        }

        # 删除与主体不相连的单像素生成噪点，但保留手、脚等正常小块。
        $isolatedPixels = @()
        for ($row = 0; $row -lt 4; $row++) {
            for ($column = 0; $column -lt 4; $column++) {
                $originX = $column * 32
                $originY = $row * 32
                for ($localY = 1; $localY -lt 31; $localY++) {
                    for ($localX = 1; $localX -lt 31; $localX++) {
                        $pixelX = $originX + $localX
                        $pixelY = $originY + $localY
                        if ($sheet.GetPixel($pixelX, $pixelY).A -le 20) {
                            continue
                        }
                        $neighbors = 0
                        for ($offsetY = -1; $offsetY -le 1; $offsetY++) {
                            for ($offsetX = -1; $offsetX -le 1; $offsetX++) {
                                if ($offsetX -eq 0 -and $offsetY -eq 0) { continue }
                                if ($sheet.GetPixel($pixelX + $offsetX, $pixelY + $offsetY).A -gt 20) {
                                    $neighbors++
                                }
                            }
                        }
                        if ($neighbors -eq 0) {
                            $isolatedPixels += [System.Drawing.Point]::new($pixelX, $pixelY)
                        }
                    }
                }
            }
        }
        foreach ($point in $isolatedPixels) {
            $sheet.SetPixel($point.X, $point.Y, [System.Drawing.Color]::Transparent)
        }

        $characterDir = Join-Path $OutputRoot $CharacterName
        $idleDir = Join-Path $characterDir 'idle'
        $walkDir = Join-Path $characterDir 'walk'
        New-Item -ItemType Directory -Path $idleDir, $walkDir -Force | Out-Null
        Save-Png $sheet (Join-Path $characterDir 'player_sprite_sheet.png')

        $directions = @('down', 'left', 'right', 'up')
        for ($row = 0; $row -lt 4; $row++) {
            $strip = New-Object System.Drawing.Bitmap(128, 32, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
            $stripGraphics = [System.Drawing.Graphics]::FromImage($strip)
            $stripGraphics.Clear([System.Drawing.Color]::Transparent)
            $stripGraphics.DrawImage($sheet, [System.Drawing.Rectangle]::new(0, 0, 128, 32), [System.Drawing.Rectangle]::new(0, $row * 32, 128, 32), [System.Drawing.GraphicsUnit]::Pixel)
            $stripGraphics.Dispose()
            Save-Png $strip (Join-Path $walkDir ("walk_{0}.png" -f $directions[$row]))

            $idle = New-Object System.Drawing.Bitmap(32, 32, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
            $idleGraphics = [System.Drawing.Graphics]::FromImage($idle)
            $idleGraphics.Clear([System.Drawing.Color]::Transparent)
            $idleGraphics.DrawImage($sheet, [System.Drawing.Rectangle]::new(0, 0, 32, 32), [System.Drawing.Rectangle]::new(0, $row * 32, 32, 32), [System.Drawing.GraphicsUnit]::Pixel)
            $idleGraphics.Dispose()
            Save-Png $idle (Join-Path $idleDir ("idle_{0}.png" -f $directions[$row]))
            $idle.Dispose()
            $strip.Dispose()
        }
        $sheet.Dispose()
        Write-Output "$CharacterName scale=$scale source_max=${maxWidth}x${maxHeight}"
    } finally {
        $source.Dispose()
    }
}

New-Item -ItemType Directory -Path $OutputRoot -Force | Out-Null
Build-Character $MaleSource 'male_1' $true 29
Build-Character $FemaleSource 'female_1' $false 30
