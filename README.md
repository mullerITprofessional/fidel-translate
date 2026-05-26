# FidelTranslate 🇪🇹

FidelTranslate is a premium, feature-rich, **fully offline** Flutter-based mobile application designed for English-Amharic translation, dictionary lookup, vocabulary learning, and grammar education.

---

## ✨ Features
1. **Offline Dictionary**: Fast English-to-Amharic and Amharic-to-English lookups powered by SQLite indexes.
2. **Offline Hybrid Translation**: Supports direct phrasebook matching, word-by-word sentence segmentation, and Amharic morphological stem analysis.
3. **Vocabulary Categories**: Grouped phrases and terms for:
   * 🌟 Personality & Emotion (ስሜት እና ስብዕና)
   * 💼 Office & Work (ቢሮ እና ስራ)
   * 🏥 Hospital & Health (ሆስፒታል እና ጤና)
   * 🏨 Hotel & Dining (ሆቴል እና ምግብ)
   * 🛒 Shopping & Groceries (ግብይት እና ሱቅ)
4. **Offline Text-To-Speech (TTS)**: Clean audio pronunciation for both English and Amharic.
5. **Education Center**:
   * **Tenses (ጊዜያት)**: Formulations, explanations, and side-by-side conjugation tables.
   * **Grammar (ሰዋስው)**: Guides on SVO vs. SOV structures, pronoun shifts, and article suffixes.
6. **Glassmorphic UI**: Beautiful responsive design with custom light & dark modes.

---

## 🛠️ Getting Started & Installation

To run this application on your local machine:

1. **Restructure Workspace**:
   If this directory was initialized as a native Android project:
   ```bash
   # Re-generate Flutter platform binders (iOS, Android, macOS, Web, Windows)
   flutter create . --org com.fideltranslate.app
   ```

2. **Fetch Dependencies**:
   ```bash
   flutter pub get
   ```

3. **Run the Application**:
   Ensure you have a simulator/emulator open, then run:
   ```bash
   flutter run
   ```

---

## 🗣️ Enabling Offline Amharic Text-To-Speech (TTS)

Since the app is fully offline, the device relies on local text-to-speech voice packs. Most modern devices support Amharic (`am-ET`), but it might need to be downloaded in settings:

### On Android:
1. Open your phone's **Settings**.
2. Navigate to **System** -> **Languages & Input** -> **Text-to-Speech Output** (or search "Text-to-speech").
3. Click on the gear icon next to **Preferred Engine** (typically *Speech Services by Google*).
4. Tap **Install voice data**.
5. Find **Amharic (Ethiopia)** or **አማርኛ** and click **Download** to save the voice data for offline playback.

### On iOS (iPhone/iPad):
1. Open **Settings**.
2. Navigate to **Accessibility** -> **Spoken Content** -> **Voices**.
3. Select **Amharic** and download the voice model.

---

## 📁 Core Directory Map

```text
lib/
├── main.dart                   # Entry point, SharedPreferences & SQLite initialization
├── core/
│   ├── theme.dart              # Custom glassmorphic typography and light/dark configurations
│   └── tts_helper.dart         # Handles offline speech playback and language capability check
├── data/
│   ├── db_helper.dart          # Local SQLite initialization, seeding transaction, and query search
│   ├── seed_data.dart          # Static offline dictionary list, categories, and tenses
│   └── models/
│       ├── word_model.dart     # Dictionary word model mapper
│       ├── category_model.dart # Categories mapper
│       ├── tense_model.dart    # Tenses mapper
│       └── grammar_model.dart  # Grammar lessons mapper
└── presentation/
    ├── providers/
    │   └── app_provider.dart   # App state controller, search queries, and hybrid translator
    ├── widgets/
    │   ├── glass_container.dart# Reusable glassmorphism layout card
    │   └── word_card.dart      # Renders terms with action bars (Bookmark, Copy, Play Audio)
    └── screens/
        ├── home_screen.dart    # Main dashboard, search list & Word of the Day
        ├── translator_screen.dart # Interactive paragraph & phrase translator
        ├── categories_screen.dart # Topic list selector
        ├── category_detail_screen.dart # browses and plays category words
        ├── education_screen.dart # Tabbed interface for Tenses and Grammar
        └── favorites_screen.dart # Lists bookmarked terms
```
