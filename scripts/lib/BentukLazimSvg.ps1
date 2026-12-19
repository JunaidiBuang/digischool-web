# DigiSchool.my - Deterministic Bentuk Lazim SVG Grid Builder (PowerShell 5.1 Mirror)
# Mirrors scripts/lib/bentuk-lazim-svg.js (Masterplan v4.2)

$script:SYM_MINUS = [string][char]0x2212
$script:SYM_MUL   = [string][char]0x00D7
$script:SYM_DIV   = [string][char]0x00F7
$script:SYM_DOT   = [string][char]0x2022
$script:SYM_ARROW = [string][char]0x2192
$script:SYM_DOWN  = [string][char]0x2193
$script:SYM_CHECK = [string][char]0x2713

function Esc-Xml {
  param([string]$Text)
  if ($null -eq $Text) { return '' }
  return $Text.Replace('&', '&amp;').Replace('<', '&lt;').Replace('>', '&gt;').Replace('"', '&quot;')
}

function Format-NumSpaced {
  param([long]$Num)
  $s = [string][Math]::Abs($Num)
  return [regex]::Replace($s, '\B(?=(\d{3})+(?!\d))', ' ')
}

function Get-PlaceNameBm {
  param([int]$IdxFromRight)
  $names = @('Sa', 'Puluh', 'Ratus', 'Ribu', 'Puluh Ribu', 'Ratus Ribu', 'Juta')
  if ($IdxFromRight -ge 0 -and $IdxFromRight -lt $names.Count) { return $names[$IdxFromRight] }
  return "Lajur $($IdxFromRight + 1)"
}

function Get-PlaceNameEn {
  param([int]$IdxFromRight)
  $names = @('Ones', 'Tens', 'Hundreds', 'Thousands', 'Ten Thousands', 'Hundred Thousands', 'Millions')
  if ($IdxFromRight -ge 0 -and $IdxFromRight -lt $names.Count) { return $names[$IdxFromRight] }
  return "Column $($IdxFromRight + 1)"
}

function Get-PlaceShortBm {
  param([int]$IdxFromRight)
  $names = @('S', 'Pu', 'Ra', 'R', 'PuR', 'RaR', 'J')
  if ($IdxFromRight -ge 0 -and $IdxFromRight -lt $names.Count) { return $names[$IdxFromRight] }
  return ''
}

function Get-PlaceShortEn {
  param([int]$IdxFromRight)
  $names = @('O', 'T', 'H', 'Th', 'TTh', 'HTh', 'M')
  if ($IdxFromRight -ge 0 -and $IdxFromRight -lt $names.Count) { return $names[$IdxFromRight] }
  return ''
}

function Get-ColX {
  param([int]$NumCols, [int]$RightEdgeX, [int]$Dx)
  $cols = @()
  for ($i = 0; $i -lt $NumCols; $i++) {
    $cols += ($RightEdgeX - ($NumCols - 1 - $i) * $Dx)
  }
  return $cols
}

