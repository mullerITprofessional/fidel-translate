const fs = require('fs');
const path = require('path');

const seedDataPath = path.join(__dirname, '../lib/data/seed_data.dart');
const allCatWordsPath = path.join(__dirname, 'all_category_words.dart');
const allGenWordsPath = path.join(__dirname, 'all_general_words.dart');

if (!fs.existsSync(seedDataPath)) {
    console.error("seed_data.dart not found!");
    process.exit(1);
}

let seedData = fs.readFileSync(seedDataPath, 'utf8');

// Normalize line endings to \n to avoid Windows CRLF mismatches
seedData = seedData.replace(/\r\n/g, '\n');

// Prepare the new categories (IDs 11 to 36)
const newCategories = `    {
      'id': 11,
      'name_en': 'Daily Conversation',
      'name_am': 'የዕለት ተዕለት ተግባቦት',
      'icon_name': 'chat',
    },
    {
      'id': 12,
      'name_en': 'Education & Grammar',
      'name_am': 'ትምህርት እና ሰዋስው',
      'icon_name': 'school',
    },
    {
      'id': 13,
      'name_en': 'Technology & Internet',
      'name_am': 'ቴክኖሎጂ እና ኢንተርኔት',
      'icon_name': 'computer',
    },
    {
      'id': 14,
      'name_en': 'Fitness & Sports',
      'name_am': 'የአካል ብቃት እና ስፖርት',
      'icon_name': 'fitness_center',
    },
    {
      'id': 15,
      'name_en': 'Home & Furniture',
      'name_am': 'ቤት እና የቤት ዕቃዎች',
      'icon_name': 'home',
    },
    {
      'id': 16,
      'name_en': 'Weather & Nature',
      'name_am': 'አየር ንብረት እና ተፈጥሮ',
      'icon_name': 'wb_sunny',
    },
    {
      'id': 17,
      'name_en': 'Animals & Agriculture',
      'name_am': 'እንስሳት እና ግብርና',
      'icon_name': 'pets',
    },
    {
      'id': 18,
      'name_en': 'Religion & Culture',
      'name_am': 'ሃይማኖት እና ባህል',
      'icon_name': 'church',
    },
    {
      'id': 19,
      'name_en': 'Government & Law',
      'name_am': 'መንግሥት እና ሕግ',
      'icon_name': 'gavel',
    },
    {
      'id': 20,
      'name_en': 'Safety & Emergency',
      'name_am': 'ደኅንነት እና ድንገተኛ አደጋ',
      'icon_name': 'warning',
    },
    {
      'id': 21,
      'name_en': 'Kids & School',
      'name_am': 'ልጆች እና ትምህርት ቤት',
      'icon_name': 'child_care',
    },
    {
      'id': 22,
      'name_en': 'Colors & Numbers',
      'name_am': 'ቀለማት እና ቁጥሮች',
      'icon_name': 'palette',
    },
    {
      'id': 23,
      'name_en': 'Time & Calendar',
      'name_am': 'ጊዜ እና የቀን መቁጠሪያ',
      'icon_name': 'today',
    },
    {
      'id': 24,
      'name_en': 'Music & Entertainment',
      'name_am': 'ሙዚቃ እና መዝናኛ',
      'icon_name': 'music_note',
    },
    {
      'id': 25,
      'name_en': 'Art & Creativity',
      'name_am': 'ጥበብ እና ፈጠራ',
      'icon_name': 'brush',
    },
    {
      'id': 26,
      'name_en': 'Science & Engineering',
      'name_am': 'ሳይንስ እና ምህንድስና',
      'icon_name': 'science',
    },
    {
      'id': 27,
      'name_en': 'Jobs & Careers',
      'name_am': 'ሥራ እና የሙያ መስኮች',
      'icon_name': 'work',
    },
    {
      'id': 28,
      'name_en': 'Communication & Social Media',
      'name_am': 'ኮሙኒኬሽን እና ማኅበራዊ ሚዲያ',
      'icon_name': 'forum',
    },
    {
      'id': 29,
      'name_en': 'Idioms & Proverbs',
      'name_am': 'ፈሊጣዊ አባባሎች እና ምሳሌያዊ አነጋገሮች',
      'icon_name': 'menu_book',
    },
    {
      'id': 30,
      'name_en': 'Holidays & Festivals',
      'name_am': 'በዓላት እና ፌስቲቫሎች',
      'icon_name': 'celebration',
    },
    {
      'id': 31,
      'name_en': 'Airport & Immigration',
      'name_am': 'አውሮፕላን ማረፊያ እና ኢሚግሬሽን',
      'icon_name': 'flight_takeoff',
    },
    {
      'id': 32,
      'name_en': 'Mobile Phones & Telecom',
      'name_am': 'ሞባይል ስልኮች እና ቴሌኮም',
      'icon_name': 'phone_android',
    },
    {
      'id': 33,
      'name_en': 'Motivation & Leadership',
      'name_am': 'ተነሳሽነት እና መሪነት',
      'icon_name': 'leaderboard',
    },
    {
      'id': 34,
      'name_en': 'Banking & Finance',
      'name_am': 'ባንክ እና ፋይናንስ',
      'icon_name': 'account_balance',
    },
    {
      'id': 35,
      'name_en': 'Ethiopian Traditional Foods',
      'name_am': 'የኢትዮጵያ ባህላዊ ምግቦች',
      'icon_name': 'restaurant',
    },
    {
      'id': 36,
      'name_en': 'Ethiopian Culture',
      'name_am': 'የኢትዮጵያ ባህል',
      'icon_name': 'people',
    },`;

