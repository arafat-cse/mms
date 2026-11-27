# SmartMMS box: Hardware guide

Ki ki kinte hobe, kon tar shathe kon ta lagabe, ar step by step kivabe banabe.
Pin gulo [smartmms_box.ino](smartmms_box/smartmms_box.ino)-r shathe mile (`SLOT_LED_PINS`, `PIN_BUZZER` ...). Firmware upload ar website setup-er jonno [esp32.md](../esp32.md) dekho.

![Wiring diagram](images/wiring.png)

## Box ta kivabe kaj kore (ma-baba-r jonno)

**Prottek compartment-er nijer ekta LED ache.** Medicine khawar somoy hole **shudhu sei compartment-er LED jole** ar buzzer baje. Ma-baba ke kon medicine kokhon khabe ta mone rakhte hobe na, shudhu **jei khop-e alo jolche, sekhan theke medicine khabe**, tarpor **Confirm** button chapbe.

| Somoy (udahoron) | Ki jole | Ma-baba ki korbe |
|---|---|---|
| Sokal 8:00 | Compartment 1-er LED + beep | Compartment 1 theke medicine kheye Confirm |
| Dupur 2:00 | Compartment 2-er LED + beep | Compartment 2 theke kheye Confirm |
| Rat 10:00 | Compartment 3-er LED + beep | Compartment 3 theke kheye Confirm |
| Ek-i somoy 2 ta medicine | Duto compartment-er LED ek shathe | Duto khop thekei kheye ekbar Confirm |

- Confirm chaple LED nibhe jay, green LED jole, website-e "taken" dekhay.
- Kichu na korle LED jolte thake ar 5 second por por beep hoy. Somoy par hoye gele red LED jole ar website-e "missed" dekhay, tokhon apni bujhte parben.
- Kon compartment-e kon medicine thakbe ta website-e medicine add korar somoy compartment number diye thik koro. Box-e oi number-er LED-i jolbe.

**Tips:** LED ta compartment-er **bhetore ba thik shamne** lagao, jate jolle pura khop ta alo hoy. Boyoshko manush-er chokhe pore emon jaygay lagao. Box-e 4 ta compartment-er jonno 4 ta LED, 6 ta porjonto lagano jay.

---

## 1. Ki ki kinte hobe (shopping list)

### Box-er jonno (eigulo lagbei)

| # | Jinis | Koyta | Keno / note |
|---|---|---|---|
| 1 | **ESP32 DevKit V1, 30 pin (ESP32-WROOM-32)** | 1 | Box-er brain. **WROVER na**, WROOM nao (WROVER-e GPIO 16/17 kaj kore na) |
| 2 | **Micro-USB data cable** (board USB-C hole USB-C) | 1 | Upload + power. Shudhu charging cable hole computer board dekhbe na |
| 3 | **Holud (yellow) LED, 5mm** | 4 (max 6) | Prottek compartment-e ekta |
| 4 | **Green LED, 5mm** | 1 | "Taken" (confirm hoyeche) |
| 5 | **Red LED, 5mm** | 1 | "Missed" / temperature alarm |
| 6 | **220Ω resistor** (lal-lal-badami) | 6 (LED joto, totota) | Prottek LED-er shathe ekta. Kichu extra kinte paro |
| 7 | **Active buzzer, 3.3V–5V** | 1 | **Active** nao (power dilei baje). Passive buzzer ei code-e bajbe na |
| 8 | **Push button (tactile switch)** 12×12mm ba 6×6mm | 2 | Confirm, Snooze. Boro button hole bayoshko manush-er jonno shubidha |
| 9 | **5V 1A–2A phone charger** (USB adapter) | 1 | Box family-r basay chalate |

### Breadboard-e test korar jonno

| # | Jinis | Koyta | Note |
|---|---|---|---|
| 10 | Breadboard 830 point | **2** | ESP32 chowra, ek breadboard-e boshale dui pashe jayga thake na. Duto pashapashi jor koro |
| 11 | Jumper wire Male-Male | ~30 | Breadboard-e |
| 12 | Jumper wire Male-Female | ~10 | Dorkar hole ESP32-er pa theke shorashori |

### Optional (lagle)

| # | Jinis | Koyta | Note |
|---|---|---|---|
| 13 | DS18B20 temperature sensor (waterproof) | 1 | Insulin-er temperature dekhte |
| 14 | 4.7kΩ resistor (holud-begun-lal) | 1 | DS18B20-er shathe **lagbei** |
| 15 | 2 ta extra holud LED + 220Ω | 2 | Compartment 5, 6 lagle |
| 16 | S8050 / 2N2222 NPN transistor + 1kΩ resistor | 1 | Shudhu jodi buzzer khub aste baje (niche "Shomossa" dekho) |

