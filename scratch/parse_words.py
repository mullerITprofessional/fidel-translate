import re
import json

def parse_words():
    raw_path = "c:\\Users\\mulug\\AndroidStudioProjects\\FidelTranslate\\scratch\\raw_words.txt"
    with open(raw_path, 'r', encoding='utf-8') as f:
        lines = f.readlines()

    current_cat_id = None
    category_words = []
    general_words = []

    # Map headers to target category ID or "general"
    category_map = {
        1: 11, # Daily Conversation -> New category 11
        2: 1,  # Personality & Emotions -> Existing category 1
        3: 9,  # Family & Relationships -> Existing category 9
        4: 12, # Education & Grammar -> New category 12
        5: 2,  # Office & Business -> Existing category 2
        6: 13, # Technology & Internet -> New category 13
        7: 3,  # Health & Body -> Existing category 3
        8: 14, # Fitness & Sports -> New category 14
        9: 4,  # Food & Restaurant -> Existing category 4
        10: 5, # Shopping & Supermarket -> Existing category 5
        11: "general" # ተጨማሪ የድርጊት ግሦች -> generalDictionary
    }

    # Regex to match: English (Phonetic) - Amharic
    word_regex = re.compile(r"^\s*([^\(]+)\s*\(([^)]+)\)\s*[-–—]\s*(.+)$")

    for line in lines:
        line = line.strip()
        if not line:
            continue

        # Check for category header (e.g., "1. Daily Conversation (የዕለት ተዕለት ተግባቦት)")
        cat_header_match = re.match(r"^(\d+)\.\s*(.+)$", line)
        if cat_header_match:
            cat_num = int(cat_header_match.group(1))
            current_cat_id = category_map.get(cat_num)
            print(f"Parsing Category {cat_num}: {cat_header_match.group(2)} -> Target ID: {current_cat_id}")
            continue

        # Match word entries
        word_match = word_regex.match(line)
        if word_match:
            english = word_match.group(1).strip()
            phonetic = word_match.group(2).strip()
            amharic = word_match.group(3).strip()

            # Clean keyboard language leak typos
            if english == "Maddን" or english == "Madden" or "Madd" in english:
                english = "Madden"
            if english == "Yawn" and amharic == "ማዛጋat":
                amharic = "ማዛጋት"
            
            # Escape single quotes in strings for Dart compatibility
            english_escaped = english.replace("'", "\\'")
            amharic_escaped = amharic.replace("'", "\\'")
            phonetic_escaped = phonetic.replace("'", "\\'")

            # Guess word type based on category or prefix
            word_type = "Verb" if (current_cat_id == "general" or amharic.startswith("መ")) else "Noun"
            if current_cat_id in [1, 9] and not amharic.startswith("መ"):
                word_type = "Adjective"

            entry = {
                "english": english_escaped,
                "amharic": amharic_escaped,
                "word_type": word_type,
                "english_example": None,
                "amharic_example": None,
                "phonetic": phonetic_escaped
            }

            if current_cat_id == "general":
                general_words.append(entry)
            elif current_cat_id is not None:
                entry["category_id"] = current_cat_id
                category_words.append(entry)

    # Generate Dart code
    print(f"\nSuccessfully parsed {len(category_words)} category words and {len(general_words)} general action verbs!")

    # Format category words
    cat_words_dart = []
    for w in category_words:
        cat_words_dart.append(
            f"    {{'english': '{w['english']}', 'amharic': '{w['amharic']}', 'word_type': '{w['word_type']}', 'english_example': null, 'amharic_example': null, 'phonetic': '{w['phonetic']}', 'category_id': {w['category_id']}}},"
        )

    # Format general words
    gen_words_dart = []
    for w in general_words:
        gen_words_dart.append(
            f"    {{'english': '{w['english']}', 'amharic': '{w['amharic']}', 'word_type': '{w['word_type']}', 'english_example': null, 'amharic_example': null, 'phonetic': '{w['phonetic']}'}},"
        )

    # Write output files
    with open("c:\\Users\\mulug\\AndroidStudioProjects\\FidelTranslate\\scratch\\parsed_category_words.dart", 'w', encoding='utf-8') as out:
        out.write("\n".join(cat_words_dart))

    with open("c:\\Users\\mulug\\AndroidStudioProjects\\FidelTranslate\\scratch\\parsed_general_words.dart", 'w', encoding='utf-8') as out:
        out.write("\n".join(gen_words_dart))

    print("Output Dart snippets saved in scratch folder!")

if __name__ == "__main__":
    parse_words()
