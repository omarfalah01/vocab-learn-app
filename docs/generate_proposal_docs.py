"""Generate project proposal (.docx) and UI/UX specification (.pdf)."""

from __future__ import annotations

from datetime import date
from pathlib import Path

from docx import Document
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.shared import Inches, Pt, RGBColor
from reportlab.lib import colors
from reportlab.lib.pagesizes import A4
from reportlab.lib.styles import ParagraphStyle, getSampleStyleSheet
from reportlab.lib.units import mm
from reportlab.pdfgen import canvas
from reportlab.platypus import Paragraph, SimpleDocTemplate, Spacer, Table, TableStyle

ROOT = Path(__file__).resolve().parent
DOCX_PATH = ROOT / "VocabLearn_Project_Proposal.docx"
PDF_PATH = ROOT / "VocabLearn_UI_UX_Specification.pdf"

BRAND = RGBColor(0x2B, 0xAE, 0x9E)
BRAND_HEX = "#2BAE9E"
ACCENT_HEX = "#168878"
BG_HEX = "#F5F8F7"


def add_heading(doc: Document, text: str, level: int = 1) -> None:
    p = doc.add_heading(text, level=level)
    for run in p.runs:
        run.font.color.rgb = BRAND


def add_bullet(doc: Document, text: str) -> None:
    doc.add_paragraph(text, style="List Bullet")


