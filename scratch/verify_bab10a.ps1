$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Xml.Linq
Add-Type -AssemblyName System.Web.Extensions

$path = 'data-sm\tingkatan1-bab10a-perimeter.json'
$bytes = [System.IO.File]::ReadAllBytes((Join-Path $PWD $path))
$errors = New-Object System.Collections.ArrayList
$warnings = New-Object System.Collections.ArrayList

# 1. BOM check
if ($bytes.Length -ge 3 -and $bytes[0] -eq 0xEF -and $bytes[1] -eq 0xBB -and $bytes[2] -eq 0xBF) {
    [void]$warnings.Add('UTF-8 BOM detected')
}

$raw = [System.Text.Encoding]::UTF8.GetString($bytes)

# 2. Parse JSON using JavaScriptSerializer (preserves key order? No, let's check both ConvertFrom-Json and regex for param order, or use .NET)
$ser = New-Object System.Web.Script.Serialization.JavaScriptSerializer
$ser.MaxJsonLength = 50MB
try {
    $data = $raw | ConvertFrom-Json
} catch {
    [void]$errors.Add("JSON parse failed: $_")
}

# Helper: recursive string collector
function Collect-Strings($node, [string]$prefix, $list) {
    if ($null -eq $node) { return }
    if ($node -is [string]) {
        [void]$list.Add([PSCustomObject]@{ Path = $prefix; Value = $node })
        return
    }
    if ($node -is [System.Collections.IEnumerable] -and -not ($node -is [System.Management.Automation.PSCustomObject])) {
        $i = 0
        foreach ($item in $node) {
            Collect-Strings $item "$prefix[$i]" $list
            $i++
        }
        return
    }
    if ($node -is [System.Management.Automation.PSCustomObject]) {
        foreach ($prop in $node.PSObject.Properties) {
            $next = if ($prefix) { "$prefix.$($prop.Name)" } else { $prop.Name }
            Collect-Strings $prop.Value $next $list
        }
    }
}

function Test-SvgXml([string]$svg, [string]$label) {
    if ([string]::IsNullOrWhiteSpace($svg)) {
        [void]$errors.Add("$label`: Empty SVG")
        return
    }
    $t = $svg.Trim()
    if ($t -notmatch '^<svg\b' -or $t -notmatch '</svg>$') {
        [void]$errors.Add("$label`: Must start with <svg> and end with </svg>")
        return
    }
    if ($t -notmatch 'viewBox="0 0 440 ') {
        [void]$errors.Add("$label`: Missing viewBox='0 0 440 ...'")
    }
    try {
        [void][System.Xml.Linq.XDocument]::Parse($t)
    } catch {
        [void]$errors.Add("$label`: XML parse error: $($_.Exception.Message)")
    }
}

# 3. Scan all strings for raw \n, artifacts, and leaked internal phrases
$allStrings = New-Object System.Collections.ArrayList
Collect-Strings $data '' $allStrings
foreach ($s in $allStrings) {
    if ($s.Value -match '\\n' -or $s.Value -match "`n" -or $s.Value -match "`r") {
        [void]$errors.Add("$($s.Path): Raw newline detected")
    }
    if ($s.Value -match '\b(TODO|TBD|FIXME|XXX|undefined|NaN)\b' -or $s.Value -match 'tanpa\s+bocor\s+jawapan' -or $s.Value -match 'file://') {
        [void]$warnings.Add("$($s.Path): Forbidden artifact or internal phrase detected")
    }
    if ($s.Path -notmatch '^generators\[' -and $s.Value -match '\{\{[^}]+\}\}') {
        [void]$errors.Add("$($s.Path): Unfilled template in static data")
    }
}

# 4. Meta & Notes
if ($data.meta.id -ne 'math-f1-bab10a-perimeter') { [void]$errors.Add("meta.id mismatch: $($data.meta.id)") }
$notesSec = $data.meta.notes.sections
if ($notesSec.Count -ne 5) { [void]$errors.Add("Expected 5 notes sections, got $($notesSec.Count)") }
for ($i = 0; $i -lt $notesSec.Count; $i++) {
    $sec = $notesSec[$i]
    Test-SvgXml $sec.svg.bm "notes.sections[$i].svg.bm"
    Test-SvgXml $sec.svg.en "notes.sections[$i].svg.en"
}

# 5. Static Questions (36)
$qs = $data.questions
if ($qs.Count -ne 36) { [void]$errors.Add("Expected 36 static questions, got $($qs.Count)") }

