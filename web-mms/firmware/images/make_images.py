"""Generate the SmartMMS wiring diagram and box layout as SVG."""
import sys

OUT_DIR = sys.argv[1]

W, H = 1200, 960
o = []
a = o.append

# ---------- colours ----------
BG = "#ffffff"
INK = "#1e293b"
MUTED = "#94a3b8"
GND = "#111827"
C_SLOT = "#d97706"
C_BUZ = "#7c3aed"
C_BTN = "#2563eb"
C_GRN = "#16a34a"
C_RED = "#dc2626"
C_TMP = "#0891b2"
C_3V3 = "#e11d48"
YEL = "#facc15"

FONT = "font-family='Segoe UI, Arial, sans-serif'"


def text(x, y, s, size=12, anchor="start", fill=INK, weight="normal", extra=""):
    a(f"<text x='{x}' y='{y}' font-size='{size}' text-anchor='{anchor}' fill='{fill}' "
      f"font-weight='{weight}' {FONT} {extra}>{s}</text>")


def line(pts, color, w=3, dash=False):
    d = " ".join(f"{x},{y}" for x, y in pts)
    da = " stroke-dasharray='8 6'" if dash else ""
    a(f"<polyline points='{d}' fill='none' stroke='{color}' stroke-width='{w}' "
      f"stroke-linejoin='round' stroke-linecap='round'{da}/>")


def dot(x, y, color=GND, r=5):
    a(f"<circle cx='{x}' cy='{y}' r='{r}' fill='{color}'/>")


def resistor_h(x1, x2, y, label, color):
    """Horizontal resistor body between x1 and x2."""
    a(f"<rect x='{x1}' y='{y-7}' width='{x2-x1}' height='14' rx='3' fill='#e7d3a8' stroke='#8a6d3b' stroke-width='1.5'/>")
    # colour bands (red-red-brown = 220 ohm)
    for i, c in enumerate(["#dc2626", "#dc2626", "#7c4a1e", "#c9a227"]):
        bx = x1 + 10 + i * 11 if i < 3 else x2 - 12
        a(f"<rect x='{bx}' y='{y-7}' width='4' height='14' fill='{c}'/>")
    text((x1 + x2) / 2, y - 11, label, 10, "middle", "#6b4f1d", "bold")


def led(x, y, fill, plus_left=True, faded=False):
    op = " opacity='0.45'" if faded else ""
    a(f"<g{op}>")
    a(f"<circle cx='{x}' cy='{y}' r='11' fill='{fill}' stroke='{INK}' stroke-width='1.5'/>")
    a(f"<circle cx='{x-3}' cy='{y-4}' r='3' fill='#ffffff' opacity='0.7'/>")
    px, mx = (x - 18, x + 18) if plus_left else (x + 18, x - 18)
    text(px, y - 9, "+", 12, "middle", C_RED, "bold")
    text(mx, y - 9, "−", 13, "middle", INK, "bold")
    a("</g>")


def button(x1, x2, y, color):
    """Push button symbol, terminals at x1 and x2 on the wire."""
    mid = (x1 + x2) / 2
    a(f"<circle cx='{x1}' cy='{y}' r='4' fill='#fff' stroke='{color}' stroke-width='2'/>")
    a(f"<circle cx='{x2}' cy='{y}' r='4' fill='#fff' stroke='{color}' stroke-width='2'/>")
    a(f"<line x1='{x1-4}' y1='{y-9}' x2='{x2+4}' y2='{y-9}' stroke='{color}' stroke-width='3' stroke-linecap='round'/>")
    a(f"<line x1='{mid}' y1='{y-9}' x2='{mid}' y2='{y-17}' stroke='{color}' stroke-width='3'/>")
    a(f"<line x1='{mid-9}' y1='{y-17}' x2='{mid+9}' y2='{y-17}' stroke='{color}' stroke-width='3' stroke-linecap='round'/>")


a(f"<svg xmlns='http://www.w3.org/2000/svg' width='{W}' height='{H}' viewBox='0 0 {W} {H}'>")
a(f"<rect width='{W}' height='{H}' fill='{BG}'/>")

# ---------- title ----------
text(600, 38, "SmartMMS Box — Wiring Diagram", 24, "middle", INK, "bold")
text(600, 62, "ESP32 DevKit V1 (30 pin, ESP32-WROOM-32)  •  Shob GND ek line-e  •  Board-e lekha \"D18\" mane GPIO 18", 13, "middle", "#475569")

