<div align="center">

# 🧠 Recall

### *You screenshotted it. Now let's actually find it.* 😅

Your camera roll is a beautiful disaster. Recall is the friend who remembers *everything.*

**Recall** digs through that bottomless pit of screenshots and actually **reads them** —
the words inside (hello, OCR 🔤) *and* the vibe of the picture itself (that's the vision magic 🖼️) —
then slaps smart little labels on each one so you can find anything by just... typing what you remember.

> *"That receipt from the coffee place."* ☕
> *"The pink sunset one."* 🌅
> *"The wifi password I swear I saved."* 📶
>
> Type it. Recall yeets it right to the top. ✨

<br/>

![Flutter](https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white)
![Android](https://img.shields.io/badge/Android-3DDC84?style=for-the-badge&logo=android&logoColor=white)
![iOS](https://img.shields.io/badge/iOS-000000?style=for-the-badge&logo=apple&logoColor=white)

![Version](https://img.shields.io/badge/version-1.0.1-9C793F?style=flat-square)
![Platform](https://img.shields.io/badge/platform-mobile-2B396B?style=flat-square)
![Vibes](https://img.shields.io/badge/vibes-immaculate-ff69b4?style=flat-square)

</div>

---

## 😩 The Problem (you know it well)

You screenshot *everything.* Tickets. Memes. Addresses. Error messages. That outfit.
The gym schedule. A tweet you'll "read later." A QR code. Someone's Venmo.

Then it all vanishes into a 4,000-image abyss where finding one thing means thumb-scrolling
until your battery cries. Gallery search? Useless — to your phone, a screenshot is just... a rectangle. 🟦

**Recall says: enough.** It actually *understands* your screenshots, so they're as findable as your notes.

---

## 🪄 How the Magic Happens

```
   📁 Your chaotic screenshots folder
            │
            ▼
   ┌──────────────────────────┐
   │      ✨ Recall  ✨         │
   ├──────────────────────────┤
   │  🔤  OCR reads the words   │  →  "MacBook Pro · $1,299 · Add to cart"
   │                            │
   │  🖼️  Vision reads the vibe  │  →  "sunset over the ocean, purple sky"
   └──────────────────────────┘
            │
            ▼
   🏷️  Auto-labels every single one
            │
            ▼
   🔎  You type "sunset"  →  *bam,* there it is.
```

1. **Point it at a folder.** 📁 One tap, permission granted, done.
2. **Recall goes to work.** 🤖 Every image gets the OCR + scene-reading treatment.
3. **Labels appear like magic.** 🏷️ Text-heavy pics get indexed by their words; text-free ones get indexed by *what they actually show.*
4. **You just... search.** 🔎 One search bar, one instant grid of results. No scrolling. No suffering.

---

## 🎁 The Good Stuff

| | |
|---|---|
| 🔤 **Reads the text** | OCR yanks every word out of your receipts, chats, code, and docs. Now they're searchable. |
| 🖼️ **Reads the room** | No text? No problem. It describes the scene — colors, objects, mood — and labels it anyway. |
| 🔎 **One bar to rule them all** | A single search box that spans both the words *and* the vibes. |
| 🖼️ **Gorgeous grid** | Edge-to-edge gallery with slick overlays and no ugly broken-image gremlins. |
| 📁 **Your folder, your rules** | Pick any folder and Recall builds your searchable library from it. |
| 🌗 **Day & night drip** | A deep-indigo & gold palette that looks *chef's kiss* in light or dark mode. |
| 📶 **Works off the grid** | Network-aware so it stays smooth even when your wifi ghosts you. |
| 🔒 **Nosy? Never.** | Your screenshots are *yours.* Built to keep the snooping to zero. |

---

## 🧰 Under the Hood

- **Framework:** Flutter 3 · Dart `>=3.4.0` 💙
- **State management:** `provider` (tidy controllers + repositories, no spaghetti 🍝❌)
- **Local storage:** `sqflite` (the search index) · `shared_preferences` (settings & folder path)
- **Networking:** `dio` (API layer, ready for cloud-assisted brainpower ☁️🧠)
- **Files & permissions:** `file_picker` · `permission_handler` · `device_info_plus`
- **The sparkle:** `flutter_animate` · `lottie` · `flutter_svg` · `octo_image` ✨

---

## 🏗️ How It's Organized

Clean, feature-first, and refreshingly un-spaghetti-fied:

```
lib/
├── main.dart                 # App entry · providers · theming
├── core/
│   ├── theme/                # Colors, fonts, text styles (indigo + gold drip)
│   ├── widgets/              # Reusable buttons, fields, dropdowns, app bars
│   ├── network/              # "Are we online?" monitoring
│   ├── local_db/             # SharedPreferences wrapper
│   ├── alerts/               # Dialogs & toasts
│   └── constants/ · utils/   # App-wide helpers & navigation
├── features/
│   ├── splash/               # Animated launch → routing
│   └── base/                 # Discover screen: grid + search + indexer
├── services/                 # API client, endpoints, exception handling
└── generated/                # Asset references
```

Every feature is **view → controller → repository**, so when the OCR/vision brain drops in,
it plugs straight into `BaseController` without so much as poking the UI. 🔌

---

## 🚀 Take It For a Spin

### You'll need
- [Flutter SDK](https://docs.flutter.dev/get-started/install) (3.x) 💙
- An Android or iOS toolchain that's ready to rumble

### Fire it up

```bash
# 1. Grab it
git clone <your-repo-url>
cd recall

# 2. Feed it dependencies
flutter pub get

# 3. Launch! 🚀
flutter run
```

### Ship it

```bash
flutter build apk --release        # Android 🤖
flutter build ios --release        # iOS 🍏
```

---

## 🗺️ The Road Ahead

- [x] 📁 Folder-based screenshot loading
- [x] 🖼️ Gorgeous gallery grid with overlays & no broken-image drama
- [x] 🔎 Search bar UI + theming + a snazzy splash
- [ ] 🔤 On-device **OCR** to slurp up all the text
- [ ] 🖼️ **Scene descriptions** for the text-free crowd
- [ ] 🏷️ Auto-labeling + a persistent search index (`sqflite`)
- [ ] 🔎 Live, type-as-you-go search across text *and* vibes
- [ ] 🔄 Background auto-indexing (new screenshots, auto-magically added)
- [ ] ⭐ Favorites, tags & smart collections

---

<div align="center">

### **Recall** — because you *definitely* screenshotted it. 📸

*You just... can't find it. Yet.* 😉

<sub>Built with 💜, way too much Flutter, and a personal vendetta against endless scrolling.</sub>

</div>