def build_proposal_docx() -> None:
    doc = Document()
    section = doc.sections[0]
    section.top_margin = Inches(0.9)
    section.bottom_margin = Inches(0.9)
    section.left_margin = Inches(1)
    section.right_margin = Inches(1)

    title = doc.add_paragraph()
    title.alignment = WD_ALIGN_PARAGRAPH.CENTER
    run = title.add_run("VocabLearn")
    run.bold = True
    run.font.size = Pt(28)
    run.font.color.rgb = BRAND

    subtitle = doc.add_paragraph()
    subtitle.alignment = WD_ALIGN_PARAGRAPH.CENTER
    sub_run = subtitle.add_run("Project Proposal — Kurdish Vocabulary Learning Platform")
    sub_run.font.size = Pt(14)
    sub_run.font.color.rgb = RGBColor(0x55, 0x55, 0x55)

    meta = doc.add_paragraph()
    meta.alignment = WD_ALIGN_PARAGRAPH.CENTER
    meta_run = meta.add_run(f"Prepared: {date.today():%B %d, %Y}\nAuthor: mohamedfalah3")
    meta_run.font.size = Pt(10)
    meta_run.font.color.rgb = RGBColor(0x88, 0x88, 0x88)

    doc.add_paragraph()

    add_heading(doc, "1. Executive Summary", 1)
    doc.add_paragraph(
        "VocabLearn is a mobile-first language learning application designed to teach "
        "English vocabulary with Sorani Kurdish translations through structured lessons, "
        "interactive exercises, spaced-repetition review, and gamified progress tracking. "
        "The platform combines a Flutter client, Node.js API, and PostgreSQL database to "
        "deliver a scalable learning experience suitable for CEFR-aligned curriculum paths."
    )

    add_heading(doc, "2. Problem Statement", 1)
    doc.add_paragraph(
        "Learners need more than static word lists. Effective vocabulary acquisition requires:"
    )
    for item in [
        "Context through video and audio exposure",
        "Active recall through varied exercise types",
        "Personalized review scheduling (spaced repetition)",
        "Clear progress signals (sections, levels, stars, XP, streaks)",
        "Culturally relevant Kurdish (Sorani) support with RTL text handling",
    ]:
        add_bullet(doc, item)

    add_heading(doc, "3. Project Objectives", 1)
    for item in [
        "Deliver a structured learning path organized by sections and levels",
        "Support 13+ exercise formats in a single lesson runner",
        "Reward performance with a 3-star rating system per level",
        "Provide a practice hub for review puzzles (meaning, translation, unscramble, true/false)",
        "Maintain learner motivation through XP, streaks, and visual progress",
        "Enable content management through backend-driven exercise data",
    ]:
        add_bullet(doc, item)

    add_heading(doc, "4. Target Users", 1)
    doc.add_paragraph(
        "Primary users are Kurdish-speaking learners studying English at beginner to intermediate "
        "levels (A1–C2 framework). Secondary users include educators or administrators who manage "
        "levels, words, and exercise content through the admin tooling."
    )

    add_heading(doc, "5. Current Product Scope", 1)

    add_heading(doc, "5.1 Home & Learning Path", 2)
    for item in [
        "Section-based course map with collapsible cards",
        "Zigzag level path with colorful unlocked nodes and lock states",
        "Continue-learning hero card with course stats (levels, stars, progress %)",
        "Best star rating displayed under each completed unlocked level",
    ]:
        add_bullet(doc, item)

    add_heading(doc, "5.2 Lesson Exercises", 2)
    for item in [
        "Watch (video intro) and Listen Word (audio intro) — non-scored",
        "Multiple choice: listen pick, listen understand, complete word, partial word",
        "Fill-in-the-blank and sentence blanks",
        "Arrange lines, arrange sentence, tap words order",
        "Missing letters and keyboard spelling",
        "Chat simulation with multi-step replies",
        "Wrong answers are re-queued with spaced retries within the session",
    ]:
        add_bullet(doc, item)

    add_heading(doc, "5.3 Star Rating System", 2)
    doc.add_paragraph(
        "Each level awards 0–3 stars based on accuracy (75%) and speed (25%). "
        "Only answerable exercises count toward the score; video/audio intro steps are excluded. "
        "Best star rating per level is saved in the database and never downgraded on replay."
    )
    table = doc.add_table(rows=4, cols=2)
    table.style = "Table Grid"
    rows = [
        ("Metric", "Rule"),
        ("Accuracy", "(correct first attempts / scored questions) × 100"),
        ("Speed", "<7s avg = 100, <10s = 80, else 40"),
        ("Stars", "≥85 = 3★, ≥60 = 2★, ≥1 = 1★"),
    ]
    for i, (a, b) in enumerate(rows):
        table.rows[i].cells[0].text = a
        table.rows[i].cells[1].text = b

    add_heading(doc, "5.4 Practice Hub", 2)
    for item in [
        "Meaning puzzle — pick correct English meaning",
        "Translation puzzle — pick Kurdish from English prompt",
        "Unscramble — rebuild the word",
        "True/False — verify Kurdish translation statements",
        "Shuffled answer options for fair placement",
    ]:
        add_bullet(doc, item)

    add_heading(doc, "5.5 Profile & Engagement", 2)
    for item in [
        "XP and daily streak tracking",
        "Light/dark theme support",
        "Custom bottom navigation icons",
        "Lesson completion screen with animated stars and score breakdown",
    ]:
        add_bullet(doc, item)

    add_heading(doc, "6. Technical Architecture", 1)
    arch = doc.add_table(rows=5, cols=2)
    arch.style = "Table Grid"
    arch_data = [
        ("Layer", "Technology"),
        ("Mobile", "Flutter 3, Riverpod, GoRouter, Dio"),
        ("API", "Node.js, Express, TypeScript, Zod"),
        ("Database", "PostgreSQL, Prisma ORM"),
        ("Auth", "JWT + bcrypt"),
    ]
    for i, (a, b) in enumerate(arch_data):
        arch.rows[i].cells[0].text = a
        arch.rows[i].cells[1].text = b

    doc.add_paragraph()
    add_heading(doc, "7. Data Model (Key Entities)", 1)
    for item in [
        "Section → contains ordered Levels",
        "Level → contains Words and Exercises",
        "Exercise → typed JSON payload (watch, fill_blanks, keyboard_spelling, etc.)",
        "UserProgress → SM-2 spaced repetition per word",
        "LevelStar → best stars + score per user per level",
    ]:
        add_bullet(doc, item)

    add_heading(doc, "8. UX Design Principles", 1)
    for item in [
        "Friendly, calm teal palette with soft hill background",
        "One primary action per screen (Continue / Check)",
        "Immediate feedback on exercises (correct/wrong states)",
        "Progress always visible (top bar, section bars, stars)",
        "Accessible touch targets on lesson path nodes",
        "Intro steps (video/audio) separated from scored questions",
    ]:
        add_bullet(doc, item)

    add_heading(doc, "9. Recommended Roadmap", 1)
    phases = [
        ("Phase 1 — Core MVP", "Auth, home path, exercises, level completion, stars"),
        ("Phase 2 — Practice+", "Review puzzles, admin content tools, analytics"),
        ("Phase 3 — Growth", "Push notifications, leaderboards, offline mode, iOS release"),
        ("Phase 4 — Scale", "Multi-dialect support, teacher dashboard, marketplace content"),
    ]
    for phase, desc in phases:
        p = doc.add_paragraph()
        p.add_run(f"{phase}: ").bold = True
        p.add_run(desc)

    add_heading(doc, "10. Success Metrics", 1)
    for item in [
        "Daily active learners and lesson completion rate",
        "Average stars per level and replay improvement",
        "Review session completion and retention (D1/D7)",
        "Time-on-task per exercise type",
        "Drop-off points in lesson runner",
    ]:
        add_bullet(doc, item)

    add_heading(doc, "11. Conclusion", 1)
    doc.add_paragraph(
        "VocabLearn combines structured curriculum design with modern mobile UX and robust "
        "backend architecture. The current build already supports a full lesson loop—from "
        "home path navigation through exercises, scoring, star persistence, and review practice. "
        "The proposed roadmap extends this foundation into a complete learning ecosystem."
    )

    doc.add_paragraph()
    footer = doc.add_paragraph("Repository: github.com/omarfalah01/vocab-learn-app")
    footer.alignment = WD_ALIGN_PARAGRAPH.CENTER
    for run in footer.runs:
        run.font.size = Pt(9)
        run.font.color.rgb = RGBColor(0x99, 0x99, 0x99)

    doc.save(DOCX_PATH)


