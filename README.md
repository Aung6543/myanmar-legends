# Myanmar Legends (မြန်မာလဂျန့်စ်) — Godot 4 3v3 MOBA

Godot **4.3+** အတွက် ကိုယ်ပိုင် **မြန်မာဇာတ်ကောင် Hero ၁၅ ကောင်** ပါဝင်တဲ့ **3v3 Mini-MOBA** ဂိမ်း Project ဖြစ်ပါတယ်။

## ပါဝင်သည့် Feature များ
- **Hero ၁၅ ကောင် (မြန်မာဇာတ်ကောင်များ)**: Fighter, Tank, Marksman, Assassin, Mage, Support အမျိုးအစားစုံ + Passive + Skill 1 / Skill 2 / Ultimate
  1. ကျန်စစ်သား (Kyansittha) — Fighter
  2. ဘုရင့်နောင် (Bayinnaung) — Fighter
  3. မဟာဗန္ဓုလ (Maha Bandula) — Tank
  4. အနော်ရထာ (Anawrahta) — Tank
  5. ပျူစောထီး (Pyusawhti) — Marksman
  6. ရှင်စောပု (Shin Sawbu) — Support
  7. ဇော်ဂျီ (Zawgyi) — Assassin
  8. ဘီလူးမင်း (Bilu Min) — Tank
  9. နဂါးမင်းသမီး (Naga Princess) — Mage
  10. ကျားဖြူသခင် (White Tiger Lord) — Assassin
  11. ရွှေဖျင်းကြီး (Shwe Hpyin Gyi) — Marksman
  12. ရွှေဖျင်းလေး (Shwe Hpyin Lay) — Assassin
  13. မင်းသမီးမေတ္တာ (Metta Princess) — Support
  14. ဂမ္ဘီရဆရာ (Gambira Sayar) — Mage
  15. လှံရှည်သခင် (Hlan Shay Thakhin) — Fighter
- **3v3 Battlefield (မြန်မာ့ဟန် Map)**: အဓိကလမ်းမကြီး (Bagan stone lane)၊ ဧရာဝတီမြစ်နှင့် ကျွန်းသစ်တံတား၊ ကြာပန်း၊ မီးအိမ်များ၊ အပြင်/အတွင်း တာဝါ ၂ လုံးစီနှင့် Base (Nexus)
- **Minion Waves & Jungle Camps**: ၁၆ စက္ကန့်တစ်ကြိမ် ထွက်တဲ့ တပ်သား/လေးသည် လှိုင်းများ + ရွှေနဂါး (ATK Buff) နှင့် ကျောက်စိမ်းဘီလူး (HP Regen Buff)
- **Item Shop (6 Items)**: ပုဂံဓားရှည်၊ ရွှေစည်းခုံဒိုင်း၊ နဂါးခြေနင်း၊ ကြာပန်းအဆောင်၊ ရွှေသရဖူ၊ မိုးကြိုးလှံ
- **PC + Mobile Controls**:
  - PC: `WASD` / Arrow Keys (ရွှေ့ရန်), `Space` (Basic Attack), `Q` (Skill 1), `E` (Skill 2), `R` (Ultimate)
  - Mobile / Mouse: Virtual Joystick + Attack/Skill ခလုတ်များ
- **Procedural Audio + Voice Hooks**: အသံဖိုင်မလိုဘဲ တန်းမြည်တဲ့ SFX + နောက်ပိုင်း မြန်မာစကားသံ `.ogg`/`.wav` ထည့်နိုင်တဲ့ `assets/audio/voices/` hook

## ဖွင့်နည်း (How to Run)
1. **Godot 4.3+** (Standard version) ကို ဖွင့်ပါ။
2. **Import** ကို နှိပ်ပြီး `myanmar_legends/project.godot` ကို ရွေးပါ။
3. **Play (F5)** ကို နှိပ်ပြီး Hero ၁၅ ကောင်ထဲက ကြိုက်ရာ ရွေးကာ ကစားနိုင်ပါတယ်။

> **မှတ်ချက် (မြန်မာဖောင့်)**: ဂိမ်းထဲက မြန်မာစာတွေ ပိုလှပပြီး တိကျစွာ ပေါ်ဖို့ Godot Project Settings (`gui/theme/custom_font`) မှာ **Noto Sans Myanmar** သို့မဟုတ် **Pyidaungsu** `.ttf` ဖောင့်ကို ထည့်သုံးနိုင်ပါတယ်။
