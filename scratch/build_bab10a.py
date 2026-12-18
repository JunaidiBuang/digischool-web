import json
from pathlib import Path

OUT_PATH = Path("data-sm/tingkatan1-bab10a-perimeter.json")


def dark_svg(badge_text, diagram_svg, box_text, sub_text, is_final=False, sub_text2=None):
    box_fill = "#065f46" if is_final else "#1e3a8a"
    box_stroke = "#34d399" if is_final else "#60a5fa"
    extra = ""
    if sub_text2:
        extra = f'<text x="308" y="132" text-anchor="middle" font-family="Inter, sans-serif" font-size="10" font-weight="600" fill="#94a3b8">{sub_text2}</text>'
    return (
        '<svg viewBox="0 0 440 162" xmlns="http://www.w3.org/2000/svg" style="width:100%;max-width:440px;height:auto;">'
        '<rect x="6" y="6" width="428" height="150" rx="10" fill="#0f172a"/>'
        '<rect x="16" y="14" width="166" height="20" rx="5" fill="#1e293b" stroke="#475569" stroke-width="1"/>'
        f'<text x="99" y="28" text-anchor="middle" font-family="JetBrains Mono, monospace" font-size="9.5" font-weight="700" fill="#c7d2fe">{badge_text}</text>'
        f'<g>{diagram_svg}</g>'
        f'<rect x="196" y="44" width="224" height="44" rx="8" fill="{box_fill}" stroke="{box_stroke}" stroke-width="1.8"/>'
        f'<text x="308" y="71" text-anchor="middle" font-family="JetBrains Mono, monospace" font-size="13" font-weight="800" fill="#ffffff">{box_text}</text>'
        f'<text x="308" y="114" text-anchor="middle" font-family="Inter, sans-serif" font-size="11" font-weight="600" fill="#cbd5e1">{sub_text}</text>'
        f'{extra}'
        '</svg>'
    )


def make_step(m_num, s_num, bm_text, en_text, diag_bm, diag_en, box_bm, box_en, sub_bm, sub_en, sub2_bm=None, sub2_en=None):
    is_final = (s_num == 4)
    return {
        "bm": f"Langkah {s_num}: {bm_text}",
        "en": f"Step {s_num}: {en_text}",
        "svg": {
            "bm": dark_svg(f"KAEDAH {m_num} • LANGKAH {s_num}/4", diag_bm, box_bm, sub_bm, is_final, sub2_bm),
            "en": dark_svg(f"METHOD {m_num} • STEP {s_num}/4", diag_en, box_en, sub_en, is_final, sub2_en),
        },
    }


def make_q(
    qid, sub_id, sub_bm, sub_en, diff,
    scr_bm, scr_en, pr_bm, pr_en,
    opts_bm, opts_en, ans_idx,
    exp_bm, exp_en,
    m1_bm, m1_en, m1_steps,
    m2_bm, m2_en, m2_steps,
    q_svg=None
):
    obj = {
        "id": qid,
        "subtopic_id": sub_id,
        "subtopic_label": {"bm": sub_bm, "en": sub_en},
        "difficulty": diff,
        "scratchEquation": {"bm": scr_bm, "en": scr_en},
        "prompt": {"bm": pr_bm, "en": pr_en},
    }
    if q_svg:
        obj["svg"] = q_svg
    obj.update({
        "options": [{"bm": opts_bm[i], "en": opts_en[i]} for i in range(4)],
        "answerIndex": ans_idx,
        "explain": {"bm": exp_bm, "en": exp_en},
        "methods": {
            "m1": {"title": {"bm": m1_bm, "en": m1_en}, "steps": m1_steps},
            "m2": {"title": {"bm": m2_bm, "en": m2_en}, "steps": m2_steps},
        },
    })
    return obj


# Common SVG diagrams for dark step panels (x: 24..182, y: 42..148)
def svg_rect(top_lbl, right_lbl, bot_lbl=None, left_lbl=None, tick_all=False):
    b_txt = f'<text x="102" y="138" text-anchor="middle" font-family="JetBrains Mono, monospace" font-size="9.5" font-weight="700" fill="#93c5fd">{bot_lbl}</text>' if bot_lbl else ""
    l_txt = f'<text x="38" y="94" text-anchor="end" font-family="JetBrains Mono, monospace" font-size="9.5" font-weight="700" fill="#93c5fd">{left_lbl}</text>' if left_lbl else ""
    ticks = ""
    if tick_all:
        ticks = (
            '<line x1="99" y1="54" x2="105" y2="62" stroke="#fde68a" stroke-width="1.8"/>'
            '<line x1="99" y1="122" x2="105" y2="130" stroke="#fde68a" stroke-width="1.8"/>'
            '<line x1="42" y1="89" x2="50" y2="95" stroke="#fde68a" stroke-width="1.8"/>'
            '<line x1="154" y1="89" x2="162" y2="95" stroke="#fde68a" stroke-width="1.8"/>'
        )
    return (
        '<rect x="46" y="58" width="112" height="68" fill="#1d4ed8" fill-opacity="0.24" stroke="#38bdf8" stroke-width="2.2"/>'
        f'<text x="102" y="52" text-anchor="middle" font-family="JetBrains Mono, monospace" font-size="9.5" font-weight="700" fill="#93c5fd">{top_lbl}</text>'
        f'<text x="164" y="95" font-family="JetBrains Mono, monospace" font-size="9.5" font-weight="700" fill="#fde68a">{right_lbl}</text>'
        f'{b_txt}{l_txt}{ticks}'
    )


def svg_square(side_lbl):
    return (
        '<rect x="64" y="54" width="76" height="76" fill="#1d4ed8" fill-opacity="0.24" stroke="#38bdf8" stroke-width="2.2"/>'
        '<line x1="99" y1="50" x2="105" y2="58" stroke="#fde68a" stroke-width="1.8"/>'
        '<line x1="99" y1="126" x2="105" y2="134" stroke="#fde68a" stroke-width="1.8"/>'
        '<line x1="60" y1="89" x2="68" y2="95" stroke="#fde68a" stroke-width="1.8"/>'
        '<line x1="136" y1="89" x2="144" y2="95" stroke="#fde68a" stroke-width="1.8"/>'
        f'<text x="102" y="47" text-anchor="middle" font-family="JetBrains Mono, monospace" font-size="9.5" font-weight="700" fill="#fde68a">{side_lbl}</text>'
    )


def svg_tri(left_lbl, right_lbl, bot_lbl, iso=False):
    ticks = ""
    if iso:
        ticks = (
            '<line x1="68" y1="84" x2="78" y2="90" stroke="#fde68a" stroke-width="1.8"/>'
            '<line x1="136" y1="84" x2="126" y2="90" stroke="#fde68a" stroke-width="1.8"/>'
        )
    return (
        '<polygon points="102,48 48,126 156,126" fill="#1d4ed8" fill-opacity="0.24" stroke="#38bdf8" stroke-width="2.2"/>'
        f'{ticks}'
        f'<text x="64" y="84" text-anchor="end" font-family="JetBrains Mono, monospace" font-size="9.5" font-weight="700" fill="#93c5fd">{left_lbl}</text>'
        f'<text x="140" y="84" font-family="JetBrains Mono, monospace" font-size="9.5" font-weight="700" fill="#93c5fd">{right_lbl}</text>'
        f'<text x="102" y="141" text-anchor="middle" font-family="JetBrains Mono, monospace" font-size="9.5" font-weight="700" fill="#fde68a">{bot_lbl}</text>'
    )


def svg_reg_poly(n_lbl, s_lbl):
    return (
        '<polygon points="102,48 142,74 128,122 76,122 62,74" fill="#1d4ed8" fill-opacity="0.24" stroke="#38bdf8" stroke-width="2.2"/>'
        '<line x1="119" y1="57" x2="125" y2="65" stroke="#fde68a" stroke-width="1.8"/>'
        '<line x1="132" y1="96" x2="139" y2="100" stroke="#fde68a" stroke-width="1.8"/>'
        '<line x1="100" y1="118" x2="104" y2="126" stroke="#fde68a" stroke-width="1.8"/>'
        '<line x1="65" y1="96" x2="72" y2="100" stroke="#fde68a" stroke-width="1.8"/>'
        '<line x1="79" y1="57" x2="85" y2="65" stroke="#fde68a" stroke-width="1.8"/>'
        f'<text x="102" y="92" text-anchor="middle" font-family="JetBrains Mono, monospace" font-size="9.5" font-weight="700" fill="#ffffff">{n_lbl}</text>'
        f'<text x="102" y="141" text-anchor="middle" font-family="JetBrains Mono, monospace" font-size="9.5" font-weight="700" fill="#fde68a">{s_lbl}</text>'
    )


def svg_lshape(w_lbl, h_lbl, a_lbl, b_lbl, miss_h_lbl="?", miss_v_lbl="?"):
    return (
        '<polygon points="48,54 96,54 96,88 156,88 156,128 48,128" fill="#1d4ed8" fill-opacity="0.24" stroke="#38bdf8" stroke-width="2.2"/>'
        f'<text x="72" y="49" text-anchor="middle" font-family="JetBrains Mono, monospace" font-size="9" font-weight="700" fill="#93c5fd">{a_lbl}</text>'
        f'<text x="103" y="75" font-family="JetBrains Mono, monospace" font-size="9" font-weight="700" fill="#fde68a">{miss_v_lbl}</text>'
        f'<text x="128" y="83" text-anchor="middle" font-family="JetBrains Mono, monospace" font-size="9" font-weight="700" fill="#fde68a">{miss_h_lbl}</text>'
        f'<text x="163" y="112" font-family="JetBrains Mono, monospace" font-size="9" font-weight="700" fill="#93c5fd">{b_lbl}</text>'
        f'<text x="102" y="142" text-anchor="middle" font-family="JetBrains Mono, monospace" font-size="9" font-weight="700" fill="#93c5fd">{w_lbl}</text>'
        f'<text x="41" y="95" text-anchor="end" font-family="JetBrains Mono, monospace" font-size="9" font-weight="700" fill="#93c5fd">{h_lbl}</text>'
    )