# ---------- board ----------
BX1, BX2, BY1, BY2 = 470, 730, 112, 700
a(f"<rect x='{BX1}' y='{BY1}' width='{BX2-BX1}' height='{BY2-BY1}' rx='14' fill='#1e3a5f' stroke='#0f2340' stroke-width='3'/>")
# antenna + module
a(f"<rect x='530' y='124' width='140' height='34' rx='3' fill='#0f2340'/>")
a(f"<path d='M545 150 h18 v-16 h14 v16 h14 v-16 h14 v16 h14 v-16 h14 v16 h18' fill='none' stroke='#c9a227' stroke-width='3'/>")
a(f"<rect x='525' y='164' width='150' height='170' rx='4' fill='#c0c6ce' stroke='#8b939c' stroke-width='2'/>")
text(600, 240, "ESP32", 20, "middle", "#334155", "bold")
text(600, 262, "WROOM-32", 13, "middle", "#334155")
text(600, 380, "ESP32", 18, "middle", "#ffffff", "bold")
text(600, 402, "DevKit V1", 14, "middle", "#cbd5e1")
# EN / BOOT buttons + onboard LED
a("<rect x='520' y='600' width='26' height='20' rx='3' fill='#334155'/><circle cx='533' cy='610' r='6' fill='#111'/>")
a("<rect x='654' y='600' width='26' height='20' rx='3' fill='#334155'/><circle cx='667' cy='610' r='6' fill='#111'/>")
text(533, 636, "EN", 10, "middle", "#cbd5e1")
text(667, 636, "BOOT", 10, "middle", "#cbd5e1")
a("<circle cx='600' cy='560' r='7' fill='#3b82f6' stroke='#bfdbfe' stroke-width='2'/>")
text(600, 584, "neel LED (GPIO 2)", 10, "middle", "#bfdbfe")
# USB
a("<rect x='572' y='684' width='56' height='30' rx='4' fill='#9ca3af' stroke='#6b7280' stroke-width='2'/>")
text(600, 734, "USB (power + upload)", 11, "middle", "#475569")

LEFT = ["EN", "VP", "VN", "D34", "D35", "D32", "D33", "D25", "D26", "D27", "D14", "D12", "D13", "GND", "VIN"]
RIGHT = ["D23", "D22", "TX0", "RX0", "D21", "D19", "D18", "D5", "TX2", "RX2", "D4", "D2", "D15", "GND", "3V3"]
USED_L = {"D25", "D26", "D27", "D14", "GND"}
USED_R = {"D23", "D22", "D21", "D19", "D18", "TX2", "RX2", "D4", "3V3"}


def py(i):
    return 170 + i * 34


for i, n in enumerate(LEFT):
    y = py(i)
    used = n in USED_L
    dot(BX1, y, "#facc15" if used else "#9ca3af", 6)
    text(BX1 + 14, y + 4, n, 12, "start", "#fde047" if used else "#94a3b8", "bold" if used else "normal")
for i, n in enumerate(RIGHT):
    y = py(i)
    used = n in USED_R
    dot(BX2, y, "#facc15" if used else "#9ca3af", 6)
    text(BX2 - 14, y + 4, n, 12, "end", "#fde047" if used else "#94a3b8", "bold" if used else "normal")

# ---------- GND bus (U shape around the board) ----------
BUS_R, BUS_L, BUS_B = 1135, 65, 770
line([(BUS_R, 170), (BUS_R, BUS_B), (BUS_L, BUS_B), (BUS_L, 408)], GND, 5)
text(600, BUS_B + 20, "GND line  (breadboard-er neel / − rail)  — shob “−” ekhane", 13, "middle", GND, "bold")

# ---------- right side ----------
LED_X, R1, R2 = 880, 935, 995


def slot_row(i, label, gpio, dashed=False):
    y = py(i)
    col = C_SLOT
    line([(BX2, y), (LED_X - 11, y)], col, 3, dashed)
    text(BX2 + 16, y - 7, gpio, 11, "start", col, "bold")
    led(LED_X, y, YEL, True, dashed)
    line([(LED_X + 11, y), (R1, y)], GND, 2.5, dashed)
    resistor_h(R1, R2, y, "220Ω", col)
    line([(R2, y), (BUS_R, y)], GND, 2.5, dashed)
    text(R2 + 10, y - 7, label, 11, "start", INK if not dashed else MUTED, "bold")
    dot(BUS_R, y)