// Insert the new categories inside `categories = [...]`
const cat10Target = `      'icon_name': 'monetization_on',
    },`;

if (!seedData.includes(cat10Target)) {
    console.error("Could not find monetization_on category inside seed_data.dart!");
    process.exit(1);
}

seedData = seedData.replace(cat10Target, `${cat10Target}\n${newCategories}`);
console.log("Categories 11 to 36 injected successfully!");

// 2. Read category words
const catWordsContent = fs.readFileSync(allCatWordsPath, 'utf8').replace(/\r\n/g, '\n');

// Insert them at the end of categoryWords array
const categoryWordsEndTarget = `    {'english': 'Diversification', 'amharic': 'የገቢ ምንጭን ማብዛት', 'word_type': 'Noun', 'english_example': 'Economic diversification.', 'amharic_example': 'የኢኮኖሚ ገቢ ምንጮችን ማብዛት።', 'phonetic': 'ዳይቨርሲፊኬሽን', 'category_id': 10},
  ];`;

if (!seedData.includes(categoryWordsEndTarget)) {
    console.error("Could not find the end of categoryWords in seed_data.dart!");
    process.exit(1);
}

seedData = seedData.replace(
    categoryWordsEndTarget,
    `    {'english': 'Diversification', 'amharic': 'የገቢ ምንጭን ማብዛት', 'word_type': 'Noun', 'english_example': 'Economic diversification.', 'amharic_example': 'የኢኮኖሚ ገቢ ምንጮችን ማብዛት።', 'phonetic': 'ዳይቨርሲፊኬሽን', 'category_id': 10},\n\n    // --- DYNAMICALLY INJECTED BATCHES ---\n${catWordsContent}\n  ];`
);
console.log("Category words injected successfully!");

// 3. Read general words
const genWordsContent = fs.readFileSync(allGenWordsPath, 'utf8').replace(/\r\n/g, '\n');

// Insert them at the end of generalDictionary array
const generalDictionaryEndTarget = `    {'english': 'Rational', 'amharic': 'ምክንያታዊ', 'word_type': 'Adjective', 'english_example': 'We need a rational decision.', 'amharic_example': 'ምክንያታዊ ውሳኔ ያስፈልገናል።', 'phonetic': 'ራሽናል'},
  ];`;

if (!seedData.includes(generalDictionaryEndTarget)) {
    console.error("Could not find the end of generalDictionary in seed_data.dart!");
    process.exit(1);
}

seedData = seedData.replace(
    generalDictionaryEndTarget,
    `    {'english': 'Rational', 'amharic': 'ምክንያታዊ', 'word_type': 'Adjective', 'english_example': 'We need a rational decision.', 'amharic_example': 'ምክንያታዊ ውሳኔ ያስፈልገናል።', 'phonetic': 'ራሽናል'},\n\n    // --- DYNAMICALLY INJECTED GENERAL BATCHES ---\n${genWordsContent}\n  ];`
);
console.log("General words injected successfully!");

// Save the updated seed_data.dart
fs.writeFileSync(seedDataPath, seedData, 'utf8');
console.log("seed_data.dart successfully updated!");
