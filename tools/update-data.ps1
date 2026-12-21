<#
  Rebuilds the game data in ../data from public sources.
  Run from the repo root on Windows PowerShell 5.1+:
      powershell -ExecutionPolicy Bypass -File tools\update-data.ps1

  Sources:
    - Path of Building Community (PoE2): mod tiers, roll ranges, trade hashes, unique ranges
      https://github.com/PathOfBuildingCommunity/PathOfBuilding-PoE2
    - RePoE (PoE2): base item art paths, unique art paths, item PNGs
      https://repoe-fork.github.io/poe2/

  Output:
    data/mods.json      [type, source, tier, tierCount, level, [lines], [tradeHashes]]
    data/uniques.json   { "Unique Name": ["mod line with (min-max) ranges", ...] }
    data/passives.json  { "Notable passive": tree node id }
    data/images.json    { "u:Unique Name" | "b:Base Name": "Category/number" }
    data/img/*.json     { number: base64 JPEG } one pack per item category
#>
param([string]$Branch = 'dev', [int]$ImageSize = 96, [int]$JpegQuality = 86, [string]$OutDir = '')
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
Add-Type -AssemblyName System.Drawing, System.Net.Http

$root = Split-Path -Parent $PSScriptRoot
$out  = if ($OutDir) { $OutDir } else { Join-Path $root 'data' }
$tmp  = Join-Path ([IO.Path]::GetTempPath()) ('poe2-gear-data-' + [guid]::NewGuid().ToString('N').Substring(0, 8))
New-Item -ItemType Directory -Force $tmp, "$tmp\uniq", "$out\img" | Out-Null
$pob = "https://raw.githubusercontent.com/PathOfBuildingCommunity/PathOfBuilding-PoE2/$Branch/src/Data"
$repoe = 'https://repoe-fork.github.io/poe2'

Write-Host 'Downloading Path of Building data...'
$src = [ordered]@{ ModItem = 'i'; ModJewel = 'j'; ModCharm = 'c'; ModFlask = 'f'; ModCorrupted = 'x' }
foreach ($f in $src.Keys) { Invoke-WebRequest "$pob/$f.lua" -OutFile "$tmp\$f.lua" -UseBasicParsing }
$list = Invoke-RestMethod "https://api.github.com/repos/PathOfBuildingCommunity/PathOfBuilding-PoE2/contents/src/Data/Uniques?ref=$Branch"
$list | Where-Object { $_.type -eq 'file' -and $_.name -like '*.lua' } | ForEach-Object { Invoke-WebRequest $_.download_url -OutFile "$tmp\uniq\$($_.name)" -UseBasicParsing }
$trees = Invoke-RestMethod "https://api.github.com/repos/PathOfBuildingCommunity/PathOfBuilding-PoE2/contents/src/TreeData?ref=$Branch"
$treeVer = $trees | Where-Object { $_.type -eq 'dir' -and $_.name -match '^\d+_\d+$' } | Sort-Object { [version]($_.name -replace '_', '.') } | Select-Object -Last 1 -ExpandProperty name
Invoke-WebRequest "https://raw.githubusercontent.com/PathOfBuildingCommunity/PathOfBuilding-PoE2/$Branch/src/TreeData/$treeVer/tree.json" -OutFile "$tmp\tree.json" -UseBasicParsing
Write-Host 'Downloading RePoE data...'
Invoke-WebRequest "$repoe/base_items.min.json" -OutFile "$tmp\base_items.json" -UseBasicParsing
Invoke-WebRequest "$repoe/uniques.html" -OutFile "$tmp\uniques.html" -UseBasicParsing

# ---------- affixes with tiers and trade hashes ----------
Write-Host 'Building mods.json...'
$mods = New-Object System.Collections.Generic.List[object]
$rx = [regex]'^\s*\["(?<key>[^"]+)"\] = \{ type = "(?<type>[^"]+)", affix = "(?<affix>[^"]*)", (?<lines>(?:"(?:[^"\\]|\\.)*", )+)statOrder = \{[^}]*\}, level = (?<lvl>\d+), group = "(?<grp>[^"]*)"'
foreach ($f in $src.Keys) {
  foreach ($l in [IO.File]::ReadLines("$tmp\$f.lua")) {
    $m = $rx.Match($l); if (!$m.Success) { continue }
    $t = $m.Groups['type'].Value
    if ($t -notin 'Prefix', 'Suffix', 'Corrupted') { continue }
    $lines = @([regex]::Matches($m.Groups['lines'].Value, '"((?:[^"\\]|\\.)*)"') | ForEach-Object { $_.Groups[1].Value })
    $th = @{}
    $tm = [regex]::Match($l, 'tradeHashes = \{(.*)\} \}')
    foreach ($h in [regex]::Matches($tm.Groups[1].Value, '\[(\d+)\] = \{ ((?:"(?:[^"\\]|\\.)*",? ?)+)\}')) {
      foreach ($s in [regex]::Matches($h.Groups[2].Value, '"((?:[^"\\]|\\.)*)"')) { $th[$s.Groups[1].Value] = $h.Groups[1].Value }
    }
    $hs = @($lines | ForEach-Object { if ($th.ContainsKey($_)) { $th[$_] } else { '' } })
    $mods.Add([pscustomobject]@{ k = $m.Groups['key'].Value; t = $t.Substring(0, 1); s = $src[$f]; g = $m.Groups['grp'].Value; lv = [int]$m.Groups['lvl'].Value; l = $lines; h = $hs })
  }
}
$tpl = { param($s) ($s -replace '\(-?[\d.]+--?[\d.]+\)', '#' -replace '-?\d+(\.\d+)?', '#') }
$outMods = foreach ($g in ($mods | Group-Object { "$($_.s)|$($_.g)|$($_.t)|" + (& $tpl $_.l[0]) })) {
  $sorted = @($g.Group | Sort-Object @{ e = { $_.lv }; Descending = $true }, @{ e = { [string]::Join('', ([int[]][char[]]$_.k | ForEach-Object { $_.ToString('x4') })) } }); $i = 0
  foreach ($m in $sorted) { $i++; , @($m.t, $m.s, $i, $sorted.Count, $m.lv, $m.l, $m.h) }
}
if (@($outMods).Count -lt 2000) { throw "Only $(@($outMods).Count) affix tiers parsed - Path of Building data looks broken, nothing written." }
[IO.File]::WriteAllText("$out\mods.json", (ConvertTo-Json -Compress -Depth 5 @($outMods)))

# ---------- unique roll ranges ----------
Write-Host 'Building uniques.json...'
$uniq = New-Object 'System.Collections.Generic.SortedDictionary[string,object]' ([StringComparer]::Ordinal)
foreach ($f in Get-ChildItem "$tmp\uniq\*.lua") {
  foreach ($b in [regex]::Matches([IO.File]::ReadAllText($f.FullName), '\[\[\s*([\s\S]*?)\]\]')) {
    $ls = @($b.Groups[1].Value -split "`r?`n" | ForEach-Object { $_.Trim() } | Where-Object { $_ })
    if ($ls.Count -lt 2) { continue }
    $ml = @($ls[2..($ls.Count - 1)] | Where-Object { $_ -notmatch '^(Version|League|Implicits|Variant|Selected Variant|Source|Requires|LevelReq|Limited to|Radius|Has Alt Variant)\b' } |
      ForEach-Object { $_ -replace '\{(tags|range|fractured|crafted|enchant|rune|desecrated)[^}]*\}', '' } | Where-Object { $_ -match '\(' })
    if ($ml.Count) { $uniq[$ls[0]] = $ml }
  }
}
if ($uniq.Count -lt 300) { throw "Only $($uniq.Count) uniques parsed - nothing more written." }
$uo = [ordered]@{}; foreach ($k in $uniq.Keys) { $uo[$k] = $uniq[$k] }
[IO.File]::WriteAllText("$out\uniques.json", (ConvertTo-Json -Compress -Depth 4 $uo))

# ---------- notable and anointable passives, for "Allocates X" trade filters (the trade option id is the tree node id) ----------
Write-Host "Building passives.json from tree $treeVer..."
$pas = New-Object 'System.Collections.Generic.SortedDictionary[string,int]' ([StringComparer]::Ordinal)
$tree = [IO.File]::ReadAllText("$tmp\tree.json") | ConvertFrom-Json
foreach ($p in $tree.nodes.PSObject.Properties) {
  $n = $p.Value
  if ((!$n.isNotable -and !$n.recipe) -or !$n.name -or $n.ascendancyName -or $n.ascendancyId) { continue }
  $id = [int]$n.skill
  # same name twice: prefer the node that can be anointed (has a recipe), then the higher id - the one the trade site lists for explicit mods
  if ($pas.ContainsKey($n.name)) {
    $old = $tree.nodes."$($pas[$n.name])"
    if ([bool]$old.recipe -and ![bool]$n.recipe) { continue }
    if ([bool]$old.recipe -eq [bool]$n.recipe -and $pas[$n.name] -gt $id) { continue }
  }
  $pas[$n.name] = $id
}
if ($pas.Count -lt 400) { throw "Only $($pas.Count) notable passives parsed - passives.json left unchanged." }
$po = [ordered]@{}; foreach ($k in $pas.Keys) { $po[$k] = $pas[$k] }
[IO.File]::WriteAllText("$out\passives.json", (ConvertTo-Json -Compress $po))

# ---------- item art ----------
Write-Host 'Collecting image paths...'
$img = [ordered]@{}
foreach ($a in [regex]::Matches([IO.File]::ReadAllText("$tmp\uniques.html"), "<a href='([^']+\.png)'>([^<]+)</a>")) {
  $n = [Net.WebUtility]::HtmlDecode($a.Groups[2].Value); if (!$img.Contains("u:$n")) { $img["u:$n"] = $a.Groups[1].Value }
}
$classes = 'Amulet', 'Ring', 'Belt', 'Helmet', 'Body Armour', 'Gloves', 'Boots', 'Shield', 'Focus', 'Quiver', 'Buckler', 'Wand', 'Staff', 'Sceptre', 'One Hand Mace', 'Two Hand Mace', 'Spear', 'Bow', 'Crossbow', 'Quarterstaff', 'Warstaff', 'Claw', 'Dagger', 'Flail', 'One Hand Sword', 'Two Hand Sword', 'One Hand Axe', 'Two Hand Axe', 'Talisman', 'Jewel', 'LifeFlask', 'ManaFlask', 'UtilityFlask', 'Charm', 'AbyssJewel', 'TrapTool'
$bi = [IO.File]::ReadAllText("$tmp\base_items.json") | ConvertFrom-Json
foreach ($p in $bi.PSObject.Properties) {
  $v = $p.Value
  if ($v.release_state -ne 'released' -or $v.item_class -notin $classes -or !$v.visual_identity.dds_file) { continue }
  if (!$img.Contains("b:$($v.name)")) { $img["b:$($v.name)"] = $v.visual_identity.dds_file -replace '\.dds$', '.png' }
}
$paths = [Linq.Enumerable]::ToArray([Linq.Enumerable]::Distinct([string[]]@($img.Values))); [Array]::Sort($paths, [StringComparer]::Ordinal)
Write-Host "Downloading and packing $($paths.Count) images..."
$enc = [Drawing.Imaging.ImageCodecInfo]::GetImageEncoders() | Where-Object { $_.MimeType -eq 'image/jpeg' }
$ep = New-Object Drawing.Imaging.EncoderParameters 1
$ep.Param[0] = New-Object Drawing.Imaging.EncoderParameter ([Drawing.Imaging.Encoder]::Quality), ([long]$JpegQuality)
$bg = [Drawing.Color]::FromArgb(28, 23, 17)   # tile background colour in the page
$http = New-Object System.Net.Http.HttpClient
$packs = @{}; $ref = @{}; $num = 0; $failed = 0
$numOf = @{}; for ($q = 0; $q -lt $paths.Count; $q++) { $numOf[$paths[$q]] = $q }   # stable number per image path
for ($k = 0; $k -lt $paths.Count; $k += 24) {
  $batch = $paths[$k..([Math]::Min($k + 23, $paths.Count - 1))]
  $tasks = @{}; foreach ($p in $batch) { $tasks[$p] = $http.GetByteArrayAsync("$repoe/$p") }
  foreach ($p in $batch) {
    try {
      try { $bytes = $tasks[$p].GetAwaiter().GetResult() } catch { Start-Sleep 2; $bytes = $http.GetByteArrayAsync("$repoe/$p").GetAwaiter().GetResult() }
      $srcImg = [Drawing.Image]::FromStream((New-Object IO.MemoryStream(, $bytes)))
      $s = [Math]::Min([double]1, [double]$ImageSize / [Math]::Max($srcImg.Width, $srcImg.Height))
      $w = [Math]::Max(1, [int]($srcImg.Width * $s)); $h = [Math]::Max(1, [int]($srcImg.Height * $s))
      $bmp = New-Object Drawing.Bitmap $w, $h; $g = [Drawing.Graphics]::FromImage($bmp)
      $g.Clear($bg); $g.InterpolationMode = 'HighQualityBicubic'; $g.DrawImage($srcImg, 0, 0, $w, $h); $g.Dispose(); $srcImg.Dispose()
      $ms = New-Object IO.MemoryStream; $bmp.Save($ms, $enc, $ep); $bmp.Dispose()
      $seg = @(($p -replace '^Art/2DItems/', '').Split('/') | Where-Object { $_ -notin 'Uniques', 'Basetypes', 'Basetype', 'Unique' })
      $cat = (($seg[0..([Math]::Min(1, $seg.Count - 2))]) -join '-') -replace '[^A-Za-z0-9-]', ''
      if (!$cat) { $cat = 'misc' }
      if (!$packs.ContainsKey($cat)) { $packs[$cat] = [ordered]@{} }
      $packs[$cat]["$($numOf[$p])"] = [Convert]::ToBase64String($ms.ToArray())
      $ref[$p] = "$cat/$($numOf[$p])"; $num++
    } catch { $failed++ }
  }
}
if ($num -lt $paths.Count * 0.95) { throw "Only $num of $($paths.Count) images downloaded - image packs left unchanged." }
Get-ChildItem "$out\img\*.json" | Remove-Item
foreach ($c in ($packs.Keys | Sort-Object)) { [IO.File]::WriteAllText("$out\img\$c.json", (ConvertTo-Json -Compress $packs[$c])) }
$idx = [ordered]@{}; foreach ($key in $img.Keys) { if ($ref.ContainsKey($img[$key])) { $idx[$key] = $ref[$img[$key]] } }
[IO.File]::WriteAllText("$out\images.json", (ConvertTo-Json -Compress $idx))
Remove-Item -Recurse -Force $tmp
Write-Host "Done: $($outMods.Count) affix tiers, $($uniq.Count) uniques, $($pas.Count) passives, $num images in $($packs.Count) packs ($failed failed)."