def build_notes():
    return {
        "title": {
            "bm": "📖 Nota Konsep: Perimeter",
            "en": "📖 Concept Notes: Perimeter"
        },
        "sections": [
            {
                "heading": {
                    "bm": "1. Asas Perimeter & Penukaran Unit Panjang",
                    "en": "1. Perimeter Basics & Length Unit Conversion"
                },
                "body": {
                    "bm": "Perimeter ialah jumlah panjang kesemua sisi di SEMPADAN LUAR suatu bentuk tertutup sahaja. Garis pembahagi di bahagian dalam bentuk TIDAK dikira dalam perimeter. Sebelum menambah, pastikan semua ukuran ditukar kepada unit yang sama: 1 cm = 10 mm, 1 m = 100 cm, dan 1 km = 1000 m.",
                    "en": "Perimeter is the total length around the OUTSIDE boundary of a closed shape only. Interior dividing lines are NOT counted in the perimeter. Before adding, convert all measurements into the same unit: 1 cm = 10 mm, 1 m = 100 cm, and 1 km = 1000 m."
                },
                "example": {
                    "bm": "Sebuah segi empat tepat berpanjang 1.2 m dan lebar 80 cm: tukar 1.2 m = 120 cm. Maka P = 120 + 80 + 120 + 80 = 400 cm (atau 4 m).",
                    "en": "A rectangle is 1.2 m long and 80 cm wide: convert 1.2 m = 120 cm. Then P = 120 + 80 + 120 + 80 = 400 cm (or 4 m)."
                },
                "tip": {
                    "bm": "Bayangkan anda berjalan mengelilingi pagar luar taman sekali pusingan — hanya pagar luar yang dilalui, bukan laluan di tengah taman!",
                    "en": "Imagine walking once around the outer fence of a park — only the outside fence is walked, never the path cutting across the middle!"
                },
                "highlight": {
                    "bm": "PERANGKAP LAZIM: (1) Mengira garis putus-putus/pembahagi di dalam rajah. (2) Menambah terus nombor berbeza unit (misalnya 2 m + 50 cm ≠ 52 cm)!",
                    "en": "COMMON TRAPS: (1) Counting interior dividing lines inside a figure. (2) Adding numbers with mismatched units directly (e.g., 2 m + 50 cm ≠ 52 cm)!"
                },
                "svg": {
                    "bm": "<svg viewBox=\"0 0 440 156\" xmlns=\"http://www.w3.org/2000/svg\" style=\"width:100%;max-width:440px;height:auto;\"><rect x=\"6\" y=\"6\" width=\"428\" height=\"144\" rx=\"10\" fill=\"#f8fafc\" stroke=\"#cbd5e1\" stroke-width=\"1.5\"/><rect x=\"16\" y=\"16\" width=\"202\" height=\"124\" rx=\"8\" fill=\"#ecfdf5\" stroke=\"#10b981\" stroke-width=\"1.5\"/><text x=\"117\" y=\"34\" text-anchor=\"middle\" font-size=\"10\" font-weight=\"800\" fill=\"#065f46\">✓ SEMPADAN LUAR SAHAJA</text><rect x=\"48\" y=\"52\" width=\"138\" height=\"58\" fill=\"#d1fae5\" stroke=\"#059669\" stroke-width=\"2.6\"/><line x1=\"117\" y1=\"52\" x2=\"117\" y2=\"110\" stroke=\"#dc2626\" stroke-width=\"2\" stroke-dasharray=\"4,3\"/><text x=\"117\" y=\"47\" text-anchor=\"middle\" font-size=\"9\" font-weight=\"700\" fill=\"#047857\">120 cm</text><text x=\"192\" y=\"84\" font-size=\"9\" font-weight=\"700\" fill=\"#047857\">80 cm</text><text x=\"117\" y=\"84\" text-anchor=\"middle\" font-size=\"8.5\" font-weight=\"800\" fill=\"#b91c1c\">Dalam ✗</text><text x=\"117\" y=\"128\" text-anchor=\"middle\" font-family=\"JetBrains Mono, monospace\" font-size=\"9.5\" font-weight=\"700\" fill=\"#065f46\">P = 2(120+80) = 400 cm</text><rect x=\"228\" y=\"16\" width=\"196\" height=\"124\" rx=\"8\" fill=\"#eff6ff\" stroke=\"#3b82f6\" stroke-width=\"1.5\"/><text x=\"326\" y=\"34\" text-anchor=\"middle\" font-size=\"10\" font-weight=\"800\" fill=\"#1e40af\">PENUKARAN UNIT</text><text x=\"326\" y=\"62\" text-anchor=\"middle\" font-family=\"JetBrains Mono, monospace\" font-size=\"10\" font-weight=\"700\" fill=\"#1d4ed8\">1 cm = 10 mm</text><text x=\"326\" y=\"84\" text-anchor=\"middle\" font-family=\"JetBrains Mono, monospace\" font-size=\"10\" font-weight=\"700\" fill=\"#1d4ed8\">1 m = 100 cm</text><text x=\"326\" y=\"106\" text-anchor=\"middle\" font-family=\"JetBrains Mono, monospace\" font-size=\"10\" font-weight=\"700\" fill=\"#1d4ed8\">1 km = 1000 m</text><text x=\"326\" y=\"128\" text-anchor=\"middle\" font-size=\"8.5\" font-weight=\"700\" fill=\"#475569\">Samakan unit sebelum kira</text></svg>",
                    "en": "<svg viewBox=\"0 0 440 156\" xmlns=\"http://www.w3.org/2000/svg\" style=\"width:100%;max-width:440px;height:auto;\"><rect x=\"6\" y=\"6\" width=\"428\" height=\"144\" rx=\"10\" fill=\"#f8fafc\" stroke=\"#cbd5e1\" stroke-width=\"1.5\"/><rect x=\"16\" y=\"16\" width=\"202\" height=\"124\" rx=\"8\" fill=\"#ecfdf5\" stroke=\"#10b981\" stroke-width=\"1.5\"/><text x=\"117\" y=\"34\" text-anchor=\"middle\" font-size=\"10\" font-weight=\"800\" fill=\"#065f46\">✓ OUTER BOUNDARY ONLY</text><rect x=\"48\" y=\"52\" width=\"138\" height=\"58\" fill=\"#d1fae5\" stroke=\"#059669\" stroke-width=\"2.6\"/><line x1=\"117\" y1=\"52\" x2=\"117\" y2=\"110\" stroke=\"#dc2626\" stroke-width=\"2\" stroke-dasharray=\"4,3\"/><text x=\"117\" y=\"47\" text-anchor=\"middle\" font-size=\"9\" font-weight=\"700\" fill=\"#047857\">120 cm</text><text x=\"192\" y=\"84\" font-size=\"9\" font-weight=\"700\" fill=\"#047857\">80 cm</text><text x=\"117\" y=\"84\" text-anchor=\"middle\" font-size=\"8.5\" font-weight=\"800\" fill=\"#b91c1c\">Inside ✗</text><text x=\"117\" y=\"128\" text-anchor=\"middle\" font-family=\"JetBrains Mono, monospace\" font-size=\"9.5\" font-weight=\"700\" fill=\"#065f46\">P = 2(120+80) = 400 cm</text><rect x=\"228\" y=\"16\" width=\"196\" height=\"124\" rx=\"8\" fill=\"#eff6ff\" stroke=\"#3b82f6\" stroke-width=\"1.5\"/><text x=\"326\" y=\"34\" text-anchor=\"middle\" font-size=\"10\" font-weight=\"800\" fill=\"#1e40af\">UNIT CONVERSION</text><text x=\"326\" y=\"62\" text-anchor=\"middle\" font-family=\"JetBrains Mono, monospace\" font-size=\"10\" font-weight=\"700\" fill=\"#1d4ed8\">1 cm = 10 mm</text><text x=\"326\" y=\"84\" text-anchor=\"middle\" font-family=\"JetBrains Mono, monospace\" font-size=\"10\" font-weight=\"700\" fill=\"#1d4ed8\">1 m = 100 cm</text><text x=\"326\" y=\"106\" text-anchor=\"middle\" font-family=\"JetBrains Mono, monospace\" font-size=\"10\" font-weight=\"700\" fill=\"#1d4ed8\">1 km = 1000 m</text><text x=\"326\" y=\"128\" text-anchor=\"middle\" font-size=\"8.5\" font-weight=\"700\" fill=\"#475569\">Match units before adding</text></svg>"
                }
            },
            {
                "heading": {
                    "bm": "2. Perimeter Bentuk Asas & Poligon Sekata",
                    "en": "2. Perimeter of Basic Shapes & Regular Polygons"
                },
                "body": {
                    "bm": "Gunakan sifat sisi sama dan tanda senggatan ('/') untuk mengelak daripada tertinggal sisi: Segi empat sama & Rombus = 4s; Segi empat tepat & Segi empat selari = 2(p + l); Lelayang = 2(a + b); Segi tiga & Trapezium = jumlah semua sisi; Poligon sekata (n sisi sama panjang s) = n × s.",
                    "en": "Use equal-side properties and tick marks ('/') so no side is missed: Square & Rhombus = 4s; Rectangle & Parallelogram = 2(p + l); Kite = 2(a + b); Triangle & Trapezium = sum of all sides; Regular polygon (n equal sides of length s) = n × s."
                },
                "example": {
                    "bm": "Segi empat tepat 11 cm × 5 cm → P = 2(11 + 5) = 32 cm. Rombus bersisi 7 cm → P = 4 × 7 = 28 cm. Pentagon sekata (n = 5) bersisi 6 cm → P = 5 × 6 = 30 cm.",
                    "en": "Rectangle 11 cm × 5 cm → P = 2(11 + 5) = 32 cm. Rhombus of side 7 cm → P = 4 × 7 = 28 cm. Regular pentagon (n = 5) of side 6 cm → P = 5 × 6 = 30 cm."
                },
                "tip": {
                    "bm": "Jika soalan melukis tanda senggatan yang sama ('/' atau '//') pada dua atau lebih sisi, sisi-sisi itu mempunyai panjang yang sama walaupun nombornya hanya ditulis sekali!",
                    "en": "If a diagram shows matching tick marks ('/' or '//') on two or more sides, those sides share the same length even if the number is labelled only once!"
                },
                "highlight": {
                    "bm": "INGAT: Segi empat tepat mempunyai 4 sisi (bukan 2 sisi!). Rumus 2(p + l) bermakna panjang dan lebar masing-masing digandakan dua.",
                    "en": "REMEMBER: A rectangle has 4 sides (not 2 sides!). The formula 2(p + l) doubles both the length and the width."
                },
                "svg": {
                    "bm": "<svg viewBox=\"0 0 440 160\" xmlns=\"http://www.w3.org/2000/svg\" style=\"width:100%;max-width:440px;height:auto;\"><rect x=\"6\" y=\"6\" width=\"428\" height=\"148\" rx=\"10\" fill=\"#f8fafc\" stroke=\"#cbd5e1\" stroke-width=\"1.5\"/><rect x=\"24\" y=\"34\" width=\"104\" height=\"58\" fill=\"#dbeafe\" stroke=\"#2563eb\" stroke-width=\"2\"/><text x=\"76" + "\" y=\"28\" text-anchor=\"middle\" font-size=\"9.5\" font-weight=\"800\" fill=\"#1d4ed8\">11 cm</text><text x=\"133\" y=\"66\" font-size=\"9.5\" font-weight=\"800\" fill=\"#1d4ed8\">5 cm</text><text x=\"76\" y=\"114\" text-anchor=\"middle\" font-size=\"9.5\" font-weight=\"800\" fill=\"#1e3a8a\">S.E. Tepat</text><text x=\"76\" y=\"132\" text-anchor=\"middle\" font-family=\"JetBrains Mono, monospace\" font-size=\"9.5\" font-weight=\"700\" fill=\"#1d4ed8\">2(11+5)=32 cm</text><polygon points=\"224,26 264,63 224,100 184,63\" fill=\"#d1fae5\" stroke=\"#059669\" stroke-width=\"2\"/><line x1=\"241\" y1=\"40\" x2=\"247\" y2=\"48\" stroke="#047857\" stroke-width=\"1.8\"/><line x1=\"201\" y1=\"40\" x2=\"207\" y2=\"48\" stroke="#047857\" stroke-width=\"1.8\"/><line x1=\"241\" y1=\"78\" x2=\"247\" y2=\"86\" stroke="#047857\" stroke-width=\"1.8\"/><line x1=\"201\" y1=\"78\" x2=\"207\" y2=\"86\" stroke="#047857\" stroke-width=\"1.8\"/><text x=\"258\" y=\"42\" font-size=\"9.5\" font-weight=\"800\" fill=\"#047857\">7 cm</text><text x=\"224\" y=\"114\" text-anchor=\"middle\" font-size=\"9.5\" font-weight=\"800\" fill=\"#065f46\">Rombus</text><text x=\"224\" y=\"132\" text-anchor=\"middle\" font-family=\"JetBrains Mono, monospace\" font-size=\"9.5\" font-weight=\"700\" fill=\"#047857\">4×7 = 28 cm</text><polygon points=\"362,28 400,54 385,96 339,96 324,54\" fill=\"#fef3c7\" stroke=\"#d97706\" stroke-width=\"2\"/><text x=\"362\" y=\"68\" text-anchor=\"middle\" font-size=\"9.5\" font-weight=\"800\" fill=\"#92400e\">n = 5</text><text x=\"362\" y=\"114\" text-anchor=\"middle\" font-size=\"9.5\" font-weight=\"800\" fill=\"#92400e\">Pentagon (s=6)</text><text x=\"362\" y=\"132\" text-anchor=\"middle\" font-family=\"JetBrains Mono, monospace\" font-size=\"9.5\" font-weight=\"700\" fill=\"#b45309\">5×6 = 30 cm</text></svg>".replace('stroke="#047857', 'stroke="#047857'),
                    "en": "<svg viewBox=\"0 0 440 160\" xmlns=\"http://www.w3.org/2000/svg\" style=\"width:100%;max-width:440px;height:auto;\"><rect x=\"6\" y=\"6\" width=\"428\" height=\"148\" rx=\"10\" fill=\"#f8fafc\" stroke=\"#cbd5e1\" stroke-width=\"1.5\"/><rect x=\"24\" y=\"34\" width=\"104\" height=\"58\" fill=\"#dbeafe\" stroke=\"#2563eb\" stroke-width=\"2\"/><text x=\"76\" y=\"28\" text-anchor=\"middle\" font-size=\"9.5\" font-weight=\"800\" fill=\"#1d4ed8\">11 cm</text><text x=\"133\" y=\"66\" font-size=\"9.5\" font-weight=\"800\" fill=\"#1d4ed8\">5 cm</text><text x=\"76\" y=\"114\" text-anchor=\"middle\" font-size=\"9.5\" font-weight=\"800\" fill=\"#1e3a8a\">Rectangle</text><text x=\"76\" y=\"132\" text-anchor=\"middle\" font-family=\"JetBrains Mono, monospace\" font-size=\"9.5\" font-weight=\"700\" fill=\"#1d4ed8\">2(11+5)=32 cm</text><polygon points=\"224,26 264,63 224,100 184,63\" fill=\"#d1fae5\" stroke=\"#059669\" stroke-width=\"2\"/><line x1=\"241\" y1=\"40\" x2=\"247\" y2=\"48\" stroke=\"#047857\" stroke-width=\"1.8\"/><line x1=\"201\" y1=\"40\" x2=\"207\" y2=\"48\" stroke=\"#047857\" stroke-width=\"1.8\"/><line x1=\"241\" y1=\"78\" x2=\"247\" y2=\"86\" stroke=\"#047857\" stroke-width=\"1.8\"/><line x1=\"201\" y1=\"78\" x2=\"207\" y2=\"86\" stroke="#047857\" stroke-width=\"1.8\"/><text x=\"258\" y=\"42\" font-size=\"9.5\" font-weight=\"800\" fill=\"#047857\">7 cm</text><text x=\"224\" y=\"114\" text-anchor=\"middle\" font-size=\"9.5\" font-weight=\"800\" fill=\"#065f46\">Rhombus</text><text x=\"224\" y=\"132\" text-anchor=\"middle\" font-family=\"JetBrains Mono, monospace\" font-size=\"9.5\" font-weight=\"700\" fill=\"#047857\">4×7 = 28 cm</text><polygon points=\"362,28 400,54 385,96 339,96 324,54\" fill=\"#fef3c7\" stroke=\"#d97706\" stroke-width=\"2\"/><text x=\"362\" y=\"68\" text-anchor=\"middle\" font-size=\"9.5\" font-weight=\"800\" fill=\"#92400e\">n = 5</text><text x=\"362\" y=\"114\" text-anchor=\"middle\" font-size=\"9.5\" font-weight=\"800\" fill=\"#92400e\">Pentagon (s=6)</text><text x=\"362\" y=\"132\" text-anchor=\"middle\" font-family=\"JetBrains Mono, monospace\" font-size=\"9.5\" font-weight=\"700\" fill=\"#b45309\">5×6 = 30 cm</text></svg>"
                }
            },
            {
                "heading": {
                    "bm": "3. Perimeter Bentuk Gabungan (L-Shape, T-Shape & Bercantum)",
                    "en": "3. Composite Shapes Perimeter (L-Shape, T-Shape & Joined)"
                },
                "body": {
                    "bm": "Untuk bentuk gabungan: (1) Cari semua sisi luar yang tidak berlabel menggunakan sisi bertentangan yang selari (jumlah panjang atas = jumlah panjang bawah; jumlah tinggi kiri = jumlah tinggi kanan). (2) Apabila dua bentuk dicantumkan, sempadan cantuman di bahagian DALAM hilang daripada sempadan luar dan TIDAK boleh ditambah!",
                    "en": "For composite shapes: (1) Find any unlabelled outer sides using parallel opposite edges (total top = total bottom; total left = total right). (2) When two shapes are joined together, the shared interior joining edge disappears from the outside boundary and must NOT be added!"
                },
                "example": {
                    "bm": "Bentuk-L berlebar 10 cm, tinggi 8 cm, lebar atas 4 cm, tinggi kanan 3 cm: sisi hilang mendatar = 10 − 4 = 6 cm; sisi hilang menegak = 8 − 3 = 5 cm. Jumlah P = 10 + 8 + 4 + 5 + 6 + 3 = 36 cm (sama dengan 2 × (10 + 8)!).",
                    "en": "L-shape with base 10 cm, left 8 cm, top 4 cm, right 3 cm: missing horizontal = 10 − 4 = 6 cm; missing vertical = 8 − 3 = 5 cm. Total P = 10 + 8 + 4 + 5 + 6 + 3 = 36 cm (equals 2 × (10 + 8)!)."
                },
                "tip": {
                    "bm": "Semakan 'Tolak Keluar' bagi bentuk-L: bayangkan sudut lekuk ditolak keluar membentuk segi empat tepat penuh — perimeternya sentiasa sama dengan 2(lebar penuh + tinggi penuh)!",
                    "en": "'Push-Out' check for L-shapes: imagine pushing the inward corner out to form a full rectangle — the perimeter always equals 2(full width + full height)!"
                },
                "highlight": {
                    "bm": "AWAS: Jangan tambah dua perimeter berasingan terus apabila bentuk dicantum! Sentiasa tolak 2 kali panjang sisi cantuman dalaman, atau jejak sempadan luar satu demi satu.",
                    "en": "WATCH OUT: Never just add two separate perimeters when shapes are joined! Always subtract twice the shared internal edge, or trace the outer boundary one side at a time."
                },
                "svg": {
                    "bm": "<svg viewBox=\"0 0 440 160\" xmlns=\"http://www.w3.org/2000/svg\" style=\"width:100%;max-width:440px;height:auto;\"><rect x=\"6\" y=\"6\" width=\"428\" height=\"148\" rx=\"10\" fill=\"#f8fafc\" stroke=\"#cbd5e1\" stroke-width=\"1.5\"/><polygon points=\"42,32 90,32 90,74 162,74 162,118 42,118\" fill=\"#dbeafe\" stroke=\"#2563eb\" stroke-width=\"2.2\"/><text x=\"66\" y=\"26\" text-anchor=\"middle\" font-size=\"9\" font-weight=\"800\" fill=\"#1d4ed8\">4 cm</text><text x=\"96\" y=\"56\" font-size=\"9\" font-weight=\"800\" fill=\"#dc2626\">5 cm</text><text x=\"126\" y=\"68\" text-anchor=\"middle\" font-size=\"9\" font-weight=\"800\" fill=\"#dc2626\">6 cm</text><text x=\"168\" y=\"99\" font-size=\"9\" font-weight=\"800\" fill=\"#1d4ed8\">3 cm</text><text x=\"102\" y=\"132\" text-anchor=\"middle\" font-size=\"9\" font-weight=\"800\" fill=\"#1d4ed8\">10 cm</text><text x=\"36\" y=\"78\" text-anchor=\"end\" font-size=\"9\" font-weight=\"800\" fill=\"#1d4ed8\">8 cm</text><text x=\"102\" y=\"146\" text-anchor=\"middle\" font-family=\"JetBrains Mono, monospace\" font-size=\"9.5\" font-weight=\"800\" fill=\"#1e3a8a\">P = 36 cm</text><rect x=\"228\" y=\"18\" width=\"194\" height=\"124\" rx=\"8\" fill=\"#fef2f2\" stroke=\"#ef4444\" stroke-width=\"1.3\"/><polygon points=\"262,48 334,48 378,82 334,116 262,116\" fill=\"#fee2e2\" stroke=\"#dc2626\" stroke-width=\"2\"/><line x1=\"334\" y1=\"48\" x2=\"334\" y2=\"116\" stroke=\"#991b1b\" stroke-width=\"2\" stroke-dasharray=\"4,3\"/><text x=\"325\" y=\"85\" text-anchor=\"end\" font-size=\"8.5\" font-weight=\"800\" fill=\"#991b1b\">Dalam ✗</text><text x=\"325\" y=\"134\" text-anchor=\"middle\" font-size=\"9\" font-weight=\"800\" fill=\"#991b1b\">Sisi cantuman tidak dikira!</text></svg>",
                    "en": "<svg viewBox=\"0 0 440 160\" xmlns=\"http://www.w3.org/2000/svg\" style=\"width:100%;max-width:440px;height:auto;\"><rect x=\"6\" y=\"6\" width=\"428\" height=\"148\" rx=\"10\" fill=\"#f8fafc\" stroke=\"#cbd5e1\" stroke-width=\"1.5\"/><polygon points=\"42,32 90,32 90,74 162,74 162,118 42,118\" fill=\"#dbeafe\" stroke=\"#2563eb\" stroke-width=\"2.2\"/><text x=\"66\" y=\"26\" text-anchor=\"middle\" font-size=\"9\" font-weight=\"800\" fill=\"#1d4ed8\">4 cm</text><text x=\"96\" y=\"56\" font-size=\"9\" font-weight=\"800\" fill=\"#dc2626\">5 cm</text><text x=\"126\" y=\"68\" text-anchor=\"middle\" font-size=\"9\" font-weight=\"800\" fill=\"#dc2626\">6 cm</text><text x=\"168\" y=\"99\" font-size=\"9\" font-weight=\"800\" fill=\"#1d4ed8\">3 cm</text><text x=\"102\" y=\"132\" text-anchor=\"middle\" font-size=\"9\" font-weight=\"800\" fill=\"#1d4ed8\">10 cm</text><text x=\"36\" y=\"78\" text-anchor=\"end\" font-size=\"9\" font-weight=\"800\" fill=\"#1d4ed8\">8 cm</text><text x=\"102\" y=\"146\" text-anchor=\"middle\" font-family=\"JetBrains Mono, monospace\" font-size=\"9.5\" font-weight=\"800\" fill=\"#1e3a8a\">P = 36 cm</text><rect x=\"228\" y=\"18\" width=\"194\" height=\"124\" rx=\"8\" fill=\"#fef2f2\" stroke=\"#ef4444\" stroke-width=\"1.3\"/><polygon points=\"262,48 334,48 378,82 334,116 262,116\" fill=\"#fee2e2\" stroke=\"#dc2626\" stroke-width=\"2\"/><line x1=\"334\" y1=\"48\" x2=\"334\" y2=\"116\" stroke=\"#991b1b\" stroke-width=\"2\" stroke-dasharray=\"4,3\"/><text x=\"325\" y=\"85\" text-anchor=\"end\" font-size=\"8.5\" font-weight=\"800\" fill=\"#991b1b\">Inside ✗</text><text x=\"325\" y=\"134\" text-anchor=\"middle\" font-size=\"9\" font-weight=\"800\" fill=\"#991b1b\">Joined edge is NOT counted!</text></svg>"
                }
            },
            {
                "heading": {
                    "bm": "4. Mencari Sisi Hilang & Algebra Perimeter",
                    "en": "4. Finding Missing Sides & Perimeter Algebra"
                },
                "body": {
                    "bm": "Apabila perimeter P diberi dan satu sisi hilang: bagi segi empat tepat, guna P ÷ 2 = p + l atau tolak dua sisi yang diketahui daripada P lalu bahagi 2. Bagi soalan algebra, bentukkan persamaan linear daripada jumlah kesemua sisi luar = P, kumpulkan sebutan serupa, kemudian selesaikan untuk x.",
                    "en": "When perimeter P is given and a side is missing: for a rectangle, use P ÷ 2 = p + l or subtract the two known sides from P and divide by 2. For algebra problems, form a linear equation by summing all outer sides = P, collect like terms, then solve for x."
                },
                "example": {
                    "bm": "Segi empat tepat mempunyai panjang (x + 3) cm, lebar x cm, dan perimeter 38 cm: 2(x + 3) + 2x = 38 → 4x + 6 = 38 → 4x = 32 → x = 8 cm.",
                    "en": "A rectangle has length (x + 3) cm, width x cm, and perimeter 38 cm: 2(x + 3) + 2x = 38 → 4x + 6 = 38 → 4x = 32 → x = 8 cm."
                },
                "tip": {
                    "bm": "Cara pantas mencari sisi hilang segi empat tepat: bahagi perimeter dengan 2 dahulu untuk dapat (panjang + lebar), barulah tolak sisi yang diberi!",
                    "en": "Fast way to find a rectangle's missing side: divide the perimeter by 2 first to get (length + width), then subtract the given side!"
                },
                "highlight": {
                    "bm": "PERINGATAN: Sentiasa semak sama ada soalan meminta nilai pemboleh ubah 'x' ATAU panjang sebenar sisi seperti '(x + 3)'!",
                    "en": "REMINDER: Always check whether the question asks for the variable 'x' OR the actual side length such as '(x + 3)'!"
                },
                "svg": {
                    "bm": "<svg viewBox=\"0 0 440 150\" xmlns=\"http://www.w3.org/2000/svg\" style=\"width:100%;max-width:440px;height:auto;\"><rect x=\"6\" y=\"6\" width=\"428\" height=\"138\" rx=\"10\" fill=\"#f8fafc\" stroke=\"#cbd5e1\" stroke-width=\"1.5\"/><rect x=\"32\" y=\"38\" width=\"136\" height=\"72\" fill=\"#ede9fe\" stroke=\"#7c3aed\" stroke-width=\"2.2\"/><text x=\"100\" y=\"30\" text-anchor=\"middle\" font-size=\"10\" font-weight=\"800\" fill=\"#5b21b6\">x + 3</text><text x=\"176\" y=\"78\" font-size=\"10\" font-weight=\"800\" fill=\"#5b21b6\">x</text><text x=\"100\" y=\"78\" text-anchor=\"middle\" font-size=\"10\" font-weight=\"800\" fill=\"#4c1d95\">P = 38 cm</text><rect x=\"212\" y=\"22\" width=\"208\" height=\"106\" rx=\"8\" fill=\"#f5f3ff\" stroke=\"#8b5cf6\" stroke-width=\"1.5\"/><text x=\"316\" y=\"44\" text-anchor=\"middle\" font-size=\"10\" font-weight=\"800\" fill=\"#5b21b6\">PERSAMAAN LINEAR</text><text x=\"316\" y=\"68\" text-anchor=\"middle\" font-family=\"JetBrains Mono, monospace\" font-size=\"10.5\" font-weight=\"700\" fill=\"#4c1d95\">2(x + 3) + 2x = 38</text><text x=\"316\" y=\"90\" text-anchor=\"middle\" font-family=\"JetBrains Mono, monospace\" font-size=\"10.5\" font-weight=\"700\" fill=\"#4c1d95\">4x + 6 = 38 → 4x = 32</text><text x=\"316\" y=\"114\" text-anchor=\"middle\" font-family=\"JetBrains Mono, monospace\" font-size=\"11\" font-weight=\"800\" fill=\"#047857\">x = 8 cm</text></svg>",
                    "en": "<svg viewBox=\"0 0 440 150\" xmlns=\"http://www.w3.org/2000/svg\" style=\"width:100%;max-width:440px;height:auto;\"><rect x=\"6\" y=\"6\" width=\"428\" height=\"138\" rx=\"10\" fill=\"#f8fafc\" stroke=\"#cbd5e1\" stroke-width=\"1.5\"/><rect x=\"32\" y=\"38\" width=\"136\" height=\"72\" fill=\"#ede9fe\" stroke=\"#7c3aed\" stroke-width=\"2.2\"/><text x=\"100\" y=\"30\" text-anchor=\"middle\" font-size=\"10\" font-weight=\"800\" fill=\"#5b21b6\">x + 3</text><text x=\"176\" y=\"78\" font-size=\"10\" font-weight=\"800\" fill=\"#5b21b6\">x</text><text x=\"100\" y=\"78\" text-anchor=\"middle\" font-size=\"10\" font-weight=\"800\" fill=\"#4c1d95\">P = 38 cm</text><rect x=\"212\" y=\"22\" width=\"208\" height=\"106\" rx=\"8\" fill=\"#f5f3ff\" stroke=\"#8b5cf6\" stroke-width=\"1.5\"/><text x=\"316\" y=\"44\" text-anchor=\"middle\" font-size=\"10\" font-weight=\"800\" fill=\"#5b21b6\">LINEAR EQUATION</text><text x=\"316\" y=\"68\" text-anchor=\"middle\" font-family=\"JetBrains Mono, monospace\" font-size=\"10.5\" font-weight=\"700\" fill=\"#4c1d95\">2(x + 3) + 2x = 38</text><text x=\"316\" y=\"90\" text-anchor=\"middle\" font-family=\"JetBrains Mono, monospace\" font-size=\"10.5\" font-weight=\"700\" fill=\"#4c1d95\">4x + 6 = 38 → 4x = 32</text><text x=\"316\" y=\"114\" text-anchor=\"middle\" font-family=\"JetBrains Mono, monospace\" font-size=\"11\" font-weight=\"800\" fill=\"#047857\">x = 8 cm</text></svg>"
                }
            },
            {
                "heading": {
                    "bm": "5. Anggaran Perimeter Grid & Aplikasi Harian (KBAT)",
                    "en": "5. Grid Perimeter Estimation & Daily Applications (HOTS)"
                },
                "body": {
                    "bm": "Untuk bentuk melengkung tidak sekata pada grid 1 cm × 1 cm, perimeter dianggarkan menggunakan benang/tali yang dililit mengikut sempadan luar atau dengan membilang segmen unit di sepanjang lilitan (lengkok pepenjuru kecil ≈ 1.4 cm). Dalam masalah pagar: tolak lebar pintu pagar daripada perimeter; bagi pagar berlapis atau larian berbilang pusingan, darabkan perimeter dengan bilangan pusingan.",
                    "en": "For irregular curved shapes on a 1 cm × 1 cm grid, estimate perimeter using a thread traced along the outer boundary or by counting grid boundary segments (diagonal corner arcs ≈ 1.4 cm). In fencing problems: subtract any gate opening from the perimeter; for multi-round wire or running tracks, multiply the perimeter by the number of rounds."
                },
                "example": {
                    "bm": "Taman 12 m × 8 m berpagar dengan pintu pagar 2 m: perimeter penuh = 2(12 + 8) = 40 m; panjang pagar = 40 − 2 = 38 m. Jika dawai 3 lapis, jumlah dawai = 38 × 3 = 114 m.",
                    "en": "A 12 m × 8 m garden fenced with a 2 m gate: full perimeter = 2(12 + 8) = 40 m; fence length = 40 − 2 = 38 m. For 3 layers of wire, total wire = 38 × 3 = 114 m."
                },
                "tip": {
                    "bm": "Semasa mengira kos pagar, sentiasa ikut turutan 3 langkah: (1) Kira perimeter penuh → (2) Tolak pintu pagar (jika ada) &amp; darab bilangan lapis → (3) Darab harga per meter!",
                    "en": "When calculating fencing cost, follow 3 steps: (1) Find full perimeter → (2) Subtract any gate &amp; multiply by layers → (3) Multiply by cost per metre!"
                },
                "highlight": {
                    "bm": "AWAS KBAT: Pintu pagar TIDAK dipasang pagar, jadi mesti DITOLAK! Sebaliknya, bilangan pusingan/lapisan dawai mesti DIDARAB.",
                    "en": "HOTS ALERT: A gate opening is NOT fenced, so it must be SUBTRACTED! Conversely, multiple rounds/layers of wire must be MULTIPLIED."
                },
                "svg": {
                    "bm": "<svg viewBox=\"0 0 440 156\" xmlns=\"http://www.w3.org/2000/svg\" style=\"width:100%;max-width:440px;height:auto;\"><rect x=\"6\" y=\"6\" width=\"428\" height=\"144\" rx=\"10\" fill=\"#f8fafc\" stroke=\"#cbd5e1\" stroke-width=\"1.5\"/><rect x=\"16\" y=\"16\" width=\"190\" height=\"124\" rx=\"8\" fill=\"#eff6ff\" stroke=\"#3b82f6\" stroke-width=\"1.4\"/><text x=\"111\" y=\"33\" text-anchor=\"middle\" font-size=\"9.5\" font-weight=\"800\" fill=\"#1e40af\">GRID 1 cm × 1 cm</text><path d=\"M63 44 V116 M87 44 V116 M111 44 V116 M135 44 V116 M159 44 V116 M45 56 H177 M45 80 H177 M45 104 H177\" stroke=\"#bfdbfe\" stroke-width=\"1\"/><ellipse cx=\"111\" cy=\"80\" rx=\"44\" ry=\"22\" fill=\"#93c5fd\" fill-opacity=\"0.4\" stroke=\"#1d4ed8\" stroke-width=\"2.2\"/><text x=\"111\" y=\"131\" text-anchor=\"middle\" font-size=\"9\" font-weight=\"700\" fill=\"#1e40af\">Anggaran ≈ 14 cm</text><rect x=\"218\" y=\"16\" width=\"206\" height=\"124\" rx=\"8\" fill=\"#ecfdf5\" stroke=\"#10b981\" stroke-width=\"1.4\"/><text x=\"321\" y=\"33\" text-anchor=\"middle\" font-size=\"9.5\" font-weight=\"800\" fill=\"#065f46\">PAGAR &amp; PINTU (2 m)</text><rect x=\"252\" y=\"48\" width=\"138\" height=\"58\" fill=\"#d1fae5\" stroke=\"#059669\" stroke-width=\"2.4\"/><line x1=\"305\" y1=\"106\" x2=\"337\" y2=\"106\" stroke=\"#f8fafc\" stroke-width=\"4\"/><text x=\"321\" y=\"44\" text-anchor=\"middle\" font-size=\"9\" font-weight=\"700\" fill=\"#047857\">12 m</text><text x=\"396\" y=\"80\" font-size=\"9\" font-weight=\"700\" fill=\"#047857\">8 m</text><text x=\"321\" y=\"116\" text-anchor=\"middle\" font-size=\"8.5\" font-weight=\"800\" fill=\"#dc2626\">Pintu 2 m</text><text x=\"321\" y=\"133\" text-anchor=\"middle\" font-family=\"JetBrains Mono, monospace\" font-size=\"9.5\" font-weight=\"800\" fill=\"#065f46\">40 − 2 = 38 m</text></svg>",
                    "en": "<svg viewBox=\"0 0 440 156\" xmlns=\"http://www.w3.org/2000/svg\" style=\"width:100%;max-width:440px;height:auto;\"><rect x=\"6\" y=\"6\" width=\"428\" height=\"144\" rx=\"10\" fill=\"#f8fafc\" stroke=\"#cbd5e1\" stroke-width=\"1.5\"/><rect x=\"16\" y=\"16\" width=\"190\" height=\"124\" rx=\"8\" fill=\"#eff6ff\" stroke=\"#3b82f6\" stroke-width=\"1.4\"/><text x=\"111\" y=\"33\" text-anchor=\"middle\" font-size=\"9.5\" font-weight=\"800\" fill=\"#1e40af\">1 cm × 1 cm GRID</text><path d=\"M63 44 V116 M87 44 V116 M111 44 V116 M135 44 V116 M159 44 V116 M45 56 H177 M45 80 H177 M45 104 H177\" stroke=\"#bfdbfe\" stroke-width=\"1\"/><ellipse cx=\"111\" cy=\"80\" rx=\"44\" ry=\"22\" fill=\"#93c5fd\" fill-opacity=\"0.4\" stroke=\"#1d4ed8\" stroke-width=\"2.2\"/><text x=\"111\" y=\"131\" text-anchor=\"middle\" font-size=\"9\" font-weight=\"700\" fill=\"#1e40af\">Estimate ≈ 14 cm</text><rect x=\"218\" y=\"16\" width=\"206\" height=\"124\" rx=\"8\" fill=\"#ecfdf5\" stroke=\"#10b981\" stroke-width=\"1.4\"/><text x=\"321\" y=\"33\" text-anchor=\"middle\" font-size=\"9.5\" font-weight=\"800\" fill=\"#065f46\">FENCE &amp; GATE (2 m)</text><rect x=\"252\" y=\"48\" width=\"138\" height=\"58\" fill=\"#d1fae5\" stroke=\"#059669\" stroke-width=\"2.4\"/><line x1=\"305\" y1=\"106\" x2=\"337\" y2=\"106\" stroke=\"#f8fafc\" stroke-width=\"4\"/><text x=\"321\" y=\"44\" text-anchor=\"middle\" font-size=\"9\" font-weight=\"700\" fill=\"#047857\">12 m</text><text x=\"396\" y=\"80\" font-size=\"9\" font-weight=\"700\" fill=\"#047857\">8 m</text><text x=\"321\" y=\"116\" text-anchor=\"middle\" font-size=\"8.5\" font-weight=\"800\" fill=\"#dc2626\">Gate 2 m</text><text x=\"321\" y=\"133\" text-anchor=\"middle\" font-family=\"JetBrains Mono, monospace\" font-size=\"9.5\" font-weight=\"800\" fill=\"#065f46\">40 − 2 = 38 m</text></svg>"
                }
            }
        ]
    }