$diffCounts = @{ easy = 0; medium = 0; hard = 0 }
$subCounts = @{}
$ansDist = @{ 0 = 0; 1 = 0; 2 = 0; 3 = 0 }
$promptBmSet = New-Object 'System.Collections.Generic.HashSet[string]'
$promptEnSet = New-Object 'System.Collections.Generic.HashSet[string]'
$skelSet = New-Object 'System.Collections.Generic.HashSet[string]'

for ($i = 0; $i -lt $qs.Count; $i++) {
    $q = $qs[$i]
    $ql = "questions[$i] ($($q.id))"
    if (-not $promptBmSet.Add($q.prompt.bm.Trim().ToLower())) { [void]$errors.Add("$ql`: Duplicate prompt.bm") }
    if (-not $promptEnSet.Add($q.prompt.en.Trim().ToLower())) { [void]$errors.Add("$ql`: Duplicate prompt.en") }

    $skel = ($q.prompt.bm -replace '−','-' -replace '-?\d+(?:\.\d+)?','#' -replace '\s+',' ').Trim().ToLower()
    $wc = ([regex]::Matches($skel, '[a-z]+')).Count
    if ($wc -ge 6 -and -not $skelSet.Add($skel)) {
        [void]$warnings.Add("$ql`: Similar prompt skeleton")
    }

    $diffCounts[$q.difficulty]++
    if (-not $subCounts.ContainsKey($q.subtopic_id)) { $subCounts[$q.subtopic_id] = 0 }
    $subCounts[$q.subtopic_id]++
    $ansDist[[int]$q.answerIndex]++

    if ($i -ge 2 -and $qs[$i].answerIndex -eq $qs[$i-1].answerIndex -and $qs[$i].answerIndex -eq $qs[$i-2].answerIndex) {
        [void]$warnings.Add("$ql`: >2 identical answerIndex in a row ($($q.answerIndex))")
    }

    # Options uniqueness
    $obm = New-Object 'System.Collections.Generic.HashSet[string]'
    $oen = New-Object 'System.Collections.Generic.HashSet[string]'
    foreach ($opt in $q.options) {
        if (-not $obm.Add($opt.bm.Trim().ToLower())) { [void]$errors.Add("$ql`: Duplicate option.bm '$($opt.bm)'") }
        if (-not $oen.Add($opt.en.Trim().ToLower())) { [void]$errors.Add("$ql`: Duplicate option.en '$($opt.en)'") }
    }

    # Check answer leak in scratchEquation
    $ansBm = $q.options[$q.answerIndex].bm.Trim()
    if ($ansBm.Length -ge 3 -and $q.scratchEquation.bm.Contains($ansBm)) {
        [void]$warnings.Add("$ql`: Possible answer leak in scratchEquation.bm ('$ansBm')")
    }
    if ($q.prompt.bm -match "\(\s*$([regex]::Escape($ansBm))\s*\)") {
        [void]$warnings.Add("$ql`: Possible answer leak in prompt.bm")
    }

    # Methods m1 & m2 (4 steps each)
    foreach ($mk in @('m1', 'm2')) {
        $m = $q.methods.$mk
        if ($m.steps.Count -ne 4) { [void]$errors.Add("$ql.$mk`: Expected 4 steps, got $($m.steps.Count)") }
        for ($si = 0; $si -lt $m.steps.Count; $si++) {
            $st = $m.steps[$si]
            Test-SvgXml $st.svg.bm "$ql.$mk.steps[$si].svg.bm"
            Test-SvgXml $st.svg.en "$ql.$mk.steps[$si].svg.en"
        }
    }
}

# 6. Generators (5) + Exhaustive Cartesian Product
function Eval-Expr([string]$expr, $env) {
    $e = $expr
    # Replace longest keys first to avoid partial replacement
    $keys = $env.Keys | Sort-Object { $_.Length } -Descending
    foreach ($k in $keys) {
        $e = [regex]::Replace($e, "\b$([regex]::Escape($k))\b", [string]$env[$k])
    }
    $dt = New-Object System.Data.DataTable
    return [double]$dt.Compute($e, '')
}

function Interp-Str([string]$s, $env) {
    return [regex]::Replace($s, '\{\{\s*([^}]+)\s*\}\}', {
        param($m)
        $k = $m.Groups[1].Value.Trim()
        if ($env.ContainsKey($k)) { return [string]$env[$k] }
        return [string](Eval-Expr $k $env)
    })
}

$gens = $data.generators
if ($gens.Count -ne 5) { [void]$errors.Add("Expected 5 generators, got $($gens.Count)") }

