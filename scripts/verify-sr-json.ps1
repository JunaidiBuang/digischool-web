# DigiSchool.my - PowerShell/.NET Automated JSON Verifier for SR (Tahun 1-6)
# Mirrors scripts/verify-sr-json.js (Masterplan v4.2) for environments without Node.js.
param(
  [string[]]$Targets = @('data-sr'),
  [int]$MinQuestions = 26,
  [int]$RecommendedQuestions = 30,
  [switch]$StrictWarnings
)

$ErrorActionPreference = 'Stop'

$script:VALID_SCRATCH = [System.Collections.Generic.HashSet[string]]::new([string[]]@(
  'bentuk-lazim','tukar-unit','pecahan-bar','puluh-sa','ratus-puluh-sa','rm-sen','equation'
))

function Test-NonEmptyString { param($v) return ($v -is [string]) -and ($v.Trim().Length -gt 0) }

function Get-BiFields {
  param($field)
  if ($null -eq $field -or $field -is [string] -or $field -is [ValueType] -or $field -is [array]) {
    return @{ bm = ''; en = ''; valid = $false }
  }
  $bm = if ($field.PSObject.Properties['bm'] -and $field.bm -is [string]) { $field.bm.Trim() } else { '' }
  $en = if ($field.PSObject.Properties['en'] -and $field.en -is [string]) { $field.en.Trim() } else { '' }
  return @{ bm = $bm; en = $en; valid = ($bm.Length -gt 0 -and $en.Length -gt 0) }
}

function Normalize-Text {
  param([string]$s)
  if ($null -eq $s) { return '' }
  return ([regex]::Replace($s.Trim(), '\s+', ' ')).ToLowerInvariant()
}

function Strip-SvgTags {
  param([string]$svg)
  if ($null -eq $svg) { return '' }
  return ([regex]::Replace([regex]::Replace($svg, '<[^>]+>', ' '), '\s+', ' ')).Trim()
}

function Test-SvgMarkup {
  param([string]$rawSvg)
  if (-not ($rawSvg -is [string]) -or -not $rawSvg.Trim()) {
    return @{ ok = $false; reason = 'SVG kosong / bukan rentetan' }
  }
  $trimmed = $rawSvg.Trim()
  if ($trimmed -notmatch '(?is)^<svg\b' -or $trimmed -notmatch '(?is)</svg>\s*$') {
    return @{ ok = $false; reason = 'Markup SVG mesti bermula dengan <svg> dan berakhir dengan </svg>' }
  }
  if ($trimmed -match '(?i)<script\b|<foreignObject\b|javascript:|<[^>]*\bon\w+\s*=') {
    return @{ ok = $false; reason = 'SVG mengandungi tag/atribut tidak selamat' }
  }
  if ($trimmed -match '&(?!(?:amp|lt|gt|quot|apos|#\d+|#x[0-9a-fA-F]+);)') {
    return @{ ok = $false; reason = 'SVG mengandungi aksara "&" tidak di-escape' }
  }
  try {
    $null = [xml]$trimmed
  } catch {
    return @{ ok = $false; reason = "XML SVG tidak sah: $($_.Exception.Message)" }
  }
  return @{ ok = $true }
}

function Collect-Strings {
  param($node, [string]$prefix, [System.Collections.ArrayList]$out)
  if ($null -eq $node) { return }
  if ($node -is [string]) {
    [void]$out.Add([pscustomobject]@{ path = $prefix; value = $node })
    return
  }
  if ($node -is [System.Collections.IEnumerable] -and -not ($node -is [System.Collections.IDictionary])) {
    $idx = 0
    foreach ($item in $node) {
      Collect-Strings $item "${prefix}[$idx]" $out
      $idx++
    }
    return
  }
  if ($node.PSObject) {
    foreach ($prop in $node.PSObject.Properties) {
      $p = if ($prefix) { "$prefix.$($prop.Name)" } else { $prop.Name }
      Collect-Strings $prop.Value $p $out
    }
  }
}

