# Packs files into an uncompressed Gothic VDF volume under SYSTEM\AUTORUN\ (where Union loads plugins
# and zParserExtender loads .d scripts from).
param(
    [Parameter(Mandatory)] [string[]] $Files,
    [Parameter(Mandatory)] [string] $Output,
    [string] $Comment = "ItemHighlight - Union plugin"
)

$ErrorActionPreference = 'Stop'
$Output = [IO.Path]::GetFullPath((Join-Path (Get-Location) $Output))
$enc = [Text.Encoding]::ASCII

function Get-Fixed([string]$s, [int]$len, [byte]$pad) {
    $b = New-Object byte[] $len
    for ($i = 0; $i -lt $len; $i++) { $b[$i] = $pad }
    $src = $enc.GetBytes($s)
    [Array]::Copy($src, $b, [Math]::Min($src.Length, $len))
    return ,$b
}

function Get-DosTime([datetime]$t) {
    $date = [uint64]((($t.Year - 1980) -shl 9) -bor ($t.Month -shl 5) -bor $t.Day)
    $time = [uint64](($t.Hour -shl 11) -bor ($t.Minute -shl 5) -bor [int][Math]::Floor($t.Second / 2))
    return [uint32]($date * 65536 + $time)
}

$DIR  = [uint64]2147483648
$LAST = [uint64]1073741824
$headerSize = 256 + 16 + 6 * 4   # 296
$entrySize  = 80

$payload = foreach ($f in $Files) {
    $full = (Resolve-Path $f).Path
    @{ Name = [IO.Path]::GetFileName($full).ToUpperInvariant(); Data = [IO.File]::ReadAllBytes($full) }
}

$entries = New-Object System.Collections.ArrayList
[void]$entries.Add(@{ Name = 'SYSTEM';  Offset = 1; Size = 0; Type = $DIR -bor $LAST; Attr = 0 })
[void]$entries.Add(@{ Name = 'AUTORUN'; Offset = 2; Size = 0; Type = $DIR -bor $LAST; Attr = 0 })

$offset = $headerSize + (2 + $payload.Count) * $entrySize
$total = 0
for ($i = 0; $i -lt $payload.Count; $i++) {
    $p = $payload[$i]
    $type = if ($i -eq $payload.Count - 1) { $LAST } else { [uint64]0 }
    [void]$entries.Add(@{ Name = $p.Name; Offset = $offset; Size = $p.Data.Length; Type = $type; Attr = 0x20 })
    $offset += $p.Data.Length
    $total  += $p.Data.Length
}

$ms = New-Object IO.MemoryStream
$bw = New-Object IO.BinaryWriter($ms)
$bw.Write((Get-Fixed $Comment 256 0x1A))
$bw.Write($enc.GetBytes("PSVDSC_V2.00`n`r`n`r"))   # note: LF CR LF CR, exactly as GothicVDFS writes it
$bw.Write([uint32]$entries.Count)      # entries
$bw.Write([uint32]$payload.Count)      # files
$bw.Write((Get-DosTime (Get-Date)))    # timestamp
$bw.Write([uint32]$total)              # data size
$bw.Write([uint32]$headerSize)         # root catalog offset
$bw.Write([uint32]0x50)                # 0x50 = uncompressed volume (0xA0 would mean Union-compressed data)
foreach ($e in $entries) {
    $bw.Write((Get-Fixed $e.Name 64 0x20))
    $bw.Write([uint32]$e.Offset)
    $bw.Write([uint32]$e.Size)
    $bw.Write([uint32]$e.Type)
    $bw.Write([uint32]$e.Attr)
}
foreach ($p in $payload) { $bw.Write($p.Data) }
$bw.Flush()

$outDir = Split-Path -Parent $Output
if ($outDir) { New-Item -ItemType Directory -Force $outDir | Out-Null }
[IO.File]::WriteAllBytes($Output, $ms.ToArray())
foreach ($p in $payload) { Write-Host "Packed SYSTEM\AUTORUN\$($p.Name) ($($p.Data.Length) bytes)" }
Write-Host "-> $Output"