def build_questions():
    qs = []
    # Ladder 1: asas-perimeter-unit (7 questions: 01..07)
    L1 = ("asas-perimeter-unit", "Tangga 1: Asas Perimeter & Penukaran Unit", "Step 1: Perimeter Basics & Unit Conversion")

    # 01 (easy, ansIdx 0)
    d_poly = '<polygon points="56,52 146,52 158,118 48,118" fill="#1d4ed8" fill-opacity="0.24" stroke="#38bdf8" stroke-width="2.2"/><line x1="102" y1="52" x2="102" y2="118" stroke="#f87171" stroke-width="2" stroke-dasharray="4,3"/>'
    qs.append(make_q(
        "sm-f1-p10a-01", *L1, "easy",
        "Maksud perimeter bentuk tertutup", "Meaning of perimeter of closed shape",
        "Apakah yang dimaksudkan dengan perimeter bagi suatu bentuk tertutup 2D?",
        "What is meant by the perimeter of a closed 2D shape?",
        ["Jumlah panjang semua sisi di sempadan luarnya", "Luas kawasan di bahagian dalam bentuk", "Panjang garis pembahagi di tengah bentuk", "Hasil darab panjang dengan lebarnya"],
        ["Total length of all sides along its outer boundary", "Area of the region inside the shape", "Length of a dividing line inside the shape", "Product of its length and width"],
        0,
        "Perimeter ialah jumlah ukuran panjang mengelilingi sempadan luar suatu bentuk tertutup, tanpa mengira garis di bahagian dalam.",
        "Perimeter is the total distance around the outer boundary of a closed shape, excluding any lines inside.",
        "Kaedah 1: Kenal Pasti Sempadan Luar", "Method 1: Identify Outer Boundary",
        [
            make_step(1, 1, "Jejak tepi luar bentuk tertutup.", "Trace the outer edge of the closed shape.", d_poly, d_poly, "Sempadan Luar", "Outer Boundary", "Pagar luar sahaja", "Outside fence only"),
            make_step(1, 2, "Abaikan garis pembahagi di dalam.", "Ignore dividing lines inside.", d_poly, d_poly, "Garis dalam ✗", "Inner line ✗", "Bukan perimeter", "Not perimeter"),
            make_step(1, 3, "Jumlahkan semua panjang sisi luar.", "Add all outer side lengths.", d_poly, d_poly, "Jumlah sisi luar", "Sum outer sides", "Bukan hasil darab", "Not multiplication"),
            make_step(1, 4, "Maka perimeter ialah jumlah panjang sempadan luar.", "Thus perimeter is total outer boundary length.", d_poly, d_poly, "✓ Sempadan luar", "✓ Outer boundary", "Disahkan", "Confirmed"),
        ],
        "Kaedah 2: Singkirkan Konsep Salah", "Method 2: Eliminate Wrong Concepts",
        [
            make_step(2, 1, "Luas mengukur permukaan dalaman, bukan lilitan.", "Area measures inner surface, not boundary.", d_poly, d_poly, "Luas = Dalam", "Area = Inside", "Singkirkan luas", "Eliminate area"),
            make_step(2, 2, "Panjang × lebar ialah rumus luas.", "Length × width is the area formula.", d_poly, d_poly, "p × l = Luas", "l × w = Area", "Singkirkan darab", "Eliminate product"),
            make_step(2, 3, "Garis dalam tidak disentuh oleh sempadan luar.", "Inner lines are not on the outer edge.", d_poly, d_poly, "Garis dalam ✗", "Inner line ✗", "Tolak garis dalam", "Reject inner line"),
            make_step(2, 4, "Tinggal definisi tepat: jumlah sisi sempadan luar.", "Correct definition: total outer boundary sides.", d_poly, d_poly, "✓ Jumlah luar", "✓ Outer total", "Tepat", "Exact"),
        ]
    ))

    # 02 (easy, ansIdx 1)
    d_q2 = '<rect x="46" y="56" width="112" height="66" fill="#1d4ed8" fill-opacity="0.24" stroke="#38bdf8" stroke-width="2.2"/><line x1="102" y1="56" x2="102" y2="122" stroke="#f87171" stroke-width="2" stroke-dasharray="4,3"/><text x="102" y="50" text-anchor="middle" font-family="JetBrains Mono, monospace" font-size="9" font-weight="700" fill="#93c5fd">9 cm</text><text x="164" y="92" font-family="JetBrains Mono, monospace" font-size="9" font-weight="700" fill="#93c5fd">6 cm</text><text x="102" y="92" text-anchor="middle" font-family="JetBrains Mono, monospace" font-size="8.5" font-weight="700" fill="#fca5a5">6 cm</text>'
    qs.append(make_q(
        "sm-f1-p10a-02", *L1, "easy",
        "Segi empat tepat 9 cm × 6 cm (garis tengah 6 cm)", "Rectangle 9 cm × 6 cm (inner line 6 cm)",
        "Sebuah segi empat tepat berukuran 9 cm panjang dan 6 cm lebar dibahagi dua oleh satu garis putus-putus 6 cm di tengah. Hitung perimeternya.",
        "A rectangle measuring 9 cm long and 6 cm wide is split in half by a 6 cm dashed line inside. Calculate its perimeter.",
        ["21 cm", "30 cm", "36 cm", "42 cm"],
        ["21 cm", "30 cm", "36 cm", "42 cm"],
        1,
        "Garis tengah 6 cm ialah garis dalaman dan tidak dikira. Perimeter = 9 + 6 + 9 + 6 = 30 cm.",
        "The middle 6 cm line is interior and not counted. Perimeter = 9 + 6 + 9 + 6 = 30 cm.",
        "Kaedah 1: Abaikan Garis Dalam", "Method 1: Ignore Inner Line",
        [
            make_step(1, 1, "Kenal pasti 4 sisi luar: 9, 6, 9, 6.", "Identify 4 outer sides: 9, 6, 9, 6.", d_q2, d_q2, "9, 6, 9, 6", "9, 6, 9, 6", "Abaikan garis merah", "Ignore dashed line"),
            make_step(1, 2, "Jumlahkan dua sisi bertentangan: 9 + 9 = 18.", "Add length pair: 9 + 9 = 18.", d_q2, d_q2, "9 + 9 = 18", "9 + 9 = 18", "Dua panjang", "Two lengths"),
            make_step(1, 3, "Tambah dua lebar: 18 + 6 + 6 = 30 cm.", "Add two widths: 18 + 6 + 6 = 30 cm.", d_q2, d_q2, "18 + 12 = 30 cm", "18 + 12 = 30 cm", "Jumlah akhir", "Final sum"),
            make_step(1, 4, "Perimeter ialah 30 cm.", "Perimeter is 30 cm.", d_q2, d_q2, "✓ 30 cm", "✓ 30 cm", "Disahkan", "Confirmed"),
        ],
        "Kaedah 2: Rumus 2(p + l)", "Method 2: Formula 2(p + l)",
        [
            make_step(2, 1, "Guna p = 9 cm dan l = 6 cm sahaja.", "Use p = 9 cm and l = 6 cm only.", d_q2, d_q2, "P = 2(9 + 6)", "P = 2(9 + 6)", "Rumus luar", "Outer formula"),
            make_step(2, 2, "Tambah dalam kurungan: 9 + 6 = 15 cm.", "Add inside bracket: 9 + 6 = 15 cm.", d_q2, d_q2, "2 × 15", "2 × 15", "Separuh perimeter", "Half perimeter"),
            make_step(2, 3, "Darab dengan 2: 2 × 15 = 30 cm.", "Multiply by 2: 2 × 15 = 30 cm.", d_q2, d_q2, "30 cm", "30 cm", "Hasil darab", "Product"),
            make_step(2, 4, "Jawapannya 30 cm.", "Answer is 30 cm.", d_q2, d_q2, "✓ 30 cm", "✓ 30 cm", "Tepat", "Exact"),
        ]
    ))

    # 03 (easy, ansIdx 2)
    d_q3 = svg_tri("4.5 cm", "4.5 cm", "60 mm", iso=True)
    qs.append(make_q(
        "sm-f1-p10a-03", *L1, "easy",
        "Segi tiga: 4.5 cm, 4.5 cm, 60 mm", "Triangle: 4.5 cm, 4.5 cm, 60 mm",
        "Tiga sisi sebuah segi tiga ialah 4.5 cm, 4.5 cm, dan 60 mm. Cari perimeter segi tiga itu dalam cm.",
        "The three sides of a triangle are 4.5 cm, 4.5 cm, and 60 mm. Find its perimeter in cm.",
        ["69 cm", "12 cm", "15 cm", "150 cm"],
        ["69 cm", "12 cm", "15 cm", "150 cm"],
        2,
        "Tukar 60 mm kepada cm: 60 ÷ 10 = 6 cm. Maka perimeter = 4.5 + 4.5 + 6 = 15 cm.",
        "Convert 60 mm to cm: 60 ÷ 10 = 6 cm. Then perimeter = 4.5 + 4.5 + 6 = 15 cm.",
        "Kaedah 1: Tukar mm ke cm Dahulu", "Method 1: Convert mm to cm First",
        [
            make_step(1, 1, "1 cm = 10 mm, jadi 60 mm = 60 ÷ 10.", "1 cm = 10 mm, so 60 mm = 60 ÷ 10.", d_q3, d_q3, "60 mm = 6 cm", "60 mm = 6 cm", "Samakan unit", "Match units"),
            make_step(1, 2, "Tambah dua sisi sama: 4.5 + 4.5 = 9 cm.", "Add two equal sides: 4.5 + 4.5 = 9 cm.", d_q3, d_q3, "4.5 + 4.5 = 9", "4.5 + 4.5 = 9", "Dua sisi", "Two sides"),
            make_step(1, 3, "Tambah tapak 6 cm: 9 + 6 = 15 cm.", "Add base 6 cm: 9 + 6 = 15 cm.", d_q3, d_q3, "9 + 6 = 15 cm", "9 + 6 = 15 cm", "Jumlah cm", "Total in cm"),
            make_step(1, 4, "Perimeter ialah 15 cm.", "Perimeter is 15 cm.", d_q3, d_q3, "✓ 15 cm", "✓ 15 cm", "Disahkan", "Confirmed"),
        ],
        "Kaedah 2: Kira dalam mm, Tukar ke cm", "Method 2: Add in mm, Convert to cm",
        [
            make_step(2, 1, "Tukar 4.5 cm = 45 mm.", "Convert 4.5 cm = 45 mm.", d_q3, d_q3, "4.5 cm = 45 mm", "4.5 cm = 45 mm", "Darab 10", "Multiply by 10"),
            make_step(2, 2, "Jumlah dalam mm: 45 + 45 + 60 = 150 mm.", "Total in mm: 45 + 45 + 60 = 150 mm.", d_q3, d_q3, "150 mm", "150 mm", "Tambah semua", "Add all"),
            make_step(2, 3, "Tukar ke cm: 150 ÷ 10 = 15 cm.", "Convert to cm: 150 ÷ 10 = 15 cm.", d_q3, d_q3, "150 ÷ 10 = 15 cm", "150 ÷ 10 = 15 cm", "Bahagi 10", "Divide by 10"),
            make_step(2, 4, "Jawapannya 15 cm.", "Answer is 15 cm.", d_q3, d_q3, "✓ 15 cm", "✓ 15 cm", "Tepat", "Exact"),
        ]
    ))

    # 04 (easy, ansIdx 3)
    d_q4 = svg_rect("2 m", "75 cm")
    qs.append(make_q(
        "sm-f1-p10a-04", *L1, "easy",
        "Meja: panjang 2 m, lebar 75 cm", "Table: length 2 m, width 75 cm",
        "Permukaan sebuah meja berbentuk segi empat tepat mempunyai panjang 2 m dan lebar 75 cm. Berapakah perimeternya dalam cm?",
        "A rectangular tabletop has length 2 m and width 75 cm. What is its perimeter in cm?",
        ["154 cm", "275 cm", "350 cm", "550 cm"],
        ["154 cm", "275 cm", "350 cm", "550 cm"],
        3,
        "2 m = 200 cm. Perimeter = 2(200 + 75) = 2(275) = 550 cm.",
        "2 m = 200 cm. Perimeter = 2(200 + 75) = 2(275) = 550 cm.",
        "Kaedah 1: Tukar Meter & Guna 2(p + l)", "Method 1: Convert Metres & Use 2(p + l)",
        [
            make_step(1, 1, "Tukar 2 m kepada cm: 2 × 100 = 200 cm.", "Convert 2 m to cm: 2 × 100 = 200 cm.", d_q4, d_q4, "2 m = 200 cm", "2 m = 200 cm", "1 m = 100 cm", "1 m = 100 cm"),
            make_step(1, 2, "Tambah panjang dan lebar: 200 + 75 = 275.", "Add length and width: 200 + 75 = 275.", d_q4, d_q4, "200 + 75 = 275", "200 + 75 = 275", "Separuh perimeter", "Half perimeter"),
            make_step(1, 3, "Darab 2: 2 × 275 = 550 cm.", "Multiply by 2: 2 × 275 = 550 cm.", d_q4, d_q4, "2 × 275 = 550", "2 × 275 = 550", "Semua 4 sisi", "All 4 sides"),
            make_step(1, 4, "Perimeter meja ialah 550 cm.", "Table perimeter is 550 cm.", d_q4, d_q4, "✓ 550 cm", "✓ 550 cm", "Disahkan", "Confirmed"),
        ],
        "Kaedah 2: Kira dalam Meter Dahulu", "Method 2: Calculate in Metres First",
        [
            make_step(2, 1, "Tukar 75 cm = 0.75 m.", "Convert 75 cm = 0.75 m.", d_q4, d_q4, "75 cm = 0.75 m", "75 cm = 0.75 m", "Bahagi 100", "Divide by 100"),
            make_step(2, 2, "Perimeter = 2(2 + 0.75) = 5.5 m.", "Perimeter = 2(2 + 0.75) = 5.5 m.", d_q4, d_q4, "2(2.75) = 5.5 m", "2(2.75) = 5.5 m", "Dalam meter", "In metres"),
            make_step(2, 3, "Tukar ke cm: 5.5 × 100 = 550 cm.", "Convert to cm: 5.5 × 100 = 550 cm.", d_q4, d_q4, "5.5 × 100 = 550", "5.5 × 100 = 550", "Darab 100", "Multiply by 100"),
            make_step(2, 4, "Jawapannya 550 cm.", "Answer is 550 cm.", d_q4, d_q4, "✓ 550 cm", "✓ 550 cm", "Tepat", "Exact"),
        ]
    ))

    # 05 (medium, ansIdx 0)
    d_q5 = '<polygon points="48,120 76,56 128,56 156,120" fill="#1d4ed8" fill-opacity="0.24" stroke="#38bdf8" stroke-width="2.2"/><text x="102" y="50" text-anchor="middle" font-family="JetBrains Mono, monospace" font-size="9" font-weight="700" fill="#93c5fd">0.4 km</text><text x="148" y="88" font-family="JetBrains Mono, monospace" font-size="9" font-weight="700" fill="#93c5fd">350 m</text><text x="102" y="136" text-anchor="middle" font-family="JetBrains Mono, monospace" font-size="9" font-weight="700" fill="#93c5fd">650 m</text><text x="56" y="88" text-anchor="end" font-family="JetBrains Mono, monospace" font-size="9" font-weight="700" fill="#93c5fd">0.3 km</text>'
    qs.append(make_q(
        "sm-f1-p10a-05", *L1, "medium",
        "Laluan 4 sisi: 0.4 km, 350 m, 650 m, 0.3 km", "4-sided trail: 0.4 km, 350 m, 650 m, 0.3 km",
        "Sebuah taman berbentuk sisi empat mempunyai empat sisi luar berukuran 0.4 km, 350 m, 650 m, dan 0.3 km. Hitung perimeter taman itu dalam km.",
        "A quadrilateral park has four outer sides measuring 0.4 km, 350 m, 650 m, and 0.3 km. Calculate the park's perimeter in km.",
        ["1.7 km", "1.0 km", "17 km", "1000.7 km"],
        ["1.7 km", "1.0 km", "17 km", "1000.7 km"],
        0,
        "350 m + 650 m = 1000 m = 1.0 km. Tambah 0.4 km + 0.3 km = 0.7 km. Jumlah = 1.0 + 0.7 = 1.7 km.",
        "350 m + 650 m = 1000 m = 1.0 km. Add 0.4 km + 0.3 km = 0.7 km. Total = 1.0 + 0.7 = 1.7 km.",
        "Kaedah 1: Tukar Semua ke km", "Method 1: Convert All to km",
        [
            make_step(1, 1, "350 m = 0.35 km dan 650 m = 0.65 km.", "350 m = 0.35 km and 650 m = 0.65 km.", d_q5, d_q5, "0.35 & 0.65 km", "0.35 & 0.65 km", "Bahagi 1000", "Divide by 1000"),
            make_step(1, 2, "Tambah pasangan meter: 0.35 + 0.65 = 1.0 km.", "Add metre pair: 0.35 + 0.65 = 1.0 km.", d_q5, d_q5, "0.35 + 0.65 = 1.0", "0.35 + 0.65 = 1.0", "Pasangan 1", "Pair 1"),
            make_step(1, 3, "Tambah baki: 1.0 + 0.4 + 0.3 = 1.7 km.", "Add remaining: 1.0 + 0.4 + 0.3 = 1.7 km.", d_q5, d_q5, "1.0 + 0.7 = 1.7 km", "1.0 + 0.7 = 1.7 km", "Jumlah akhir", "Final sum"),
            make_step(1, 4, "Perimeter taman ialah 1.7 km.", "Park perimeter is 1.7 km.", d_q5, d_q5, "✓ 1.7 km", "✓ 1.7 km", "Disahkan", "Confirmed"),
        ],
        "Kaedah 2: Kira dalam Meter Dahulu", "Method 2: Calculate in Metres First",
        [
            make_step(2, 1, "0.4 km = 400 m dan 0.3 km = 300 m.", "0.4 km = 400 m and 0.3 km = 300 m.", d_q5, d_q5, "400 m & 300 m", "400 m & 300 m", "Darab 1000", "Multiply by 1000"),
            make_step(2, 2, "Tambah semua meter: 400 + 350 + 650 + 300.", "Add all metres: 400 + 350 + 650 + 300.", d_q5, d_q5, "Jumlah = 1700 m", "Total = 1700 m", "Dalam meter", "In metres"),
            make_step(2, 3, "Tukar ke km: 1700 ÷ 1000 = 1.7 km.", "Convert to km: 1700 ÷ 1000 = 1.7 km.", d_q5, d_q5, "1700 ÷ 1000 = 1.7", "1700 ÷ 1000 = 1.7", "Bahagi 1000", "Divide by 1000"),
            make_step(2, 4, "Jawapannya 1.7 km.", "Answer is 1.7 km.", d_q5, d_q5, "✓ 1.7 km", "✓ 1.7 km", "Tepat", "Exact"),
        ]
    ))

    # 06 (medium, ansIdx 1)
    d_q6 = '<polygon points="48,54 156,54 156,124 48,124" fill="#1d4ed8" fill-opacity="0.24" stroke="#38bdf8" stroke-width="2.2"/><line x1="48" y1="54" x2="156" y2="124" stroke="#f87171" stroke-width="2" stroke-dasharray="4,3"/><text x="102" y="48" text-anchor="middle" font-family="JetBrains Mono, monospace" font-size="9" font-weight="700" fill="#93c5fd">12 cm</text><text x="163" y="92" font-family="JetBrains Mono, monospace" font-size="9" font-weight="700" fill="#93c5fd">5 cm</text><text x="102" y="84" text-anchor="middle" font-family="JetBrains Mono, monospace" font-size="8.5" font-weight="700" fill="#fca5a5">13 cm</text>'
    qs.append(make_q(
        "sm-f1-p10a-06", *L1, "medium",
        "Dua segi tiga bersudut tegak dicantum (pepenjuru 13 cm)", "Two right triangles joined (diagonal 13 cm)",
        "Dua segi tiga bersudut tegak yang masing-masing bersisi 5 cm, 12 cm, dan 13 cm dicantumkan pada sisi 13 cm untuk membentuk sebuah segi empat tepat. Hitung perimeter segi empat tepat itu.",
        "Two right-angled triangles with sides 5 cm, 12 cm, and 13 cm are joined along their 13 cm sides to form a rectangle. Calculate the rectangle's perimeter.",
        ["60 cm", "34 cm", "47 cm", "26 cm"],
        ["60 cm", "34 cm", "47 cm", "26 cm"],
        1,
        "Sisi 13 cm menjadi pepenjuru di dalam segi empat tepat dan tidak dikira. Perimeter luar = 2(12 + 5) = 34 cm.",
        "The 13 cm edge becomes an interior diagonal and is excluded. Outer perimeter = 2(12 + 5) = 34 cm.",
        "Kaedah 1: Tolak Dua Kali Sisi Cantuman", "Method 1: Subtract Twice Joined Edge",
        [
            make_step(1, 1, "Perimeter satu segi tiga = 5 + 12 + 13 = 30.", "One triangle perimeter = 5 + 12 + 13 = 30.", d_q6, d_q6, "P1 = 30 cm", "P1 = 30 cm", "Satu segi tiga", "One triangle"),
            make_step(1, 2, "Dua segi tiga berasingan: 30 + 30 = 60 cm.", "Two separate triangles: 30 + 30 = 60 cm.", d_q6, d_q6, "2 × 30 = 60 cm", "2 × 30 = 60 cm", "Sebelum cantum", "Before joining"),
            make_step(1, 3, "Tolak 2 × 13 cm (sisi dalam): 60 − 26 = 34 cm.", "Subtract 2 × 13 cm (inside): 60 − 26 = 34 cm.", d_q6, d_q6, "60 − 26 = 34 cm", "60 − 26 = 34 cm", "Buang cantuman", "Remove joined"),
            make_step(1, 4, "Perimeter ialah 34 cm.", "Perimeter is 34 cm.", d_q6, d_q6, "✓ 34 cm", "✓ 34 cm", "Disahkan", "Confirmed"),
        ],
        "Kaedah 2: Guna Dimensi Segi Empat Tepat", "Method 2: Use Rectangle Dimensions",
        [
            make_step(2, 1, "Sisi luar segi empat tepat ialah 12 cm dan 5 cm.", "Outer rectangle sides are 12 cm and 5 cm.", d_q6, d_q6, "p = 12, l = 5", "p = 12, w = 5", "Abaikan pepenjuru", "Ignore diagonal"),
            make_step(2, 2, "Tambah panjang dan lebar: 12 + 5 = 17 cm.", "Add length and width: 12 + 5 = 17 cm.", d_q6, d_q6, "12 + 5 = 17", "12 + 5 = 17", "Separuh perimeter", "Half perimeter"),
            make_step(2, 3, "Darab 2: 2 × 17 = 34 cm.", "Multiply by 2: 2 × 17 = 34 cm.", d_q6, d_q6, "2 × 17 = 34 cm", "2 × 17 = 34 cm", "Semua 4 sisi", "All 4 sides"),
            make_step(2, 4, "Jawapannya 34 cm.", "Answer is 34 cm.", d_q6, d_q6, "✓ 34 cm", "✓ 34 cm", "Tepat", "Exact"),
        ]
    ))

    # 07 (medium, ansIdx 2)
    d_q7 = svg_square("1 m 25 cm")
    qs.append(make_q(
        "sm-f1-p10a-07", *L1, "medium",
        "Bingkai segi empat sama bersisi 1 m 25 cm", "Square frame of side 1 m 25 cm",
        "Sebuah bingkai papan kenyataan berbentuk segi empat sama mempunyai panjang sisi 1 m 25 cm. Hitung perimeternya dalam meter.",
        "A square noticeboard frame has a side length of 1 m 25 cm. Calculate its perimeter in metres.",
        ["4.25 m", "2.5 m", "5.0 m", "500 m"],
        ["4.25 m", "2.5 m", "5.0 m", "500 m"],
        2,
        "1 m 25 cm = 1.25 m. Perimeter segi empat sama = 4 × 1.25 m = 5.0 m.",
        "1 m 25 cm = 1.25 m. Perimeter of square = 4 × 1.25 m = 5.0 m.",
        "Kaedah 1: Tukar ke Perpuluhan Meter", "Method 1: Convert to Decimal Metres",
        [
            make_step(1, 1, "25 cm = 0.25 m, jadi sisi = 1.25 m.", "25 cm = 0.25 m, so side = 1.25 m.", d_q7, d_q7, "s = 1.25 m", "s = 1.25 m", "Dalam meter", "In metres"),
            make_step(1, 2, "Segi empat sama ada 4 sisi sama: 4 × 1.25.", "Square has 4 equal sides: 4 × 1.25.", d_q7, d_q7, "P = 4 × 1.25", "P = 4 × 1.25", "Rumus 4s", "Formula 4s"),
            make_step(1, 3, "4 × 1 = 4 dan 4 × 0.25 = 1 → 4 + 1 = 5.0 m.", "4 × 1 = 4 and 4 × 0.25 = 1 → 4 + 1 = 5.0 m.", d_q7, d_q7, "4 + 1 = 5.0 m", "4 + 1 = 5.0 m", "Hasil darab", "Product"),
            make_step(1, 4, "Perimeter bingkai ialah 5.0 m.", "Frame perimeter is 5.0 m.", d_q7, d_q7, "✓ 5.0 m", "✓ 5.0 m", "Disahkan", "Confirmed"),
        ],
        "Kaedah 2: Kira dalam cm, Tukar ke m", "Method 2: Calculate in cm, Convert to m",
        [
            make_step(2, 1, "1 m 25 cm = 125 cm.", "1 m 25 cm = 125 cm.", d_q7, d_q7, "s = 125 cm", "s = 125 cm", "Dalam cm", "In cm"),
            make_step(2, 2, "Darab 4: 4 × 125 = 500 cm.", "Multiply by 4: 4 × 125 = 500 cm.", d_q7, d_q7, "4 × 125 = 500 cm", "4 × 125 = 500 cm", "Jumlah cm", "Total cm"),
            make_step(2, 3, "Tukar ke meter: 500 ÷ 100 = 5.0 m.", "Convert to metres: 500 ÷ 100 = 5.0 m.", d_q7, d_q7, "500 ÷ 100 = 5.0 m", "500 ÷ 100 = 5.0 m", "Bahagi 100", "Divide by 100"),
            make_step(2, 4, "Jawapannya 5.0 m.", "Answer is 5.0 m.", d_q7, d_q7, "✓ 5.0 m", "✓ 5.0 m", "Tepat", "Exact"),
        ]
    ))

    # Ladder 2: perimeter-bentuk-asas (7 questions: 08..14)
    L2 = ("perimeter-bentuk-asas", "Tangga 2: Perimeter Bentuk Asas & Poligon Sekata", "Step 2: Basic Shapes & Regular Polygons")

    # 08 (easy, ansIdx 3)
    d_q8 = '<polygon points="102,48 154,87 102,126 50,87" fill="#1d4ed8" fill-opacity="0.24" stroke="#38bdf8" stroke-width="2.2"/><line x1="125" y1="62" x2="132" y2="71" stroke="#fde68a" stroke-width="1.8"/><line x1="79" y1="62" x2="72" y2="71" stroke="#fde68a" stroke-width="1.8"/><line x1="125" y1="104" x2="132" y2="112" stroke="#fde68a" stroke-width="1.8"/><line x1="79" y1="104" x2="72" y2="112" stroke="#fde68a" stroke-width="1.8"/><text x="140" y="68" font-family="JetBrains Mono, monospace" font-size="9.5" font-weight="700" fill="#fde68a">8.5 cm</text>'
    qs.append(make_q(
        "sm-f1-p10a-08", *L2, "easy",
        "Rombus bersisi 8.5 cm", "Rhombus of side 8.5 cm",
        "Sebuah rombus mempunyai panjang sisi 8.5 cm. Hitung perimeternya.",
        "A rhombus has a side length of 8.5 cm. Calculate its perimeter.",
        ["17 cm", "25.5 cm", "32 cm", "34 cm"],
        ["17 cm", "25.5 cm", "32 cm", "34 cm"],
        3,
        "Keempat-empat sisi rombus adalah sama panjang. Perimeter = 4 × 8.5 = 34 cm.",
        "All four sides of a rhombus are equal. Perimeter = 4 × 8.5 = 34 cm.",
        "Kaedah 1: Rumus 4 × s", "Method 1: Formula 4 × s",
        [
            make_step(1, 1, "Rombus mempunyai 4 sisi sama panjang.", "A rhombus has 4 equal sides.", d_q8, d_q8, "P = 4 × s", "P = 4 × s", "Sifat rombus", "Rhombus property"),
            make_step(1, 2, "Gantikan s = 8.5 cm: 4 × 8.5.", "Substitute s = 8.5 cm: 4 × 8.5.", d_q8, d_q8, "4 × 8.5", "4 × 8.5", "Darab 4", "Multiply by 4"),
            make_step(1, 3, "4 × 8 = 32 dan 4 × 0.5 = 2 → 32 + 2 = 34.", "4 × 8 = 32 and 4 × 0.5 = 2 → 32 + 2 = 34.", d_q8, d_q8, "32 + 2 = 34 cm", "32 + 2 = 34 cm", "Jumlah tepat", "Exact product"),
            make_step(1, 4, "Perimeter rombus ialah 34 cm.", "Rhombus perimeter is 34 cm.", d_q8, d_q8, "✓ 34 cm", "✓ 34 cm", "Disahkan", "Confirmed"),
        ],
        "Kaedah 2: Tambah Berpasangan", "Method 2: Add in Pairs",
        [
            make_step(2, 1, "Dua sisi pertama: 8.5 + 8.5 = 17 cm.", "First two sides: 8.5 + 8.5 = 17 cm.", d_q8, d_q8, "8.5 + 8.5 = 17", "8.5 + 8.5 = 17", "Pasangan 1", "Pair 1"),
            make_step(2, 2, "Dua sisi lagi juga berjumlah 17 cm.", "Other two sides also total 17 cm.", d_q8, d_q8, "17 + 17", "17 + 17", "Pasangan 2", "Pair 2"),
            make_step(2, 3, "17 + 17 = 34 cm.", "17 + 17 = 34 cm.", d_q8, d_q8, "34 cm", "34 cm", "Jumlah", "Sum"),
            make_step(2, 4, "Jawapannya 34 cm.", "Answer is 34 cm.", d_q8, d_q8, "✓ 34 cm", "✓ 34 cm", "Tepat", "Exact"),
        ]
    ))

    # 09 (easy, ansIdx 0)
    d_q9 = '<polygon points="102,48 136,76 102,130 68,76" fill="#1d4ed8" fill-opacity="0.24" stroke="#38bdf8" stroke-width="2.2"/><text x="128" y="60" font-family="JetBrains Mono, monospace" font-size="9" font-weight="700" fill="#93c5fd">6 cm</text><text x="128" y="110" font-family="JetBrains Mono, monospace" font-size="9" font-weight="700" fill="#fde68a">10 cm</text>'
    qs.append(make_q(
        "sm-f1-p10a-09", *L2, "easy",
        "Lelayang: sisi bersebelahan 6 cm dan 10 cm", "Kite: adjacent sides 6 cm and 10 cm",
        "Sebuah lelayang mempunyai sepasang sisi pendek berukuran 6 cm dan sepasang sisi panjang berukuran 10 cm. Hitung perimeternya.",
        "A kite has a pair of short sides measuring 6 cm and a pair of long sides measuring 10 cm. Calculate its perimeter.",
        ["32 cm", "16 cm", "26 cm", "60 cm"],
        ["32 cm", "16 cm", "26 cm", "60 cm"],
        0,
        "Lelayang mempunyai 2 sisi 6 cm dan 2 sisi 10 cm. Perimeter = 2(6 + 10) = 32 cm.",
        "A kite has two 6 cm sides and two 10 cm sides. Perimeter = 2(6 + 10) = 32 cm.",
        "Kaedah 1: Rumus 2(a + b)", "Method 1: Formula 2(a + b)",
        [
            make_step(1, 1, "Lelayang ada 2 pasang sisi bersebelahan sama.", "Kite has 2 pairs of equal adjacent sides.", d_q9, d_q9, "P = 2(6 + 10)", "P = 2(6 + 10)", "Sifat lelayang", "Kite property"),
            make_step(1, 2, "Tambah sepasang sisi: 6 + 10 = 16 cm.", "Add one pair: 6 + 10 = 16 cm.", d_q9, d_q9, "6 + 10 = 16", "6 + 10 = 16", "Separuh lilitan", "Half perimeter"),
            make_step(1, 3, "Darab 2: 2 × 16 = 32 cm.", "Multiply by 2: 2 × 16 = 32 cm.", d_q9, d_q9, "2 × 16 = 32 cm", "2 × 16 = 32 cm", "Keempat-empat sisi", "All 4 sides"),
            make_step(1, 4, "Perimeter lelayang ialah 32 cm.", "Kite perimeter is 32 cm.", d_q9, d_q9, "✓ 32 cm", "✓ 32 cm", "Disahkan", "Confirmed"),
        ],
        "Kaedah 2: Tambah Keempat-empat Sisi", "Method 2: Add All Four Sides",
        [
            make_step(2, 1, "Senaraikan sisi: 6, 6, 10, 10.", "List sides: 6, 6, 10, 10.", d_q9, d_q9, "6 + 6 + 10 + 10", "6 + 6 + 10 + 10", "Empat sisi", "Four sides"),
            make_step(2, 2, "Dua sisi pendek: 6 + 6 = 12 cm.", "Two short sides: 6 + 6 = 12 cm.", d_q9, d_q9, "6 + 6 = 12", "6 + 6 = 12", "Pasangan pendek", "Short pair"),
            make_step(2, 3, "Tambah dua sisi panjang: 12 + 20 = 32 cm.", "Add two long sides: 12 + 20 = 32 cm.", d_q9, d_q9, "12 + 20 = 32 cm", "12 + 20 = 32 cm", "Jumlah", "Sum"),
            make_step(2, 4, "Jawapannya 32 cm.", "Answer is 32 cm.", d_q9, d_q9, "✓ 32 cm", "✓ 32 cm", "Tepat", "Exact"),
        ]
    ))

    # 10 (easy, ansIdx 1)
    d_q10 = svg_reg_poly("n = 6", "s = 7 cm")
    qs.append(make_q(
        "sm-f1-p10a-10", *L2, "easy",
        "Heksagon sekata bersisi 7 cm", "Regular hexagon of side 7 cm",
        "Hitung perimeter sebuah heksagon sekata yang panjang setiap sisinya ialah 7 cm.",
        "Calculate the perimeter of a regular hexagon whose side length is 7 cm.",
        ["35 cm", "42 cm", "49 cm", "56 cm"],
        ["35 cm", "42 cm", "49 cm", "56 cm"],
        1,
        "Heksagon mempunyai 6 sisi sama panjang. Perimeter = 6 × 7 = 42 cm.",
        "A hexagon has 6 equal sides. Perimeter = 6 × 7 = 42 cm.",
        "Kaedah 1: Rumus P = n × s", "Method 1: Formula P = n × s",
        [
            make_step(1, 1, "Heksagon sekata mempunyai n = 6 sisi sama.", "Regular hexagon has n = 6 equal sides.", d_q10, d_q10, "n = 6, s = 7", "n = 6, s = 7", "6 sisi sama", "6 equal sides"),
            make_step(1, 2, "Bentuk darab: P = 6 × 7.", "Set product: P = 6 × 7.", d_q10, d_q10, "P = 6 × 7", "P = 6 × 7", "Rumus poligon", "Polygon formula"),
            make_step(1, 3, "6 × 7 = 42 cm.", "6 × 7 = 42 cm.", d_q10, d_q10, "42 cm", "42 cm", "Hasil darab", "Product"),
            make_step(1, 4, "Perimeter heksagon ialah 42 cm.", "Hexagon perimeter is 42 cm.", d_q10, d_q10, "✓ 42 cm", "✓ 42 cm", "Disahkan", "Confirmed"),
        ],
        "Kaedah 2: Kumpul 3 Pasangan", "Method 2: Group 3 Pairs",
        [
            make_step(2, 1, "Sepasang sisi = 7 + 7 = 14 cm.", "One pair of sides = 7 + 7 = 14 cm.", d_q10, d_q10, "7 + 7 = 14", "7 + 7 = 14", "2 sisi", "2 sides"),
            make_step(2, 2, "6 sisi terdiri daripada 3 pasangan.", "6 sides form 3 pairs.", d_q10, d_q10, "3 × 14", "3 × 14", "3 pasangan", "3 pairs"),
            make_step(2, 3, "14 + 14 + 14 = 42 cm.", "14 + 14 + 14 = 42 cm.", d_q10, d_q10, "42 cm", "42 cm", "Jumlah", "Sum"),
            make_step(2, 4, "Jawapannya 42 cm.", "Answer is 42 cm.", d_q10, d_q10, "✓ 42 cm", "✓ 42 cm", "Tepat", "Exact"),
        ]
    ))

    # 11 (easy, ansIdx 2)
    d_q11 = svg_reg_poly("n = 8", "s = 4.5 cm")
    qs.append(make_q(
        "sm-f1-p10a-11", *L2, "easy",
        "Oktagon sekata bersisi 4.5 cm", "Regular octagon of side 4.5 cm",
        "Sebuah papan tanda berbentuk oktagon sekata mempunyai panjang sisi 4.5 cm. Berapakah perimeternya?",
        "A regular octagon sign has a side length of 4.5 cm. What is its perimeter?",
        ["27 cm", "32 cm", "36 cm", "40.5 cm"],
        ["27 cm", "32 cm", "36 cm", "40.5 cm"],
        2,
        "Oktagon mempunyai 8 sisi sama panjang. Perimeter = 8 × 4.5 = 36 cm.",
        "An octagon has 8 equal sides. Perimeter = 8 × 4.5 = 36 cm.",
        "Kaedah 1: Rumus P = n × s", "Method 1: Formula P = n × s",
        [
            make_step(1, 1, "Oktagon sekata mempunyai n = 8 sisi sama.", "Regular octagon has n = 8 equal sides.", d_q11, d_q11, "n = 8, s = 4.5", "n = 8, s = 4.5", "8 sisi sama", "8 equal sides"),
            make_step(1, 2, "P = 8 × 4.5.", "P = 8 × 4.5.", d_q11, d_q11, "P = 8 × 4.5", "P = 8 × 4.5", "Darab 8", "Multiply by 8"),
            make_step(1, 3, "8 × 4 = 32 dan 8 × 0.5 = 4 → 32 + 4 = 36.", "8 × 4 = 32 and 8 × 0.5 = 4 → 32 + 4 = 36.", d_q11, d_q11, "32 + 4 = 36 cm", "32 + 4 = 36 cm", "Jumlah tepat", "Exact product"),
            make_step(1, 4, "Perimeter oktagon ialah 36 cm.", "Octagon perimeter is 36 cm.", d_q11, d_q11, "✓ 36 cm", "✓ 36 cm", "Disahkan", "Confirmed"),
        ],
        "Kaedah 2: Gandakan Berulang (×2 ×2 ×2)", "Method 2: Repeated Doubling (×2 ×2 ×2)",
        [
            make_step(2, 1, "2 sisi = 4.5 × 2 = 9 cm.", "2 sides = 4.5 × 2 = 9 cm.", d_q11, d_q11, "2s = 9 cm", "2s = 9 cm", "Ganda 1", "Double 1"),
            make_step(2, 2, "4 sisi = 9 × 2 = 18 cm.", "4 sides = 9 × 2 = 18 cm.", d_q11, d_q11, "4s = 18 cm", "4s = 18 cm", "Ganda 2", "Double 2"),
            make_step(2, 3, "8 sisi = 18 × 2 = 36 cm.", "8 sides = 18 × 2 = 36 cm.", d_q11, d_q11, "8s = 36 cm", "8s = 36 cm", "Ganda 3", "Double 3"),
            make_step(2, 4, "Jawapannya 36 cm.", "Answer is 36 cm.", d_q11, d_q11, "✓ 36 cm", "✓ 36 cm", "Tepat", "Exact"),
        ]
    ))

    # 12 (medium, ansIdx 3)
    d_q12 = '<polygon points="62,56 146,56 130,122 46,122" fill="#1d4ed8" fill-opacity="0.24" stroke="#38bdf8" stroke-width="2.2"/><text x="104" y="50" text-anchor="middle" font-family="JetBrains Mono, monospace" font-size="9" font-weight="700" fill="#93c5fd">14 cm</text><text x="148" y="92" font-family="JetBrains Mono, monospace" font-size="9" font-weight="700" fill="#fde68a">9 cm</text>'
    qs.append(make_q(
        "sm-f1-p10a-12", *L2, "medium",
        "Segi empat selari: sisi 14 cm dan 9 cm (tinggi 7 cm)", "Parallelogram: sides 14 cm and 9 cm (height 7 cm)",
        "Sebuah segi empat selari mempunyai sisi berturutan 14 cm dan 9 cm, manakala tinggi serenjangnya ialah 7 cm. Hitung perimeter segi empat selari itu.",
        "A parallelogram has adjacent sides of 14 cm and 9 cm, while its perpendicular height is 7 cm. Calculate its perimeter.",
        ["42 cm", "23 cm", "37 cm", "46 cm"],
        ["42 cm", "23 cm", "37 cm", "46 cm"],
        3,
        "Tinggi serenjang 7 cm bukan sisi luar. Gunakan sisi luar 14 cm dan 9 cm sahaja: P = 2(14 + 9) = 46 cm.",
        "The 7 cm perpendicular height is not an outer side. Use outer sides 14 cm and 9 cm only: P = 2(14 + 9) = 46 cm.",
        "Kaedah 1: Abaikan Tinggi Serenjang", "Method 1: Ignore Perpendicular Height",
        [
            make_step(1, 1, "Tinggi 7 cm ialah garis dalam, bukan sisi luar.", "Height 7 cm is inside, not an outer side.", d_q12, d_q12, "Sisi: 14 & 9 cm", "Sides: 14 & 9 cm", "Tinggi 7 cm ✗", "Height 7 cm ✗"),
            make_step(1, 2, "Tambah sepasang sisi: 14 + 9 = 23 cm.", "Add one pair: 14 + 9 = 23 cm.", d_q12, d_q12, "14 + 9 = 23", "14 + 9 = 23", "Separuh lilitan", "Half perimeter"),
            make_step(1, 3, "Darab 2: 2 × 23 = 46 cm.", "Multiply by 2: 2 × 23 = 46 cm.", d_q12, d_q12, "2 × 23 = 46 cm", "2 × 23 = 46 cm", "4 sisi luar", "4 outer sides"),
            make_step(1, 4, "Perimeter ialah 46 cm.", "Perimeter is 46 cm.", d_q12, d_q12, "✓ 46 cm", "✓ 46 cm", "Disahkan", "Confirmed"),
        ],
        "Kaedah 2: Tambah Sisi Bertentangan", "Method 2: Add Opposite Sides",
        [
            make_step(2, 1, "Dua sisi selari panjang: 14 + 14 = 28 cm.", "Two long parallel sides: 14 + 14 = 28 cm.", d_q12, d_q12, "14 + 14 = 28", "14 + 14 = 28", "Tapak & atas", "Base & top"),
            make_step(2, 2, "Dua sisi condong: 9 + 9 = 18 cm.", "Two slanted sides: 9 + 9 = 18 cm.", d_q12, d_q12, "9 + 9 = 18", "9 + 9 = 18", "Kiri & kanan", "Left & right"),
            make_step(2, 3, "28 + 18 = 46 cm.", "28 + 18 = 46 cm.", d_q12, d_q12, "28 + 18 = 46 cm", "28 + 18 = 46 cm", "Jumlah", "Sum"),
            make_step(2, 4, "Jawapannya 46 cm.", "Answer is 46 cm.", d_q12, d_q12, "✓ 46 cm", "✓ 46 cm", "Tepat", "Exact"),
        ]
    ))

    # 13 (medium, ansIdx 0)
    d_q13 = '<polygon points="64,56 140,56 160,122 44,122" fill="#1d4ed8" fill-opacity="0.24" stroke="#38bdf8" stroke-width="2.2"/><line x1="50" y1="86" x2="58" y2="91" stroke="#fde68a" stroke-width="1.8"/><line x1="154" y1="86" x2="146" y2="91" stroke="#fde68a" stroke-width="1.8"/><text x="102" y="50" text-anchor="middle" font-family="JetBrains Mono, monospace" font-size="9" font-weight="700" fill="#93c5fd">9 cm</text><text x="102" y="138" text-anchor="middle" font-family="JetBrains Mono, monospace" font-size="9" font-weight="700" fill="#93c5fd">15 cm</text><text x="157" y="88" font-family="JetBrains Mono, monospace" font-size="9" font-weight="700" fill="#fde68a">7 cm</text>'
    qs.append(make_q(
        "sm-f1-p10a-13", *L2, "medium",
        "Trapezium sama kaki: selari 9 cm & 15 cm, condong 7 cm", "Isosceles trapezium: parallel 9 cm & 15 cm, slant 7 cm",
        "Sebuah trapezium sama kaki mempunyai dua sisi selari berukuran 9 cm dan 15 cm. Jika satu sisi condongnya ialah 7 cm, hitung perimeter trapezium itu.",
        "An isosceles trapezium has two parallel sides measuring 9 cm and 15 cm. If one slanted side is 7 cm, calculate its perimeter.",
        ["38 cm", "31 cm", "45 cm", "36 cm"],
        ["38 cm", "31 cm", "45 cm", "36 cm"],
        0,
        "Trapezium sama kaki mempunyai kedua-dua sisi condong yang sama panjang (7 cm dan 7 cm). Perimeter = 9 + 15 + 7 + 7 = 38 cm.",
        "An isosceles trapezium has two equal slanted sides (7 cm and 7 cm). Perimeter = 9 + 15 + 7 + 7 = 38 cm.",
        "Kaedah 1: Kenal Pasti Kedua-dua Sisi Condong", "Method 1: Identify Both Slanted Sides",
        [
            make_step(1, 1, "Kedua-dua sisi condong sama: 7 cm dan 7 cm.", "Both slanted sides are equal: 7 cm and 7 cm.", d_q13, d_q13, "Condong: 7 & 7", "Slant: 7 & 7", "Sama kaki", "Isosceles"),
            make_step(1, 2, "Tambah sisi selari: 9 + 15 = 24 cm.", "Add parallel sides: 9 + 15 = 24 cm.", d_q13, d_q13, "9 + 15 = 24", "9 + 15 = 24", "Atas & bawah", "Top & bottom"),
            make_step(1, 3, "Tambah dua sisi condong: 24 + 14 = 38 cm.", "Add both slanted sides: 24 + 14 = 38 cm.", d_q13, d_q13, "24 + 14 = 38 cm", "24 + 14 = 38 cm", "Jumlah akhir", "Final sum"),
            make_step(1, 4, "Perimeter trapezium ialah 38 cm.", "Trapezium perimeter is 38 cm.", d_q13, d_q13, "✓ 38 cm", "✓ 38 cm", "Disahkan", "Confirmed"),
        ],
        "Kaedah 2: Tambah Ikut Arah Jam", "Method 2: Add Clockwise",
        [
            make_step(2, 1, "Mula dari atas ke kanan: 9 + 7 = 16 cm.", "Start top to right: 9 + 7 = 16 cm.", d_q13, d_q13, "9 + 7 = 16", "9 + 7 = 16", "2 sisi", "2 sides"),
            make_step(2, 2, "Tambah tapak bawah: 16 + 15 = 31 cm.", "Add bottom base: 16 + 15 = 31 cm.", d_q13, d_q13, "16 + 15 = 31", "16 + 15 = 31", "3 sisi", "3 sides"),
            make_step(2, 3, "Tambah sisi kiri (7 cm): 31 + 7 = 38 cm.", "Add left side (7 cm): 31 + 7 = 38 cm.", d_q13, d_q13, "31 + 7 = 38 cm", "31 + 7 = 38 cm", "Semua 4 sisi", "All 4 sides"),
            make_step(2, 4, "Jawapannya 38 cm.", "Answer is 38 cm.", d_q13, d_q13, "✓ 38 cm", "✓ 38 cm", "Tepat", "Exact"),
        ]
    ))

    # 14 (medium, ansIdx 1)
    d_q14 = svg_tri("2x", "2x", "x")
    qs.append(make_q(
        "sm-f1-p10a-14", *L2, "medium",
        "Segi tiga sama kaki: tapak 8 cm, sisi sama 2 × tapak", "Isosceles triangle: base 8 cm, equal side 2 × base",
        "Tapak sebuah segi tiga sama kaki ialah 8 cm. Panjang setiap sisi yang sama ialah dua kali panjang tapaknya. Cari perimeter segi tiga itu.",
        "The base of an isosceles triangle is 8 cm. Each equal side is twice as long as the base. Find the triangle's perimeter.",
        ["24 cm", "40 cm", "32 cm", "48 cm"],
        ["24 cm", "40 cm", "32 cm", "48 cm"],
        1,
        "Setiap sisi sama = 2 × 8 = 16 cm. Perimeter = 16 + 16 + 8 = 40 cm.",
        "Each equal side = 2 × 8 = 16 cm. Perimeter = 16 + 16 + 8 = 40 cm.",
        "Kaedah 1: Cari Panjang Sisi Sama Dahulu", "Method 1: Find Equal Side Length First",
        [
            make_step(1, 1, "Sisi sama = 2 × tapak = 2 × 8 = 16 cm.", "Equal side = 2 × base = 2 × 8 = 16 cm.", d_q14, d_q14, "Sisi = 16 cm", "Side = 16 cm", "Dua kali tapak", "Twice base"),
            make_step(1, 2, "Tambah dua sisi sama: 16 + 16 = 32 cm.", "Add two equal sides: 16 + 16 = 32 cm.", d_q14, d_q14, "16 + 16 = 32", "16 + 16 = 32", "Dua kaki", "Two legs"),
            make_step(1, 3, "Tambah tapak 8 cm: 32 + 8 = 40 cm.", "Add 8 cm base: 32 + 8 = 40 cm.", d_q14, d_q14, "32 + 8 = 40 cm", "32 + 8 = 40 cm", "Jumlah akhir", "Final sum"),
            make_step(1, 4, "Perimeter ialah 40 cm.", "Perimeter is 40 cm.", d_q14, d_q14, "✓ 40 cm", "✓ 40 cm", "Disahkan", "Confirmed"),
        ],
        "Kaedah 2: Guna Nisbah Bahagian Tapak", "Method 2: Use Base Unit Parts",
        [
            make_step(2, 1, "Tapak = 1 bahagian, setiap kaki = 2 bahagian.", "Base = 1 part, each leg = 2 parts.", d_q14, d_q14, "1 + 2 + 2 = 5 bhg", "1 + 2 + 2 = 5 parts", "Jumlah bahagian", "Total parts"),
            make_step(2, 2, "1 bahagian bernilai 8 cm.", "1 part equals 8 cm.", d_q14, d_q14, "5 × 8 cm", "5 × 8 cm", "Darab 8 cm", "Multiply by 8 cm"),
            make_step(2, 3, "5 × 8 = 40 cm.", "5 × 8 = 40 cm.", d_q14, d_q14, "40 cm", "40 cm", "Hasil darab", "Product"),
            make_step(2, 4, "Jawapannya 40 cm.", "Answer is 40 cm.", d_q14, d_q14, "✓ 40 cm", "✓ 40 cm", "Tepat", "Exact"),
        ]
    ))

    # Ladder 3: perimeter-bentuk-gabungan (7 questions: 15..21)
    L3 = ("perimeter-bentuk-gabungan", "Tangga 3: Perimeter Bentuk Gabungan", "Step 3: Composite Shapes Perimeter")

    # 15 (easy, ansIdx 2)
    d_q15 = svg_lshape("12 cm", "9 cm", "5 cm", "4 cm", "?", "?")
    d_q15_ans = svg_lshape("12 cm", "9 cm", "5 cm", "4 cm", "7 cm", "5 cm")
    qs.append(make_q(
        "sm-f1-p10a-15", *L3, "easy",
        "Bentuk-L: tapak 12 cm, kiri 9 cm, atas 5 cm, kanan 4 cm", "L-shape: base 12 cm, left 9 cm, top 5 cm, right 4 cm",
        "Sebuah bentuk-L mempunyai tapak bawah 12 cm, tinggi kiri 9 cm, bahagian atas 5 cm, dan tinggi kanan 4 cm. Hitung perimeter bentuk-L itu.",
        "An L-shape has a bottom base of 12 cm, left height 9 cm, top edge 5 cm, and right height 4 cm. Calculate its perimeter.",
        ["30 cm", "37 cm", "42 cm", "46 cm"],
        ["30 cm", "37 cm", "42 cm", "46 cm"],
        2,
        "Sisi hilang mendatar = 12 − 5 = 7 cm; sisi hilang menegak = 9 − 4 = 5 cm. Perimeter = 12 + 9 + 5 + 5 + 7 + 4 = 42 cm.",
        "Missing horizontal = 12 − 5 = 7 cm; missing vertical = 9 − 4 = 5 cm. Perimeter = 12 + 9 + 5 + 5 + 7 + 4 = 42 cm.",
        "Kaedah 1: Cari Dua Sisi Hilang Dahulu", "Method 1: Find Both Missing Sides First",
        [
            make_step(1, 1, "Sisi mendatar hilang = 12 − 5 = 7 cm.", "Missing horizontal side = 12 − 5 = 7 cm.", d_q15, d_q15, "12 − 5 = 7 cm", "12 − 5 = 7 cm", "Tolak selari", "Subtract parallel"),
            make_step(1, 2, "Sisi menegak hilang = 9 − 4 = 5 cm.", "Missing vertical side = 9 − 4 = 5 cm.", d_q15_ans, d_q15_ans, "9 − 4 = 5 cm", "9 − 4 = 5 cm", "Lengkap 6 sisi", "All 6 sides"),
            make_step(1, 3, "Jumlah: 12 + 9 + 5 + 5 + 7 + 4 = 42 cm.", "Total: 12 + 9 + 5 + 5 + 7 + 4 = 42 cm.", d_q15_ans, d_q15_ans, "Jumlah = 42 cm", "Sum = 42 cm", "Tambah semua", "Add all"),
            make_step(1, 4, "Perimeter bentuk-L ialah 42 cm.", "L-shape perimeter is 42 cm.", d_q15_ans, d_q15_ans, "✓ 42 cm", "✓ 42 cm", "Disahkan", "Confirmed"),
        ],
        "Kaedah 2: Tolak Keluar ke Segi Empat Penuh", "Method 2: Push-Out to Full Rectangle",
        [
            make_step(2, 1, "Lebar penuh = 12 cm, tinggi penuh = 9 cm.", "Full width = 12 cm, full height = 9 cm.", d_q15, d_q15, "p = 12, t = 9", "w = 12, h = 9", "Tolak sudut lekuk", "Push inner corner"),
            make_step(2, 2, "Tambah dimensi penuh: 12 + 9 = 21 cm.", "Add full dimensions: 12 + 9 = 21 cm.", d_q15, d_q15, "12 + 9 = 21", "12 + 9 = 21", "Separuh lilitan", "Half perimeter"),
            make_step(2, 3, "Darab 2: 2 × 21 = 42 cm.", "Multiply by 2: 2 × 21 = 42 cm.", d_q15_ans, d_q15_ans, "2 × 21 = 42 cm", "2 × 21 = 42 cm", "Sifat bentuk-L", "L-shape property"),
            make_step(2, 4, "Jawapannya 42 cm.", "Answer is 42 cm.", d_q15_ans, d_q15_ans, "✓ 42 cm", "✓ 42 cm", "Tepat", "Exact"),
        ]
    ))

    # 16 (medium, ansIdx 3)
    d_q16 = '<polygon points="48,54 120,54 158,89 120,124 48,124" fill="#1d4ed8" fill-opacity="0.24" stroke="#38bdf8" stroke-width="2.2"/><line x1="120" y1="54" x2="120" y2="124" stroke="#f87171" stroke-width="2" stroke-dasharray="4,3"/><text x="84" y="48" text-anchor="middle" font-family="JetBrains Mono, monospace" font-size="9" font-weight="700" fill="#93c5fd">10 cm</text><text x="42" y="92" text-anchor="end" font-family="JetBrains Mono, monospace" font-size="9" font-weight="700" fill="#93c5fd">6 cm</text><text x="148" y="68" font-family="JetBrains Mono, monospace" font-size="9" font-weight="700" fill="#fde68a">5 cm</text><text x="148" y="114" font-family="JetBrains Mono, monospace" font-size="9" font-weight="700" fill="#fde68a">5 cm</text>'
    qs.append(make_q(
        "sm-f1-p10a-16", *L3, "medium",
        "Segi empat tepat 10 × 6 dicantum segi tiga 5, 5, 6", "Rectangle 10 × 6 joined with triangle 5, 5, 6",
        "Sebuah segi empat tepat 10 cm × 6 cm dicantumkan pada sisi 6 cm dengan sebuah segi tiga sama kaki yang mempunyai dua sisi luar 5 cm setiap satu. Hitung perimeter seluruh rajah.",
        "A 10 cm × 6 cm rectangle is joined along its 6 cm side to an isosceles triangle with two outer sides of 5 cm each. Calculate the perimeter of the whole figure.",
        ["48 cm", "42 cm", "32 cm", "36 cm"],
        ["48 cm", "42 cm", "32 cm", "36 cm"],
        3,
        "Sisi cantuman 6 cm berada di dalam dan tidak dikira. Sisi luar = 10 + 5 + 5 + 10 + 6 = 36 cm.",
        "The 6 cm joined edge is inside and excluded. Outer sides = 10 + 5 + 5 + 10 + 6 = 36 cm.",
        "Kaedah 1: Jejak Semua 5 Sisi Luar", "Method 1: Trace All 5 Outer Sides",
        [
            make_step(1, 1, "Sisi luar segi empat tepat: 6 + 10 + 10 = 26.", "Rectangle outer sides: 6 + 10 + 10 = 26.", d_q16, d_q16, "6 + 10 + 10 = 26", "6 + 10 + 10 = 26", "3 sisi luar", "3 outer sides"),
            make_step(1, 2, "Sisi luar segi tiga: 5 + 5 = 10 cm.", "Triangle outer sides: 5 + 5 = 10 cm.", d_q16, d_q16, "5 + 5 = 10 cm", "5 + 5 = 10 cm", "2 sisi luar", "2 outer sides"),
            make_step(1, 3, "Jumlah: 26 + 10 = 36 cm.", "Total: 26 + 10 = 36 cm.", d_q16, d_q16, "26 + 10 = 36 cm", "26 + 10 = 36 cm", "Abaikan 6 cm dalam", "Ignore inner 6 cm"),
            make_step(1, 4, "Perimeter seluruh rajah ialah 36 cm.", "Whole figure perimeter is 36 cm.", d_q16, d_q16, "✓ 36 cm", "✓ 36 cm", "Disahkan", "Confirmed"),
        ],
        "Kaedah 2: Tolak 2 × Sisi Cantuman", "Method 2: Subtract 2 × Joined Edge",
        [
            make_step(2, 1, "Jumlah perimeter asal: 32 + 16 = 48 cm.", "Sum of separate perimeters: 32 + 16 = 48 cm.", d_q16, d_q16, "32 + 16 = 48", "32 + 16 = 48", "2(10+6) & 5+5+6", "2(10+6) & 5+5+6"),
            make_step(2, 2, "Sisi cantuman 6 cm hilang pada kedua-dua bentuk.", "6 cm joined edge disappears from both.", d_q16, d_q16, "2 × 6 = 12 cm", "2 × 6 = 12 cm", "Bahagian dalam", "Interior part"),
            make_step(2, 3, "Tolak 12 cm: 48 − 12 = 36 cm.", "Subtract 12 cm: 48 − 12 = 36 cm.", d_q16, d_q16, "48 − 12 = 36 cm", "48 − 12 = 36 cm", "Hasil tolak", "Difference"),
            make_step(2, 4, "Jawapannya 36 cm.", "Answer is 36 cm.", d_q16, d_q16, "✓ 36 cm", "✓ 36 cm", "Tepat", "Exact"),
        ]
    ))

    # 17 (medium, ansIdx 0)
    d_q17 = '<polygon points="48,54 156,54 156,78 116,78 116,130 88,130 88,78 48,78" fill="#1d4ed8" fill-opacity="0.24" stroke="#38bdf8" stroke-width="2.2"/><text x="102" y="48" text-anchor="middle" font-family="JetBrains Mono, monospace" font-size="9" font-weight="700" fill="#93c5fd">14 cm</text><text x="163" y="70" font-family="JetBrains Mono, monospace" font-size="9" font-weight="700" fill="#93c5fd">3 cm</text><text x="122" y="108" font-family="JetBrains Mono, monospace" font-size="9" font-weight="700" fill="#fde68a">6 cm</text><text x="102" y="142" text-anchor="middle" font-family="JetBrains Mono, monospace" font-size="9" font-weight="700" fill="#93c5fd">4 cm</text>'
    qs.append(make_q(
        "sm-f1-p10a-17", *L3, "medium",
        "Bentuk-T simetri: palang 14×3, tiang 4×6", "Symmetric T-shape: bar 14×3, stem 4×6",
        "Sebuah bentuk-T simetri mempunyai palang atas berukuran 14 cm lebar dan 3 cm tebal, serta tiang tengah berukuran 4 cm lebar dan 6 cm tinggi di bawah palang. Hitung perimeter bentuk-T itu.",
        "A symmetric T-shape has a top bar 14 cm wide and 3 cm thick, and a central stem 4 cm wide and 6 cm tall below the bar. Calculate its perimeter.",
        ["46 cm", "40 cm", "34 cm", "50 cm"],
        ["46 cm", "40 cm", "34 cm", "50 cm"],
        0,
        "Lebar mendatar atas = 14 cm; jumlah mendatar bawah = 14 cm (termasuk tiang 4 cm). Tinggi penuh = 3 + 6 = 9 cm (kiri & kanan). Perimeter = 14 + 14 + 9 + 9 = 46 cm.",
        "Top horizontal = 14 cm; bottom horizontal parts sum to 14 cm. Full height = 3 + 6 = 9 cm on left & right. Perimeter = 14 + 14 + 9 + 9 = 46 cm.",
        "Kaedah 1: Kira Bahu & Semua Sisi", "Method 1: Find Shoulders & All Sides",
        [
            make_step(1, 1, "Setiap bahu bawah = (14 − 4) ÷ 2 = 5 cm.", "Each lower shoulder = (14 − 4) ÷ 2 = 5 cm.", d_q17, d_q17, "Bahu = 5 cm", "Shoulder = 5 cm", "Simetri", "Symmetric"),
            make_step(1, 2, "Sisi mendatar: 14 + 5 + 4 + 5 = 28 cm.", "Horizontal sides: 14 + 5 + 4 + 5 = 28 cm.", d_q17, d_q17, "Mendatar = 28", "Horiz = 28", "Semua mendatar", "All horizontal"),
            make_step(1, 3, "Sisi menegak: 3 + 3 + 6 + 6 = 18 → 28 + 18 = 46.", "Vertical sides: 3 + 3 + 6 + 6 = 18 → 28 + 18 = 46.", d_q17, d_q17, "28 + 18 = 46 cm", "28 + 18 = 46 cm", "Jumlah akhir", "Final sum"),
            make_step(1, 4, "Perimeter bentuk-T ialah 46 cm.", "T-shape perimeter is 46 cm.", d_q17, d_q17, "✓ 46 cm", "✓ 46 cm", "Disahkan", "Confirmed"),
        ],
        "Kaedah 2: Kotak Pembungkus Penuh", "Method 2: Full Bounding Box",
        [
            make_step(2, 1, "Lebar penuh = 14 cm; tinggi penuh = 3 + 6 = 9 cm.", "Full width = 14 cm; full height = 3 + 6 = 9 cm.", d_q17, d_q17, "p = 14, t = 9", "w = 14, h = 9", "Tiada lekuk berbalik", "No inward pocket"),
            make_step(2, 2, "Tambah lebar dan tinggi: 14 + 9 = 23 cm.", "Add width and height: 14 + 9 = 23 cm.", d_q17, d_q17, "14 + 9 = 23", "14 + 9 = 23", "Separuh lilitan", "Half perimeter"),
            make_step(2, 3, "Darab 2: 2 × 23 = 46 cm.", "Multiply by 2: 2 × 23 = 46 cm.", d_q17, d_q17, "2 × 23 = 46 cm", "2 × 23 = 46 cm", "Semua sisi luar", "All outer sides"),
            make_step(2, 4, "Jawapannya 46 cm.", "Answer is 46 cm.", d_q17, d_q17, "✓ 46 cm", "✓ 46 cm", "Tepat", "Exact"),
        ]
    ))

    # 18 (medium, ansIdx 1)
    d_q18 = '<rect x="52" y="54" width="34" height="34" fill="#1d4ed8" fill-opacity="0.24" stroke="#38bdf8" stroke-width="2"/><rect x="86" y="54" width="34" height="34" fill="#1d4ed8" fill-opacity="0.24" stroke="#38bdf8" stroke-width="2"/><rect x="120" y="54" width="34" height="34" fill="#1d4ed8" fill-opacity="0.24" stroke="#38bdf8" stroke-width="2"/><rect x="86" y="88" width="34" height="34" fill="#1d4ed8" fill-opacity="0.24" stroke="#38bdf8" stroke-width="2"/><text x="103" y="48" text-anchor="middle" font-family="JetBrains Mono, monospace" font-size="9" font-weight="700" fill="#fde68a">4 petak (4 cm)</text>'
    qs.append(make_q(
        "sm-f1-p10a-18", *L3, "medium",
        "4 segi empat sama bersisi 4 cm disusun membentuk T", "4 squares of side 4 cm arranged in a T",
        "Empat buah segi empat sama bersisi 4 cm dicantumkan mengikut susunan bentuk-T (tiga di baris atas, satu di bawah petak tengah). Hitung perimeter rajah gabungan itu.",
        "Four 4 cm squares are joined to form a T-shape (three across the top row, one below the middle square). Calculate the composite perimeter.",
        ["64 cm", "40 cm", "48 cm", "36 cm"],
        ["64 cm", "40 cm", "48 cm", "36 cm"],
        1,
        "Setiap sisi petak = 4 cm. Bilang sisi luar di sekeliling bentuk-T: 10 segmen luar. Perimeter = 10 × 4 = 40 cm.",
        "Each square side = 4 cm. Count the outer segments around the T-shape: 10 outer segments. Perimeter = 10 × 4 = 40 cm.",
        "Kaedah 1: Bilang Segmen Sisi Luar", "Method 1: Count Outer Side Segments",
        [
            make_step(1, 1, "Setiap petak ada 4 sisi sepanjang 4 cm.", "Each square has 4 sides of 4 cm.", d_q18, d_q18, "1 segmen = 4 cm", "1 segment = 4 cm", "Asas grid", "Grid unit"),
            make_step(1, 2, "Bilang sempadan luar: atas 3, bawah 3, tepi 4.", "Count outer edges: top 3, bottom 3, sides 4.", d_q18, d_q18, "3 + 3 + 4 = 10", "3 + 3 + 4 = 10", "10 segmen luar", "10 outer segments"),
            make_step(1, 3, "Darab: 10 × 4 = 40 cm.", "Multiply: 10 × 4 = 40 cm.", d_q18, d_q18, "10 × 4 = 40 cm", "10 × 4 = 40 cm", "Jumlah perimeter", "Total perimeter"),
            make_step(1, 4, "Perimeter rajah ialah 40 cm.", "Composite perimeter is 40 cm.", d_q18, d_q18, "✓ 40 cm", "✓ 40 cm", "Disahkan", "Confirmed"),
        ],
        "Kaedah 2: Tolak Cantuman Dalaman", "Method 2: Subtract Internal Joins",
        [
            make_step(2, 1, "4 petak berasingan = 4 × 16 = 64 cm.", "4 separate squares = 4 × 16 = 64 cm.", d_q18, d_q18, "4 × 16 = 64 cm", "4 × 16 = 64 cm", "Jumlah asal", "Initial total"),
            make_step(2, 2, "Terdapat 3 garis cantuman dalaman (6 sisi).", "There are 3 internal joins (6 edges).", d_q18, d_q18, "6 × 4 = 24 cm", "6 × 4 = 24 cm", "Sisi tersembunyi", "Hidden edges"),
            make_step(2, 3, "Tolak: 64 − 24 = 40 cm.", "Subtract: 64 − 24 = 40 cm.", d_q18, d_q18, "64 − 24 = 40 cm", "64 − 24 = 40 cm", "Baki luar", "Remaining outer"),
            make_step(2, 4, "Jawapannya 40 cm.", "Answer is 40 cm.", d_q18, d_q18, "✓ 40 cm", "✓ 40 cm", "Tepat", "Exact"),
        ]
    ))

    # 19 (medium, ansIdx 2)
    d_q19 = '<polygon points="48,54 84,54 84,82 120,82 120,108 156,108 156,130 48,130" fill="#1d4ed8" fill-opacity="0.24" stroke="#38bdf8" stroke-width="2.2"/><text x="102" y="143" text-anchor="middle" font-family="JetBrains Mono, monospace" font-size="9" font-weight="700" fill="#93c5fd">15 cm</text><text x="42" y="96" text-anchor="end" font-family="JetBrains Mono, monospace" font-size="9" font-weight="700" fill="#93c5fd">12 cm</text><text x="102" y="76" text-anchor="middle" font-family="JetBrains Mono, monospace" font-size="8.5" font-weight="700" fill="#fde68a">3 anak tangga</text>'
    qs.append(make_q(
        "sm-f1-p10a-19", *L3, "medium",
        "Bentuk tangga 3 tingkat: tapak 15 cm, tinggi 12 cm", "3-step staircase: base 15 cm, height 12 cm",
        "Sebuah bentuk tangga menurun mempunyai jumlah tapak 15 cm dan jumlah tinggi kiri 12 cm dengan 3 anak tangga sekata. Hitung perimeternya.",
        "A descending staircase shape has a total base of 15 cm and total left height of 12 cm with 3 uniform steps. Calculate its perimeter.",
        ["27 cm", "42 cm", "54 cm", "60 cm"],
        ["27 cm", "42 cm", "54 cm", "60 cm"],
        2,
        "Jumlah semua anak tangga mendatar = 15 cm dan jumlah semua anak tangga menegak = 12 cm. Maka perimeter = 2(15 + 12) = 54 cm.",
        "All horizontal treads sum to 15 cm and all vertical risers sum to 12 cm. So perimeter = 2(15 + 12) = 54 cm.",
        "Kaedah 1: Kira Saiz Setiap Anak Tangga", "Method 1: Find Each Step Size",
        [
            make_step(1, 1, "Setiap mendatar = 15 ÷ 3 = 5; menegak = 12 ÷ 3 = 4.", "Each tread = 15 ÷ 3 = 5; riser = 12 ÷ 3 = 4.", d_q19, d_q19, "5 cm & 4 cm", "5 cm & 4 cm", "3 tangga sama", "3 equal steps"),
            make_step(1, 2, "Jumlah semua tangga = 3(5 + 4) = 27 cm.", "Sum of all steps = 3(5 + 4) = 27 cm.", d_q19, d_q19, "3 × 9 = 27 cm", "3 × 9 = 27 cm", "Sisi bertangga", "Stepped side"),
            make_step(1, 3, "Tambah tapak & kiri: 27 + 15 + 12 = 54 cm.", "Add base & left: 27 + 15 + 12 = 54 cm.", d_q19, d_q19, "27 + 27 = 54 cm", "27 + 27 = 54 cm", "Jumlah penuh", "Full total"),
            make_step(1, 4, "Perimeter tangga ialah 54 cm.", "Staircase perimeter is 54 cm.", d_q19, d_q19, "✓ 54 cm", "✓ 54 cm", "Disahkan", "Confirmed"),
        ],
        "Kaedah 2: Tolak Keluar ke Segi Empat", "Method 2: Push-Out to Rectangle",
        [
            make_step(2, 1, "Jumlah mendatar atas = tapak = 15 cm.", "Sum of top treads = base = 15 cm.", d_q19, d_q19, "Mendatar = 15+15", "Horiz = 15+15", "Selari mendatar", "Parallel horiz"),
            make_step(2, 2, "Jumlah menegak kanan = kiri = 12 cm.", "Sum of right risers = left = 12 cm.", d_q19, d_q19, "Menegak = 12+12", "Vert = 12+12", "Selari menegak", "Parallel vert"),
            make_step(2, 3, "Perimeter = 2(15 + 12) = 54 cm.", "Perimeter = 2(15 + 12) = 54 cm.", d_q19, d_q19, "2 × 27 = 54 cm", "2 × 27 = 54 cm", "Rumus penuh", "Full formula"),
            make_step(2, 4, "Jawapannya 54 cm.", "Answer is 54 cm.", d_q19, d_q19, "✓ 54 cm", "✓ 54 cm", "Tepat", "Exact"),
        ]
    ))

    # 20 (hard, ansIdx 3)
    d_q20 = '<polygon points="46,52 158,52 158,124 128,124 128,84 76,84 76,124 46,124" fill="#1d4ed8" fill-opacity="0.24" stroke="#38bdf8" stroke-width="2.2"/><text x="102" y="46" text-anchor="middle" font-family="JetBrains Mono, monospace" font-size="9" font-weight="700" fill="#93c5fd">16 cm</text><text x="40" y="92" text-anchor="end" font-family="JetBrains Mono, monospace" font-size="9" font-weight="700" fill="#93c5fd">10 cm</text><text x="102" y="78" text-anchor="middle" font-family="JetBrains Mono, monospace" font-size="8.5" font-weight="700" fill="#fde68a">lekuk 5 cm</text>'
    qs.append(make_q(
        "sm-f1-p10a-20", *L3, "hard",
        "Bentuk-U: lebar 16 cm, tinggi 10 cm, lekuk dalam 5 cm", "U-shape: width 16 cm, height 10 cm, inner notch 5 cm deep",
        "Sebuah blok berbentuk-U mempunyai lebar luar 16 cm dan tinggi luar 10 cm. Di bahagian tengah bawah terdapat lekuk segi empat tepat sedalam 5 cm. Hitung perimeter blok itu.",
        "A U-shaped block has outer width 16 cm and outer height 10 cm. At the bottom middle there is a rectangular notch 5 cm deep. Calculate its perimeter.",
        ["52 cm", "57 cm", "67 cm", "62 cm"],
        ["52 cm", "57 cm", "67 cm", "62 cm"],
        3,
        "Bentuk-U mempunyai 2 dinding menegak tambahan di dalam lekuk (5 cm + 5 cm = 10 cm). Perimeter = 2(16 + 10) + 2(5) = 52 + 10 = 62 cm.",
        "A U-shape adds 2 extra vertical walls inside the notch (5 cm + 5 cm = 10 cm). Perimeter = 2(16 + 10) + 2(5) = 52 + 10 = 62 cm.",
        "Kaedah 1: Segi Empat Penuh + 2 Dinding Lekuk", "Method 1: Full Rectangle + 2 Notch Walls",
        [
            make_step(1, 1, "Perimeter luar penuh = 2(16 + 10) = 52 cm.", "Full outer rectangle = 2(16 + 10) = 52 cm.", d_q20, d_q20, "2(16+10) = 52", "2(16+10) = 52", "Luar asas", "Outer base"),
            make_step(1, 2, "Lekuk menambah 2 dinding dalam sedalam 5 cm.", "Notch adds 2 inner walls of depth 5 cm.", d_q20, d_q20, "2 × 5 = 10 cm", "2 × 5 = 10 cm", "Dinding lekuk", "Notch walls"),
            make_step(1, 3, "Jumlah: 52 + 10 = 62 cm.", "Total: 52 + 10 = 62 cm.", d_q20, d_q20, "52 + 10 = 62 cm", "52 + 10 = 62 cm", "Tambah dinding", "Add walls"),
            make_step(1, 4, "Perimeter blok-U ialah 62 cm.", "U-block perimeter is 62 cm.", d_q20, d_q20, "✓ 62 cm", "✓ 62 cm", "Disahkan", "Confirmed"),
        ],
        "Kaedah 2: Kumpul Mendatar & Menegak", "Method 2: Group Horizontal & Vertical",
        [
            make_step(2, 1, "Jumlah mendatar atas & bawah = 16 + 16 = 32.", "Top & bottom horizontal = 16 + 16 = 32.", d_q20, d_q20, "Mendatar = 32", "Horiz = 32", "Atas + bawah", "Top + bottom"),
            make_step(2, 2, "Menegak luar (10+10) + dalam (5+5) = 30.", "Outer vert (10+10) + inner (5+5) = 30.", d_q20, d_q20, "Menegak = 30", "Vert = 30", "4 dinding", "4 walls"),
            make_step(2, 3, "32 + 30 = 62 cm.", "32 + 30 = 62 cm.", d_q20, d_q20, "32 + 30 = 62 cm", "32 + 30 = 62 cm", "Jumlah akhir", "Final sum"),
            make_step(2, 4, "Jawapannya 62 cm.", "Answer is 62 cm.", d_q20, d_q20, "✓ 62 cm", "✓ 62 cm", "Tepat", "Exact"),
        ]
    ))

    # 21 (hard, ansIdx 0)
    d_q21 = '<polygon points="48,124 88,54 128,124" fill="#1d4ed8" fill-opacity="0.24" stroke="#38bdf8" stroke-width="2"/><polygon points="88,124 128,54 168,124" fill="#1d4ed8" fill-opacity="0.24" stroke="#38bdf8" stroke-width="2"/><text x="64" y="84" text-anchor="end" font-family="JetBrains Mono, monospace" font-size="9" font-weight="700" fill="#93c5fd">6 cm</text><text x="108" y="138" text-anchor="middle" font-family="JetBrains Mono, monospace" font-size="9" font-weight="700" fill="#fde68a">tindih 2 cm</text>'
    qs.append(make_q(
        "sm-f1-p10a-21", *L3, "hard",
        "2 segi tiga sama sisi (6 cm) bertindih pada tapak 2 cm", "2 equilateral triangles (6 cm) overlapping 2 cm on base",
        "Dua segi tiga sama sisi bersisi 6 cm diletakkan sebaris di atas satu garis lurus sehingga bertindih membentuk segi tiga sama sisi kecil bersisi 2 cm di tengah. Hitung perimeter luar bentuk gabungan itu.",
        "Two equilateral triangles of side 6 cm sit side-by-side on a straight line, overlapping in a small 2 cm equilateral triangle in the middle. Calculate the outer perimeter of the combined shape.",
        ["30 cm", "36 cm", "32 cm", "28 cm"],
        ["30 cm", "36 cm", "32 cm", "28 cm"],
        0,
        "Sisi luar yang hilang akibat pertindihan ialah dua sisi atas segi tiga kecil (2 + 2 = 4 cm) dan tapak tindih 2 cm di bawah (jumlah 6 cm). Perimeter = 36 − 6 = 30 cm.",
        "The hidden edges from overlapping are the two 2 cm slant sides inside plus the 2 cm overlapping base (total 6 cm). Perimeter = 36 − 6 = 30 cm.",
        "Kaedah 1: Tolak Bahagian Bertindih", "Method 1: Subtract Overlapping Edges",
        [
            make_step(1, 1, "2 segi tiga berasingan: 18 + 18 = 36 cm.", "2 separate triangles: 18 + 18 = 36 cm.", d_q21, d_q21, "2 × 18 = 36 cm", "2 × 18 = 36 cm", "Sebelum tindih", "Before overlap"),
            make_step(1, 2, "Segi tiga tindih bersisi 2 cm ada perimeter 6 cm.", "Overlap triangle (side 2 cm) has perimeter 6 cm.", d_q21, d_q21, "Tindih = 6 cm", "Overlap = 6 cm", "3 sisi × 2 cm", "3 sides × 2 cm"),
            make_step(1, 3, "Tolak 6 cm daripada 36 cm: 36 − 6 = 30 cm.", "Subtract 6 cm from 36 cm: 36 − 6 = 30 cm.", d_q21, d_q21, "36 − 6 = 30 cm", "36 − 6 = 30 cm", "Buang sisi dalam", "Remove inner"),
            make_step(1, 4, "Perimeter luar ialah 30 cm.", "Outer perimeter is 30 cm.", d_q21, d_q21, "✓ 30 cm", "✓ 30 cm", "Disahkan", "Confirmed"),
        ],
        "Kaedah 2: Jejak Sempadan Luar", "Method 2: Trace Outer Boundary",
        [
            make_step(2, 1, "Tapak bawah = 6 + 6 − 2 = 10 cm.", "Bottom base = 6 + 6 − 2 = 10 cm.", d_q21, d_q21, "Tapak = 10 cm", "Base = 10 cm", "Tolak tindih 2", "Minus 2 overlap"),
            make_step(2, 2, "Dua tepi luar = 6 + 6 = 12 cm.", "Two outer slants = 6 + 6 = 12 cm.", d_q21, d_q21, "Tepi = 12 cm", "Slants = 12 cm", "Kiri & kanan", "Left & right"),
            make_step(2, 3, "Dua cerun dalam ke lekuk V = 4 + 4 = 8 → 10+12+8.", "Two inner V-edges = 4 + 4 = 8 → 10+12+8.", d_q21, d_q21, "22 + 8 = 30 cm", "22 + 8 = 30 cm", "6 − 2 = 4 setiap satu", "6 − 2 = 4 each"),
            make_step(2, 4, "Jawapannya 30 cm.", "Answer is 30 cm.", d_q21, d_q21, "✓ 30 cm", "✓ 30 cm", "Tepat", "Exact"),
        ]
    ))

    # Ladder 4: sisi-hilang-algebra-perimeter (7 questions: 22..28)
    L4 = ("sisi-hilang-algebra-perimeter", "Tangga 4: Sisi Hilang & Algebra Perimeter", "Step 4: Missing Sides & Perimeter Algebra")

    # 22 (easy, ansIdx 1)
    d_q22 = svg_rect("13 cm", "?")
    qs.append(make_q(
        "sm-f1-p10a-22", *L4, "easy",
        "Segi empat tepat: P = 42 cm, panjang = 13 cm", "Rectangle: P = 42 cm, length = 13 cm",
        "Perimeter sebuah segi empat tepat ialah 42 cm. Jika panjangnya 13 cm, berapakah lebarnya?",
        "The perimeter of a rectangle is 42 cm. If its length is 13 cm, what is its width?",
        ["16 cm", "8 cm", "29 cm", "21 cm"],
        ["16 cm", "8 cm", "29 cm", "21 cm"],
        1,
        "Separuh perimeter = 42 ÷ 2 = 21 cm. Lebar = 21 − 13 = 8 cm.",
        "Half perimeter = 42 ÷ 2 = 21 cm. Width = 21 − 13 = 8 cm.",
        "Kaedah 1: Bahagi 2 Dahulu (P ÷ 2)", "Method 1: Divide by 2 First (P ÷ 2)",
        [
            make_step(1, 1, "P ÷ 2 memberi (panjang + lebar): 42 ÷ 2.", "P ÷ 2 gives (length + width): 42 ÷ 2.", d_q22, d_q22, "42 ÷ 2 = 21 cm", "42 ÷ 2 = 21 cm", "Separuh lilitan", "Half perimeter"),
            make_step(1, 2, "Tolak panjang 13 cm daripada 21 cm.", "Subtract length 13 cm from 21 cm.", d_q22, d_q22, "21 − 13", "21 − 13", "Cari lebar", "Find width"),
            make_step(1, 3, "21 − 13 = 8 cm.", "21 − 13 = 8 cm.", d_q22, d_q22, "l = 8 cm", "w = 8 cm", "Hasil tolak", "Difference"),
            make_step(1, 4, "Lebar segi empat tepat ialah 8 cm.", "Rectangle width is 8 cm.", d_q22, d_q22, "✓ 8 cm", "✓ 8 cm", "Disahkan", "Confirmed"),
        ],
        "Kaedah 2: Tolak Dua Panjang, Bahagi 2", "Method 2: Subtract 2 Lengths, Divide by 2",
        [
            make_step(2, 1, "Dua panjang = 13 + 13 = 26 cm.", "Two lengths = 13 + 13 = 26 cm.", d_q22, d_q22, "2 × 13 = 26 cm", "2 × 13 = 26 cm", "Atas & bawah", "Top & bottom"),
            make_step(2, 2, "Baki untuk dua lebar = 42 − 26 = 16 cm.", "Remaining for 2 widths = 42 − 26 = 16 cm.", d_q22, d_q22, "42 − 26 = 16 cm", "42 − 26 = 16 cm", "Dua lebar", "Two widths"),
            make_step(2, 3, "Bahagi 2: 16 ÷ 2 = 8 cm.", "Divide by 2: 16 ÷ 2 = 8 cm.", d_q22, d_q22, "16 ÷ 2 = 8 cm", "16 ÷ 2 = 8 cm", "Satu lebar", "One width"),
            make_step(2, 4, "Jawapannya 8 cm.", "Answer is 8 cm.", d_q22, d_q22, "✓ 8 cm", "✓ 8 cm", "Tepat", "Exact"),
        ]
    ))

    # 23 (easy, ansIdx 2)
    d_q23 = svg_tri("?", "?", "10 cm", iso=True)
    qs.append(make_q(
        "sm-f1-p10a-23", *L4, "easy",
        "Segi tiga sama kaki: P = 34 cm, tapak = 10 cm", "Isosceles triangle: P = 34 cm, base = 10 cm",
        "Sebuah segi tiga sama kaki mempunyai perimeter 34 cm dan panjang tapak 10 cm. Hitung panjang setiap sisi yang sama.",
        "An isosceles triangle has a perimeter of 34 cm and a base of 10 cm. Calculate the length of each equal side.",
        ["24 cm", "17 cm", "12 cm", "14 cm"],
        ["24 cm", "17 cm", "12 cm", "14 cm"],
        2,
        "Tolak tapak: 34 − 10 = 24 cm. Bahagi 2 untuk setiap sisi sama: 24 ÷ 2 = 12 cm.",
        "Subtract base: 34 − 10 = 24 cm. Divide by 2 for each equal side: 24 ÷ 2 = 12 cm.",
        "Kaedah 1: Tolak Tapak & Bahagi 2", "Method 1: Subtract Base & Divide by 2",
        [
            make_step(1, 1, "Tolak tapak 10 cm daripada 34 cm.", "Subtract 10 cm base from 34 cm.", d_q23, d_q23, "34 − 10 = 24 cm", "34 − 10 = 24 cm", "Jumlah 2 kaki", "Sum of 2 legs"),
            make_step(1, 2, "Kedua-dua sisi sama panjang, bahagi 2.", "Both legs are equal, divide by 2.", d_q23, d_q23, "24 ÷ 2", "24 ÷ 2", "Setiap kaki", "Each leg"),
            make_step(1, 3, "24 ÷ 2 = 12 cm.", "24 ÷ 2 = 12 cm.", d_q23, d_q23, "12 cm", "12 cm", "Hasil bahagi", "Quotient"),
            make_step(1, 4, "Setiap sisi sama ialah 12 cm.", "Each equal side is 12 cm.", d_q23, d_q23, "✓ 12 cm", "✓ 12 cm", "Disahkan", "Confirmed"),
        ],
        "Kaedah 2: Persamaan Linear 2s + 10 = 34", "Method 2: Linear Equation 2s + 10 = 34",
        [
            make_step(2, 1, "Bentuk persamaan: 2s + 10 = 34.", "Form equation: 2s + 10 = 34.", d_q23, d_q23, "2s + 10 = 34", "2s + 10 = 34", "s = sisi sama", "s = equal side"),
            make_step(2, 2, "Tolak 10 kedua-dua belah: 2s = 24.", "Subtract 10 from both sides: 2s = 24.", d_q23, d_q23, "2s = 24", "2s = 24", "Asingkan 2s", "Isolate 2s"),
            make_step(2, 3, "Bahagi 2: s = 12 cm.", "Divide by 2: s = 12 cm.", d_q23, d_q23, "s = 12 cm", "s = 12 cm", "Nilai s", "Value of s"),
            make_step(2, 4, "Jawapannya 12 cm.", "Answer is 12 cm.", d_q23, d_q23, "✓ 12 cm", "✓ 12 cm", "Tepat", "Exact"),
        ]
    ))

    # 24 (medium, ansIdx 3)
    d_q24 = svg_reg_poly("P = 54 cm", "s = ?")
    qs.append(make_q(
        "sm-f1-p10a-24", *L4, "medium",
        "Pentagon sekata & segi empat sama berperimeter sama", "Regular pentagon & square with equal perimeter",
        "Sebatang dawai dibengkokkan menjadi sebuah segi empat sama bersisi 15 cm. Dawai yang sama diluruskan semula dan dibentuk menjadi sebuah pentagon sekata. Hitung panjang sisi pentagon itu.",
        "A wire is bent into a square of side 15 cm. The same wire is straightened and reshaped into a regular pentagon. Calculate the side length of the pentagon.",
        ["15 cm", "10 cm", "20 cm", "12 cm"],
        ["15 cm", "10 cm", "20 cm", "12 cm"],
        3,
        "Panjang dawai = perimeter segi empat sama = 4 × 15 = 60 cm. Sisi pentagon (5 sisi) = 60 ÷ 5 = 12 cm.",
        "Wire length = square perimeter = 4 × 15 = 60 cm. Pentagon side (5 sides) = 60 ÷ 5 = 12 cm.",
        "Kaedah 1: Cari Panjang Dawai, Bahagi 5", "Method 1: Find Wire Length, Divide by 5",
        [
            make_step(1, 1, "Panjang dawai = 4 × 15 = 60 cm.", "Wire length = 4 × 15 = 60 cm.", d_q24, d_q24, "P = 4 × 15 = 60", "P = 4 × 15 = 60", "Perimeter sama", "Same perimeter"),
            make_step(1, 2, "Pentagon sekata ada 5 sisi sama panjang.", "Regular pentagon has 5 equal sides.", d_q24, d_q24, "60 ÷ 5", "60 ÷ 5", "Bahagi 5 sisi", "Divide by 5"),
            make_step(1, 3, "60 ÷ 5 = 12 cm.", "60 ÷ 5 = 12 cm.", d_q24, d_q24, "s = 12 cm", "s = 12 cm", "Hasil bahagi", "Quotient"),
            make_step(1, 4, "Panjang sisi pentagon ialah 12 cm.", "Pentagon side length is 12 cm.", d_q24, d_q24, "✓ 12 cm", "✓ 12 cm", "Disahkan", "Confirmed"),
        ],
        "Kaedah 2: Persamaan 5s = 4 × 15", "Method 2: Equation 5s = 4 × 15",
        [
            make_step(2, 1, "Samakan perimeter: 5s = 4 × 15.", "Equate perimeters: 5s = 4 × 15.", d_q24, d_q24, "5s = 60", "5s = 60", "Dawai kekal", "Wire conserved"),
            make_step(2, 2, "Darabkan 4 × (15 ÷ 5) = 4 × 3.", "Simplify 4 × (15 ÷ 5) = 4 × 3.", d_q24, d_q24, "s = 4 × 3", "s = 4 × 3", "Permudah dulu", "Simplify first"),
            make_step(2, 3, "4 × 3 = 12 cm.", "4 × 3 = 12 cm.", d_q24, d_q24, "s = 12 cm", "s = 12 cm", "Nilai s", "Value of s"),
            make_step(2, 4, "Jawapannya 12 cm.", "Answer is 12 cm.", d_q24, d_q24, "✓ 12 cm", "✓ 12 cm", "Tepat", "Exact"),
        ]
    ))

    # 25 (medium, ansIdx 0)
    d_q25 = svg_rect("x + 4", "x")
    qs.append(make_q(
        "sm-f1-p10a-25", *L4, "medium",
        "Segi empat tepat: panjang (x + 4), lebar x, P = 36 cm", "Rectangle: length (x + 4), width x, P = 36 cm",
        "Sebuah segi empat tepat mempunyai panjang (x + 4) cm dan lebar x cm. Jika perimeternya ialah 36 cm, cari nilai x.",
        "A rectangle has length (x + 4) cm and width x cm. If its perimeter is 36 cm, find the value of x.",
        ["7", "8", "9", "11"],
        ["7", "8", "9", "11"],
        0,
        "2(x + 4) + 2x = 36 → 4x + 8 = 36 → 4x = 28 → x = 7.",
        "2(x + 4) + 2x = 36 → 4x + 8 = 36 → 4x = 28 → x = 7.",
        "Kaedah 1: Persamaan Penuh 4 Sisi", "Method 1: Full 4-Side Equation",
        [
            make_step(1, 1, "Bentuk persamaan: 2(x + 4) + 2x = 36.", "Form equation: 2(x + 4) + 2x = 36.", d_q25, d_q25, "4x + 8 = 36", "4x + 8 = 36", "Kumpul sebutan", "Collect terms"),
            make_step(1, 2, "Tolak 8: 4x = 36 − 8 = 28.", "Subtract 8: 4x = 36 − 8 = 28.", d_q25, d_q25, "4x = 28", "4x = 28", "Asingkan 4x", "Isolate 4x"),
            make_step(1, 3, "Bahagi 4: x = 28 ÷ 4 = 7.", "Divide by 4: x = 28 ÷ 4 = 7.", d_q25, d_q25, "x = 7", "x = 7", "Nilai x", "Value of x"),
            make_step(1, 4, "Nilai x ialah 7.", "Value of x is 7.", d_q25, d_q25, "✓ x = 7", "✓ x = 7", "Disahkan", "Confirmed"),
        ],
        "Kaedah 2: Separuh Perimeter (P ÷ 2)", "Method 2: Half Perimeter (P ÷ 2)",
        [
            make_step(2, 1, "p + l = 36 ÷ 2 = 18 cm.", "l + w = 36 ÷ 2 = 18 cm.", d_q25, d_q25, "2x + 4 = 18", "2x + 4 = 18", "Separuh lilitan", "Half perimeter"),
            make_step(2, 2, "Tolak 4: 2x = 18 − 4 = 14.", "Subtract 4: 2x = 18 − 4 = 14.", d_q25, d_q25, "2x = 14", "2x = 14", "Asingkan 2x", "Isolate 2x"),
            make_step(2, 3, "Bahagi 2: x = 14 ÷ 2 = 7.", "Divide by 2: x = 14 ÷ 2 = 7.", d_q25, d_q25, "x = 7", "x = 7", "Nilai x", "Value of x"),
            make_step(2, 4, "Jawapannya 7.", "Answer is 7.", d_q25, d_q25, "✓ 7", "✓ 7", "Tepat", "Exact"),
        ]
    ))

    # 26 (medium, ansIdx 1)
    d_q26 = svg_tri("2x", "2x + 1", "x + 3")
    qs.append(make_q(
        "sm-f1-p10a-26", *L4, "medium",
        "Segi tiga: sisi 2x, 2x + 1, x + 3; P = 29 cm", "Triangle: sides 2x, 2x + 1, x + 3; P = 29 cm",
        "Panjang sisi sebuah segi tiga ialah 2x cm, (2x + 1) cm, dan (x + 3) cm. Jika perimeternya ialah 29 cm, hitung panjang sisi yang terpanjang.",
        "The side lengths of a triangle are 2x cm, (2x + 1) cm, and (x + 3) cm. If its perimeter is 29 cm, calculate the length of the longest side.",
        ["5 cm", "11 cm", "10 cm", "8 cm"],
        ["5 cm", "11 cm", "10 cm", "8 cm"],
        1,
        "2x + (2x + 1) + (x + 3) = 29 → 5x + 4 = 29 → 5x = 25 → x = 5. Tiga sisi ialah 10 cm, 11 cm, 8 cm. Sisi terpanjang = 11 cm.",
        "2x + (2x + 1) + (x + 3) = 29 → 5x + 4 = 29 → 5x = 25 → x = 5. The sides are 10 cm, 11 cm, 8 cm. Longest side = 11 cm.",
        "Kaedah 1: Selesaikan x, Ganti Semua Sisi", "Method 1: Solve x, Substitute All Sides",
        [
            make_step(1, 1, "Tambah semua sisi: 5x + 4 = 29.", "Sum all sides: 5x + 4 = 29.", d_q26, d_q26, "5x + 4 = 29", "5x + 4 = 29", "Kumpul sebutan", "Collect terms"),
            make_step(1, 2, "5x = 25 → x = 5.", "5x = 25 → x = 5.", d_q26, d_q26, "x = 5", "x = 5", "Cari x dahulu", "Find x first"),
            make_step(1, 3, "Sisi: 2(5)=10, 2(5)+1=11, 5+3=8.", "Sides: 2(5)=10, 2(5)+1=11, 5+3=8.", d_q26, d_q26, "10, 11, 8 cm", "10, 11, 8 cm", "Banding sisi", "Compare sides"),
            make_step(1, 4, "Sisi terpanjang ialah 11 cm.", "Longest side is 11 cm.", d_q26, d_q26, "✓ 11 cm", "✓ 11 cm", "Disahkan", "Confirmed"),
        ],
        "Kaedah 2: Banding Ungkapan Terbesar", "Method 2: Compare Largest Expression",
        [
            make_step(2, 1, "5x = 29 − 4 = 25 → x = 5.", "5x = 29 − 4 = 25 → x = 5.", d_q26, d_q26, "x = 5", "x = 5", "Selesai persamaan", "Solve equation"),
            make_step(2, 2, "Untuk x = 5, 2x + 1 > 2x > x + 3.", "For x = 5, 2x + 1 > 2x > x + 3.", d_q26, d_q26, "Terpanjang: 2x+1", "Longest: 2x+1", "Pilih terbesar", "Pick largest"),
            make_step(2, 3, "Ganti x = 5: 2(5) + 1 = 11 cm.", "Sub x = 5: 2(5) + 1 = 11 cm.", d_q26, d_q26, "10 + 1 = 11 cm", "10 + 1 = 11 cm", "Hitung nilai", "Compute value"),
            make_step(2, 4, "Jawapannya 11 cm.", "Answer is 11 cm.", d_q26, d_q26, "✓ 11 cm", "✓ 11 cm", "Tepat", "Exact"),
        ]
    ))

    # 27 (hard, ansIdx 2)
    d_q27 = svg_rect("3y cm", "1.5y cm")
    qs.append(make_q(
        "sm-f1-p10a-27", *L4, "hard",
        "Segi empat tepat: panjang 2× lebar, P = 4.5 m", "Rectangle: length 2× width, P = 4.5 m",
        "Panjang sebuah dewan segi empat tepat ialah dua kali lebarnya. Jika perimeter dewan itu ialah 4.5 m, cari panjangnya dalam cm.",
        "The length of a rectangular hall is twice its width. If its perimeter is 4.5 m, find its length in cm.",
        ["75 cm", "225 cm", "150 cm", "300 cm"],
        ["75 cm", "225 cm", "150 cm", "300 cm"],
        2,
        "4.5 m = 450 cm. Biar lebar = w, panjang = 2w. P = 2(2w + w) = 6w = 450 → w = 75 cm. Panjang = 2 × 75 = 150 cm.",
        "4.5 m = 450 cm. Let width = w, length = 2w. P = 2(2w + w) = 6w = 450 → w = 75 cm. Length = 2 × 75 = 150 cm.",
        "Kaedah 1: Tukar ke cm & Persamaan", "Method 1: Convert to cm & Equation",
        [
            make_step(1, 1, "4.5 m = 450 cm; p = 2w.", "4.5 m = 450 cm; l = 2w.", d_q27, d_q27, "6w = 450 cm", "6w = 450 cm", "2(2w+w) = 6w", "2(2w+w) = 6w"),
            make_step(1, 2, "Lebar w = 450 ÷ 6 = 75 cm.", "Width w = 450 ÷ 6 = 75 cm.", d_q27, d_q27, "w = 75 cm", "w = 75 cm", "Cari lebar", "Find width"),
            make_step(1, 3, "Panjang = 2 × 75 = 150 cm.", "Length = 2 × 75 = 150 cm.", d_q27, d_q27, "p = 150 cm", "l = 150 cm", "Darab 2", "Multiply by 2"),
            make_step(1, 4, "Panjang dewan ialah 150 cm.", "Hall length is 150 cm.", d_q27, d_q27, "✓ 150 cm", "✓ 150 cm", "Disahkan", "Confirmed"),
        ],
        "Kaedah 2: Separuh Perimeter & Nisbah", "Method 2: Half Perimeter & Ratio",
        [
            make_step(2, 1, "p + w = 4.5 ÷ 2 = 2.25 m = 225 cm.", "l + w = 4.5 ÷ 2 = 2.25 m = 225 cm.", d_q27, d_q27, "p + w = 225 cm", "l + w = 225 cm", "Separuh lilitan", "Half perimeter"),
            make_step(2, 2, "Nisbah p : w = 2 : 1 (jumlah 3 bahagian).", "Ratio l : w = 2 : 1 (total 3 parts).", d_q27, d_q27, "1 bhg = 225 ÷ 3", "1 part = 225 ÷ 3", "Bahagi 3", "Divide by 3"),
            make_step(2, 3, "1 bhg = 75 cm → p (2 bhg) = 150 cm.", "1 part = 75 cm → l (2 parts) = 150 cm.", d_q27, d_q27, "2 × 75 = 150 cm", "2 × 75 = 150 cm", "2 bahagian", "2 parts"),
            make_step(2, 4, "Jawapannya 150 cm.", "Answer is 150 cm.", d_q27, d_q27, "✓ 150 cm", "✓ 150 cm", "Tepat", "Exact"),
        ]
    ))

    # 28 (hard, ansIdx 3)
    d_q28 = svg_lshape("14 cm", "10 cm", "?", "4 cm", "6 cm", "?")
    qs.append(make_q(
        "sm-f1-p10a-28", *L4, "hard",
        "Bentuk-L dengan lekuk dalam: P = 56 cm", "L-shape with missing step: P = 56 cm",
        "Sebuah poligon berbucu tegak mempunyai lebar luar 14 cm, tinggi kiri 10 cm, dan satu lekuk atas sedalam x cm ke bawah yang menambah dua dinding menegak x cm setiap satu. Jika perimeternya ialah 56 cm, cari x.",
        "A right-angled polygon has outer width 14 cm, left height 10 cm, and a top notch of depth x cm adding two vertical walls of x cm each. If its perimeter is 56 cm, find x.",
        ["8 cm", "6 cm", "2 cm", "4 cm"],
        ["8 cm", "6 cm", "2 cm", "4 cm"],
        3,
        "Perimeter asas tanpa lekuk = 2(14 + 10) = 48 cm. Lekuk menambah 2x: 48 + 2x = 56 → 2x = 8 → x = 4 cm.",
        "Base perimeter without notch = 2(14 + 10) = 48 cm. The notch adds 2x: 48 + 2x = 56 → 2x = 8 → x = 4 cm.",
        "Kaedah 1: Banding dengan Segi Empat Penuh", "Method 1: Compare to Full Rectangle",
        [
            make_step(1, 1, "Segi empat penuh = 2(14 + 10) = 48 cm.", "Full rectangle = 2(14 + 10) = 48 cm.", d_q28, d_q28, "Asas = 48 cm", "Base = 48 cm", "Tanpa lekuk", "Without notch"),
            make_step(1, 2, "Beza perimeter = 56 − 48 = 8 cm.", "Perimeter difference = 56 − 48 = 8 cm.", d_q28, d_q28, "2x = 56 − 48 = 8", "2x = 56 − 48 = 8", "2 dinding lekuk", "2 notch walls"),
            make_step(1, 3, "Bahagi 2: x = 8 ÷ 2 = 4 cm.", "Divide by 2: x = 8 ÷ 2 = 4 cm.", d_q28, d_q28, "x = 4 cm", "x = 4 cm", "Kedalaman x", "Depth x"),
            make_step(1, 4, "Nilai x ialah 4 cm.", "Value of x is 4 cm.", d_q28, d_q28, "✓ 4 cm", "✓ 4 cm", "Disahkan", "Confirmed"),
        ],
        "Kaedah 2: Persamaan Semua Sisi", "Method 2: Equation of All Sides",
        [
            make_step(2, 1, "Mendatar = 14 + 14 = 28 cm.", "Horizontal = 14 + 14 = 28 cm.", d_q28, d_q28, "28 + 20 + 2x = 56", "28 + 20 + 2x = 56", "Menegak = 20+2x", "Vertical = 20+2x"),
            make_step(2, 2, "48 + 2x = 56 → 2x = 8.", "48 + 2x = 56 → 2x = 8.", d_q28, d_q28, "2x = 8", "2x = 8", "Tolak 48", "Subtract 48"),
            make_step(2, 3, "x = 8 ÷ 2 = 4 cm.", "x = 8 ÷ 2 = 4 cm.", d_q28, d_q28, "x = 4 cm", "x = 4 cm", "Bahagi 2", "Divide by 2"),
            make_step(2, 4, "Jawapannya 4 cm.", "Answer is 4 cm.", d_q28, d_q28, "✓ 4 cm", "✓ 4 cm", "Tepat", "Exact"),
        ]
    ))

    # Ladder 5: anggaran-aplikasi-kbat-10a (8 questions: 29..36)
    L5 = ("anggaran-aplikasi-kbat-10a", "Tangga 5: Anggaran Perimeter & Aplikasi KBAT", "Step 5: Perimeter Estimation & HOTS Applications")

    # 29 (easy, ansIdx 0)
    d_q29 = '<path d="M52 54 V126 M77 54 V126 M102 54 V126 M127 54 V126 M152 54 V126 M42 64 H162 M42 89 H162 M42 114 H162" stroke="#334155" stroke-width="1"/><polygon points="52,64 127,64 127,89 152,89 152,114 52,114" fill="#1d4ed8" fill-opacity="0.3" stroke="#38bdf8" stroke-width="2.2"/><text x="102" y="142" text-anchor="middle" font-family="JetBrains Mono, monospace" font-size="9" font-weight="700" fill="#93c5fd">Grid 1 cm</text>'
    qs.append(make_q(
        "sm-f1-p10a-29", *L5, "easy",
        "Bentuk pada grid 1 cm × 1 cm (lebar 4, tinggi 2)", "Shape on 1 cm × 1 cm grid (width 4, height 2)",
        "Suatu bentuk bertangga dilukis pada grid 1 cm × 1 cm dengan tapak bawah sepanjang 4 petak dan tinggi kiri 2 petak. Berapakah perimeternya?",
        "A stepped shape is drawn on a 1 cm × 1 cm grid with a bottom base of 4 squares and left height of 2 squares. What is its perimeter?",
        ["12 cm", "8 cm", "10 cm", "14 cm"],
        ["12 cm", "8 cm", "10 cm", "14 cm"],
        0,
        "Lebar penuh = 4 cm, tinggi penuh = 2 cm. Mengikut sempadan grid: 4 + 2 + 3 + 1 + 1 + 1 = 12 cm.",
        "Full width = 4 cm, full height = 2 cm. Tracing grid edges: 4 + 2 + 3 + 1 + 1 + 1 = 12 cm.",
        "Kaedah 1: Bilang Segmen Grid Luar", "Method 1: Count Outer Grid Segments",
        [
            make_step(1, 1, "Tapak = 4 petak (4 cm), kiri = 2 petak (2 cm).", "Base = 4 units (4 cm), left = 2 units (2 cm).", d_q29, d_q29, "4 + 2 = 6 cm", "4 + 2 = 6 cm", "2 sisi penuh", "2 full sides"),
            make_step(1, 2, "Tangga atas = 3 + 1 + 1 + 1 = 6 segmen.", "Top steps = 3 + 1 + 1 + 1 = 6 segments.", d_q29, d_q29, "Tangga = 6 cm", "Steps = 6 cm", "Baki sisi", "Other sides"),
            make_step(1, 3, "Jumlah: 6 + 6 = 12 cm.", "Total: 6 + 6 = 12 cm.", d_q29, d_q29, "6 + 6 = 12 cm", "6 + 6 = 12 cm", "Jumlah segmen", "Total segments"),
            make_step(1, 4, "Perimeter pada grid ialah 12 cm.", "Grid perimeter is 12 cm.", d_q29, d_q29, "✓ 12 cm", "✓ 12 cm", "Disahkan", "Confirmed"),
        ],
        "Kaedah 2: Rumus Kotak Grid 2(p + t)", "Method 2: Grid Box 2(w + h)",
        [
            make_step(2, 1, "Lebar = 4 unit, tinggi = 2 unit.", "Width = 4 units, height = 2 units.", d_q29, d_q29, "p = 4, t = 2", "w = 4, h = 2", "Dimensi penuh", "Full dimensions"),
            make_step(2, 2, "4 + 2 = 6 cm.", "4 + 2 = 6 cm.", d_q29, d_q29, "4 + 2 = 6", "4 + 2 = 6", "Separuh", "Half"),
            make_step(2, 3, "2 × 6 = 12 cm.", "2 × 6 = 12 cm.", d_q29, d_q29, "2 × 6 = 12 cm", "2 × 6 = 12 cm", "Darab 2", "Multiply by 2"),
            make_step(2, 4, "Jawapannya 12 cm.", "Answer is 12 cm.", d_q29, d_q29, "✓ 12 cm", "✓ 12 cm", "Tepat", "Exact"),
        ]
    ))

    # 30 (easy, ansIdx 1)
    d_q30 = '<path d="M52 54 V126 M77 54 V126 M102 54 V126 M127 54 V126 M152 54 V126 M42 64 H162 M42 89 H162 M42 114 H162" stroke="#334155" stroke-width="1"/><ellipse cx="102" cy="89" rx="38" ry="20" fill="#1d4ed8" fill-opacity="0.3" stroke="#38bdf8" stroke-width="2.2"/><text x="102" y="142" text-anchor="middle" font-family="JetBrains Mono, monospace" font-size="9" font-weight="700" fill="#fde68a">Grid 1 cm</text>'
    qs.append(make_q(
        "sm-f1-p10a-30", *L5, "easy",
        "Anggaran perimeter bentuk melengkung dengan benang", "Estimating curved perimeter with thread",
        "Alat apakah yang paling sesuai digunakan bersama pembaris untuk menganggarkan perimeter sehelai daun melengkung yang ditekap di atas kertas?",
        "Which tool is best used together with a ruler to estimate the perimeter of a curved leaf traced onto paper?",
        ["Jangka sudut", "Seutas benang atau tali", "Set sesiku", "Jangka lukis"],
        ["Protractor", "A piece of thread or string", "Set square", "Pair of compasses"],
        1,
        "Benang atau tali boleh dilentur mengikut sempadan lengkung daun, kemudian diluruskan di atas pembaris untuk mengukur panjangnya.",
        "A thread or string can curve along the leaf's boundary, then be straightened against a ruler to measure its length.",
        "Kaedah 1: Sifat Sempadan Melengkung", "Method 1: Curved Boundary Property",
        [
            make_step(1, 1, "Sempadan daun berbentuk melengkung, bukan lurus.", "Leaf boundary is curved, not straight.", d_q30, d_q30, "Sisi melengkung", "Curved edge", "Pembaris kaku", "Ruler is rigid"),
            make_step(1, 2, "Benang boleh dilentur mengikut bentuk lengkung.", "Thread bends smoothly along curves.", d_q30, d_q30, "Lilit benang", "Trace with thread", "Ikut sempadan", "Follow edge"),
            make_step(1, 3, "Luruskan benang di tepi pembaris untuk bacaan cm.", "Straighten thread on ruler to read cm.", d_q30, d_q30, "Ukur benang", "Measure thread", "Anggaran tepat", "Good estimate"),
            make_step(1, 4, "Jawapannya seutas benang atau tali.", "Answer is a piece of thread or string.", d_q30, d_q30, "✓ Benang / tali", "✓ Thread / string", "Disahkan", "Confirmed"),
        ],
        "Kaedah 2: Banding Fungsi Alat Geometri", "Method 2: Compare Geometry Tools",
        [
            make_step(2, 1, "Jangka sudut & sesiku untuk sudut, bukan lengkung.", "Protractor & set square measure angles.", d_q30, d_q30, "Sudut ✗", "Angles ✗", "Bukan panjang", "Not length"),
            make_step(2, 2, "Jangka lukis untuk bulatan tepat sahaja.", "Compasses draw exact circles only.", d_q30, d_q30, "Bulatan ✗", "Circles ✗", "Daun tak sekata", "Irregular leaf"),
            make_step(2, 3, "Benang lentur sesuai untuk sempadan tak sekata.", "Flexible thread fits irregular curves.", d_q30, d_q30, "Benang ✓", "Thread ✓", "Alat sesuai", "Right tool"),
            make_step(2, 4, "Pilih seutas benang atau tali.", "Select a piece of thread or string.", d_q30, d_q30, "✓ Benang / tali", "✓ Thread / string", "Tepat", "Exact"),
        ]
    ))

    # 31 (medium, ansIdx 2)
    d_q31 = '<rect x="46" y="54" width="112" height="72" fill="#1d4ed8" fill-opacity="0.24" stroke="#38bdf8" stroke-width="2.2"/><line x1="88" y1="126" x2="116" y2="126" stroke="#0f172a" stroke-width="4"/><text x="102" y="48" text-anchor="middle" font-family="JetBrains Mono, monospace" font-size="9" font-weight="700" fill="#93c5fd">15 m</text><text x="164" y="94" font-family="JetBrains Mono, monospace" font-size="9" font-weight="700" fill="#93c5fd">10 m</text><text x="102" y="139" text-anchor="middle" font-family="JetBrains Mono, monospace" font-size="8.5" font-weight="700" fill="#fca5a5">pintu 3 m</text>'
    qs.append(make_q(
        "sm-f1-p10a-31", *L5, "medium",
        "Kebun 15 m × 10 m dengan pintu pagar 3 m", "Garden 15 m × 10 m with 3 m gate",
        "Pak Ali hendak memagar sekeliling kebunnya yang berukuran 15 m × 10 m dengan meninggalkan ruang pintu pagar selebar 3 m. Berapakah panjang pagar yang diperlukan?",
        "Pak Ali wants to fence around his 15 m × 10 m garden, leaving a 3 m opening for a gate. How much fencing is needed?",
        ["50 m", "53 m", "47 m", "22 m"],
        ["50 m", "53 m", "47 m", "22 m"],
        2,
        "Perimeter penuh = 2(15 + 10) = 50 m. Tolak pintu pagar 3 m: 50 − 3 = 47 m.",
        "Full perimeter = 2(15 + 10) = 50 m. Subtract the 3 m gate: 50 − 3 = 47 m.",
        "Kaedah 1: Perimeter Penuh − Pintu Pagar", "Method 1: Full Perimeter − Gate",
        [
            make_step(1, 1, "Kira perimeter penuh: 2(15 + 10).", "Find full perimeter: 2(15 + 10).", d_q31, d_q31, "2 × 25 = 50 m", "2 × 25 = 50 m", "Sekeliling kebun", "Around garden"),
            make_step(1, 2, "Pintu pagar 3 m tidak dipasang pagar.", "The 3 m gate is not fenced.", d_q31, d_q31, "50 − 3", "50 − 3", "Tolak ruang pintu", "Subtract gate"),
            make_step(1, 3, "50 − 3 = 47 m.", "50 − 3 = 47 m.", d_q31, d_q31, "47 m", "47 m", "Panjang pagar", "Fence length"),
            make_step(1, 4, "Panjang pagar diperlukan ialah 47 m.", "Fencing needed is 47 m.", d_q31, d_q31, "✓ 47 m", "✓ 47 m", "Disahkan", "Confirmed"),
        ],
        "Kaedah 2: Tambah Sisi Berpagar Terus", "Method 2: Add Fenced Sides Directly",
        [
            make_step(2, 1, "Sisi bertentangan penuh = 15 + 10 + 10 = 35.", "Three full sides = 15 + 10 + 10 = 35.", d_q31, d_q31, "15 + 20 = 35 m", "15 + 20 = 35 m", "3 sisi penuh", "3 full sides"),
            make_step(2, 2, "Sisi berpintu = 15 − 3 = 12 m.", "Side with gate = 15 − 3 = 12 m.", d_q31, d_q31, "15 − 3 = 12 m", "15 − 3 = 12 m", "Baki sisi ke-4", "4th side part"),
            make_step(2, 3, "Jumlah: 35 + 12 = 47 m.", "Total: 35 + 12 = 47 m.", d_q31, d_q31, "35 + 12 = 47 m", "35 + 12 = 47 m", "Jumlah pagar", "Total fence"),
            make_step(2, 4, "Jawapannya 47 m.", "Answer is 47 m.", d_q31, d_q31, "✓ 47 m", "✓ 47 m", "Tepat", "Exact"),
        ]
    ))

    # 32 (medium, ansIdx 3)
    d_q32 = svg_rect("120 m", "80 m")
    qs.append(make_q(
        "sm-f1-p10a-32", *L5, "medium",
        "Balapan 120 m × 80 m; 5 pusingan", "Track 120 m × 80 m; 5 rounds",
        "Aina berjoging mengelilingi sebuah padang segi empat tepat berukuran 120 m × 80 m sebanyak 5 pusingan. Hitung jumlah jarak lariannya dalam km.",
        "Aina jogs 5 rounds around a rectangular field measuring 120 m × 80 m. Calculate her total running distance in km.",
        ["1.0 km", "4.0 km", "2000 km", "2.0 km"],
        ["1.0 km", "4.0 km", "2000 km", "2.0 km"],
        3,
        "1 pusingan = 2(120 + 80) = 400 m. 5 pusingan = 5 × 400 = 2000 m = 2.0 km.",
        "1 round = 2(120 + 80) = 400 m. 5 rounds = 5 × 400 = 2000 m = 2.0 km.",
        "Kaedah 1: Kira Meter, Tukar ke km", "Method 1: Find Metres, Convert to km",
        [
            make_step(1, 1, "1 pusingan = 2(120 + 80) = 400 m.", "1 round = 2(120 + 80) = 400 m.", d_q32, d_q32, "P = 400 m", "P = 400 m", "Perimeter padang", "Field perimeter"),
            make_step(1, 2, "5 pusingan = 5 × 400 = 2000 m.", "5 rounds = 5 × 400 = 2000 m.", d_q32, d_q32, "5 × 400 = 2000 m", "5 × 400 = 2000 m", "Jumlah meter", "Total metres"),
            make_step(1, 3, "Tukar ke km: 2000 ÷ 1000 = 2.0 km.", "Convert to km: 2000 ÷ 1000 = 2.0 km.", d_q32, d_q32, "2000 ÷ 1000 = 2.0", "2000 ÷ 1000 = 2.0", "1 km = 1000 m", "1 km = 1000 m"),
            make_step(1, 4, "Jumlah jarak larian ialah 2.0 km.", "Total running distance is 2.0 km.", d_q32, d_q32, "✓ 2.0 km", "✓ 2.0 km", "Disahkan", "Confirmed"),
        ],
        "Kaedah 2: Tukar ke km Setiap Pusingan", "Method 2: Convert Each Round to km",
        [
            make_step(2, 1, "1 pusingan = 400 m = 0.4 km.", "1 round = 400 m = 0.4 km.", d_q32, d_q32, "1 pusingan = 0.4 km", "1 round = 0.4 km", "Bahagi 1000", "Divide by 1000"),
            make_step(2, 2, "Darab 5 pusingan: 5 × 0.4 km.", "Multiply 5 rounds: 5 × 0.4 km.", d_q32, d_q32, "5 × 0.4", "5 × 0.4", "5 pusingan", "5 rounds"),
            make_step(2, 3, "5 × 0.4 = 2.0 km.", "5 × 0.4 = 2.0 km.", d_q32, d_q32, "2.0 km", "2.0 km", "Hasil darab", "Product"),
            make_step(2, 4, "Jawapannya 2.0 km.", "Answer is 2.0 km.", d_q32, d_q32, "✓ 2.0 km", "✓ 2.0 km", "Tepat", "Exact"),
        ]
    ))

    # 33 (medium, ansIdx 0)
    d_q33 = svg_square("18 m")
    qs.append(make_q(
        "sm-f1-p10a-33", *L5, "medium",
        "Plot segi empat sama bersisi 18 m, 2 lapis dawai, RM8/m", "Square plot side 18 m, 2 wire layers, RM8/m",
        "Sebuah plot tanaman berbentuk segi empat sama bersisi 18 m dipagar menggunakan 2 lapis dawai berduri. Jika kos dawai ialah RM8 semeter, hitung jumlah kosnya.",
        "A square garden plot of side 18 m is fenced with 2 layers of barbed wire. If wire costs RM8 per metre, calculate the total cost.",
        ["RM1152", "RM576", "RM288", "RM144"],
        ["RM1152", "RM576", "RM288", "RM144"],
        0,
        "Perimeter = 4 × 18 = 72 m. 2 lapis dawai = 2 × 72 = 144 m. Jumlah kos = 144 × RM8 = RM1152.",
        "Perimeter = 4 × 18 = 72 m. 2 layers of wire = 2 × 72 = 144 m. Total cost = 144 × RM8 = RM1152.",
        "Kaedah 1: Kira Panjang Dawai → Darab Kos", "Method 1: Find Wire Length → Multiply Cost",
        [
            make_step(1, 1, "Perimeter = 4 × 18 = 72 m.", "Perimeter = 4 × 18 = 72 m.", d_q33, d_q33, "P = 72 m", "P = 72 m", "1 lapis", "1 layer"),
            make_step(1, 2, "2 lapis dawai = 2 × 72 = 144 m.", "2 layers of wire = 2 × 72 = 144 m.", d_q33, d_q33, "2 × 72 = 144 m", "2 × 72 = 144 m", "Jumlah dawai", "Total wire"),
            make_step(1, 3, "Kos = 144 × RM8 = RM1152.", "Cost = 144 × RM8 = RM1152.", d_q33, d_q33, "144 × 8 = RM1152", "144 × 8 = RM1152", "Darab RM8", "Multiply RM8"),
            make_step(1, 4, "Jumlah kos ialah RM1152.", "Total cost is RM1152.", d_q33, d_q33, "✓ RM1152", "✓ RM1152", "Disahkan", "Confirmed"),
        ],
        "Kaedah 2: Kos 1 Lapis → Darab 2 Lapis", "Method 2: Cost of 1 Layer → Multiply by 2",
        [
            make_step(2, 1, "Perimeter = 4 × 18 = 72 m.", "Perimeter = 4 × 18 = 72 m.", d_q33, d_q33, "P = 72 m", "P = 72 m", "Sekeliling", "Perimeter"),
            make_step(2, 2, "Kos 1 lapis = 72 × RM8 = RM576.", "Cost of 1 layer = 72 × RM8 = RM576.", d_q33, d_q33, "72 × 8 = RM576", "72 × 8 = RM576", "Satu pusingan", "One layer"),
            make_step(2, 3, "2 lapis = 2 × RM576 = RM1152.", "2 layers = 2 × RM576 = RM1152.", d_q33, d_q33, "2 × 576 = RM1152", "2 × 576 = RM1152", "Dua lapis", "Two layers"),
            make_step(2, 4, "Jawapannya RM1152.", "Answer is RM1152.", d_q33, d_q33, "✓ RM1152", "✓ RM1152", "Tepat", "Exact"),
        ]
    ))

    # 34 (hard, ansIdx 1)
    d_q34 = svg_lshape("20 m", "12 m", "8 m", "5 m", "12 m", "7 m")
    qs.append(make_q(
        "sm-f1-p10a-34", *L5, "hard",
        "Halaman bentuk-L: 20 m × 12 m, tiang setiap 4 m", "L-shaped yard: 20 m × 12 m, posts every 4 m",
        "Sebuah halaman bentuk-L berlebar penuh 20 m dan tinggi penuh 12 m hendak dipasangkan tiang lampu di sepanjang sempadan luarnya pada jarak sekata setiap 4 m. Berapakah bilangan tiang lampu yang diperlukan?",
        "An L-shaped courtyard with full width 20 m and full height 12 m is to have lamp posts placed along its outer boundary at equal intervals of 4 m. How many lamp posts are needed?",
        ["17", "16", "15", "8"],
        ["17", "16", "15", "8"],
        1,
        "Perimeter bentuk-L = 2(20 + 12) = 64 m. Kerana ini gelung tertutup (tiang pertama dan terakhir bertemu), bilangan tiang = 64 ÷ 4 = 16 tiang.",
        "L-shape perimeter = 2(20 + 12) = 64 m. Because it is a closed loop (first and last meet), posts = 64 ÷ 4 = 16 posts.",
        "Kaedah 1: Kira Perimeter Gelung Tertutup", "Method 1: Closed-Loop Perimeter",
        [
            make_step(1, 1, "Perimeter bentuk-L = 2(20 + 12) = 64 m.", "L-shape perimeter = 2(20 + 12) = 64 m.", d_q34, d_q34, "P = 64 m", "P = 64 m", "Lilitan luar", "Outer boundary"),
            make_step(1, 2, "Gelung tertutup: tidak perlu tambah 1.", "Closed loop: do NOT add 1.", d_q34, d_q34, "64 ÷ 4", "64 ÷ 4", "Bahagi jarak 4 m", "Divide by 4 m"),
            make_step(1, 3, "64 ÷ 4 = 16 tiang.", "64 ÷ 4 = 16 posts.", d_q34, d_q34, "16 tiang", "16 posts", "Hasil bahagi", "Quotient"),
            make_step(1, 4, "Bilangan tiang lampu ialah 16.", "Number of lamp posts is 16.", d_q34, d_q34, "✓ 16", "✓ 16", "Disahkan", "Confirmed"),
        ],
        "Kaedah 2: Bahagi Setiap Bahagian & Tolak Bertindih", "Method 2: Divide Segments & Subtract Corners",
        [
            make_step(2, 1, "Sisi: 20, 12, 8, 7, 12, 5 m (6 sisi).", "Sides: 20, 12, 8, 7, 12, 5 m (6 sides).", d_q34, d_q34, "64 m jumlah", "64 m total", "Semua selari", "All parallel"),
            make_step(2, 2, "Setiap selang 4 m mengambil 1 tiang.", "Each 4 m gap takes 1 post.", d_q34, d_q34, "16 selang 4 m", "16 gaps of 4 m", "Tiada baki", "No remainder"),
            make_step(2, 3, "Dalam gelung, bilangan tiang = bilangan selang = 16.", "In a loop, posts = gaps = 16.", d_q34, d_q34, "Tiang = 16", "Posts = 16", "Sama bilangan", "Equal count"),
            make_step(2, 4, "Jawapannya 16.", "Answer is 16.", d_q34, d_q34, "✓ 16", "✓ 16", "Tepat", "Exact"),
        ]
    ))

    # 35 (hard, ansIdx 2)
    d_q35 = svg_rect("18 m", "?", "Bajet RM600", "RM12/m")
    qs.append(make_q(
        "sm-f1-p10a-35", *L5, "hard",
        "Bajet RM600, kadar RM12/m, pintu 4 m, panjang 18 m", "Budget RM600, rate RM12/m, gate 4 m, length 18 m",
        "Zaki mempunyai bajet tepat RM600 untuk memagar taman segi empat tepat berpanjang 18 m dengan pintu pagar 4 m. Jika kos pagar ialah RM12 semeter, berapakah lebar maksimum taman itu?",
        "Zaki has an exact budget of RM600 to fence a rectangular garden 18 m long with a 4 m gate. If fencing costs RM12 per metre, what is the maximum width of the garden?",
        ["7 m", "11 m", "9 m", "25 m"],
        ["7 m", "11 m", "9 m", "25 m"],
        2,
        "Panjang pagar dibeli = 600 ÷ 12 = 50 m. Tambah balik ruang pintu 4 m → perimeter penuh = 54 m. Lebar = (54 ÷ 2) − 18 = 27 − 18 = 9 m.",
        "Fencing bought = 600 ÷ 12 = 50 m. Add back the 4 m gate → full perimeter = 54 m. Width = (54 ÷ 2) − 18 = 27 − 18 = 9 m.",
        "Kaedah 1: Kerja Songsang dari Bajet", "Method 1: Work Backwards from Budget",
        [
            make_step(1, 1, "Panjang pagar = RM600 ÷ RM12 = 50 m.", "Fence length = RM600 ÷ RM12 = 50 m.", d_q35, d_q35, "Pagar = 50 m", "Fence = 50 m", "Bahagi kadar", "Divide by rate"),
            make_step(1, 2, "Perimeter penuh = 50 + 4 (pintu) = 54 m.", "Full perimeter = 50 + 4 (gate) = 54 m.", d_q35, d_q35, "P = 54 m", "P = 54 m", "Tambah pintu", "Add gate back"),
            make_step(1, 3, "Lebar = (54 ÷ 2) − 18 = 27 − 18 = 9 m.", "Width = (54 ÷ 2) − 18 = 27 − 18 = 9 m.", d_q35, d_q35, "27 − 18 = 9 m", "27 − 18 = 9 m", "Separuh − panjang", "Half − length"),
            make_step(1, 4, "Lebar maksimum ialah 9 m.", "Maximum width is 9 m.", d_q35, d_q35, "✓ 9 m", "✓ 9 m", "Disahkan", "Confirmed"),
        ],
        "Kaedah 2: Persamaan Kos Pagar", "Method 2: Fencing Cost Equation",
        [
            make_step(2, 1, "Pagar = 2(18 + l) − 4 = 32 + 2l.", "Fence = 2(18 + w) − 4 = 32 + 2w.", d_q35, d_q35, "12(32 + 2l) = 600", "12(32 + 2w) = 600", "Bentukkan kos", "Set cost eqn"),
            make_step(2, 2, "Bahagi 12: 32 + 2l = 50.", "Divide by 12: 32 + 2w = 50.", d_q35, d_q35, "32 + 2l = 50", "32 + 2w = 50", "Permudah", "Simplify"),
            make_step(2, 3, "2l = 18 → l = 9 m.", "2w = 18 → w = 9 m.", d_q35, d_q35, "l = 9 m", "w = 9 m", "Selesai", "Solve"),
            make_step(2, 4, "Jawapannya 9 m.", "Answer is 9 m.", d_q35, d_q35, "✓ 9 m", "✓ 9 m", "Tepat", "Exact"),
        ]
    ))

    # 36 (hard, ansIdx 3)
    d_q36 = '<rect x="52" y="54" width="100" height="72" fill="#1d4ed8" fill-opacity="0.24" stroke="#38bdf8" stroke-width="2.2"/><text x="102" y="48" text-anchor="middle" font-family="JetBrains Mono, monospace" font-size="9" font-weight="700" fill="#fde68a">p = 12, l = 8</text><text x="102" y="92" text-anchor="middle" font-family="JetBrains Mono, monospace" font-size="9" font-weight="700" fill="#93c5fd">potong sudut 2×3</text>'
    qs.append(make_q(
        "sm-f1-p10a-36", *L5, "hard",
        "Kadbod 12 cm × 8 cm dipotong satu sudut 2 cm × 3 cm", "Card 12 cm × 8 cm with 2 cm × 3 cm corner cut",
        "Sekeping kadbod segi empat tepat berukuran 12 cm × 8 cm dipotong keluar satu sudutnya berukuran 2 cm × 3 cm. Berapakah perubahan pada perimeternya?",
        "A 12 cm × 8 cm rectangular card has a 2 cm × 3 cm piece cut out from one corner. How does its perimeter change?",
        ["Berkurang 10 cm", "Berkurang 5 cm", "Bertambah 5 cm", "Tidak berubah (kekal 40 cm)"],
        ["Decreases by 10 cm", "Decreases by 5 cm", "Increases by 5 cm", "Unchanged (remains 40 cm)"],
        3,
        "Memotong satu sudut segi empat tepat menggantikan 2 cm + 3 cm tepi asal dengan 2 cm + 3 cm tepi baharu di dalam, jadi perimeter kekal 2(12 + 8) = 40 cm.",
        "Cutting a corner replaces the original 2 cm + 3 cm outer edges with new 2 cm + 3 cm inner edges, so the perimeter stays 2(12 + 8) = 40 cm.",
        "Kaedah 1: Kira Sebelum & Selepas Potong", "Method 1: Calculate Before & After Cut",
        [
            make_step(1, 1, "Perimeter asal = 2(12 + 8) = 40 cm.", "Original perimeter = 2(12 + 8) = 40 cm.", d_q36, d_q36, "Asal = 40 cm", "Before = 40 cm", "Sebelum potong", "Before cut"),
            make_step(1, 2, "Sisi selepas potong: 12, 8, 9, 2, 3, 6.", "Sides after cut: 12, 8, 9, 2, 3, 6.", d_q36, d_q36, "12+8+9+2+3+6", "12+8+9+2+3+6", "Bentuk-L baharu", "New L-shape"),
            make_step(1, 3, "Jumlah baharu = 40 cm (tiada beza).", "New total = 40 cm (no difference).", d_q36, d_q36, "40 − 40 = 0", "40 − 40 = 0", "Sama nilai", "Same value"),
            make_step(1, 4, "Perimeter tidak berubah (kekal 40 cm).", "Perimeter is unchanged (remains 40 cm).", d_q36, d_q36, "✓ Kekal 40 cm", "✓ Unchanged 40 cm", "Disahkan", "Confirmed"),
        ],
        "Kaedah 2: Prinsip Tolak Keluar", "Method 2: Push-Out Principle",
        [
            make_step(2, 1, "Sudut hilang 2 cm & 3 cm di luar.", "Corner loses 2 cm & 3 cm outside.", d_q36, d_q36, "Hilang: 2 + 3", "Lost: 2 + 3", "Tepi lama", "Old edges"),
            make_step(2, 2, "Potongan wujudkan 2 cm & 3 cm di dalam.", "Cut creates 2 cm & 3 cm inside.", d_q36, d_q36, "Tambah: 2 + 3", "Gained: 2 + 3", "Tepi baharu", "New edges"),
            make_step(2, 3, "Hilang 5 cm, tambah 5 cm → perubahan sifar.", "Lose 5 cm, gain 5 cm → zero change.", d_q36, d_q36, "−5 + 5 = 0", "−5 + 5 = 0", "Saling mansuh", "Cancels out"),
            make_step(2, 4, "Jawapannya tidak berubah (kekal 40 cm).", "Answer is unchanged (remains 40 cm).", d_q36, d_q36, "✓ Kekal 40 cm", "✓ Unchanged 40 cm", "Tepat", "Exact"),
        ]
    ))

    return qs