function Scan-Artifacts {
  param($node, [string]$prefix, [bool]$allowTemplates = $false)
  $errors = New-Object System.Collections.ArrayList
  $warnings = New-Object System.Collections.ArrayList
  $strings = New-Object System.Collections.ArrayList
  Collect-Strings $node $prefix $strings

  foreach ($item in $strings) {
    $v = $item.value; $p = $item.path
    if (-not $allowTemplates -and $v -match '\{\{[^}]+\}\}') {
      [void]$errors.Add("${p}: Templat belum diisi ({{...}}) tertinggal dalam data statik")
    }
    if ($v -cmatch '\\n') { [void]$errors.Add("${p}: Aksara '\n' mentah dikesan dalam teks") }
    if ($v -cmatch '\bundefined\b') { [void]$errors.Add("${p}: Nilai 'undefined' tertinggal") }
    if ($v -cmatch '\bNaN\b') { [void]$errors.Add("${p}: Nilai 'NaN' tertinggal") }
    if ($v -match '(?i)tanpa\s+bocor\s+jawapan') { [void]$errors.Add("${p}: Frasa teknikal dalaman terdedah kepada murid") }
    if ($v.Contains([char]0xFFFD)) { [void]$errors.Add("${p}: Aksara rosak (UTF-8 replacement) dikesan") }

    if ($v -cmatch '\b(TODO|TBD|FIXME|XXX)\b') { [void]$warnings.Add("${p}: Penanda TODO/TBD/FIXME tertinggal") }
    if ($v -match '(?i)\blorem\s+ipsum\b') { [void]$warnings.Add("${p}: Teks contoh lorem ipsum tertinggal") }
    if ($v -match '(?i)\bplaceholder\b') { [void]$warnings.Add("${p}: Perkataan placeholder tertinggal") }
    if ($v -match '\?\?+') { [void]$warnings.Add("${p}: Tanda soal berganda ('??') mencurigakan") }
  }
  return @{ errors = $errors; warnings = $warnings }
}