# buzzer
y = py(0)
line([(BX2, y), (886, y)], C_BUZ, 3)
text(BX2 + 16, y - 7, "GPIO 23", 11, "start", C_BUZ, "bold")
a(f"<circle cx='900' cy='{y}' r='15' fill='#111827' stroke='{C_BUZ}' stroke-width='2'/>")
a(f"<circle cx='900' cy='{y}' r='4' fill='#374151'/>")
text(880, y - 18, "+", 13, "middle", C_RED, "bold")
line([(915, y), (BUS_R, y)], GND, 2.5)
text(R2 + 10, y - 7, "Active buzzer", 11, "start", INK, "bold")
dot(BUS_R, y)

slot_row(1, "Comp. 6 (optional)", "GPIO 22", True)
slot_row(4, "Comp. 5 (optional)", "GPIO 21", True)
slot_row(5, "Compartment 4", "GPIO 19")
slot_row(6, "Compartment 3", "GPIO 18")
slot_row(8, "Compartment 2", "GPIO 17 (TX2)")
slot_row(9, "Compartment 1", "GPIO 16 (RX2)")

# DS18B20 (optional)
yd, y3 = py(10), py(14)
line([(BX2, yd), (840, yd), (840, 560), (905, 560)], C_TMP, 3, True)
text(BX2 + 16, yd - 7, "GPIO 4", 11, "start", C_TMP, "bold")
line([(BX2, y3), (870, y3), (870, 620), (905, 620)], C_3V3, 3, True)
text(BX2 + 16, y3 - 7, "3.3V", 11, "start", C_3V3, "bold")
# pull-up 4.7k vertical between DQ and VDD
line([(870, 560), (870, 570)], INK, 2)
a("<rect x='863' y='570' width='14' height='40' rx='3' fill='#e7d3a8' stroke='#8a6d3b' stroke-width='1.5'/>")
for i, c in enumerate(["#eab308", "#7c3aed", "#dc2626"]):
    a(f"<rect x='863' y='{576 + i*9}' width='14' height='4' fill='{c}'/>")
line([(870, 610), (870, 620)], INK, 2)
dot(870, 560, C_TMP, 4)
dot(870, 620, C_3V3, 4)
text(856, 594, "4.7kΩ", 11, "end", "#6b4f1d", "bold")
a("<rect x='905' y='540' width='110' height='100' rx='10' fill='#1f2937' stroke='#0f172a' stroke-width='2' stroke-dasharray='6 4'/>")
text(912, 564, "DQ", 11, "start", "#67e8f9", "bold")
text(912, 624, "VDD", 11, "start", "#fda4af", "bold")
text(1008, 594, "GND", 11, "end", "#e5e7eb", "bold")
text(948, 600, "DS18B20", 12, "middle", "#ffffff", "bold")
line([(1015, 590), (BUS_R, 590)], GND, 2.5, True)
dot(BUS_R, 590)
text(905, 530, "Temp sensor (optional)", 11, "start", C_TMP, "bold")
text(BX2 + 16, py(11) + 4, "← neel LED", 10, "start", MUTED)
text(BX2 + 16, py(13) + 4, "← eta-o GND (lagbe na)", 10, "start", MUTED)

# ---------- left side ----------
L_LED, LR1, LR2 = 320, 200, 260


def btn_row(i, label, gpio):
    y = py(i)
    line([(BX1, y), (300, y)], C_BTN, 3)
    text(BX1 - 16, y - 7, gpio, 11, "end", C_BTN, "bold")
    button(250, 300, y, C_BTN)
    line([(250, y), (BUS_L, y)], GND, 2.5)
    text(150, y - 7, label, 11, "middle", INK, "bold")
    dot(BUS_L, y)


def led_row_left(i, label, gpio, col, fill):
    y = py(i)
    line([(BX1, y), (L_LED + 11, y)], col, 3)
    text(BX1 - 16, y - 7, gpio, 11, "end", col, "bold")
    led(L_LED, y, fill, False)
    line([(L_LED - 11, y), (LR2, y)], GND, 2.5)
    resistor_h(LR1, LR2, y, "220Ω", col)
    line([(LR1, y), (BUS_L, y)], GND, 2.5)
    text(132, y - 7, label, 11, "middle", INK, "bold")
    dot(BUS_L, y)