$totalCombos = 0
for ($gi = 0; $gi -lt $gens.Count; $gi++) {
    $g = $gens[$gi]
    $gl = "generators[$gi] ($($g.id))"

    # Check param dependency order
    $seen = New-Object 'System.Collections.Generic.HashSet[string]'
    $pickKeys = @()
    $allParamKeys = @($g.params.PSObject.Properties.Name)
    foreach ($pk in $allParamKeys) {
        $spec = $g.params.$pk
        if ($spec.type -eq 'pick') {
            $pickKeys += $pk
        } elseif ($spec.expr) {
            foreach ($m in [regex]::Matches($spec.expr, '[a-zA-Z_][a-zA-Z0-9_]*')) {
                $dep = $m.Value
                if ($allParamKeys -contains $dep -and -not $seen.Contains($dep)) {
                    [void]$errors.Add("$gl.params.$pk`: References '$dep' defined later!")
                }
            }
        }
        [void]$seen.Add($pk)
    }

    # Build Cartesian product of pickKeys
    $combos = @( @{} )
    foreach ($pk in $pickKeys) {
        $nextCombos = @()
        foreach ($c in $combos) {
            foreach ($v in $g.params.$pk.values) {
                $nc = @{}
                foreach ($ck in $c.Keys) { $nc[$ck] = $c[$ck] }
                $nc[$pk] = $v
                $nextCombos += $nc
            }
        }
        $combos = $nextCombos
    }

    $gCombos = $combos.Count
    $totalCombos += $gCombos
    if ($gCombos -lt 16) { [void]$errors.Add("$gl`: Only $gCombos combinations (<16)") }

    $checkedSvg = $false
    foreach ($env in $combos) {
        # Sequential evaluation of expr params
        foreach ($pk in $allParamKeys) {
            $spec = $g.params.$pk
            if ($spec.expr) {
                $env[$pk] = [int][math]::Round((Eval-Expr $spec.expr $env))
            }
        }
        $obm = New-Object 'System.Collections.Generic.HashSet[string]'
        $oen = New-Object 'System.Collections.Generic.HashSet[string]'
        $optListBm = @()
        foreach ($opt in $g.options) {
            $b = (Interp-Str $opt.bm $env).Trim()
            $e = (Interp-Str $opt.en $env).Trim()
            $optListBm += $b
            if (-not $obm.Add($b.ToLower())) { [void]$errors.Add("$gl`: Option collision BM [$($optListBm -join ', ')]") }
            if (-not $oen.Add($e.ToLower())) { [void]$errors.Add("$gl`: Option collision EN") }
        }
        $expectedAns = (Interp-Str $g.answer $env).Trim()
        if ($optListBm[$g.answerIndex] -ne $expectedAns) {
            [void]$errors.Add("$gl`: answer '$expectedAns' != options[$($g.answerIndex)] '$($optListBm[$g.answerIndex])'")
        }
        if (-not $checkedSvg) {
            $checkedSvg = $true
            foreach ($mk in @('m1', 'm2')) {
                for ($si = 0; $si -lt $g.methods.$mk.steps.Count; $si++) {
                    $st = $g.methods.$mk.steps[$si]
                    Test-SvgXml (Interp-Str $st.svg.bm $env) "$gl.$mk.steps[$si].svg.bm"
                    Test-SvgXml (Interp-Str $st.svg.en $env) "$gl.$mk.steps[$si].svg.en"
                }
            }
        }
    }
    Write-Output "Generator $($g.id): $gCombos Cartesian combinations verified"
}

Write-Output "--- SUMMARY ---"
Write-Output "Errors: $($errors.Count) | Warnings: $($warnings.Count)"
Write-Output "Difficulty: easy=$($diffCounts['easy']), medium=$($diffCounts['medium']), hard=$($diffCounts['hard'])"
Write-Output "AnswerIndex: 0=$($ansDist[0]), 1=$($ansDist[1]), 2=$($ansDist[2]), 3=$($ansDist[3])"
Write-Output "Subtopics: $(($subCounts.GetEnumerator() | Sort-Object Name | ForEach-Object { "$($_.Key)=$($_.Value)" }) -join ', ')"
Write-Output "Total Cartesian Combinations Tested: $totalCombos"

if ($errors.Count -gt 0) {
    Write-Output "ERRORS:"
    $errors | ForEach-Object { Write-Output "  - $_" }
}
if ($warnings.Count -gt 0) {
    Write-Output "WARNINGS:"
    $warnings | ForEach-Object { Write-Output "  - $_" }
}