function Test-LongDivisionSvgAndSteps {
  param($mObj, [string]$mKey, [string]$qLabel)
  $errors = New-Object System.Collections.ArrayList
  $warnings = New-Object System.Collections.ArrayList
  $mTitle = Get-BiFields $mObj.title
  $isLongDiv = ("$($mTitle.bm) $($mTitle.en)") -match '(?i)bahagi panjang|long division'

  for ($sIdx = 0; $sIdx -lt $mObj.steps.Count; $sIdx++) {
    $step = $mObj.steps[$sIdx]
    $sLabel = "$qLabel.methods.$mKey.steps[$sIdx]"
    $bmSvg = if ($step.svg -and $step.svg.bm -is [string]) { $step.svg.bm } else { '' }
    $enSvg = if ($step.svg -and $step.svg.en -is [string]) { $step.svg.en } else { '' }
    $hasDivRoof = ($bmSvg -match '<path[^>]*d="M\s*[\d.]+\s+[\d.]+\s+Q[^"]*L\s*[\d.]+\s+[\d.]+"') -or ($bmSvg -match '<path[^>]*d="M\s*[\d.]+\s+[\d.]+\s+H\s*[\d.]+"')
    if (-not $isLongDiv -and -not $hasDivRoof) { continue }

    $divisorNum = 0
    $dm = [regex]::Match($bmSvg, '<text[^>]*\by="(?:9[0-9]|10[0-9])"[^>]*text-anchor="end"[^>]*>(\d+)</text>')
    if ($dm.Success) { $divisorNum = [int]$dm.Groups[1].Value }

    if ($divisorNum -lt 1000) {
      $surfaces = @(
        @{ name = 'bm'; val = [string]$step.bm },
        @{ name = 'en'; val = [string]$step.en },
        @{ name = 'svg.bm'; val = (Strip-SvgTags $bmSvg) },
        @{ name = 'svg.en'; val = (Strip-SvgTags $enSvg) }
      )
      $symMinus = [string][char]0x2212
      foreach ($sf in $surfaces) {
        $mb = [regex]::Match($sf.val, "(?:^|[\s(])[$symMinus\-]\s*([1-9]\d{0,2}(?:\s?000){1,2}|[1-9]\d{3,})\b")
        if ($mb.Success) {
          $digitsOnly = $mb.Groups[1].Value -replace '\s+', ''
          if ($digitsOnly.Length -ge 4 -and [long]$digitsOnly -ge 1000) {
            [void]$errors.Add("${sLabel}.$($sf.name): Kaedah tolak blok nilai penuh (`"$($mb.Value.Trim())`") dikesan pada bahagi panjang.")
          }
        }
      }

      if ($hasDivRoof -and $bmSvg) {
        $byY = @{}
        $nodeMatches = [regex]::Matches($bmSvg, '<text\b([^>]*)>([^<]*)</text>')
        foreach ($nm in $nodeMatches) {
          $attrs = $nm.Groups[1].Value
          $content = $nm.Groups[2].Value.Trim()
          $xm = [regex]::Match($attrs, '\bx="([\d.]+)"')
          $ym = [regex]::Match($attrs, '\by="([\d.]+)"')
          if ($xm.Success -and $ym.Success) {
            $xv = [double]$xm.Groups[1].Value
            if ($xv -ge 235) { continue }
            $yk = [int][Math]::Round([double]$ym.Groups[1].Value)
            if (-not $byY.ContainsKey($yk)) { $byY[$yk] = New-Object System.Collections.ArrayList }
            [void]$byY[$yk].Add([pscustomobject]@{ x = $xv; content = $content })
          }
        }
        foreach ($yk in $byY.Keys) {
          $sorted = $byY[$yk] | Sort-Object x
          $joined = ($sorted | ForEach-Object { $_.content }) -join ''
          if ($joined -match "^[$symMinus\-]([1-9]\d{3,})$") {
            [void]$errors.Add("${sLabel}.svg.bm: Baris tolak blok nilai penuh (`"$joined`") dikesan dalam rajah bahagi panjang.")
          }
        }
      }
    }

    if ($hasDivRoof -and $bmSvg) {
      $warnedLegacy = $false
      $qMatches = [regex]::Matches($bmSvg, '<text\b([^>]*)>([^<]*)</text>')
      foreach ($qm in $qMatches) {
        $attrs = $qm.Groups[1].Value
        $content = $qm.Groups[2].Value.Trim()
        if ($attrs -notmatch '(?i)text-anchor="middle"') { continue }
        $xm = [regex]::Match($attrs, '\bx="([\d.]+)"')
        $ym = [regex]::Match($attrs, '\by="([\d.]+)"')
        if (-not $xm.Success -or -not $ym.Success) { continue }
        $xv = [double]$xm.Groups[1].Value; $yv = [double]$ym.Groups[1].Value
        if ($xv -lt 235 -and $yv -gt 38 -and $yv -lt 85 -and $content -match '^\d[\d\s]*$') {
          $compact = $content -replace '\s+', ''
          if ($compact.Length -ge 2) {
            [void]$errors.Add("${sLabel}.svg.bm: Penggunaan satu elemen <text text-anchor=`"middle`"> berpusat untuk hasil bahagi separa (`"$content`") yang tidak dipetakan pada grid lajur.")
          } elseif (-not $warnedLegacy) {
            $warnedLegacy = $true
            [void]$warnings.Add("${sLabel}.svg.bm: Digit hasil bahagi menggunakan text-anchor=`"middle`"; disyorkan guna grid lajur tetap dengan text-anchor=`"end`".")
          }
        }
      }
    }
  }
  return @{ errors = $errors; warnings = $warnings }
}

function Verify-SrFile {
  param([string]$FilePath)
  $errors = New-Object System.Collections.ArrayList
  $warnings = New-Object System.Collections.ArrayList
  $rel = $FilePath
  try {
    $bytes = [System.IO.File]::ReadAllBytes($FilePath)
    if ($bytes.Length -ge 3 -and $bytes[0] -eq 0xEF -and $bytes[1] -eq 0xBB -and $bytes[2] -eq 0xBF) {
      [void]$warnings.Add('Fail mempunyai UTF-8 BOM; disyorkan simpan sebagai UTF-8 tanpa BOM.')
    }
    $raw = [System.IO.File]::ReadAllText($FilePath, [System.Text.Encoding]::UTF8)
    $data = $raw | ConvertFrom-Json
  } catch {
    return @{ file = $rel; status = 'FAIL'; errors = @("Gagal membaca/menghurai JSON: $($_.Exception.Message)"); warnings = @() }
  }

  $meta = $data.meta
  if ($null -eq $meta) { [void]$errors.Add('Objek `meta` tiada.') }
  else {
    if (-not (Get-BiFields $meta.grade).valid) { [void]$errors.Add('`meta.grade` tidak lengkap.') }
    if (-not (Get-BiFields $meta.chapter).valid) { [void]$errors.Add('`meta.chapter` tidak lengkap.') }
    if (-not (Get-BiFields $meta.title).valid) { [void]$errors.Add('`meta.title` tidak lengkap.') }
    $notes = $meta.notes
    if ($null -eq $notes -or $null -eq $notes.sections -or $notes.sections.Count -lt 5) {
      [void]$errors.Add('`meta.notes.sections` mesti mengandungi sekurang-kurangnya 5 bahagian.')
    } else {
      for ($i = 0; $i -lt $notes.sections.Count; $i++) {
        $sec = $notes.sections[$i]
        if ($sec.svg) {
          foreach ($lang in @('bm','en')) {
            $sVal = $sec.svg.$lang
            if (Test-NonEmptyString $sVal) {
              $chk = Test-SvgMarkup $sVal
              if (-not $chk.ok) { [void]$errors.Add("meta.notes.sections[$i].svg.${lang}: $($chk.reason)") }
            }
          }
        }
      }
    }
    $mArt = Scan-Artifacts $meta 'meta' $false
    foreach ($e in $mArt.errors) { [void]$errors.Add($e) }
    foreach ($w in $mArt.warnings) { [void]$warnings.Add($w) }
  }

  $metaIdStr = if ($meta) { "$($meta.id) $((Get-BiFields $meta.title).bm)" } else { '' }
  $isBasicOps = "$rel $metaIdStr" -match '(?i)operasi[- ]?asas|basic[- ]?operations'
  $isCoreArith = $isBasicOps -or ("$rel $metaIdStr" -match '(?i)operasi[- ]?bergabung|anu|mixed[- ]?operations|unknown')

  $questions = @($data.questions)
  $generators = @($data.generators)
  $seenIds = @{}
  $seenBm = @{}
  $seenEn = @{}

  for ($idx = 0; $idx -lt $questions.Count; $idx++) {
    $q = $questions[$idx]
    $qId = if (Test-NonEmptyString $q.id) { $q.id.Trim() } else { "#$($idx + 1)" }
    $qLabel = "questions[$idx] ($qId)"

    if ($seenIds.ContainsKey($qId)) { [void]$errors.Add("${qLabel}: ID pendua '$qId'") } else { $seenIds[$qId] = $true }
    $pr = Get-BiFields $q.prompt
    if (-not $pr.valid) { [void]$errors.Add("${qLabel}.prompt tidak lengkap.") }
    else {
      $nbm = Normalize-Text $pr.bm; $nen = Normalize-Text $pr.en
      if ($seenBm.ContainsKey($nbm)) { [void]$errors.Add("${qLabel}: Soalan pendua BM") } else { $seenBm[$nbm] = $true }
      if ($seenEn.ContainsKey($nen)) { [void]$errors.Add("${qLabel}: Soalan pendua EN") } else { $seenEn[$nen] = $true }
    }

    if ($null -ne $q.clue) {
      $cl = Get-BiFields $q.clue
      if (-not $cl.valid) { [void]$errors.Add("${qLabel}.clue tidak lengkap.") }
      elseif ($cl.bm.Contains('=') -or $cl.en.Contains('=')) {
        [void]$errors.Add("${qLabel}.clue: Dikesan tanda '=' dalam medan clue.")
      }
    }

    if ($q.svg) {
      foreach ($lang in @('bm','en')) {
        $sv = if ($q.svg -is [string]) { $q.svg } else { $q.svg.$lang }
        if (Test-NonEmptyString $sv) {
          $chk = Test-SvgMarkup $sv
          if (-not $chk.ok) { [void]$errors.Add("${qLabel}.svg.${lang}: $($chk.reason)") }
        }
      }
    }

    $qSvgBm = if ($q.svg -is [string]) { $q.svg } elseif ($q.svg) { [string]$q.svg.bm } else { '' }
    $qSvgEn = if ($q.svg -is [string]) { '' } elseif ($q.svg) { [string]$q.svg.en } else { '' }
    $qtBm = Strip-SvgTags $qSvgBm; $qtEn = Strip-SvgTags $qSvgEn
    if ($qtBm -match '(?i)\bUndur\s*:|\bSongsang\b|\bSongsangkan\b|\bOperasi\s+Songsang\b' -or $qtEn -match '(?i)\bReverse\s*:|\bInvert\w*') {
      [void]$errors.Add("${qLabel}.svg: Kebocoran kata kunci jalan kerja ('Undur:'/'Songsang') pada kad soalan.")
    }
    $isRoutine = ($pr.bm -match '(?i)^(Hitung|Cari hasil|Cari beza|Cari jumlah|Cari nilai|Apakah nombor yang perlu diisi|Diberi\s+[a-z]\s*[+\-])') -or ($pr.en -match '(?i)^(Calculate|Find the value|Find the sum|Find the difference|What number)')
    if ($qSvgBm -match '(?i)STRATEGI\s+KBAT' -or $qSvgEn -match '(?i)HOTS\s+STRATEGY') {
      [void]$errors.Add("${qLabel}.svg: Label palsu STRATEGI KBAT dikesan.")
    }
    if ($isRoutine -and ($qSvgBm -match '(?i)\(KBAT\)' -or $qSvgEn -match '(?i)\(HOTS\)')) {
      [void]$errors.Add("${qLabel}.svg: Label (KBAT)/(HOTS) tidak sesuai pada pengiraan rutin.")
    }

    if (-not $q.options -or $q.options.Count -ne 4) {
      [void]$errors.Add("${qLabel}.options: Mesti tepat 4 pilihan.")
    } else {
      $bSet = New-Object System.Collections.Generic.HashSet[string]
      $eSet = New-Object System.Collections.Generic.HashSet[string]
      foreach ($opt in $q.options) {
        $ob = Get-BiFields $opt
        if (-not $ob.valid) { [void]$errors.Add("${qLabel}.options tidak lengkap.") }
        else {
          if (-not $bSet.Add((Normalize-Text $ob.bm))) { [void]$errors.Add("${qLabel}.options BM pendua.") }
          if (-not $eSet.Add((Normalize-Text $ob.en))) { [void]$errors.Add("${qLabel}.options EN pendua.") }
        }
      }
    }

    if ($null -eq $q.methods) {
      [void]$errors.Add("${qLabel}: Medan methods tiada.")
    } else {
      foreach ($mKey in @('m1','m2')) {
        $mObj = $q.methods.$mKey
        if ($null -eq $mObj) { [void]$errors.Add("${qLabel}.methods.${mKey} tiada."); continue }
        if (-not (Get-BiFields $mObj.title).valid) { [void]$errors.Add("${qLabel}.methods.${mKey}.title tidak lengkap.") }
        if (-not $mObj.steps -or $mObj.steps.Count -lt 4) {
          [void]$errors.Add("${qLabel}.methods.${mKey}.steps: Wajib >= 4 langkah (kini: $($mObj.steps.Count)).")
          continue
        }
        for ($sIdx = 0; $sIdx -lt $mObj.steps.Count; $sIdx++) {
          $st = $mObj.steps[$sIdx]
          if (-not (Get-BiFields $st).valid) { [void]$errors.Add("${qLabel}.methods.${mKey}.steps[$sIdx]: teks bm/en kosong.") }
          if ($null -eq $st.svg) { [void]$errors.Add("${qLabel}.methods.${mKey}.steps[$sIdx].svg tiada.") }
          else {
            foreach ($lang in @('bm','en')) {
              $chk = Test-SvgMarkup $st.svg.$lang
              if (-not $chk.ok) { [void]$errors.Add("${qLabel}.methods.${mKey}.steps[$sIdx].svg.${lang}: $($chk.reason)") }
            }
          }
        }
        $dc = Test-LongDivisionSvgAndSteps $mObj $mKey $qLabel
        foreach ($e in $dc.errors) { [void]$errors.Add($e) }
        foreach ($w in $dc.warnings) { [void]$warnings.Add($w) }
      }
    }

    if ($isCoreArith -and $q.methods -and $q.methods.m1) {
      $isNoCalc = $pr.bm -match '(?i)tanpa mengira bentuk lazim|keluarga fakta|^diberi\s+[\d\s]+|apakah anu dalam situasi|ayat matematik manakah'
      if (-not $isNoCalc) {
        $m1t = Get-BiFields $q.methods.m1.title
        if (-not ($m1t.bm -match '(?i)bentuk lazim|bahagi panjang' -or $m1t.en -match '(?i)vertical form|long division')) {
          [void]$errors.Add("${qLabel}.methods.m1: Wajib Bentuk Lazim / Bahagi Panjang.")
        }
        for ($sIdx = 0; $sIdx -lt $q.methods.m1.steps.Count; $sIdx++) {
          if ($q.methods.m1.steps[$sIdx].svg.bm -match 'viewBox="0 0 440 162"') {
            [void]$errors.Add("${qLabel}.methods.m1.steps[$sIdx].svg: Masih guna templat lama 440x162.")
          }
        }
      }
    }

    $art = Scan-Artifacts $q $qLabel $false
    foreach ($e in $art.errors) { [void]$errors.Add($e) }
    foreach ($w in $art.warnings) { [void]$warnings.Add($w) }

    $allCardStrings = New-Object System.Collections.ArrayList
    Collect-Strings $q $qLabel $allCardStrings
    foreach ($cs in $allCardStrings) {
      $clean = if ($cs.value.StartsWith('<svg')) { Strip-SvgTags $cs.value } else { $cs.value }
      $sm = [regex]::Match($clean, '\b\d+(?:\.\d+)?k\b')
      if ($sm.Success) {
        [void]$errors.Add("$($cs.path): Singkatan tidak formal '$($sm.Value)' dikesan.")
      }
    }
  }

  $genSlots = 0
  for ($gIdx = 0; $gIdx -lt $generators.Count; $gIdx++) {
    $g = $generators[$gIdx]
    $cnt = if ($g.count) { [int]$g.count } else { 1 }
    $genSlots += $cnt
    $ga = Scan-Artifacts $g "generators[$gIdx]" $true
    foreach ($e in $ga.errors) { [void]$errors.Add($e) }
    foreach ($w in $ga.warnings) { [void]$warnings.Add($w) }
    if ($g.methods) {
      foreach ($mKey in @('m1','m2')) {
        $mObj = $g.methods.$mKey
        if ($mObj -and $mObj.steps) {
          if ($mObj.steps.Count -lt 4) { [void]$errors.Add("generators[$gIdx].methods.${mKey}.steps < 4") }
          $dc = Test-LongDivisionSvgAndSteps $mObj $mKey "generators[$gIdx] ($($g.id))"
          foreach ($e in $dc.errors) { [void]$errors.Add($e) }
          foreach ($w in $dc.warnings) { [void]$warnings.Add($w) }
        }
      }
    }
  }

  $effPool = $seenBm.Count + $genSlots
  if ($effPool -lt $MinQuestions) {
    [void]$errors.Add("Expandable Set: $effPool < minimum $MinQuestions.")
  } elseif ($effPool -lt $RecommendedQuestions) {
    [void]$warnings.Add("Expandable Set: $effPool < sasaran $RecommendedQuestions+.")
  }

  return @{
    file = $rel
    status = if ($errors.Count -eq 0) { 'PASS' } else { 'FAIL' }
    staticCount = $questions.Count
    genCount = $generators.Count
    genSlots = $genSlots
    effectivePool = $effPool
    errors = $errors.ToArray()
    warnings = $warnings.ToArray()
  }
}

$files = New-Object System.Collections.ArrayList
foreach ($t in $Targets) {
  if (Test-Path $t -PathType Container) {
    Get-ChildItem -Path $t -Filter '*.json' | Sort-Object Name | ForEach-Object { [void]$files.Add($_.FullName) }
  } elseif (Test-Path $t -PathType Leaf) {
    [void]$files.Add((Resolve-Path $t).Path)
  } else {
    Write-Error "Laluan tidak ditemui: $t"
  }
}

Write-Output "===================================================================="
Write-Output "DigiSchool.my - Semakan Automatik JSON SR (PowerShell/.NET v4.2)"
Write-Output "Fail disemak: $($files.Count)"
Write-Output "===================================================================="

$passCount = 0; $failCount = 0; $warnTotal = 0
foreach ($f in $files) {
  $res = Verify-SrFile -FilePath $f
  $effFail = ($res.status -eq 'FAIL') -or ($StrictWarnings -and $res.warnings.Count -gt 0)
  $stStr = if ($effFail) { 'FAIL' } else { 'PASS' }
  if ($stStr -eq 'PASS') { $passCount++ } else { $failCount++ }
  $warnTotal += $res.warnings.Count

  Write-Output "[$stStr] $($res.file)"
  Write-Output "  Pool: $($res.staticCount) statik + $($res.genCount) penjana ($($res.genSlots) slot) = $($res.effectivePool) kad"
  if ($res.errors.Count -gt 0) {
    Write-Output "  Ralat ($($res.errors.Count)):"
    foreach ($e in $res.errors) { Write-Output "    - [ERROR] $e" }
  }
  if ($res.warnings.Count -gt 0) {
    Write-Output "  Amaran ($($res.warnings.Count)):"
    foreach ($w in $res.warnings) { Write-Output "    - [WARN]  $w" }
  }
  Write-Output ""
}

Write-Output "--------------------------------------------------------------------"
Write-Output "KEPUTUSAN KESELURUHAN: PASS = $passCount, FAIL = $failCount, AMARAN = $warnTotal"
Write-Output "--------------------------------------------------------------------"
if ($failCount -gt 0) { exit 1 }