### Final box banate

| # | Jinis | Note |
|---|---|---|
| 17 | Pill organizer box (4 khop) ba plastic project box | Compartment hishabe |
| 18 | Perfboard / veroboard (5×7 cm) | Breadboard-er bodle permanent solder |
| 19 | Female header pin (15 pin × 2) | ESP32 solder na kore khule felte parba |
| 20 | Soldering iron, solder wire, hookup wire | |
| 21 | Hot glue gun | LED/button box-e atkate |
| 22 | Multimeter (thakle bhalo) | Short circuit check |

---

## 2. Kon ta kothay lagabe (connection table)

**Niyom:** LED-er **lomba pa (+)** GPIO-te, **chhoto pa (−)** resistor hoye **GND**-e. Board-e "D18" lekha mane GPIO 18. GPIO 16/17 board-e **RX2 / TX2** naame lekha thake.

| Jinis | Ek pa jabe | Onno pa jabe |
|---|---|---|
| Compartment 1 LED (holud) | **GPIO 16** (RX2) | 220Ω → GND |
| Compartment 2 LED (holud) | **GPIO 17** (TX2) | 220Ω → GND |
| Compartment 3 LED (holud) | **GPIO 18** (D18) | 220Ω → GND |
| Compartment 4 LED (holud) | **GPIO 19** (D19) | 220Ω → GND |
| Compartment 5 LED (optional) | **GPIO 21** (D21) | 220Ω → GND |
| Compartment 6 LED (optional) | **GPIO 22** (D22) | 220Ω → GND |
| Green LED | **GPIO 27** (D27) | 220Ω → GND |
| Red LED | **GPIO 14** (D14) | 220Ω → GND |
| Buzzer **(+)** pa (lomba / "+" lekha) | **GPIO 23** (D23) | Buzzer (−) → GND |
| Confirm button | **GPIO 25** (D25) | GND |
| Snooze button | **GPIO 26** (D26) | GND |
| DS18B20 **holud** wire (DQ) | **GPIO 4** (D4) | — |
| DS18B20 **lal** wire (VDD) | **3V3** | — |
| DS18B20 **kalo** wire (GND) | **GND** | — |
| 4.7kΩ resistor | GPIO 4 (DQ) | 3V3 |

- Button-e alada resistor lagbe na, code-e `INPUT_PULLUP` on kora.
- Board-er neel LED (GPIO 2) nijer theke ache, offline hole blink kore. Kichu lagate hobe na.

---

## 3. Step by step

