const fs = require('fs');
const path = require('path');

function cleanWord(english, phonetic, amharic) {
    let eng = english.trim();
    let phon = phonetic.trim();
    let amh = amharic.trim();

    // Standard Spelling and Typo Fixes
    if (eng === "Maddን" || eng === "Madden" || eng.includes("Madd")) {
        eng = "Madden";
        phon = "ማድን";
    }
    if (eng === "Yawn" && amh === "ማዛጋat") {
        amh = "ማዛጋት";
    }
    if (eng === "Lodg") {
        eng = "Lodge";
    }
    if (eng === "Crayone") {
        eng = "Crayon";
    }
    if (phon === "طلاው" || phon.includes("طلا")) {
        phon = "ግሎው";
    }
    if (eng === "Bully") {
        amh = "ማንገላታት / ማስፈራራት";
    }
    if (phon === "ኔስተ") {
        phon = "ኔስት";
    }
    if (amh.includes("(ክክፍል)")) {
        amh = amh.replace("(ክክፍል)", "(ክፍል)");
    }
    if (amh === "መገኘት (ክክፍል)") {
        amh = "መገኘት (ክፍል)";
    }

    // Batch 3 Specific Typo Fixes
    if (eng === "Guid") {
        eng = "Guide";
    }
    if (phon.includes("ፈር瞬")) {
        phon = "ፈርስት";
    }
    if (phon === "精密") {
        phon = "ቫልዩ";
    }
    if (phon.includes("ቶው瞬")) {
        phon = "ቶው瞬"; // Fallback to ቶውስት handled below
    }
    if (phon === "ቶው瞬" || phon.includes("ቶው瞬")) {
        phon = "ቶውስት";
    }
    if (phon === "ፔይንT") {
        phon = "ፔይንት";
    }
    if (phon === "ዳይሉትን") {
        phon = "ዳይሉት";
    }
    if (eng === "Think" && phon === "ዚንክ") {
        phon = "ሲንክ";
    }

    // Batch 4 Specific Typo Fixes
    if (phon === "照准") {
        phon = "ቫሊዴት";
    }
    if (phon === "ቦስተ" || phon === "ቦስተ") {
        phon = "ቦስት";
    }
    if (phon.includes("ሮው瞬")) {
        phon = "ሮውስት";
    }

    // Escape single quotes for Dart strings
    eng = eng.replace(/'/g, "\\'");
    phon = phon.replace(/'/g, "\\'");
    amh = amh.replace(/'/g, "\\'");

    return { eng, phon, amh };
}

function parseFile(fileName, batchNumber) {
    const rawPath = path.join(__dirname, fileName);
    if (!fs.existsSync(rawPath)) {
        console.error(`${fileName} not found!`);
        return [];
    }

    const content = fs.readFileSync(rawPath, 'utf8');
    const lines = content.split(/\r?\n/);

    const categoryMap1 = {
        1: 11, // Daily Conversation -> Category 11
        2: 1,  // Personality & Emotions -> Category 1
        3: 9,  // Family & Relationships -> Category 9
        4: 12, // Education & Grammar -> Category 12
        5: 2,  // Office & Business -> Category 2
        6: 13, // Technology & Internet -> Category 13
        7: 3,  // Health & Body -> Category 3
        8: 14, // Fitness & Sports -> Category 14
        9: 4,  // Food & Restaurant -> Category 4
        10: 5, // Shopping & Supermarket -> Category 5
        11: "general" // ተጨማሪ የድርጊት ግሦች -> generalDictionary
    };

    const categoryMap2 = {
        1: 7,  // Clothing & Fashion -> Category 7
        2: 15, // Home & Furniture -> Category 15
        3: 6,  // Travel & Hotel -> Category 6 (Travel & Directions)
        4: 6,  // Transportation & Directions -> Category 6 (Travel & Directions)
        5: 16, // Weather & Nature -> Category 16
        6: 17, // Animals & Agriculture -> Category 17
        7: 18, // Religion & Culture -> Category 18
        8: 19, // Government & Law -> Category 19
        9: 20, // Safety & Emergency -> Category 20
        10: 21 // Kids & School -> Category 21
    };

    const categoryMap3 = {
        1: 22, // Colors & Numbers -> Category 22
        2: 23, // Time & Calendar -> Category 23
        3: 24, // Music & Entertainment -> Category 24
        4: 25, // Art & Creativity -> Category 25
        5: 26, // Science & Engineering -> Category 26
        6: 27, // Jobs & Careers -> Category 27
        7: 28, // Communication & Social Media -> Category 28
        8: 29, // Idioms & Proverbs -> Category 29
        9: 30, // Holidays & Festivals -> Category 30
        10: 31 // Airport & Immigration -> Category 31
    };

    const categoryMap4 = {
        11: 32, // Mobile Phones & Telecom -> Category 32
        12: 33, // Motivation & Leadership -> Category 33
        13: 34, // Banking & Finance -> Category 34
        14: 35, // Ethiopian Traditional Foods -> Category 35
        15: 36  // Ethiopian Culture -> Category 36
    };

    let categoryMap;
    if (batchNumber === 1) categoryMap = categoryMap1;
    else if (batchNumber === 2) categoryMap = categoryMap2;
    else if (batchNumber === 3) categoryMap = categoryMap3;
    else categoryMap = categoryMap4;

    let currentCatId = null;
    const results = [];

    const wordRegex = /^\s*([^\(]+)\s*\(([^)]+)\)\s*[-–—]\s*(.+)$/;

    for (let line of lines) {
        line = line.trim();
        if (!line) continue;

        // Check for category header
        const catHeaderMatch = line.match(/^(\d+)\.\s*(.+)$/);
        if (catHeaderMatch) {
            const catNum = parseInt(catHeaderMatch[1], 10);
            currentCatId = categoryMap[catNum];
            console.log(`[${fileName}] Header match: Category ${catNum} -> Target ID: ${currentCatId}`);
            continue;
        }

        // Match word entries
        const wordMatch = line.match(wordRegex);
        if (wordMatch) {
            const rawEng = wordMatch[1].trim();
            const rawPhon = wordMatch[2].trim();
            const rawAmh = wordMatch[3].trim();

            const cleaned = cleanWord(rawEng, rawPhon, rawAmh);

            // Infer word type
            let wordType = (currentCatId === "general" || cleaned.amh.startsWith("መ") || cleaned.amh.startsWith("ማ")) ? "Verb" : "Noun";
            if ((currentCatId === 1 || currentCatId === 9) && !cleaned.amh.startsWith("መ") && !cleaned.amh.startsWith("ማ")) {
                wordType = "Adjective";
            }

            results.push({
                english: cleaned.eng,
                amharic: cleaned.amh,
                word_type: wordType,
                phonetic: cleaned.phon,
                category_id: currentCatId
            });
        }
    }

    return results;
}

function processAll() {
    const batch1 = parseFile('raw_words.txt', 1);
    const batch2 = parseFile('raw_words_2.txt', 2);
    const batch3 = parseFile('raw_words_3.txt', 3);
    const batch4 = parseFile('raw_words_4.txt', 4);

    const allWords = [...batch1, ...batch2, ...batch3, ...batch4];
    const categoryWords = [];
    const generalWords = [];

    for (let w of allWords) {
        if (w.category_id === "general") {
            generalWords.push(w);
        } else {
            categoryWords.push(w);
        }
    }

    console.log(`\nAggregated Total Words Parsed: ${allWords.length}`);
    console.log(`Category words: ${categoryWords.length}`);
    console.log(`General words: ${generalWords.length}`);

    // Format to Dart snippets
    const catWordsDart = categoryWords.map(w => 
        `    {'english': '${w.english}', 'amharic': '${w.amharic}', 'word_type': '${w.word_type}', 'english_example': null, 'amharic_example': null, 'phonetic': '${w.phonetic}', 'category_id': ${w.category_id}},`
    );

    const genWordsDart = generalWords.map(w => 
        `    {'english': '${w.english}', 'amharic': '${w.amharic}', 'word_type': '${w.word_type}', 'english_example': null, 'amharic_example': null, 'phonetic': '${w.phonetic}'},`
    );

    fs.writeFileSync(path.join(__dirname, 'all_category_words.dart'), catWordsDart.join('\n'), 'utf8');
    fs.writeFileSync(path.join(__dirname, 'all_general_words.dart'), genWordsDart.join('\n'), 'utf8');

    console.log("Dart snippets generated successfully in scratch/all_category_words.dart and scratch/all_general_words.dart!");
}

processAll();