function New-SvgTextEnd {
  param(
    [double]$X,
    [double]$Y,
    [string]$Text,
    [double]$Size = 18,
    [int]$Weight = 700,
    [string]$Fill = '#f8fafc',
    [string]$Family = 'JetBrains Mono, monospace'
  )
  return "<text x=`"$X`" y=`"$Y`" text-anchor=`"end`" font-family=`"$Family`" font-size=`"$Size`" font-weight=`"$Weight`" fill=`"$Fill`">$(Esc-Xml $Text)</text>"
}

function Build-FrameSvg {
  param(
    [int]$Height,
    [int]$StepIdx,
    [int]$TotalSteps,
    [string]$Lang,
    [string[]]$LeftItems,
    [string]$RightTitle,
    [string[]]$RightLines,
    [bool]$IsFinal
  )
  $isBM = ($Lang -eq 'bm')
  $badgeText = if ($isBM) {
    "KAEDAH 1 $($script:SYM_DOT) LANGKAH $($StepIdx + 1)/$TotalSteps"
  } else {
    "METHOD 1 $($script:SYM_DOT) STEP $($StepIdx + 1)/$TotalSteps"
  }

  $panelH = $Height - 48
  $rightFill = if ($IsFinal) { '#065f46' } else { '#1e293b' }
  $rightStroke = if ($IsFinal) { '#34d399' } else { '#38bdf8' }
  $rightStrokeW = if ($IsFinal) { '1.5' } else { '1.3' }

  $sb = New-Object System.Text.StringBuilder
  [void]$sb.Append("<svg viewBox=`"0 0 440 $Height`" xmlns=`"http://www.w3.org/2000/svg`" style=`"width:100%;max-width:440px;height:auto;`">")
  [void]$sb.Append("<rect x=`"4`" y=`"4`" width=`"432`" height=`"$($Height - 8)`" rx=`"12`" fill=`"#0f172a`"/>")
  [void]$sb.Append("<rect x=`"14`" y=`"10`" width=`"198`" height=`"22`" rx=`"6`" fill=`"#1e293b`" stroke=`"#334155`" stroke-width=`"1`"/>")
  [void]$sb.Append("<text x=`"113`" y=`"25`" text-anchor=`"middle`" font-family=`"JetBrains Mono, monospace`" font-size=`"10`" font-weight=`"700`" fill=`"#f8fafc`">$(Esc-Xml $badgeText)</text>")
  [void]$sb.Append("<rect x=`"14`" y=`"38`" width=`"218`" height=`"$panelH`" rx=`"10`" fill=`"#111c33`" stroke=`"#233554`" stroke-width=`"1.2`"/>")
  foreach ($item in $LeftItems) { [void]$sb.Append($item) }
  [void]$sb.Append("<rect x=`"240`" y=`"38`" width=`"186`" height=`"$panelH`" rx=`"10`" fill=`"$rightFill`" stroke=`"$rightStroke`" stroke-width=`"$rightStrokeW`"/>")

  if ($IsFinal) {
    $midY = [int][Math]::Round(38 + $panelH / 2.0)
    [void]$sb.Append("<text x=`"333`" y=`"$($midY - 26)`" text-anchor=`"middle`" font-family=`"Plus Jakarta Sans, sans-serif`" font-size=`"11`" font-weight=`"700`" fill=`"#a7f3d0`">$(Esc-Xml $RightTitle)</text>")
    $l0 = if ($RightLines.Count -gt 0) { $RightLines[0] } else { '' }
    [void]$sb.Append("<text x=`"333`" y=`"$($midY + 6)`" text-anchor=`"middle`" font-family=`"JetBrains Mono, monospace`" font-size=`"19`" font-weight=`"800`" fill=`"#ffffff`">$(Esc-Xml $l0)</text>")
    if ($RightLines.Count -gt 1 -and $RightLines[1]) {
      [void]$sb.Append("<text x=`"333`" y=`"$($midY + 30)`" text-anchor=`"middle`" font-family=`"Plus Jakarta Sans, sans-serif`" font-size=`"10`" font-weight=`"700`" fill=`"#d1fae5`">$(Esc-Xml $RightLines[1])</text>")
    }
  } else {
    [void]$sb.Append("<text x=`"333`" y=`"64`" text-anchor=`"middle`" font-family=`"Plus Jakarta Sans, sans-serif`" font-size=`"11`" font-weight=`"800`" fill=`"#fbbf24`">$(Esc-Xml $RightTitle)</text>")
    [void]$sb.Append("<line x1=`"252`" y1=`"74`" x2=`"414`" y2=`"74`" stroke=`"#334155`" stroke-width=`"1`"/>")
    $lineStartY = 98
    $lineGap = 23
    for ($idx = 0; $idx -lt $RightLines.Count; $idx++) {
      $fill = if ($idx -eq ($RightLines.Count - 1) -and $RightLines.Count -ge 3) { '#fde68a' } else { '#e2e8f0' }
      [void]$sb.Append("<text x=`"333`" y=`"$($lineStartY + $idx * $lineGap)`" text-anchor=`"middle`" font-family=`"JetBrains Mono, monospace`" font-size=`"11`" font-weight=`"700`" fill=`"$fill`">$(Esc-Xml $RightLines[$idx])</text>")
    }
  }

  [void]$sb.Append('</svg>')
  return $sb.ToString()
}

function Build-DivMethod {
  param([long]$Dividend, [long]$Divisor)
  if ($Dividend -lt 0 -or $Divisor -le 0) { throw "Invalid division operands" }

  $nStr = [string]$Dividend
  $numCols = $nStr.Length
  $dx = if ($numCols -ge 6) { 19 } else { 20 }
  $colX = Get-ColX -NumCols $numCols -RightEdgeX 214 -Dx $dx
  $roofStartX = $colX[0] - 20
  $divisorX = $roofStartX - 10

  $stages = New-Object System.Collections.ArrayList
  $idx = 0
  $curr = [long]([string]$nStr[0])
  while ($curr -lt $Divisor -and ($idx + 1) -lt $numCols) {
    $idx++
    $curr = $curr * 10 + [long]([string]$nStr[$idx])
  }

  $safety = 0
  while ($idx -lt $numCols -and $safety -lt 12) {
    $safety++
    $qDigit = [long][Math]::Floor($curr / $Divisor)
    $prod = $qDigit * $Divisor
    $rem = $curr - $prod
    $hasNext = (($idx + 1) -lt $numCols)
    $nextDigit = if ($hasNext) { [long]([string]$nStr[$idx + 1]) } else { $null }
    $nextCurr = if ($hasNext) { $rem * 10 + $nextDigit } else { $null }
    $isMiddleZero = ($qDigit -eq 0)

    [void]$stages.Add([pscustomobject]@{
      col = $idx
      curr = $curr
      qDigit = $qDigit
      prod = $prod
      rem = $rem
      hasNext = $hasNext
      nextDigit = $nextDigit
      nextCol = if ($hasNext) { $idx + 1 } else { -1 }
      nextCurr = $nextCurr
      isMiddleZero = $isMiddleZero
    })

    $idx++
    if ($hasNext) { $curr = $nextCurr }
  }

  $finalQuotient = [long][Math]::Floor($Dividend / $Divisor)
  $finalRem = $Dividend % $Divisor
  $totalSteps = $stages.Count + 1
  $numLevels = $stages.Count

  $roofY = 72; $quotY = 65; $divY = 94; $firstSubY = 114; $levelStepY = 40
  if ($numLevels -ge 5) {
    $roofY = 68; $quotY = 61; $divY = 88; $firstSubY = 106; $levelStepY = 34
  }
  $bottomY = $firstSubY + ($numLevels - 1) * $levelStepY + 22
  $height = [Math]::Max(220, [Math]::Min(280, $bottomY + 20))

  $renderDivSvg = {
    param([int]$ActiveStepIdx, [string]$Lang)
    $isBM = ($Lang -eq 'bm')
    $isFinal = ($ActiveStepIdx -eq ($totalSteps - 1))
    $maxStageIdx = if ($isFinal) { $stages.Count - 1 } else { $ActiveStepIdx }
    $left = New-Object System.Collections.ArrayList

    [void]$left.Add((New-SvgTextEnd -X $divisorX -Y $divY -Text ([string]$Divisor) -Size 18 -Weight 800 -Fill '#38bdf8'))
    [void]$left.Add("<path d=`"M $($roofStartX - 4) $($divY + 6) Q $($roofStartX + 4) $($divY - 8) $roofStartX $roofY L $($colX[$numCols - 1] + 6) $roofY`" fill=`"none`" stroke=`"#94a3b8`" stroke-width=`"2.2`" stroke-linecap=`"round`"/>")

    for ($c = 0; $c -lt $numCols; $c++) {
      [void]$left.Add((New-SvgTextEnd -X $colX[$c] -Y $divY -Text ([string]$nStr[$c]) -Size 18 -Weight 700 -Fill '#f8fafc'))
    }

    for ($s = 0; $s -le $maxStageIdx; $s++) {
      $st = $stages[$s]
      $c = $st.col
      $isCurr = (-not $isFinal) -and ($s -eq $ActiveStepIdx)
      if ($isFinal) {
        [void]$left.Add("<rect x=`"$($colX[$c] - 14)`" y=`"$($quotY - 15)`" width=`"17`" height=`"19`" rx=`"4`" fill=`"#065f46`" stroke=`"#34d399`" stroke-width=`"1`"/>")
        [void]$left.Add((New-SvgTextEnd -X $colX[$c] -Y $quotY -Text ([string]$st.qDigit) -Size 17 -Weight 800 -Fill '#34d399'))
      } elseif ($isCurr -or $st.isMiddleZero) {
        $boxFill = if ($isCurr) { '#b45309' } else { '#78350f' }
        [void]$left.Add("<rect x=`"$($colX[$c] - 14)`" y=`"$($quotY - 15)`" width=`"17`" height=`"19`" rx=`"4`" fill=`"$boxFill`" stroke=`"#fbbf24`" stroke-width=`"1.2`"/>")
        [void]$left.Add((New-SvgTextEnd -X $colX[$c] -Y $quotY -Text ([string]$st.qDigit) -Size 17 -Weight 800 -Fill '#fef3c7'))
      } else {
        [void]$left.Add((New-SvgTextEnd -X $colX[$c] -Y $quotY -Text ([string]$st.qDigit) -Size 17 -Weight 800 -Fill '#e2e8f0'))
      }
    }

    if ($isFinal) {
      [void]$left.Add("<text x=`"$($colX[$numCols - 1] + 13)`" y=`"$quotY`" text-anchor=`"middle`" font-family=`"Plus Jakarta Sans, sans-serif`" font-size=`"13`" font-weight=`"800`" fill=`"#34d399`">$($script:SYM_CHECK)</text>")
    }

    for ($s = 0; $s -le $maxStageIdx; $s++) {
      $st = $stages[$s]
      $isCurr = (-not $isFinal) -and ($s -eq $ActiveStepIdx)
      $subY = $firstSubY + $s * $levelStepY
      $lineY = $subY + 6
      $remY = $subY + 22

      $prodStr = [string]$st.prod
      $startCol = $st.col - $prodStr.Length + 1
      $subColor = if ($isCurr) { '#fb7185' } else { '#cbd5e1' }

      [void]$left.Add((New-SvgTextEnd -X ($colX[$startCol] - 13) -Y $subY -Text $script:SYM_MINUS -Size 14 -Weight 700 -Fill $subColor))
      for ($k = 0; $k -lt $prodStr.Length; $k++) {
        [void]$left.Add((New-SvgTextEnd -X $colX[$startCol + $k] -Y $subY -Text ([string]$prodStr[$k]) -Size 16 -Weight 700 -Fill $subColor))
      }

      $lineLeft = [Math]::Min($colX[$startCol] - 20, $colX[$st.col] - 16)
      $endColRef = if ($st.hasNext) { $st.nextCol } else { $st.col }
      $lineRight = $colX[$endColRef] + 5
      [void]$left.Add("<line x1=`"$lineLeft`" y1=`"$lineY`" x2=`"$lineRight`" y2=`"$lineY`" stroke=`"#64748b`" stroke-width=`"1.5`"/>")

      $remStr = [string]$st.rem
      $remStartCol = $st.col - $remStr.Length + 1
      $remFill = if ($isFinal -and $s -eq ($stages.Count - 1)) {
        if ($st.rem -eq 0) { '#34d399' } else { '#fbbf24' }
      } elseif ($isCurr) { '#f8fafc' } else { '#94a3b8' }

      for ($k = 0; $k -lt $remStr.Length; $k++) {
        [void]$left.Add((New-SvgTextEnd -X $colX[$remStartCol + $k] -Y $remY -Text ([string]$remStr[$k]) -Size 16 -Weight 800 -Fill $remFill))
      }

      if ($st.hasNext) {
        $downFill = if ($isCurr) { '#38bdf8' } else { '#64748b' }
        [void]$left.Add((New-SvgTextEnd -X $colX[$st.nextCol] -Y $remY -Text ([string]$st.nextDigit) -Size 16 -Weight 800 -Fill $downFill))
        if ($isCurr) {
          [void]$left.Add("<text x=`"$($colX[$st.nextCol] + 8)`" y=`"$($remY - 10)`" text-anchor=`"middle`" font-family=`"JetBrains Mono, monospace`" font-size=`"10`" font-weight=`"800`" fill=`"#38bdf8`">$($script:SYM_DOWN)</text>")
        }
      }
    }

    $rightTitle = ''
    $rightLines = @()
    if ($isFinal) {
      $rightTitle = if ($isBM) { 'Jawapan Akhir' } else { 'Final Answer' }
      $ansText = if ($finalRem -eq 0) {
        "$(Format-NumSpaced $finalQuotient) $($script:SYM_CHECK)"
      } else {
        $remWord = if ($isBM) { 'baki' } else { 'rem.' }
        "$(Format-NumSpaced $finalQuotient) $remWord $finalRem"
      }
      $checkText = if ($finalRem -eq 0) {
        $lbl = if ($isBM) { 'Semak' } else { 'Check' }
        "${lbl}: $(Format-NumSpaced $finalQuotient) $($script:SYM_MUL) $Divisor = $(Format-NumSpaced $Dividend)"
      } else {
        "$(Format-NumSpaced $finalQuotient) $($script:SYM_MUL) $Divisor + $finalRem = $(Format-NumSpaced $Dividend)"
      }
      $rightLines = @($ansText, $checkText)
    } else {
      $st = $stages[$ActiveStepIdx]
      $idxRight = $numCols - 1 - $st.col
      $pName = if ($isBM) { Get-PlaceNameBm $idxRight } else { Get-PlaceNameEn $idxRight }
      if ($st.isMiddleZero) {
        $rightTitle = if ($isBM) { "$pName (Sifar Tengah)" } else { "$pName (Middle Zero)" }
        $lines = @(
          "$($st.curr) < $Divisor",
          "$($st.curr) $($script:SYM_DIV) $Divisor = 0",
          $(if ($isBM) { 'WAJIB tulis 0 di atas!' } else { 'MUST write 0 above!' })
        )
        if ($st.hasNext) {
          $lines += $(if ($isBM) { "Turun $($st.nextDigit) $($script:SYM_ARROW) $($st.nextCurr)" } else { "Bring down $($st.nextDigit) $($script:SYM_ARROW) $($st.nextCurr)" })
        }
        $rightLines = $lines
      } else {
        $rightTitle = if ($isBM) { "Lajur $pName" } else { "$pName Column" }
        $lastLine = if ($st.hasNext) {
          if ($isBM) { "Turun $($st.nextDigit) $($script:SYM_ARROW) $($st.nextCurr)" } else { "Bring down $($st.nextDigit) $($script:SYM_ARROW) $($st.nextCurr)" }
        } elseif ($st.rem -eq 0) {
          if ($isBM) { 'Baki 0 (Selesai)' } else { 'Remainder 0 (Done)' }
        } else {
          if ($isBM) { "Baki akhir = $($st.rem)" } else { "Final rem. = $($st.rem)" }
        }
        $rightLines = @(
          "$($st.curr) $($script:SYM_DIV) $Divisor = $($st.qDigit)",
          "$($st.curr) $($script:SYM_MINUS) $($st.prod) = $($st.rem)",
          $lastLine
        )
      }
    }

    return Build-FrameSvg -Height $height -StepIdx $ActiveStepIdx -TotalSteps $totalSteps -Lang $Lang -LeftItems $left.ToArray() -RightTitle $rightTitle -RightLines $rightLines -IsFinal $isFinal
  }

  $steps = New-Object System.Collections.ArrayList
  for ($sIdx = 0; $sIdx -lt $stages.Count; $sIdx++) {
    $st = $stages[$sIdx]
    $idxRight = $numCols - 1 - $st.col
    $pBm = Get-PlaceNameBm $idxRight
    $pEn = Get-PlaceNameEn $idxRight
    if ($st.isMiddleZero) {
      $nextBm = if ($st.hasNext) { " Kemudian turunkan digit $($st.nextDigit) menjadi $($st.nextCurr)." } else { '' }
      $nextEn = if ($st.hasNext) { " Then bring down digit $($st.nextDigit) to form $($st.nextCurr)." } else { '' }
      $bm = "Langkah $($sIdx + 1): Pada lajur $pBm, $($st.curr) < $Divisor, maka $($st.curr) $($script:SYM_DIV) $Divisor = 0. Wajib tulis 0 di atas bumbung lajur $pBm ($($st.curr) $($script:SYM_MINUS) 0 = $($st.rem)).$nextBm"
      $en = "Step $($sIdx + 1): In the $pEn column, $($st.curr) < $Divisor, so $($st.curr) $($script:SYM_DIV) $Divisor = 0. Write 0 on the roof above $pEn ($($st.curr) $($script:SYM_MINUS) 0 = $($st.rem)).$nextEn"
    } else {
      $nextBm = if ($st.hasNext) { " Turunkan digit $($st.nextDigit) menjadi $($st.nextCurr)." } elseif ($st.rem -eq 0) { ' Baki ialah 0.' } else { " Baki akhir ialah $($st.rem)." }
      $nextEn = if ($st.hasNext) { " Bring down digit $($st.nextDigit) to make $($st.nextCurr)." } elseif ($st.rem -eq 0) { ' Remainder is 0.' } else { " Final remainder is $($st.rem)." }
      $bm = "Langkah $($sIdx + 1): Bahagi $($st.curr) $($script:SYM_DIV) $Divisor = $($st.qDigit). Tulis $($st.qDigit) di atas bumbung lajur $pBm, kemudian tolak $($st.curr) $($script:SYM_MINUS) $($st.prod) = $($st.rem).$nextBm"
      $en = "Step $($sIdx + 1): Divide $($st.curr) $($script:SYM_DIV) $Divisor = $($st.qDigit). Write $($st.qDigit) above the $pEn column, then subtract $($st.curr) $($script:SYM_MINUS) $($st.prod) = $($st.rem).$nextEn"
    }
    [void]$steps.Add([ordered]@{
      bm = $bm
      en = $en
      svg = [ordered]@{
        bm = (& $renderDivSvg $sIdx 'bm')
        en = (& $renderDivSvg $sIdx 'en')
      }
    })
  }

  $finalAnsBm = if ($finalRem -eq 0) { Format-NumSpaced $finalQuotient } else { "$(Format-NumSpaced $finalQuotient) baki $finalRem" }
  $finalAnsEn = if ($finalRem -eq 0) { Format-NumSpaced $finalQuotient } else { "$(Format-NumSpaced $finalQuotient) remainder $finalRem" }
  [void]$steps.Add([ordered]@{
    bm = "Langkah $($totalSteps): Semua digit telah diturunkan. Hasil bahagi bagi $(Format-NumSpaced $Dividend) $($script:SYM_DIV) $Divisor ialah $finalAnsBm."
    en = "Step $($totalSteps): All digits have been brought down. The quotient of $(Format-NumSpaced $Dividend) $($script:SYM_DIV) $Divisor is $finalAnsEn."
    svg = [ordered]@{
      bm = (& $renderDivSvg ($totalSteps - 1) 'bm')
      en = (& $renderDivSvg ($totalSteps - 1) 'en')
    }
  })

  return [ordered]@{
    title = [ordered]@{ bm = 'Kaedah 1: Bahagi Panjang Bentuk Lazim'; en = 'Method 1: Long Division (Vertical Form)' }
    steps = $steps.ToArray()
  }
}

function Build-AddMethod {
  param([long[]]$Operands)
  if ($Operands.Count -lt 2) { throw "Addition requires at least 2 operands" }
  [long]$total = 0
  foreach ($v in $Operands) { $total += $v }
  $maxLen = ([string]$total).Length
  foreach ($v in $Operands) { if (([string]$v).Length -gt $maxLen) { $maxLen = ([string]$v).Length } }
  $numCols = $maxLen
  $dx = if ($numCols -ge 6) { 19 } else { 21 }
  $colX = Get-ColX -NumCols $numCols -RightEdgeX 212 -Dx $dx
  $opX = $colX[0] - 18

  $paddedRows = @()
  foreach ($v in $Operands) { $paddedRows += ([string]$v).PadLeft($numCols, ' ') }
  $carries = New-Object int[] $numCols
  $colStages = New-Object System.Collections.ArrayList

  for ($c = $numCols - 1; $c -ge 0; $c--) {
    $incoming = $carries[$c]
    $colVals = @()
    $colSum = $incoming
    foreach ($row in $paddedRows) {
      $val = if ($row[$c] -eq ' ') { 0 } else { [int]([string]$row[$c]) }
      $colVals += $val
      $colSum += $val
    }
    $writeDigit = $colSum % 10
    $carryOut = [int][Math]::Floor($colSum / 10)
    if ($c -gt 0 -and $carryOut -gt 0) { $carries[$c - 1] = $carryOut }
    [void]$colStages.Add([pscustomobject]@{
      col = $c
      idxRight = $numCols - 1 - $c
      incomingCarry = $incoming
      colVals = $colVals
      colSum = $colSum
      writeDigit = $writeDigit
      carryOut = $carryOut
    })
  }

  $totalSteps = $colStages.Count + 1
  $rowGap = if ($Operands.Count -ge 3) { 23 } else { 26 }
  $headerY = 58; $carryY = 74; $firstNumY = 96
  $lineY = $firstNumY + ($Operands.Count - 1) * $rowGap + 11
  $sumY = $lineY + 24
  $height = [Math]::Max(220, [Math]::Min(280, $sumY + 34))

  $renderAddSvg = {
    param([int]$ActiveStepIdx, [string]$Lang)
    $isBM = ($Lang -eq 'bm')
    $isFinal = ($ActiveStepIdx -eq ($totalSteps - 1))
    $maxStage = if ($isFinal) { $colStages.Count - 1 } else { $ActiveStepIdx }
    $activeCol = if ($isFinal) { -1 } else { $colStages[$ActiveStepIdx].col }
    $left = New-Object System.Collections.ArrayList

    if (-not $isFinal -and $activeCol -ge 0) {
      [void]$left.Add("<rect x=`"$($colX[$activeCol] - 15)`" y=`"44`" width=`"18`" height=`"$($sumY - 34)`" rx=`"5`" fill=`"#1e3a8a`" opacity=`"0.42`"/>")
    }
    for ($c = 0; $c -lt $numCols; $c++) {
      $idxR = $numCols - 1 - $c
      $lbl = if ($isBM) { Get-PlaceShortBm $idxR } else { Get-PlaceShortEn $idxR }
      [void]$left.Add("<text x=`"$($colX[$c] - 5)`" y=`"$headerY`" text-anchor=`"middle`" font-family=`"Plus Jakarta Sans, sans-serif`" font-size=`"9`" font-weight=`"700`" fill=`"#64748b`">$(Esc-Xml $lbl)</text>")
    }
    for ($s = 0; $s -le $maxStage; $s++) {
      $st = $colStages[$s]
      if ($st.carryOut -gt 0 -and $st.col -gt 0) {
        $isFresh = (-not $isFinal) -and ($s -eq $ActiveStepIdx)
        $cFill = if ($isFresh) { '#fbbf24' } else { '#94a3b8' }
        [void]$left.Add((New-SvgTextEnd -X $colX[$st.col - 1] -Y $carryY -Text "+$($st.carryOut)" -Size 11 -Weight 800 -Fill $cFill))
      }
    }
    for ($r = 0; $r -lt $paddedRows.Count; $r++) {
      $row = $paddedRows[$r]
      $y = $firstNumY + $r * $rowGap
      $isLast = ($r -eq ($paddedRows.Count - 1))
      if ($isLast) {
        [void]$left.Add((New-SvgTextEnd -X $opX -Y $y -Text '+' -Size 18 -Weight 800 -Fill '#38bdf8'))
      }
      for ($c = 0; $c -lt $numCols; $c++) {
        if ($row[$c] -ne ' ') {
          $fill = if ($isLast) { '#38bdf8' } else { '#f8fafc' }
          [void]$left.Add((New-SvgTextEnd -X $colX[$c] -Y $y -Text ([string]$row[$c]) -Size 19 -Weight 700 -Fill $fill))
        }
      }
    }
    [void]$left.Add("<line x1=`"$($opX - 10)`" y1=`"$lineY`" x2=`"$($colX[$numCols - 1] + 6)`" y2=`"$lineY`" stroke=`"#94a3b8`" stroke-width=`"2`"/>")
    for ($s = 0; $s -le $maxStage; $s++) {
      $st = $colStages[$s]
      $isCurr = (-not $isFinal) -and ($s -eq $ActiveStepIdx)
      $fill = if ($isFinal) { '#34d399' } elseif ($isCurr) { '#fbbf24' } else { '#e2e8f0' }
      [void]$left.Add((New-SvgTextEnd -X $colX[$st.col] -Y $sumY -Text ([string]$st.writeDigit) -Size 19 -Weight 800 -Fill $fill))
    }

    $rightTitle = ''; $rightLines = @()
    if ($isFinal) {
      $rightTitle = if ($isBM) { 'Jawapan Akhir' } else { 'Final Answer' }
      $expr = ($Operands | ForEach-Object { Format-NumSpaced $_ }) -join ' + '
      $rightLines = @("$(Format-NumSpaced $total) $($script:SYM_CHECK)", $expr)
    } else {
      $st = $colStages[$ActiveStepIdx]
      $pName = if ($isBM) { Get-PlaceNameBm $st.idxRight } else { Get-PlaceNameEn $st.idxRight }
      $rightTitle = if ($isBM) { "Lajur $pName" } else { "$pName Column" }
      $terms = @()
      if ($st.incomingCarry -gt 0) { $terms += [string]$st.incomingCarry }
      for ($r = 0; $r -lt $paddedRows.Count; $r++) {
        if ($paddedRows[$r][$st.col] -ne ' ') { $terms += [string]$st.colVals[$r] }
      }
      $line3 = if ($st.carryOut -gt 0) {
        if ($isBM) { "Bawa +$($st.carryOut) ke $(Get-PlaceNameBm ($st.idxRight + 1))" } else { "Carry +$($st.carryOut) to $(Get-PlaceNameEn ($st.idxRight + 1))" }
      } else {
        if ($isBM) { 'Tiada bawaan' } else { 'No carry' }
      }
      $rightLines = @(
        "$($terms -join ' + ') = $($st.colSum)",
        $(if ($isBM) { "Tulis $($st.writeDigit)" } else { "Write $($st.writeDigit)" }),
        $line3
      )
    }

    return Build-FrameSvg -Height $height -StepIdx $ActiveStepIdx -TotalSteps $totalSteps -Lang $Lang -LeftItems $left.ToArray() -RightTitle $rightTitle -RightLines $rightLines -IsFinal $isFinal
  }

  $steps = New-Object System.Collections.ArrayList
  for ($sIdx = 0; $sIdx -lt $colStages.Count; $sIdx++) {
    $st = $colStages[$sIdx]
    $pBm = Get-PlaceNameBm $st.idxRight
    $pEn = Get-PlaceNameEn $st.idxRight
    $terms = @()
    if ($st.incomingCarry -gt 0) { $terms += [string]$st.incomingCarry }
    for ($r = 0; $r -lt $paddedRows.Count; $r++) {
      if ($paddedRows[$r][$st.col] -ne ' ') { $terms += [string]$st.colVals[$r] }
    }
    $expr = $terms -join ' + '
    $carryBm = if ($st.carryOut -gt 0) { " (tulis $($st.writeDigit), kumpul semula +$($st.carryOut) ke $(Get-PlaceNameBm ($st.idxRight + 1)))" } else { '' }
    $carryEn = if ($st.carryOut -gt 0) { " (write $($st.writeDigit), regroup +$($st.carryOut) to $(Get-PlaceNameEn ($st.idxRight + 1)))" } else { '' }
    [void]$steps.Add([ordered]@{
      bm = "Langkah $($sIdx + 1): Tambah lajur ${pBm}: $expr = $($st.colSum)$carryBm."
      en = "Step $($sIdx + 1): Add the $pEn column: $expr = $($st.colSum)$carryEn."
      svg = [ordered]@{ bm = (& $renderAddSvg $sIdx 'bm'); en = (& $renderAddSvg $sIdx 'en') }
    })
  }
  $allExpr = ($Operands | ForEach-Object { Format-NumSpaced $_ }) -join ' + '
  [void]$steps.Add([ordered]@{
    bm = "Langkah $($totalSteps): Semua lajur selesai ditambah. Hasil tambah bagi $allExpr ialah $(Format-NumSpaced $total)."
    en = "Step $($totalSteps): All columns are added. The sum of $allExpr is $(Format-NumSpaced $total)."
    svg = [ordered]@{ bm = (& $renderAddSvg ($totalSteps - 1) 'bm'); en = (& $renderAddSvg ($totalSteps - 1) 'en') }
  })

  return [ordered]@{
    title = [ordered]@{ bm = 'Kaedah 1: Bentuk Lazim'; en = 'Method 1: Vertical Form' }
    steps = $steps.ToArray()
  }
}

function Build-SubMethod {
  param([long]$Minuend, [long]$Subtrahend)
  if ($Minuend -lt $Subtrahend) { throw "Subtraction minuend must be >= subtrahend" }
  $diff = $Minuend - $Subtrahend
  $topStrRaw = [string]$Minuend
  $botStrRaw = [string]$Subtrahend
  $numCols = [Math]::Max($topStrRaw.Length, $botStrRaw.Length)
  $dx = if ($numCols -ge 6) { 19 } else { 21 }
  $colX = Get-ColX -NumCols $numCols -RightEdgeX 212 -Dx $dx
  $opX = $colX[0] - 18

  $topPadded = $topStrRaw.PadLeft($numCols, ' ')
  $botPadded = $botStrRaw.PadLeft($numCols, ' ')
  $workingTop = New-Object int[] $numCols
  for ($c = 0; $c -lt $numCols; $c++) {
    $workingTop[$c] = if ($topPadded[$c] -eq ' ') { 0 } else { [int]([string]$topPadded[$c]) }
  }

  $colStages = New-Object System.Collections.ArrayList
  for ($c = $numCols - 1; $c -ge 0; $c--) {
    $borrowedFromCol = -1
    $changes = New-Object System.Collections.ArrayList
    $botDigit = if ($botPadded[$c] -eq ' ') { 0 } else { [int]([string]$botPadded[$c]) }
    if ($workingTop[$c] -lt $botDigit) {
      $src = $c - 1
      while ($src -ge 0 -and $workingTop[$src] -eq 0) { $src-- }
      if ($src -ge 0) {
        $borrowedFromCol = $src
        $workingTop[$src] -= 1
        [void]$changes.Add([pscustomobject]@{ col = $src; val = $workingTop[$src] })
        for ($k = $src + 1; $k -lt $c; $k++) {
          $workingTop[$k] += 9
          [void]$changes.Add([pscustomobject]@{ col = $k; val = $workingTop[$k] })
        }
        $workingTop[$c] += 10
        [void]$changes.Add([pscustomobject]@{ col = $c; val = $workingTop[$c] })
      }
    }
    $topUsed = $workingTop[$c]
    $resDigit = $topUsed - $botDigit
    [void]$colStages.Add([pscustomobject]@{
      col = $c
      idxRight = $numCols - 1 - $c
      borrowedFromCol = $borrowedFromCol
      changes = $changes.ToArray()
      topUsed = $topUsed
      botUsed = $botDigit
      resDigit = $resDigit
    })
  }

  $totalSteps = $colStages.Count + 1
  $headerY = 56; $borrowY = 76; $topY = 102; $botY = 130; $lineY = 142; $resY = 170; $height = 224

  $renderSubSvg = {
    param([int]$ActiveStepIdx, [string]$Lang)
    $isBM = ($Lang -eq 'bm')
    $isFinal = ($ActiveStepIdx -eq ($totalSteps - 1))
    $maxStage = if ($isFinal) { $colStages.Count - 1 } else { $ActiveStepIdx }
    $activeCol = if ($isFinal) { -1 } else { $colStages[$ActiveStepIdx].col }
    $left = New-Object System.Collections.ArrayList

    if (-not $isFinal -and $activeCol -ge 0) {
      [void]$left.Add("<rect x=`"$($colX[$activeCol] - 15)`" y=`"44`" width=`"18`" height=`"136`" rx=`"5`" fill=`"#1e3a8a`" opacity=`"0.42`"/>")
    }
    for ($c = 0; $c -lt $numCols; $c++) {
      $idxR = $numCols - 1 - $c
      $lbl = if ($isBM) { Get-PlaceShortBm $idxR } else { Get-PlaceShortEn $idxR }
      [void]$left.Add("<text x=`"$($colX[$c] - 5)`" y=`"$headerY`" text-anchor=`"middle`" font-family=`"Plus Jakarta Sans, sans-serif`" font-size=`"9`" font-weight=`"700`" fill=`"#64748b`">$(Esc-Xml $lbl)</text>")
    }

    $modValue = New-Object object[] $numCols
    $freshCols = New-Object System.Collections.Generic.HashSet[int]
    for ($s = 0; $s -le $maxStage; $s++) {
      foreach ($chg in $colStages[$s].changes) {
        $modValue[$chg.col] = $chg.val
        if (-not $isFinal -and $s -eq $ActiveStepIdx) { [void]$freshCols.Add($chg.col) }
      }
    }

    for ($c = 0; $c -lt $numCols; $c++) {
      if ($topPadded[$c] -eq ' ') { continue }
      $isMod = ($null -ne $modValue[$c])
      $origFill = if ($isMod) { '#64748b' } else { '#f8fafc' }
      [void]$left.Add((New-SvgTextEnd -X $colX[$c] -Y $topY -Text ([string]$topPadded[$c]) -Size 19 -Weight 700 -Fill $origFill))
      if ($isMod) {
        [void]$left.Add("<line x1=`"$($colX[$c] - 12)`" y1=`"$($topY - 2)`" x2=`"$($colX[$c] + 1)`" y2=`"$($topY - 14)`" stroke=`"#fb7185`" stroke-width=`"1.8`"/>")
        $bFill = if ($freshCols.Contains($c)) { '#fbbf24' } else { '#94a3b8' }
        [void]$left.Add((New-SvgTextEnd -X $colX[$c] -Y $borrowY -Text ([string]$modValue[$c]) -Size 11.5 -Weight 800 -Fill $bFill))
      }
    }

    [void]$left.Add((New-SvgTextEnd -X $opX -Y $botY -Text $script:SYM_MINUS -Size 18 -Weight 800 -Fill '#fb7185'))
    for ($c = 0; $c -lt $numCols; $c++) {
      if ($botPadded[$c] -ne ' ') {
        [void]$left.Add((New-SvgTextEnd -X $colX[$c] -Y $botY -Text ([string]$botPadded[$c]) -Size 19 -Weight 700 -Fill '#38bdf8'))
      }
    }
    [void]$left.Add("<line x1=`"$($opX - 10)`" y1=`"$lineY`" x2=`"$($colX[$numCols - 1] + 6)`" y2=`"$lineY`" stroke=`"#94a3b8`" stroke-width=`"2`"/>")

    for ($s = 0; $s -le $maxStage; $s++) {
      $st = $colStages[$s]
      $isCurr = (-not $isFinal) -and ($s -eq $ActiveStepIdx)
      $fill = if ($isFinal) { '#34d399' } elseif ($isCurr) { '#fbbf24' } else { '#e2e8f0' }
      [void]$left.Add((New-SvgTextEnd -X $colX[$st.col] -Y $resY -Text ([string]$st.resDigit) -Size 19 -Weight 800 -Fill $fill))
    }

    $rightTitle = ''; $rightLines = @()
    if ($isFinal) {
      $rightTitle = if ($isBM) { 'Jawapan Akhir' } else { 'Final Answer' }
      $rightLines = @("$(Format-NumSpaced $diff) $($script:SYM_CHECK)", "$(Format-NumSpaced $Minuend) $($script:SYM_MINUS) $(Format-NumSpaced $Subtrahend)")
    } else {
      $st = $colStages[$ActiveStepIdx]
      $pName = if ($isBM) { Get-PlaceNameBm $st.idxRight } else { Get-PlaceNameEn $st.idxRight }
      $hasBorrow = ($st.borrowedFromCol -ge 0)
      $tag = if ($hasBorrow) { if ($isBM) { ' (Pinjam)' } else { ' (Borrow)' } } else { '' }
      $rightTitle = if ($isBM) { "Lajur $pName$tag" } else { "$pName$tag" }
      if ($hasBorrow) {
        $srcName = if ($isBM) { Get-PlaceNameBm ($numCols - 1 - $st.borrowedFromCol) } else { Get-PlaceNameEn ($numCols - 1 - $st.borrowedFromCol) }
        $rightLines = @(
          $(if ($isBM) { "Pinjam 1 drpd $srcName" } else { "Borrow 1 from $srcName" }),
          "$($st.topUsed) $($script:SYM_MINUS) $($st.botUsed) = $($st.resDigit)",
          $(if ($isBM) { "Tulis $($st.resDigit) di $pName" } else { "Write $($st.resDigit) in $pName" })
        )
      } else {
        $rightLines = @(
          "$($st.topUsed) $($script:SYM_MINUS) $($st.botUsed) = $($st.resDigit)",
          $(if ($isBM) { "Tulis $($st.resDigit) di $pName" } else { "Write $($st.resDigit) in $pName" })
        )
      }
    }

    return Build-FrameSvg -Height $height -StepIdx $ActiveStepIdx -TotalSteps $totalSteps -Lang $Lang -LeftItems $left.ToArray() -RightTitle $rightTitle -RightLines $rightLines -IsFinal $isFinal
  }

  $steps = New-Object System.Collections.ArrayList
  for ($sIdx = 0; $sIdx -lt $colStages.Count; $sIdx++) {
    $st = $colStages[$sIdx]
    $pBm = Get-PlaceNameBm $st.idxRight
    $pEn = Get-PlaceNameEn $st.idxRight
    if ($st.borrowedFromCol -ge 0) {
      $srcBm = Get-PlaceNameBm ($numCols - 1 - $st.borrowedFromCol)
      $srcEn = Get-PlaceNameEn ($numCols - 1 - $st.borrowedFromCol)
      $bm = "Langkah $($sIdx + 1): Lajur $pBm tidak cukup ditolak; pinjam 1 daripada lajur $srcBm sehingga menjadi $($st.topUsed). Maka $($st.topUsed) $($script:SYM_MINUS) $($st.botUsed) = $($st.resDigit)."
      $en = "Step $($sIdx + 1): The $pEn column is too small; borrow 1 from $srcEn so it becomes $($st.topUsed). Then $($st.topUsed) $($script:SYM_MINUS) $($st.botUsed) = $($st.resDigit)."
    } else {
      $bm = "Langkah $($sIdx + 1): Tolak lajur ${pBm}: $($st.topUsed) $($script:SYM_MINUS) $($st.botUsed) = $($st.resDigit)."
      $en = "Step $($sIdx + 1): Subtract the $pEn column: $($st.topUsed) $($script:SYM_MINUS) $($st.botUsed) = $($st.resDigit)."
    }
    [void]$steps.Add([ordered]@{
      bm = $bm
      en = $en
      svg = [ordered]@{ bm = (& $renderSubSvg $sIdx 'bm'); en = (& $renderSubSvg $sIdx 'en') }
    })
  }
  [void]$steps.Add([ordered]@{
    bm = "Langkah $($totalSteps): Semua lajur selesai ditolak. Hasil tolak $(Format-NumSpaced $Minuend) $($script:SYM_MINUS) $(Format-NumSpaced $Subtrahend) ialah $(Format-NumSpaced $diff)."
    en = "Step $($totalSteps): All columns are subtracted. $(Format-NumSpaced $Minuend) $($script:SYM_MINUS) $(Format-NumSpaced $Subtrahend) equals $(Format-NumSpaced $diff)."
    svg = [ordered]@{ bm = (& $renderSubSvg ($totalSteps - 1) 'bm'); en = (& $renderSubSvg ($totalSteps - 1) 'en') }
  })

  return [ordered]@{
    title = [ordered]@{ bm = 'Kaedah 1: Bentuk Lazim'; en = 'Method 1: Vertical Form' }
    steps = $steps.ToArray()
  }
}

function Build-MulMethod {
  param([long]$Multiplicand, [long]$Multiplier)
  if ($Multiplicand -lt 0 -or $Multiplier -lt 0) { throw "Multiplication operands must be non-negative" }

  [long]$prodTotal = $Multiplicand * $Multiplier
  $aStr = [string]$Multiplicand
  $bStr = [string]$Multiplier
  $prodStr = [string]$prodTotal
  $numCols = [Math]::Max($prodStr.Length, [Math]::Max($aStr.Length, $bStr.Length))
  $dx = if ($numCols -ge 6) { 19 } else { 21 }
  $colX = Get-ColX -NumCols $numCols -RightEdgeX 212 -Dx $dx
  $opX = $colX[0] - 18
  $aPadded = $aStr.PadLeft($numCols, ' ')
  $bPadded = $bStr.PadLeft($numCols, ' ')

  if ($bStr.Length -eq 1) {
    $k = [int]$bStr
    $carries = New-Object int[] $numCols
    $colStages = New-Object System.Collections.ArrayList

    for ($idx = $aStr.Length - 1; $idx -ge 0; $idx--) {
      $c = $numCols - $aStr.Length + $idx
      $digit = [int]([string]$aStr[$idx])
      $incoming = $carries[$c]
      $raw = $digit * $k + $incoming
      $writeDigit = $raw % 10
      $carryOut = [int][Math]::Floor($raw / 10)
      $isLeftmostWithOverflow = ($idx -eq 0 -and $carryOut -gt 0 -and $c -gt 0)
      if ($carryOut -gt 0 -and $c -gt 0 -and $idx -gt 0) { $carries[$c - 1] = $carryOut }
      [void]$colStages.Add([pscustomobject]@{
        col = $c
        idxRight = $numCols - 1 - $c
        digit = $digit
        incoming = $incoming
        raw = $raw
        writeDigit = $writeDigit
        carryOut = $carryOut
        isLeftmostWithOverflow = $isLeftmostWithOverflow
      })
    }

    $totalSteps = $colStages.Count + 1
    $headerY = 56; $carryY = 74; $topY = 98; $botY = 126; $lineY = 138; $resY = 166; $height = 220

    $renderMul1Svg = {
      param([int]$ActiveStepIdx, [string]$Lang)
      $isBM = ($Lang -eq 'bm')
      $isFinal = ($ActiveStepIdx -eq ($totalSteps - 1))
      $maxStage = if ($isFinal) { $colStages.Count - 1 } else { $ActiveStepIdx }
      $activeCol = if ($isFinal) { -1 } else { $colStages[$ActiveStepIdx].col }
      $left = New-Object System.Collections.ArrayList

      if (-not $isFinal -and $activeCol -ge 0) {
        [void]$left.Add("<rect x=`"$($colX[$activeCol] - 15)`" y=`"44`" width=`"18`" height=`"132`" rx=`"5`" fill=`"#1e3a8a`" opacity=`"0.42`"/>")
      }
      for ($c = 0; $c -lt $numCols; $c++) {
        $idxR = $numCols - 1 - $c
        $lbl = if ($isBM) { Get-PlaceShortBm $idxR } else { Get-PlaceShortEn $idxR }
        [void]$left.Add("<text x=`"$($colX[$c] - 5)`" y=`"$headerY`" text-anchor=`"middle`" font-family=`"Plus Jakarta Sans, sans-serif`" font-size=`"9`" font-weight=`"700`" fill=`"#64748b`">$(Esc-Xml $lbl)</text>")
      }
      for ($s = 0; $s -le $maxStage; $s++) {
        $st = $colStages[$s]
        if ($st.carryOut -gt 0 -and (-not $st.isLeftmostWithOverflow) -and $st.col -gt 0) {
          $isFresh = (-not $isFinal) -and ($s -eq $ActiveStepIdx)
          $cFill = if ($isFresh) { '#fbbf24' } else { '#94a3b8' }
          [void]$left.Add((New-SvgTextEnd -X $colX[$st.col - 1] -Y $carryY -Text "+$($st.carryOut)" -Size 11 -Weight 800 -Fill $cFill))
        }
      }
      for ($c = 0; $c -lt $numCols; $c++) {
        if ($aPadded[$c] -ne ' ') { [void]$left.Add((New-SvgTextEnd -X $colX[$c] -Y $topY -Text ([string]$aPadded[$c]) -Size 19 -Weight 700 -Fill '#f8fafc')) }
      }
      [void]$left.Add((New-SvgTextEnd -X $opX -Y $botY -Text $script:SYM_MUL -Size 18 -Weight 800 -Fill '#38bdf8'))
      [void]$left.Add((New-SvgTextEnd -X $colX[$numCols - 1] -Y $botY -Text $bStr -Size 19 -Weight 800 -Fill '#38bdf8'))
      [void]$left.Add("<line x1=`"$($opX - 10)`" y1=`"$lineY`" x2=`"$($colX[$numCols - 1] + 6)`" y2=`"$lineY`" stroke=`"#94a3b8`" stroke-width=`"2`"/>")

      for ($s = 0; $s -le $maxStage; $s++) {
        $st = $colStages[$s]
        $isCurr = (-not $isFinal) -and ($s -eq $ActiveStepIdx)
        $fill = if ($isFinal) { '#34d399' } elseif ($isCurr) { '#fbbf24' } else { '#e2e8f0' }
        [void]$left.Add((New-SvgTextEnd -X $colX[$st.col] -Y $resY -Text ([string]$st.writeDigit) -Size 19 -Weight 800 -Fill $fill))
        if ($st.isLeftmostWithOverflow) {
          [void]$left.Add((New-SvgTextEnd -X $colX[$st.col - 1] -Y $resY -Text ([string]$st.carryOut) -Size 19 -Weight 800 -Fill $fill))
        }
      }

      $rightTitle = ''; $rightLines = @()
      if ($isFinal) {
        $rightTitle = if ($isBM) { 'Jawapan Akhir' } else { 'Final Answer' }
        $rightLines = @("$(Format-NumSpaced $prodTotal) $($script:SYM_CHECK)", "$(Format-NumSpaced $Multiplicand) $($script:SYM_MUL) $k")
      } else {
        $st = $colStages[$ActiveStepIdx]
        $pName = if ($isBM) { Get-PlaceNameBm $st.idxRight } else { Get-PlaceNameEn $st.idxRight }
        $rightTitle = if ($isBM) { "Lajur $pName" } else { "$pName Column" }
        $expr = if ($st.incoming -gt 0) { "($($st.digit) $($script:SYM_MUL) $k) + $($st.incoming) = $($st.raw)" } else { "$($st.digit) $($script:SYM_MUL) $k = $($st.raw)" }
        $l2 = if ($st.isLeftmostWithOverflow) {
          if ($isBM) { "Tulis $($st.raw)" } else { "Write $($st.raw)" }
        } else {
          if ($isBM) { "Tulis $($st.writeDigit)" } else { "Write $($st.writeDigit)" }
        }
        $l3 = if ((-not $st.isLeftmostWithOverflow) -and $st.carryOut -gt 0) {
          if ($isBM) { "Bawa +$($st.carryOut) ke $(Get-PlaceNameBm ($st.idxRight + 1))" } else { "Carry +$($st.carryOut) to $(Get-PlaceNameEn ($st.idxRight + 1))" }
        } else {
          if ($isBM) { 'Tiada bawaan' } else { 'No carry' }
        }
        $rightLines = @($expr, $l2, $l3)
      }

      return Build-FrameSvg -Height $height -StepIdx $ActiveStepIdx -TotalSteps $totalSteps -Lang $Lang -LeftItems $left.ToArray() -RightTitle $rightTitle -RightLines $rightLines -IsFinal $isFinal
    }

    $steps = New-Object System.Collections.ArrayList
    for ($sIdx = 0; $sIdx -lt $colStages.Count; $sIdx++) {
      $st = $colStages[$sIdx]
      $pBm = Get-PlaceNameBm $st.idxRight
      $pEn = Get-PlaceNameEn $st.idxRight
      $expr = if ($st.incoming -gt 0) { "($($st.digit) $($script:SYM_MUL) $k) + $($st.incoming) = $($st.raw)" } else { "$($st.digit) $($script:SYM_MUL) $k = $($st.raw)" }
      $tailBm = ''; $tailEn = ''
      if ($st.isLeftmostWithOverflow) {
        $tailBm = " (tulis $($st.raw) terus di kiri)"
        $tailEn = " (write $($st.raw) directly on the left)"
      } elseif ($st.carryOut -gt 0) {
        $tailBm = " (tulis $($st.writeDigit), kumpul +$($st.carryOut) ke $(Get-PlaceNameBm ($st.idxRight + 1)))"
        $tailEn = " (write $($st.writeDigit), carry +$($st.carryOut) to $(Get-PlaceNameEn ($st.idxRight + 1)))"
      }
      [void]$steps.Add([ordered]@{
        bm = "Langkah $($sIdx + 1): Darab lajur ${pBm}: $expr$tailBm."
        en = "Step $($sIdx + 1): Multiply the $pEn column: $expr$tailEn."
        svg = [ordered]@{ bm = (& $renderMul1Svg $sIdx 'bm'); en = (& $renderMul1Svg $sIdx 'en') }
      })
    }
    [void]$steps.Add([ordered]@{
      bm = "Langkah $($totalSteps): Semua digit selesai didarab. Hasil darab $(Format-NumSpaced $Multiplicand) $($script:SYM_MUL) $k ialah $(Format-NumSpaced $prodTotal)."
      en = "Step $($totalSteps): All digits multiplied. $(Format-NumSpaced $Multiplicand) $($script:SYM_MUL) $k equals $(Format-NumSpaced $prodTotal)."
      svg = [ordered]@{ bm = (& $renderMul1Svg ($totalSteps - 1) 'bm'); en = (& $renderMul1Svg ($totalSteps - 1) 'en') }
    })

    return [ordered]@{
      title = [ordered]@{ bm = 'Kaedah 1: Bentuk Lazim'; en = 'Method 1: Vertical Form' }
      steps = $steps.ToArray()
    }
  }

  # 2-digit multiplier
  $ones = $Multiplier % 10
  $tens = [long][Math]::Floor($Multiplier / 10)
  $pp1 = $Multiplicand * $ones
  $pp2 = $Multiplicand * $tens * 10
  $pp1Str = ([string]$pp1).PadLeft($numCols, ' ')
  $pp2Str = ([string]$pp2).PadLeft($numCols, ' ')
  $totalSteps = 4; $height = 246

  $renderMul2Svg = {
    param([int]$ActiveStepIdx, [string]$Lang)
    $isBM = ($Lang -eq 'bm')
    $isFinal = ($ActiveStepIdx -eq 3)
    $left = New-Object System.Collections.ArrayList

    for ($c = 0; $c -lt $numCols; $c++) {
      $idxR = $numCols - 1 - $c
      $lbl = if ($isBM) { Get-PlaceShortBm $idxR } else { Get-PlaceShortEn $idxR }
      [void]$left.Add("<text x=`"$($colX[$c] - 5)`" y=`"52`" text-anchor=`"middle`" font-family=`"Plus Jakarta Sans, sans-serif`" font-size=`"9`" font-weight=`"700`" fill=`"#64748b`">$(Esc-Xml $lbl)</text>")
    }
    for ($c = 0; $c -lt $numCols; $c++) {
      if ($aPadded[$c] -ne ' ') { [void]$left.Add((New-SvgTextEnd -X $colX[$c] -Y 76 -Text ([string]$aPadded[$c]) -Size 18 -Weight 700 -Fill '#f8fafc')) }
    }
    [void]$left.Add((New-SvgTextEnd -X $opX -Y 100 -Text $script:SYM_MUL -Size 17 -Weight 800 -Fill '#38bdf8'))
    for ($c = 0; $c -lt $numCols; $c++) {
      if ($bPadded[$c] -ne ' ') { [void]$left.Add((New-SvgTextEnd -X $colX[$c] -Y 100 -Text ([string]$bPadded[$c]) -Size 18 -Weight 800 -Fill '#38bdf8')) }
    }
    [void]$left.Add("<line x1=`"$($opX - 10)`" y1=`"110`" x2=`"$($colX[$numCols - 1] + 6)`" y2=`"110`" stroke=`"#94a3b8`" stroke-width=`"1.8`"/>")

    $pp1Fill = if ($ActiveStepIdx -eq 0) { '#fbbf24' } else { '#e2e8f0' }
    for ($c = 0; $c -lt $numCols; $c++) {
      if ($pp1Str[$c] -ne ' ') { [void]$left.Add((New-SvgTextEnd -X $colX[$c] -Y 134 -Text ([string]$pp1Str[$c]) -Size 18 -Weight 800 -Fill $pp1Fill)) }
    }
    if ($ActiveStepIdx -ge 1) {
      [void]$left.Add((New-SvgTextEnd -X $opX -Y 160 -Text '+' -Size 16 -Weight 800 -Fill '#94a3b8'))
      for ($c = 0; $c -lt $numCols; $c++) {
        if ($pp2Str[$c] -ne ' ') {
          $fill = if ($c -eq ($numCols - 1)) { '#38bdf8' } elseif ($ActiveStepIdx -eq 1) { '#fbbf24' } else { '#e2e8f0' }
          [void]$left.Add((New-SvgTextEnd -X $colX[$c] -Y 160 -Text ([string]$pp2Str[$c]) -Size 18 -Weight 800 -Fill $fill))
        }
      }
      [void]$left.Add("<line x1=`"$($opX - 10)`" y1=`"170`" x2=`"$($colX[$numCols - 1] + 6)`" y2=`"170`" stroke=`"#94a3b8`" stroke-width=`"2`"/>")
    }
    if ($ActiveStepIdx -ge 2) {
      $prodPadded = $prodStr.PadLeft($numCols, ' ')
      $tFill = if ($isFinal) { '#34d399' } else { '#fbbf24' }
      for ($c = 0; $c -lt $numCols; $c++) {
        if ($prodPadded[$c] -ne ' ') { [void]$left.Add((New-SvgTextEnd -X $colX[$c] -Y 196 -Text ([string]$prodPadded[$c]) -Size 19 -Weight 800 -Fill $tFill)) }
      }
    }

    $rightTitle = ''; $rightLines = @()
    if ($isFinal) {
      $rightTitle = if ($isBM) { 'Jawapan Akhir' } else { 'Final Answer' }
      $rightLines = @("$(Format-NumSpaced $prodTotal) $($script:SYM_CHECK)", "$(Format-NumSpaced $Multiplicand) $($script:SYM_MUL) $Multiplier")
    } elseif ($ActiveStepIdx -eq 0) {
      $rightTitle = if ($isBM) { "Darab Sa ($($script:SYM_MUL) $ones)" } else { "Multiply Ones ($($script:SYM_MUL) $ones)" }
      $rightLines = @("$(Format-NumSpaced $Multiplicand) $($script:SYM_MUL) $ones", "= $(Format-NumSpaced $pp1)")
    } elseif ($ActiveStepIdx -eq 1) {
      $rightTitle = if ($isBM) { "Darab Puluh ($($script:SYM_MUL) ${tens}0)" } else { "Multiply Tens ($($script:SYM_MUL) ${tens}0)" }
      $rightLines = @($(if ($isBM) { 'Tulis 0 di lajur Sa' } else { 'Put 0 in Ones' }), "$(Format-NumSpaced $Multiplicand) $($script:SYM_MUL) $($tens * 10)", "= $(Format-NumSpaced $pp2)")
    } else {
      $rightTitle = if ($isBM) { 'Jumlahkan Baris' } else { 'Add Partial Products' }
      $rightLines = @("$(Format-NumSpaced $pp1)", "+ $(Format-NumSpaced $pp2)", "= $(Format-NumSpaced $prodTotal)")
    }

    return Build-FrameSvg -Height $height -StepIdx $ActiveStepIdx -TotalSteps $totalSteps -Lang $Lang -LeftItems $left.ToArray() -RightTitle $rightTitle -RightLines $rightLines -IsFinal $isFinal
  }

  return [ordered]@{
    title = [ordered]@{ bm = 'Kaedah 1: Bentuk Lazim'; en = 'Method 1: Vertical Form' }
    steps = @(
      [ordered]@{
        bm = "Langkah 1: Darab $(Format-NumSpaced $Multiplicand) dengan digit Sa ($ones): $(Format-NumSpaced $Multiplicand) $($script:SYM_MUL) $ones = $(Format-NumSpaced $pp1)."
        en = "Step 1: Multiply $(Format-NumSpaced $Multiplicand) by the Ones digit ($ones): $(Format-NumSpaced $Multiplicand) $($script:SYM_MUL) $ones = $(Format-NumSpaced $pp1)."
        svg = [ordered]@{ bm = (& $renderMul2Svg 0 'bm'); en = (& $renderMul2Svg 0 'en') }
      },
      [ordered]@{
        bm = "Langkah 2: Letak 0 di lajur Sa, kemudian darab dengan digit Puluh (${tens}0): $(Format-NumSpaced $Multiplicand) $($script:SYM_MUL) $($tens * 10) = $(Format-NumSpaced $pp2)."
        en = "Step 2: Put 0 in the Ones place, then multiply by the Tens digit (${tens}0): $(Format-NumSpaced $Multiplicand) $($script:SYM_MUL) $($tens * 10) = $(Format-NumSpaced $pp2)."
        svg = [ordered]@{ bm = (& $renderMul2Svg 1 'bm'); en = (& $renderMul2Svg 1 'en') }
      },
      [ordered]@{
        bm = "Langkah 3: Tambah kedua-dua hasil darab separa mengikut lajur: $(Format-NumSpaced $pp1) + $(Format-NumSpaced $pp2) = $(Format-NumSpaced $prodTotal)."
        en = "Step 3: Add both partial products by column: $(Format-NumSpaced $pp1) + $(Format-NumSpaced $pp2) = $(Format-NumSpaced $prodTotal)."
        svg = [ordered]@{ bm = (& $renderMul2Svg 2 'bm'); en = (& $renderMul2Svg 2 'en') }
      },
      [ordered]@{
        bm = "Langkah 4: Hasil darab akhir bagi $(Format-NumSpaced $Multiplicand) $($script:SYM_MUL) $Multiplier ialah $(Format-NumSpaced $prodTotal)."
        en = "Step 4: The final product of $(Format-NumSpaced $Multiplicand) $($script:SYM_MUL) $Multiplier is $(Format-NumSpaced $prodTotal)."
        svg = [ordered]@{ bm = (& $renderMul2Svg 3 'bm'); en = (& $renderMul2Svg 3 'en') }
      }
    )
  }
}

function Build-BentukLazimMethod {
  param(
    [ValidateSet('add','sub','mul','div')]
    [string]$Op,
    [long]$A = 0,
    [long]$B = 0,
    [long[]]$Operands = @()
  )
  switch ($Op.ToLower()) {
    'div' { return Build-DivMethod -Dividend $A -Divisor $B }
    'add' {
      $ops = if ($Operands.Count -ge 2) { $Operands } else { @($A, $B) }
      return Build-AddMethod -Operands $ops
    }
    'sub' { return Build-SubMethod -Minuend $A -Subtrahend $B }
    'mul' { return Build-MulMethod -Multiplicand $A -Multiplier $B }
  }
}