def draw_phone_mock(c: canvas.Canvas, x: float, y: float, w: float, h: float, title: str) -> None:
    c.setStrokeColor(colors.HexColor("#D2E3DE"))
    c.setFillColor(colors.white)
    c.roundRect(x, y, w, h, 14, fill=1, stroke=1)
    c.setFillColor(colors.HexColor(BRAND_HEX))
    c.roundRect(x, y + h - 42, w, 42, 14, fill=1, stroke=0)
    c.setFillColor(colors.white)
    c.setFont("Helvetica-Bold", 9)
    c.drawString(x + 12, y + h - 26, title)
    c.setFillColor(colors.HexColor(BG_HEX))
    c.rect(x + 8, y + 8, w - 16, h - 58, fill=1, stroke=0)


def build_uiux_pdf() -> None:
    doc = SimpleDocTemplate(
        str(PDF_PATH),
        pagesize=A4,
        leftMargin=18 * mm,
        rightMargin=18 * mm,
        topMargin=16 * mm,
        bottomMargin=16 * mm,
        title="VocabLearn UI/UX Specification",
    )
    styles = getSampleStyleSheet()
    styles.add(ParagraphStyle(name="H1", parent=styles["Heading1"], textColor=colors.HexColor(BRAND_HEX), spaceAfter=10))
    styles.add(ParagraphStyle(name="H2", parent=styles["Heading2"], textColor=colors.HexColor(ACCENT_HEX), spaceAfter=8))
    styles.add(ParagraphStyle(name="Body", parent=styles["BodyText"], leading=14, spaceAfter=8))
    styles.add(ParagraphStyle(name="Small", parent=styles["BodyText"], fontSize=9, textColor=colors.grey))

    story = [
        Paragraph("VocabLearn UI/UX Specification", styles["H1"]),
        Paragraph(f"Version 1.0 · {date.today():%B %d, %Y}", styles["Small"]),
        Spacer(1, 8),
        Paragraph(
            "This document describes the visual language, screen inventory, interaction patterns, "
            "and component guidelines for the VocabLearn mobile application.",
            styles["Body"],
        ),
        Paragraph("Design Principles", styles["H2"]),
    ]
    for item in [
        "<b>Clarity first</b> — learners always know what to do next.",
        "<b>Encouraging tone</b> — stars, XP, and soft gradients reward progress.",
        "<b>Focused practice</b> — one exercise per screen with clear Check/Continue flow.",
        "<b>Cultural fit</b> — Kurdish (Sorani) text with RTL support where needed.",
        "<b>Consistency</b> — shared tokens: primary teal, rounded cards, pill buttons.",
    ]:
        story.append(Paragraph(f"• {item}", styles["Body"]))

    story += [
        Paragraph("Color System", styles["H2"]),
        Paragraph(
            "<b>Primary:</b> #2BAE9E · <b>Primary dark:</b> #168878 · "
            "<b>Background:</b> #F5F8F7 · <b>Star gold:</b> #FFC800 · "
            "<b>Success:</b> #3A9688 · <b>Surface:</b> #FFFFFF",
            styles["Body"],
        ),
        Paragraph("Typography", styles["H2"]),
        Paragraph(
            "Font family: <b>Inter</b> (Google Fonts). "
            "Headlines 20–24px bold, body 13–15px, labels 11px. "
            "Kurdish text uses dedicated RTL-aware widget.",
            styles["Body"],
        ),
        Paragraph("Screen Inventory", styles["H2"]),
    ]

    screens = [
        ("Home", "Hero + section cards + zigzag level path with stars"),
        ("Lesson Runner", "Progress bar, exercise view, check button, keyboard panel"),
        ("Lesson Complete", "Animated stars, score, XP, accuracy"),
        ("Practice Hub", "Puzzle type cards with custom illustrations"),
        ("Review Session", "Puzzle UI per type with feedback states"),
        ("Profile", "XP, streak, settings, theme toggle"),
        ("Auth", "Login/register unified card"),
    ]
    t = Table([["Screen", "Purpose"]] + screens, colWidths=[90, 360])
    t.setStyle(TableStyle([
        ("BACKGROUND", (0, 0), (-1, 0), colors.HexColor(BRAND_HEX)),
        ("TEXTCOLOR", (0, 0), (-1, 0), colors.white),
        ("FONTNAME", (0, 0), (-1, 0), "Helvetica-Bold"),
        ("GRID", (0, 0), (-1, -1), 0.5, colors.HexColor("#D2E3DE")),
        ("ROWBACKGROUNDS", (0, 1), (-1, -1), [colors.white, colors.HexColor("#F7FCFA")]),
        ("VALIGN", (0, 0), (-1, -1), "TOP"),
        ("LEFTPADDING", (0, 0), (-1, -1), 8),
        ("RIGHTPADDING", (0, 0), (-1, -1), 8),
        ("TOPPADDING", (0, 0), (-1, -1), 6),
        ("BOTTOMPADDING", (0, 0), (-1, -1), 6),
    ]))
    story += [t, Spacer(1, 12)]

    story += [
        Paragraph("Key User Flows", styles["H2"]),
        Paragraph("<b>1. Onboarding:</b> Register → Home → tap level → lesson", styles["Body"]),
        Paragraph("<b>2. Lesson loop:</b> Exercise → Check → feedback → Continue → complete → stars", styles["Body"]),
        Paragraph("<b>3. Review:</b> Practice tab → pick puzzle → session → return home", styles["Body"]),
        Paragraph("<b>4. Replay:</b> Replay level → stars only upgrade, never downgrade", styles["Body"]),
        Paragraph("Component Guidelines", styles["H2"]),
    ]
    components = [
        ("Level node", "72px circle, gradient fill, white code text, 3 stars below"),
        ("Section card", "Rounded XL, gradient surface, progress bar + % chip"),
        ("Exercise shell", "Scroll content + pinned bottom action + optional keyboard"),
        ("Choice pill", "Rounded option buttons with selected/correct/wrong states"),
        ("Star icon", "Custom star.png asset, gold tint when earned"),
        ("Bottom nav", "Custom PNG icons with active tint"),
    ]
    ct = Table([["Component", "Spec"]] + components, colWidths=[110, 340])
    ct.setStyle(TableStyle([
        ("BACKGROUND", (0, 0), (-1, 0), colors.HexColor(ACCENT_HEX)),
        ("TEXTCOLOR", (0, 0), (-1, 0), colors.white),
        ("GRID", (0, 0), (-1, -1), 0.5, colors.HexColor("#D2E3DE")),
        ("ROWBACKGROUNDS", (0, 1), (-1, -1), [colors.white, colors.HexColor("#F7FCFA")]),
        ("VALIGN", (0, 0), (-1, -1), "TOP"),
        ("LEFTPADDING", (0, 0), (-1, -1), 8),
        ("TOPPADDING", (0, 0), (-1, -1), 6),
        ("BOTTOMPADDING", (0, 0), (-1, -1), 6),
    ]))
    story += [ct, Spacer(1, 12)]

    story += [
        Paragraph("Accessibility & Responsiveness", styles["H2"]),
        Paragraph(
            "Minimum touch target 44×44px. Content max width constrained on tablet/desktop. "
            "Sufficient color contrast on primary buttons (white on teal). "
            "Safe area padding on notched devices.",
            styles["Body"],
        ),
        Paragraph("Figma Handoff Note", styles["H2"]),
        Paragraph(
            "A full interactive Figma file can be created from this spec with frames for "
            "Home, Lesson, Complete, Practice, and Profile at 390×844 (iPhone 14). "
            "Use design tokens above and export assets from flutter_app/assets/.",
            styles["Body"],
        ),
    ]

    doc.build(story)

    # Add wireframe page with simple mockups
    c = canvas.Canvas(str(PDF_PATH).replace(".pdf", "_wireframes.pdf"), pagesize=A4)
    w, h = A4
    c.setFont("Helvetica-Bold", 18)
    c.setFillColor(colors.HexColor(BRAND_HEX))
    c.drawString(30, h - 40, "VocabLearn — Wireframe Overview")
    c.setFont("Helvetica", 10)
    c.setFillColor(colors.black)
    c.drawString(30, h - 58, "High-level layout reference (not to scale)")

    mockups = [
        (30, h - 280, "Home"),
        (210, h - 280, "Lesson"),
        (30, h - 520, "Complete"),
        (210, h - 520, "Practice"),
    ]
    for x, y, title in mockups:
        draw_phone_mock(c, x, y, 150, 220, title)
        if title == "Home":
            c.setFillColor(colors.HexColor(BRAND_HEX))
            c.roundRect(x + 16, y + 150, 118, 48, 8, fill=1, stroke=0)
            c.setFillColor(colors.HexColor("#35C7B7"))
            c.circle(x + 55, y + 95, 18, fill=1, stroke=0)
            c.circle(x + 95, y + 55, 18, fill=1, stroke=0)
        elif title == "Lesson":
            c.setFillColor(colors.HexColor("#D2E3DE"))
            c.roundRect(x + 16, y + 130, 118, 10, 4, fill=1, stroke=0)
            c.setFillColor(colors.HexColor(BRAND_HEX))
            c.roundRect(x + 16, y + 24, 118, 34, 8, fill=1, stroke=0)
        elif title == "Complete":
            c.setFillColor(colors.HexColor("#FFC800"))
            for i, ox in enumerate([40, 65, 90]):
                c.circle(x + 16 + ox, y + 120, 8, fill=1, stroke=0)
        else:
            c.setFillColor(colors.white)
            c.roundRect(x + 16, y + 120, 118, 36, 8, fill=1, stroke=1)
            c.roundRect(x + 16, y + 70, 118, 36, 8, fill=1, stroke=1)

    c.setFont("Helvetica", 9)
    c.setFillColor(colors.grey)
    c.drawString(30, 30, "Generated from VocabLearn codebase · UI/UX wireframe supplement")
    c.save()

    # Merge wireframes into main PDF by renaming - actually user gets 2 PDFs or we append
    # Simpler: keep wireframes as separate file and mention both


def main() -> None:
    ROOT.mkdir(parents=True, exist_ok=True)
    build_proposal_docx()
    build_uiux_pdf()
    print(f"Created: {DOCX_PATH}")
    print(f"Created: {PDF_PATH}")
    print(f"Created: {PDF_PATH.with_name('VocabLearn_UI_UX_Specification_wireframes.pdf')}")


if __name__ == "__main__":
    main()
