const fs = require('fs');
const path = require('path');

function parseWords() {
    const rawPath = path.join(__dirname, 'raw_words.txt');
    if (!fs.existsSync(rawPath)) {
        console.error("raw_words.txt not found at " + rawPath);
        return;
    }

    const content = fs.readFileSync(rawPath, 'utf8');
    const lines = content.split(/\r?\n/);

    let currentCatId = null;
    const categoryWords = [];
    const generalWords = [];

    const categoryMap = {
        1: 11, // Daily Conversation -> New category 11
        2: 1,  // Personality & Emotions -> Existing category 1
        3: 9,  // Family & Relationships -> Existing category 9
        4: 12, // Education & Grammar -> New category 12
        5: 2,  // Office & Business -> Existing category 2
        6: 13, // Technology & Internet -> New category 13
        7: 3,  // Health & Body -> Existing category 3
        8: 14, // Fitness & Sports -> New category 14
        9: 4,  // Food & Restaurant -> Existing category 4
        10: 5, // Shopping & Supermarket -> Existing category 5
        11: "general" // ተጨማሪ የድርጊት ግሦች -> generalDictionary
    };

    // Regex to match: English (Phonetic) – Amharic
    const wordRegex = /^\s*([^\(]+)\s*\(([^)]+)\)\s*[-–—]\s*(.+)$/;

    for (let line of lines) {
        line = line.trim();
        if (!line) continue;

        // Check for category header
        const catHeaderMatch = line.match(/^(\d+)\.\s*(.+)$/);
        if (catHeaderMatch) {
            const catNum = parseInt(catHeaderMatch[1], 10);
            currentCatId = categoryMap[catNum];
            console.log(`Parsing Category ${catNum}: ${catHeaderMatch[2]} -> Target ID: ${currentCatId}`);
            continue;
        }

        // Match word entries
        const wordMatch = line.match(wordRegex);
        if (wordMatch) {
            let english = wordMatch[1].trim();
            let phonetic = wordMatch[2].trim();
            let amharic = wordMatch[3].trim();

            // Clean language leak keyboard typos
            if (english.includes("Madd") || english === "Maddን") {
                english = "Madden";
            }
            if (english === "Yawn" && amharic === "ማዛጋat") {
                amharic = "ማዛጋት";
            }

            // Escape single quotes
            const englishEscaped = english.replace(/'/g, "\\'");
            const amharicEscaped = amharic.replace(/'/g, "\\'");
            const phoneticEscaped = phonetic.replace(/'/g, "\\'");

            // Infer word type
            let wordType = (currentCatId === "general" || amharic.startsWith("መ")) ? "Verb" : "Noun";
            if ((currentCatId === 1 || currentCatId === 9) && !amharic.startsWith("መ")) {
                wordType = "Adjective";
            }

            const entry = {
                english: englishEscaped,
                amharic: amharicEscaped,
                wordType: wordType,
                phonetic: phoneticEscaped
            };

            if (currentCatId === "general") {
                generalWords.push(entry);
            } else if (currentCatId !== null && currentCatId !== undefined) {
                entry.categoryId = currentCatId;
                categoryWords.push(entry);
            }
        }
    }

    console.log(`\nSuccessfully parsed ${categoryWords.length} category words and ${generalWords.length} general actions!`);

    // Format category words Dart
    const catWordsDart = categoryWords.map(w => 
        `    {'english': '${w.english}', 'amharic': '${w.amharic}', 'word_type': '${w.wordType}', 'english_example': null, 'amharic_example': null, 'phonetic': '${w.phonetic}', 'category_id': ${w.categoryId}},`
    );

    // Format general words Dart
    const genWordsDart = generalWords.map(w => 
        `    {'english': '${w.english}', 'amharic': '${w.amharic}', 'word_type': '${w.wordType}', 'english_example': null, 'amharic_example': null, 'phonetic': '${w.phonetic}'},`
    );

    fs.writeFileSync(path.join(__dirname, 'parsed_category_words.dart'), catWordsDart.join('\n'), 'utf8');
    fs.writeFileSync(path.join(__dirname, 'parsed_general_words.dart'), genWordsDart.join('\n'), 'utf8');

    console.log("Dart snippets generated successfully!");
}

parseWords();