btn_row(7, "Confirm button", "GPIO 25")
btn_row(8, "Snooze button", "GPIO 26")
led_row_left(9, "Green LED (taken)", "GPIO 27", C_GRN, "#22c55e")
led_row_left(10, "Red LED (missed)", "GPIO 14", C_RED, "#ef4444")
yg = py(13)
line([(BX1, yg), (BUS_L, yg)], GND, 5)
text(BX1 - 16, yg - 8, "GND", 12, "end", GND, "bold")
dot(BUS_L, yg, GND, 6)
text(BX1 - 16, py(14) + 4, "VIN = 5V (USB theke, kichu lagbe na) →", 10, "end", MUTED)

# ---------- pin summary box (top-left) ----------
a("<rect x='22' y='96' width='420' height='272' rx='10' fill='#f8fafc' stroke='#cbd5e1'/>")
text(40, 122, "Pin summary", 15, "start", INK, "bold")
rows = [
    ("GPIO 16 / 17 / 18 / 19", "Compartment LED 1 / 2 / 3 / 4", C_SLOT),
    ("GPIO 21 / 22", "Compartment LED 5 / 6 (lagle)", C_SLOT),
    ("GPIO 23", "Buzzer (+)", C_BUZ),
    ("GPIO 25", "Confirm button", C_BTN),
    ("GPIO 26", "Snooze button", C_BTN),
    ("GPIO 27", "Green LED", C_GRN),
    ("GPIO 14", "Red LED", C_RED),
    ("GPIO 4 + 3.3V", "DS18B20 (optional)", C_TMP),
    ("GND", "Shob “−”, button-er onno pa", GND),
]
for k, (p, d, c) in enumerate(rows):
    yy = 150 + k * 24
    a(f"<rect x='40' y='{yy-11}' width='12' height='12' rx='2' fill='{c}'/>")
    text(60, yy, p, 12, "start", c, "bold")
    text(225, yy, d, 12, "start", INK)

# ---------- legend ----------
LY = 820
a(f"<rect x='22' y='{LY}' width='1156' height='122' rx='10' fill='#f8fafc' stroke='#cbd5e1'/>")
text(40, LY + 26, "Kivabe porbe", 15, "start", INK, "bold")
# LED legend
lx = 40
a(f"<circle cx='{lx+20}' cy='{LY+60}' r='11' fill='{YEL}' stroke='{INK}' stroke-width='1.5'/>")
a(f"<line x1='{lx+14}' y1='{LY+71}' x2='{lx+14}' y2='{LY+100}' stroke='{INK}' stroke-width='2'/>")
a(f"<line x1='{lx+26}' y1='{LY+71}' x2='{lx+26}' y2='{LY+92}' stroke='{INK}' stroke-width='2'/>")
text(lx + 48, LY + 56, "LED: lomba pa = + (GPIO dik)", 12, "start", INK, "bold")
text(lx + 48, LY + 74, "chhoto pa = − (resistor hoye GND)", 12, "start", INK)
text(lx + 48, LY + 92, "LED-er gaye chapta dik = − pa", 12, "start", "#475569")
# resistor legend
rx = 330
resistor_h(rx, rx + 60, LY + 62, "", C_SLOT)
text(rx + 74, LY + 56, "220Ω = lal-lal-badami", 12, "start", INK, "bold")
text(rx + 74, LY + 74, "4.7kΩ = holud-begun-lal", 12, "start", INK)
text(rx + 74, LY + 92, "resistor-er ulta-palta nei", 12, "start", "#475569")
# button legend
bx = 640
button(bx, bx + 50, LY + 66, C_BTN)
text(bx + 66, LY + 56, "Button: ek pa GPIO, ek pa GND", 12, "start", INK, "bold")
text(bx + 66, LY + 74, "4 pa wala hole koni-koni (diagonal)", 12, "start", INK)
text(bx + 66, LY + 92, "duto pa use koro. Resistor lagbe na", 12, "start", "#475569")
# dashed legend
dx = 940
line([(dx, LY + 62), (dx + 50, LY + 62)], MUTED, 3, True)
text(dx + 62, LY + 56, "Dash line = optional", 12, "start", INK, "bold")
text(dx + 62, LY + 74, "lagle lagao, na hole bad", 12, "start", INK)
text(dx + 62, LY + 92, "(code bodlate hobe na)", 12, "start", "#475569")
text(600, LY + 114, "", 10, "middle")

a("</svg>")
with open(f"{OUT_DIR}/wiring.svg", "w", encoding="utf-8") as f:
    f.write("\n".join(o))