def build_generators():
    gens = []

    # 1. gen-10a-segiempat-tepat (20 combos, answerIndex: 0)
    d_g1 = svg_rect("{{p}} cm", "{{l}} cm")
    gens.append({
        "id": "gen-10a-segiempat-tepat",
        "subtopic_id": "perimeter-bentuk-asas",
        "subtopic_label": {"bm": "Tangga 2: Perimeter Bentuk Asas & Poligon Sekata", "en": "Step 2: Basic Shapes & Regular Polygons"},
        "difficulty": "easy",
        "params": {
            "p": {"type": "pick", "values": [12, 15, 18, 21, 24]},
            "l": {"type": "pick", "values": [5, 7, 9, 10]},
            "sumPL": {"expr": "p + l"},
            "twoP": {"expr": "2 * p"},
            "twoL": {"expr": "2 * l"},
            "ans": {"expr": "2 * sumPL"},
            "d1": {"expr": "sumPL"},
            "d2": {"expr": "p * l"},
            "d3": {"expr": "twoP + l"}
        },
        "scratchEquation": {"bm": "Segi empat tepat: p = {{p}} cm, l = {{l}} cm", "en": "Rectangle: l = {{p}} cm, w = {{l}} cm"},
        "prompt": {
            "bm": "Hitung perimeter sebuah segi empat tepat yang mempunyai panjang {{p}} cm dan lebar {{l}} cm.",
            "en": "Calculate the perimeter of a rectangle with length {{p}} cm and width {{l}} cm."
        },
        "answer": "{{ans}} cm",
        "explain": {
            "bm": "Perimeter = 2({{p}} + {{l}}) = 2({{sumPL}}) = {{ans}} cm.",
            "en": "Perimeter = 2({{p}} + {{l}}) = 2({{sumPL}}) = {{ans}} cm."
        },
        "methods": {
            "m1": {
                "title": {"bm": "Kaedah 1: Rumus 2(p + l)", "en": "Method 1: Formula 2(l + w)"},
                "steps": [
                    make_step(1, 1, "Bentuk 2({{p}} + {{l}}).", "Set 2({{p}} + {{l}}).", d_g1, d_g1, "2({{p}} + {{l}})", "2({{p}} + {{l}})", "Rumus luar", "Outer formula"),
                    make_step(1, 2, "Tambah: {{p}} + {{l}} = {{sumPL}} cm.", "Add: {{p}} + {{l}} = {{sumPL}} cm.", d_g1, d_g1, "2 × {{sumPL}}", "2 × {{sumPL}}", "Separuh lilitan", "Half perimeter"),
                    make_step(1, 3, "Darab 2: 2 × {{sumPL}} = {{ans}} cm.", "Multiply by 2: 2 × {{sumPL}} = {{ans}} cm.", d_g1, d_g1, "{{ans}} cm", "{{ans}} cm", "Hasil darab", "Product"),
                    make_step(1, 4, "Perimeter ialah {{ans}} cm.", "Perimeter is {{ans}} cm.", d_g1, d_g1, "✓ {{ans}} cm", "✓ {{ans}} cm", "Disahkan", "Confirmed"),
                ]
            },
            "m2": {
                "title": {"bm": "Kaedah 2: Tambah Sisi Bertentangan", "en": "Method 2: Add Opposite Sides"},
                "steps": [
                    make_step(2, 1, "Dua panjang: {{p}} + {{p}} = {{twoP}} cm.", "Two lengths: {{p}} + {{p}} = {{twoP}} cm.", d_g1, d_g1, "2p = {{twoP}} cm", "2l = {{twoP}} cm", "Atas & bawah", "Top & bottom"),
                    make_step(2, 2, "Dua lebar: {{l}} + {{l}} = {{twoL}} cm.", "Two widths: {{l}} + {{l}} = {{twoL}} cm.", d_g1, d_g1, "2l = {{twoL}} cm", "2w = {{twoL}} cm", "Kiri & kanan", "Left & right"),
                    make_step(2, 3, "Tambah: {{twoP}} + {{twoL}} = {{ans}} cm.", "Add: {{twoP}} + {{twoL}} = {{ans}} cm.", d_g1, d_g1, "{{twoP}} + {{twoL}} = {{ans}}", "{{twoP}} + {{twoL}} = {{ans}}", "Jumlah 4 sisi", "Sum 4 sides"),
                    make_step(2, 4, "Jawapannya {{ans}} cm.", "Answer is {{ans}} cm.", d_g1, d_g1, "✓ {{ans}} cm", "✓ {{ans}} cm", "Tepat", "Exact"),
                ]
            }
        },
        "count": 2,
        "options": [
            {"bm": "{{ans}} cm", "en": "{{ans}} cm"},
            {"bm": "{{d1}} cm", "en": "{{d1}} cm"},
            {"bm": "{{d2}} cm", "en": "{{d2}} cm"},
            {"bm": "{{d3}} cm", "en": "{{d3}} cm"}
        ],
        "answerIndex": 0
    })

    # 2. gen-10a-poligon-sekata (25 combos, answerIndex: 1)
    d_g2 = svg_reg_poly("n = {{n}}", "s = {{s}} cm")
    gens.append({
        "id": "gen-10a-poligon-sekata",
        "subtopic_id": "perimeter-bentuk-asas",
        "subtopic_label": {"bm": "Tangga 2: Perimeter Bentuk Asas & Poligon Sekata", "en": "Step 2: Basic Shapes & Regular Polygons"},
        "difficulty": "easy",
        "params": {
            "n": {"type": "pick", "values": [5, 6, 7, 8, 9]},
            "s": {"type": "pick", "values": [4, 6, 7, 9, 11]},
            "ans": {"expr": "n * s"},
            "d1": {"expr": "(n - 1) * s"},
            "d2": {"expr": "(n + 1) * s"},
            "d3": {"expr": "n + s"}
        },
        "scratchEquation": {"bm": "Poligon sekata: {{n}} sisi, s = {{s}} cm", "en": "Regular polygon: {{n}} sides, s = {{s}} cm"},
        "prompt": {
            "bm": "Sebuah poligon sekata mempunyai {{n}} sisi yang sama panjang. Jika setiap sisi berukuran {{s}} cm, cari perimeternya.",
            "en": "A regular polygon has {{n}} equal sides. If each side measures {{s}} cm, find its perimeter."
        },
        "answer": "{{ans}} cm",
        "explain": {
            "bm": "Semua {{n}} sisi sama panjang: P = {{n}} × {{s}} = {{ans}} cm.",
            "en": "All {{n}} sides are equal: P = {{n}} × {{s}} = {{ans}} cm."
        },
        "methods": {
            "m1": {
                "title": {"bm": "Kaedah 1: Rumus P = n × s", "en": "Method 1: Formula P = n × s"},
                "steps": [
                    make_step(1, 1, "Bilangan sisi n = {{n}}, sisi s = {{s}} cm.", "Sides n = {{n}}, side s = {{s}} cm.", d_g2, d_g2, "P = {{n}} × {{s}}", "P = {{n}} × {{s}}", "Semua sisi sama", "All sides equal"),
                    make_step(1, 2, "Darabkan bilangan sisi dengan panjang sisi.", "Multiply side count by side length.", d_g2, d_g2, "{{n}} × {{s}}", "{{n}} × {{s}}", "Operasi darab", "Multiplication"),
                    make_step(1, 3, "{{n}} × {{s}} = {{ans}} cm.", "{{n}} × {{s}} = {{ans}} cm.", d_g2, d_g2, "{{ans}} cm", "{{ans}} cm", "Hasil darab", "Product"),
                    make_step(1, 4, "Perimeter ialah {{ans}} cm.", "Perimeter is {{ans}} cm.", d_g2, d_g2, "✓ {{ans}} cm", "✓ {{ans}} cm", "Disahkan", "Confirmed"),
                ]
            },
            "m2": {
                "title": {"bm": "Kaedah 2: Pecah kepada (n − 1) + 1", "en": "Method 2: Split into (n − 1) + 1"},
                "steps": [
                    make_step(2, 1, "Ambil ({{n}} − 1) sisi dahulu.", "Take ({{n}} − 1) sides first.", d_g2, d_g2, "{{d1}} cm", "{{d1}} cm", "Kurang 1 sisi", "One side less"),
                    make_step(2, 2, "Tambah 1 sisi terakhir ({{s}} cm).", "Add the last side ({{s}} cm).", d_g2, d_g2, "{{d1}} + {{s}}", "{{d1}} + {{s}}", "Lengkap {{n}} sisi", "All {{n}} sides"),
                    make_step(2, 3, "{{d1}} + {{s}} = {{ans}} cm.", "{{d1}} + {{s}} = {{ans}} cm.", d_g2, d_g2, "{{ans}} cm", "{{ans}} cm", "Jumlah akhir", "Final sum"),
                    make_step(2, 4, "Jawapannya {{ans}} cm.", "Answer is {{ans}} cm.", d_g2, d_g2, "✓ {{ans}} cm", "✓ {{ans}} cm", "Tepat", "Exact"),
                ]
            }
        },
        "count": 2,
        "options": [
            {"bm": "{{d1}} cm", "en": "{{d1}} cm"},
            {"bm": "{{ans}} cm", "en": "{{ans}} cm"},
            {"bm": "{{d2}} cm", "en": "{{d2}} cm"},
            {"bm": "{{d3}} cm", "en": "{{d3}} cm"}
        ],
        "answerIndex": 1
    })

    # 3. gen-10a-bentuk-l (64 combos, answerIndex: 2)
    d_g3_q = svg_lshape("{{w}} cm", "{{h}} cm", "{{a}} cm", "{{b}} cm", "?", "?")
    d_g3_a = svg_lshape("{{w}} cm", "{{h}} cm", "{{a}} cm", "{{b}} cm", "{{missH}} cm", "{{missV}} cm")
    gens.append({
        "id": "gen-10a-bentuk-l",
        "subtopic_id": "perimeter-bentuk-gabungan",
        "subtopic_label": {"bm": "Tangga 3: Perimeter Bentuk Gabungan", "en": "Step 3: Composite Shapes Perimeter"},
        "difficulty": "medium",
        "params": {
            "w": {"type": "pick", "values": [12, 14, 16, 18]},
            "h": {"type": "pick", "values": [10, 12, 14, 16]},
            "a": {"type": "pick", "values": [5, 7]},
            "b": {"type": "pick", "values": [4, 6]},
            "missH": {"expr": "w - a"},
            "missV": {"expr": "h - b"},
            "sumKnown": {"expr": "w + h + a + b"},
            "ans": {"expr": "2 * (w + h)"},
            "d1": {"expr": "sumKnown"},
            "d2": {"expr": "sumKnown + missH"},
            "d3": {"expr": "ans + a"}
        },
        "scratchEquation": {"bm": "Bentuk-L: tapak {{w}} cm, kiri {{h}} cm, atas {{a}} cm, kanan {{b}} cm", "en": "L-shape: base {{w}} cm, left {{h}} cm, top {{a}} cm, right {{b}} cm"},
        "prompt": {
            "bm": "Sebuah bentuk-L mempunyai tapak {{w}} cm, tinggi kiri {{h}} cm, sisi atas {{a}} cm, dan sisi kanan {{b}} cm. Hitung perimeternya.",
            "en": "An L-shape has a base of {{w}} cm, left height {{h}} cm, top edge {{a}} cm, and right edge {{b}} cm. Calculate its perimeter."
        },
        "answer": "{{ans}} cm",
        "explain": {
            "bm": "Sisi hilang mendatar = {{w}} − {{a}} = {{missH}} cm; menegak = {{h}} − {{b}} = {{missV}} cm. Jumlah = {{ans}} cm.",
            "en": "Missing horizontal = {{w}} − {{a}} = {{missH}} cm; vertical = {{h}} − {{b}} = {{missV}} cm. Total = {{ans}} cm."
        },
        "methods": {
            "m1": {
                "title": {"bm": "Kaedah 1: Cari Dua Sisi Hilang", "en": "Method 1: Find Both Missing Sides"},
                "steps": [
                    make_step(1, 1, "Sisi mendatar hilang = {{w}} − {{a}} = {{missH}}.", "Missing horizontal = {{w}} − {{a}} = {{missH}}.", d_g3_q, d_g3_q, "{{w}} − {{a}} = {{missH}} cm", "{{w}} − {{a}} = {{missH}} cm", "Tolak selari", "Subtract parallel"),
                    make_step(1, 2, "Sisi menegak hilang = {{h}} − {{b}} = {{missV}}.", "Missing vertical = {{h}} − {{b}} = {{missV}}.", d_g3_a, d_g3_a, "{{h}} − {{b}} = {{missV}} cm", "{{h}} − {{b}} = {{missV}} cm", "Lengkap 6 sisi", "All 6 sides"),
                    make_step(1, 3, "Tambah semua 6 sisi: jumlah = {{ans}} cm.", "Add all 6 sides: total = {{ans}} cm.", d_g3_a, d_g3_a, "Jumlah = {{ans}} cm", "Total = {{ans}} cm", "Sempadan luar", "Outer boundary"),
                    make_step(1, 4, "Perimeter ialah {{ans}} cm.", "Perimeter is {{ans}} cm.", d_g3_a, d_g3_a, "✓ {{ans}} cm", "✓ {{ans}} cm", "Disahkan", "Confirmed"),
                ]
            },
            "m2": {
                "title": {"bm": "Kaedah 2: Tolak Keluar ke Segi Empat", "en": "Method 2: Push-Out to Rectangle"},
                "steps": [
                    make_step(2, 1, "Dimensi penuh ialah {{w}} cm dan {{h}} cm.", "Full dimensions are {{w}} cm and {{h}} cm.", d_g3_q, d_g3_q, "2({{w}} + {{h}})", "2({{w}} + {{h}})", "Sifat bentuk-L", "L-shape rule"),
                    make_step(2, 2, "Tambah: {{w}} + {{h}}.", "Add: {{w}} + {{h}}.", d_g3_q, d_g3_q, "{{w}} + {{h}}", "{{w}} + {{h}}", "Separuh lilitan", "Half perimeter"),
                    make_step(2, 3, "Darab 2: 2({{w}} + {{h}}) = {{ans}} cm.", "Multiply by 2: 2({{w}} + {{h}}) = {{ans}} cm.", d_g3_a, d_g3_a, "{{ans}} cm", "{{ans}} cm", "Hasil darab", "Product"),
                    make_step(2, 4, "Jawapannya {{ans}} cm.", "Answer is {{ans}} cm.", d_g3_a, d_g3_a, "✓ {{ans}} cm", "✓ {{ans}} cm", "Tepat", "Exact"),
                ]
            }
        },
        "count": 2,
        "options": [
            {"bm": "{{d1}} cm", "en": "{{d1}} cm"},
            {"bm": "{{d2}} cm", "en": "{{d2}} cm"},
            {"bm": "{{ans}} cm", "en": "{{ans}} cm"},
            {"bm": "{{d3}} cm", "en": "{{d3}} cm"}
        ],
        "answerIndex": 2
    })

    # 4. gen-10a-cari-sisi (25 combos, answerIndex: 3)
    d_g4 = svg_rect("{{p}} cm", "?")
    gens.append({
        "id": "gen-10a-cari-sisi",
        "subtopic_id": "sisi-hilang-algebra-perimeter",
        "subtopic_label": {"bm": "Tangga 4: Sisi Hilang & Algebra Perimeter", "en": "Step 4: Missing Sides & Perimeter Algebra"},
        "difficulty": "medium",
        "params": {
            "p": {"type": "pick", "values": [9, 11, 13, 15, 17]},
            "ans": {"type": "pick", "values": [4, 5, 6, 7, 8]},
            "twoP": {"expr": "2 * p"},
            "halfP": {"expr": "p + ans"},
            "peri": {"expr": "2 * halfP"},
            "rem": {"expr": "peri - twoP"},
            "d1": {"expr": "peri - p"},
            "d2": {"expr": "rem"},
            "d3": {"expr": "ans + 2"}
        },
        "scratchEquation": {"bm": "Segi empat tepat: P = {{peri}} cm, panjang = {{p}} cm", "en": "Rectangle: P = {{peri}} cm, length = {{p}} cm"},
        "prompt": {
            "bm": "Perimeter sebuah segi empat tepat ialah {{peri}} cm. Jika panjangnya ialah {{p}} cm, cari lebarnya.",
            "en": "The perimeter of a rectangle is {{peri}} cm. If its length is {{p}} cm, find its width."
        },
        "answer": "{{ans}} cm",
        "explain": {
            "bm": "Separuh perimeter = {{peri}} ÷ 2 = {{halfP}} cm. Lebar = {{halfP}} − {{p}} = {{ans}} cm.",
            "en": "Half perimeter = {{peri}} ÷ 2 = {{halfP}} cm. Width = {{halfP}} − {{p}} = {{ans}} cm."
        },
        "methods": {
            "m1": {
                "title": {"bm": "Kaedah 1: Bahagi 2 Dahulu (P ÷ 2)", "en": "Method 1: Divide by 2 First (P ÷ 2)"},
                "steps": [
                    make_step(1, 1, "Bahagi perimeter dengan 2: {{peri}} ÷ 2 = {{halfP}}.", "Divide perimeter by 2: {{peri}} ÷ 2 = {{halfP}}.", d_g4, d_g4, "p + l = {{halfP}}", "l + w = {{halfP}}", "Separuh lilitan", "Half perimeter"),
                    make_step(1, 2, "Tolak panjang {{p}} cm.", "Subtract length {{p}} cm.", d_g4, d_g4, "{{halfP}} − {{p}}", "{{halfP}} − {{p}}", "Cari lebar", "Find width"),
                    make_step(1, 3, "{{halfP}} − {{p}} = {{ans}} cm.", "{{halfP}} − {{p}} = {{ans}} cm.", d_g4, d_g4, "{{ans}} cm", "{{ans}} cm", "Hasil tolak", "Difference"),
                    make_step(1, 4, "Lebar ialah {{ans}} cm.", "Width is {{ans}} cm.", d_g4, d_g4, "✓ {{ans}} cm", "✓ {{ans}} cm", "Disahkan", "Confirmed"),
                ]
            },
            "m2": {
                "title": {"bm": "Kaedah 2: Tolak 2 Panjang, Bahagi 2", "en": "Method 2: Subtract 2 Lengths, Divide by 2"},
                "steps": [
                    make_step(2, 1, "Dua panjang = 2 × {{p}} = {{twoP}} cm.", "Two lengths = 2 × {{p}} = {{twoP}} cm.", d_g4, d_g4, "2 × {{p}} = {{twoP}}", "2 × {{p}} = {{twoP}}", "Atas & bawah", "Top & bottom"),
                    make_step(2, 2, "Baki 2 lebar = {{peri}} − {{twoP}} = {{rem}} cm.", "Remaining 2 widths = {{peri}} − {{twoP}} = {{rem}} cm.", d_g4, d_g4, "2l = {{rem}} cm", "2w = {{rem}} cm", "Tolak {{twoP}}", "Subtract {{twoP}}"),
                    make_step(2, 3, "Bahagi 2: {{rem}} ÷ 2 = {{ans}} cm.", "Divide by 2: {{rem}} ÷ 2 = {{ans}} cm.", d_g4, d_g4, "{{ans}} cm", "{{ans}} cm", "Satu lebar", "One width"),
                    make_step(2, 4, "Jawapannya {{ans}} cm.", "Answer is {{ans}} cm.", d_g4, d_g4, "✓ {{ans}} cm", "✓ {{ans}} cm", "Tepat", "Exact"),
                ]
            }
        },
        "count": 2,
        "options": [
            {"bm": "{{d1}} cm", "en": "{{d1}} cm"},
            {"bm": "{{d2}} cm", "en": "{{d2}} cm"},
            {"bm": "{{d3}} cm", "en": "{{d3}} cm"},
            {"bm": "{{ans}} cm", "en": "{{ans}} cm"}
        ],
        "answerIndex": 3
    })

    # 5. gen-10a-pagar-kos (108 combos, answerIndex: 1)
    d_g5 = '<rect x="46" y="54" width="112" height="72" fill="#1d4ed8" fill-opacity="0.24" stroke="#38bdf8" stroke-width="2.2"/><line x1="88" y1="126" x2="116" y2="126" stroke="#0f172a" stroke-width="4"/><text x="102" y="48" text-anchor="middle" font-family="JetBrains Mono, monospace" font-size="9" font-weight="700" fill="#93c5fd">{{p}} m</text><text x="164" y="94" font-family="JetBrains Mono, monospace" font-size="9" font-weight="700" fill="#93c5fd">{{l}} m</text><text x="102" y="139" text-anchor="middle" font-family="JetBrains Mono, monospace" font-size="8.5" font-weight="700" fill="#fca5a5">pintu {{g}} m</text>'
    gens.append({
        "id": "gen-10a-pagar-kos",
        "subtopic_id": "anggaran-aplikasi-kbat-10a",
        "subtopic_label": {"bm": "Tangga 5: Anggaran Perimeter & Aplikasi KBAT", "en": "Step 5: Perimeter Estimation & HOTS Applications"},
        "difficulty": "hard",
        "params": {
            "p": {"type": "pick", "values": [14, 16, 18, 20]},
            "l": {"type": "pick", "values": [8, 10, 12]},
            "g": {"type": "pick", "values": [2, 3, 4]},
            "k": {"type": "pick", "values": [10, 12, 15]},
            "peri": {"expr": "2 * (p + l)"},
            "fenceLen": {"expr": "peri - g"},
            "ans": {"expr": "fenceLen * k"},
            "d1": {"expr": "peri * k"},
            "d2": {"expr": "(peri + g) * k"},
            "d3": {"expr": "fenceLen * (k - 2)"}
        },
        "scratchEquation": {"bm": "Taman {{p}} m × {{l}} m, pintu {{g}} m, kos RM{{k}}/m", "en": "Garden {{p}} m × {{l}} m, gate {{g}} m, cost RM{{k}}/m"},
        "prompt": {
            "bm": "Sebuah taman segi empat tepat berukuran {{p}} m × {{l}} m hendak dipagar sekeliling dengan meninggalkan pintu pagar selebar {{g}} m. Jika kos pagar ialah RM{{k}} semeter, hitung jumlah kosnya.",
            "en": "A rectangular garden measuring {{p}} m × {{l}} m is to be fenced around, leaving a {{g}} m opening for a gate. If fencing costs RM{{k}} per metre, calculate the total cost."
        },
        "answer": "RM{{ans}}",
        "explain": {
            "bm": "Perimeter = 2({{p}} + {{l}}) = {{peri}} m. Panjang pagar = {{peri}} − {{g}} = {{fenceLen}} m. Kos = {{fenceLen}} × RM{{k}} = RM{{ans}}.",
            "en": "Perimeter = 2({{p}} + {{l}}) = {{peri}} m. Fence length = {{peri}} − {{g}} = {{fenceLen}} m. Cost = {{fenceLen}} × RM{{k}} = RM{{ans}}."
        },
        "methods": {
            "m1": {
                "title": {"bm": "Kaedah 1: Cari Panjang Pagar → Darab Kos", "en": "Method 1: Find Fence Length → Multiply Cost"},
                "steps": [
                    make_step(1, 1, "Perimeter penuh = 2({{p}} + {{l}}) = {{peri}} m.", "Full perimeter = 2({{p}} + {{l}}) = {{peri}} m.", d_g5, d_g5, "P = {{peri}} m", "P = {{peri}} m", "Sekeliling taman", "Around garden"),
                    make_step(1, 2, "Tolak pintu pagar {{g}} m: {{peri}} − {{g}} = {{fenceLen}} m.", "Subtract {{g}} m gate: {{peri}} − {{g}} = {{fenceLen}} m.", d_g5, d_g5, "Pagar = {{fenceLen}} m", "Fence = {{fenceLen}} m", "Tanpa pintu", "Without gate"),
                    make_step(1, 3, "Kos = {{fenceLen}} × RM{{k}} = RM{{ans}}.", "Cost = {{fenceLen}} × RM{{k}} = RM{{ans}}.", d_g5, d_g5, "RM{{ans}}", "RM{{ans}}", "Darab kadar", "Multiply rate"),
                    make_step(1, 4, "Jumlah kos ialah RM{{ans}}.", "Total cost is RM{{ans}}.", d_g5, d_g5, "✓ RM{{ans}}", "✓ RM{{ans}}", "Disahkan", "Confirmed"),
                ]
            },
            "m2": {
                "title": {"bm": "Kaedah 2: Kos Penuh − Kos Pintu Pagar", "en": "Method 2: Full Cost − Gate Saving"},
                "steps": [
                    make_step(2, 1, "Perimeter penuh = {{peri}} m.", "Full perimeter = {{peri}} m.", d_g5, d_g5, "P = {{peri}} m", "P = {{peri}} m", "Lilitan penuh", "Full perimeter"),
                    make_step(2, 2, "Kos tanpa pintu = {{peri}} × RM{{k}} = RM{{d1}}.", "Cost without gate = {{peri}} × RM{{k}} = RM{{d1}}.", d_g5, d_g5, "Penuh = RM{{d1}}", "Full = RM{{d1}}", "Andaian penuh", "If no gate"),
                    make_step(2, 3, "Tolak kos ruang pintu ({{g}} × {{k}}): RM{{ans}}.", "Subtract gate saving ({{g}} × {{k}}): RM{{ans}}.", d_g5, d_g5, "RM{{ans}}", "RM{{ans}}", "Tolak pintu", "Minus gate"),
                    make_step(2, 4, "Jawapannya RM{{ans}}.", "Answer is RM{{ans}}.", d_g5, d_g5, "✓ RM{{ans}}", "✓ RM{{ans}}", "Tepat", "Exact"),
                ]
            }
        },
        "count": 2,
        "options": [
            {"bm": "RM{{d1}}", "en": "RM{{d1}}"},
            {"bm": "RM{{ans}}", "en": "RM{{ans}}"},
            {"bm": "RM{{d2}}", "en": "RM{{d2}}"},
            {"bm": "RM{{d3}}", "en": "RM{{d3}}"}
        ],
        "answerIndex": 1
    })

    return gens