### Step 1 — Board check (kichu lagano-r age)
1. Arduino IDE ar ESP32 board install koro ([esp32.md section 3](../esp32.md#3-arduino-ide-setup-ekbar)).
2. ESP32 USB diye computer-e lagao. Board-er lal power LED jolbe.
3. Arduino IDE-te *Tools > Port*-e notun COM port asha uchit. **Na ashle** driver install koro: board-er USB chip-er pashe **CP2102** lekha hole "CP210x driver", **CH340** lekha hole "CH340 driver". Tarpor-o na ashle cable bodlao (charging-only cable).

### Step 2 — Breadboard ready koro
1. Duto breadboard pashapashi rakho, majher power rail ta (jeta dui breadboard-er majhe pore) khule felo jate ekta boro breadboard hoy.
2. ESP32 ke majhkhane boshao: ek line pa bam breadboard-e, arek line pa dan breadboard-e. Asthe chap diye boshao, pa bakabe na.
3. ESP32-er **GND** pin theke ekta wire breadboard-er **neel (−) rail**-e dao. Dui pasher − rail duto ekta wire diye jor koro. Eta-i "GND line", shob − ekhane jabe.

> **USB khule rekhe wiring koro.** Power on obosthay wire lagale short hote pare.

### Step 3 — Compartment LED (holud) lagao
Prottek LED-er jonno (1 theke 4):
1. LED breadboard-e boshao (dui pa alada row-te).
2. **Lomba pa**-r row theke jumper wire → ESP32-er pin (Compartment 1 = GPIO 16/RX2, 2 = GPIO 17/TX2, 3 = D18, 4 = D19).
3. **Chhoto pa**-r row theke 220Ω resistor → neel (−) rail.

### Step 4 — Green ar Red LED
Same niyom: Green-er lomba pa → **D27**, Red-er lomba pa → **D14**. Chhoto pa → 220Ω → − rail.

### Step 5 — Buzzer
Buzzer-er gaye **"+"** chinho dewa (ba lomba) pa → **D23**. Onno pa → − rail. Sticker thakle khule nio na, test-er por khule nio.

### Step 6 — Button duto
1. Button breadboard-er majher khaj-er upor boshao.
2. **Koni-koni (diagonal)** duto pa use koro: ek pa → **D25** (Confirm), onno pa → − rail.
3. Second button: ek pa → **D26** (Snooze), onno pa → − rail.

### Step 7 — DS18B20 (shudhu lagle)
1. Lal → **3V3**, kalo → − rail, holud → **D4**.
2. 4.7kΩ resistor-er ek pa holud wire-er row-te, onno pa 3V3-er row-te.
3. Code-e `#define USE_DS18B20 1` koro ar **OneWire** + **DallasTemperature** library install koro.

### Step 8 — Power dewar age check
- Diagram-er shathe prottek wire ekbar mile nao.
- Multimeter thakle: **3V3 ar GND-er majhe beep (short) jeno na hoy**.
- Kono LED-er pa resistor chhara shorashori GND-e jeno na thake.

### Step 9 — Hardware test sketch chalao
1. Arduino IDE-te [hw_test/hw_test.ino](hw_test/hw_test.ino) kholo, board = **ESP32 Dev Module**, Upload.
   (Upload "Connecting..." e atke thakle board-er **BOOT** button chepe dhoro jotokkhon na upload shuru hoy.)
2. Serial Monitor kholo, **115200** baud.
3. Dekho: Compartment 1 → 6, Green, Red LED **ekta ekta** jolche, tarpor buzzer beep.
4. Confirm chaple Serial-e "Confirm CHAPA" ashe ar green jole. Snooze chaple red jole.
5. Kono ta na hole niche "Shomossa" table dekho. Abar test korte Serial-e `t` likhe Enter.

### Step 10 — Asol firmware upload
[esp32.md](../esp32.md) section 3 ar 4 follow koro: `smartmms_box` folder kholo, Upload, tarpor Serial Monitor-e `wifi ...`, `server ...`, `token ...` dao. Boot-er shomoy shob compartment LED ekbar jole ar buzzer beep dey — mane hardware thik ache.

Website-e device page theke **Test box** chaple LED gulo ekta ekta kore jolbe.

### Step 11 — Final box banao
![Box layout](images/box-layout.png)

1. Breadboard-e shob kaj korle perfboard-e same circuit solder koro (ESP32 female header-e boshao).
2. Prottek compartment-er shamne futa kore holud LED lagao, hot glue diye atkao. **LED 1 = Compartment 1** (website-er compartment number-er shathe mil rakho).
3. Confirm (boro) ar Snooze button, green/red LED, buzzer shamner panel-e lagao.
4. ESP32-er USB port-er jonno box-er pashe ekta futa rakho, jate 5V charger lagano jay ar pore update dewa jay.
5. Box bondho korar age abar Step 9-er test ba website-er **Test box** chalao.

---

## 4. Shomossa hole

| Ki hocche | Ki korbe |
|---|---|
| Port dekhay na | Data cable? CP2102 / CH340 driver install? Onno USB port try koro |
| Upload-e "Failed to connect" | Upload chapar por **BOOT** button chepe dhoro |
| Ekta LED jole na | LED ulta (lomba pa GPIO-te?), resistor thik row-te?, onno LED diye try |
| Green LED khub aste jole | Kichu green LED-e 3.3V kom. 220Ω-er bodle **100Ω** dao |
| Shob LED jole na | GND wire − rail-e ache? Dui pasher − rail jora? |
| Buzzer baje na | **Active** buzzer to? "+" pa D23-e? Passive hole ekta active kino |
| Buzzer khub aste / board restart hoy | Transistor diye lagao: D23 → 1kΩ → transistor-er **B**, **E** → GND, **C** → buzzer (−), buzzer (+) → **VIN (5V)**. Code bodlate hobe na |
| Button chapar age-i "CHAPA" dekhay | Button-er pa vul jora (shob somoy connected pa duto). Koni-koni pa use koro |
| GPIO 16/17-er LED jole na | Board WROVER kina dekho (module-e lekha). WROVER hole onno pin-e niye code-e `SLOT_LED_PINS` bodlao |
| Temperature `-127` dekhay | 4.7kΩ pull-up nei ba holud wire D4-e na |

---

## 5. Shabdhan

- **5V kokhono 3V3 pin-e diyo na.** ESP32 nosto hoye jabe. Power shudhu USB diye.
- GPIO-te LED **resistor chhara** lagabe na.
- Wiring bodlanor age USB khulo.
- Basay deyar jonno bhalo manner 5V charger use koro, shosta charger-e board baar baar restart hote pare.

---

Diagram bodlate chaile [images/make_images.py](images/make_images.py) edit kore chalao: `python images/make_images.py images` (SVG banay; PNG-er jonno SVG Chrome-e khule screenshot).