# =====================================================================
#  Box layout (front view)
# =====================================================================
o.clear()
W2, H2 = 1000, 650
a(f"<svg xmlns='http://www.w3.org/2000/svg' width='{W2}' height='{H2}' viewBox='0 0 {W2} {H2}'>")
a(f"<rect width='{W2}' height='{H2}' fill='{BG}'/>")
text(500, 38, "SmartMMS Box — Box-e kothay ki boshabe (upor theke dekha)", 22, "middle", INK, "bold")
text(500, 62, "Compartment number = website-er compartment number. LED 1 ke compartment 1-er shamne lagao.", 13, "middle", "#475569")

# outer box
a("<rect x='60' y='90' width='880' height='500' rx='22' fill='#f1f5f9' stroke='#334155' stroke-width='4'/>")
names = ["Morning", "Noon", "Evening", "Night"]
cw = 200
for k in range(4):
    x = 90 + k * (cw + 10)
    a(f"<rect x='{x}' y='120' width='{cw}' height='220' rx='12' fill='#ffffff' stroke='#64748b' stroke-width='3'/>")
    text(x + cw / 2, 200, f"Compartment {k+1}", 17, "middle", INK, "bold")
    text(x + cw / 2, 224, f"(jemon: {names[k]})", 13, "middle", "#64748b")
    # pills
    for j, c in enumerate(["#fca5a5", "#93c5fd", "#fde68a"]):
        a(f"<ellipse cx='{x + 60 + j*40}' cy='270' rx='14' ry='8' fill='{c}' stroke='#94a3b8'/>")
    # LED at the front edge
    a(f"<circle cx='{x + cw/2}' cy='318' r='11' fill='{YEL}' stroke='{INK}' stroke-width='1.5'/>")
    a(f"<circle cx='{x + cw/2 - 3}' cy='314' r='3' fill='#fff' opacity='0.7'/>")
    text(x + cw / 2, 150, f"LED {k+1} → GPIO {[16,17,18,19][k]}", 12, "middle", C_SLOT, "bold")

# control panel
a("<rect x='90' y='360' width='830' height='200' rx='14' fill='#e2e8f0' stroke='#64748b' stroke-width='2'/>")
text(110, 388, "Control panel (shamner dik)", 14, "start", INK, "bold")
# confirm
a(f"<circle cx='230' cy='470' r='40' fill='#22c55e' stroke='#15803d' stroke-width='4'/>")
text(230, 476, "CONFIRM", 13, "middle", "#ffffff", "bold")
text(230, 535, "GPIO 25 (boro button)", 12, "middle", C_BTN, "bold")
# snooze
a(f"<circle cx='400' cy='470' r='32' fill='#3b82f6' stroke='#1d4ed8' stroke-width='4'/>")
text(400, 476, "SNOOZE", 12, "middle", "#ffffff", "bold")
text(400, 535, "GPIO 26", 12, "middle", C_BTN, "bold")
# green / red
a(f"<circle cx='540' cy='460' r='13' fill='#22c55e' stroke='{INK}' stroke-width='1.5'/>")
text(540, 495, "Green", 12, "middle", C_GRN, "bold")
text(540, 512, "GPIO 27", 11, "middle", C_GRN)
a(f"<circle cx='620' cy='460' r='13' fill='#ef4444' stroke='{INK}' stroke-width='1.5'/>")
text(620, 495, "Red", 12, "middle", C_RED, "bold")
text(620, 512, "GPIO 14", 11, "middle", C_RED)
# buzzer grille
a(f"<circle cx='740' cy='460' r='30' fill='#111827'/>")
for rr in (8, 16, 24):
    a(f"<circle cx='740' cy='460' r='{rr}' fill='none' stroke='#4b5563' stroke-width='2'/>")
text(740, 512, "Buzzer (GPIO 23)", 12, "middle", C_BUZ, "bold")
# usb
a("<rect x='835' y='445' width='70' height='30' rx='5' fill='#9ca3af' stroke='#475569' stroke-width='2'/>")
text(870, 465, "USB 5V", 11, "middle", INK, "bold")
text(870, 500, "pasher dik-e", 11, "middle", "#475569")
text(870, 516, "phone charger", 11, "middle", "#475569")
# ESP32 inside
text(500, 612, "ESP32 + perfboard box-er bhetore (control panel-er niche) thakbe.", 12, "middle", "#1e3a5f", "bold")
text(500, 630, "Temp sensor (DS18B20) lagale insulin rakhar jaygay / fridge-e rakho, tar wire box-e ashbe.", 12, "middle", "#475569")
a("</svg>")
with open(f"{OUT_DIR}/box-layout.svg", "w", encoding="utf-8") as f:
    f.write("\n".join(o))
print("ok")