def main():
    data = {
        "meta": {
            "id": "math-f1-bab10a-perimeter",
            "grade": {"bm": "Tingkatan 1", "en": "Form 1"},
            "subject": {"bm": "Matematik (KSSM)", "en": "Mathematics (KSSM)"},
            "chapterNo": "10A",
            "chapter": {"bm": "Bab 10A", "en": "Chapter 10A"},
            "chapterTitle": {"bm": "Perimeter", "en": "Perimeter"},
            "title": {"bm": "Perimeter", "en": "Perimeter"},
            "subtitle": {
                "bm": "Kuasai asas sempadan luar & unit, perimeter bentuk asas & poligon sekata, bentuk gabungan, sisi hilang algebra, anggaran grid & aplikasi pagar.",
                "en": "Master outer boundaries & units, basic shapes & regular polygons, composite shapes, missing sides & algebra, grid estimation & fencing problems."
            },
            "notes": build_notes(),
        },
        "questions": build_questions(),
        "generators": build_generators(),
    }

    OUT_PATH.parent.mkdir(parents=True, exist_ok=True)
    with OUT_PATH.open("w", encoding="utf-8", newline="\n") as f:
        json.dump(data, f, ensure_ascii=False, indent=2)
        f.write("\n")
    print(f"Wrote {OUT_PATH} ({len(data['questions'])} questions, {len(data['generators'])} generators)")


if __name__ == "__main__":
    main()
