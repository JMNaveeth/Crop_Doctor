"""
Complete 38 PlantVillage disease classes dataset metadata.
Provides English visual display text and English/Tamil/Sinhala TTS voice explanations.
"""

from typing import Dict, Any, List

CLASS_NAMES: List[str] = [
    "Apple___Apple_scab",
    "Apple___Black_rot",
    "Apple___Cedar_apple_rust",
    "Apple___healthy",
    "Blueberry___healthy",
    "Cherry_(including_sour)___Powdery_mildew",
    "Cherry_(including_sour)___healthy",
    "Corn_(maize)___Cercospora_leaf_spot Gray_leaf_spot",
    "Corn_(maize)___Common_rust_",
    "Corn_(maize)___Northern_Leaf_Blight",
    "Corn_(maize)___healthy",
    "Grape___Black_rot",
    "Grape___Esca_(Black_Measles)",
    "Grape___Leaf_blight_(Isariopsis_Leaf_Spot)",
    "Grape___healthy",
    "Orange___Haunglongbing_(Citrus_greening)",
    "Peach___Bacterial_spot",
    "Peach___healthy",
    "Pepper,_bell___Bacterial_spot",
    "Pepper,_bell___healthy",
    "Potato___Early_blight",
    "Potato___Late_blight",
    "Potato___healthy",
    "Raspberry___healthy",
    "Soybean___healthy",
    "Squash___Powdery_mildew",
    "Strawberry___Leaf_scorch",
    "Strawberry___healthy",
    "Tomato___Bacterial_spot",
    "Tomato___Early_blight",
    "Tomato___Late_blight",
    "Tomato___Leaf_Mold",
    "Tomato___Septoria_leaf_spot",
    "Tomato___Spider_mites Two-spotted_spider_mite",
    "Tomato___Target_Spot",
    "Tomato___Tomato_Yellow_Leaf_Curl_Virus",
    "Tomato___Tomato_mosaic_virus",
    "Tomato___healthy",
]

DISEASE_DATA: Dict[str, Dict[str, Any]] = {
    # --- MANGO (Leaf & Fruit Diseases - Sri Lanka & Tropical) ---
    "Mango___Anthracnose": {
        "en_name": "Mango Anthracnose (Leaf & Fruit Rot)",
        "severity": "high",
        "en_symptoms": "Dark brown to black sunken spots on leaves, blossoms, and fruits; causes blossom blight and fruit rot before harvest.",
        "en_solution": "Apply Copper Oxychloride (3g/L) or Carbendazim 50% WP (1g/L) before flowering and after fruit set.",
        "en_prevention": [
            "Prune infected twigs after harvest and burn fallen debris",
            "Ensure good orchard ventilation and morning sunlight penetration",
            "Avoid overhead irrigation during flowering and fruit setting",
        ],
        "voice_text": {
            "en": "Mango anthracnose detected affecting leaves and fruit. Spray copper oxychloride fungicide and remove blackened twigs.",
            "ta": "மாம்பழம் மற்றும் இலைகளில் ஆந்த்ராக்னோஸ் அழுகல் நோய் கண்டறியப்பட்டுள்ளது. தாமிர பூஞ்சைக் கொல்லியைத் தெளிக்கவும் மற்றும் கருமை நிறம் படர்ந்த கிளைகளை அகற்றவும்.",
            "si": "අඹ කොළ සහ ඵල අංගමාරය හඳුනාගෙන ඇත. තඹ දිලීර නාශක යොදා ආසාදිත අතු ඉවත් කරන්න.",
        },
    },
    "Mango___Bacterial_Canker": {
        "en_name": "Mango Bacterial Canker",
        "severity": "high",
        "en_symptoms": "Water-soaked dark lesions on leaves and star-shaped cracking sores with gummy exudate on fruits.",
        "en_solution": "Spray Streptocycline (100-200 ppm) mixed with Copper Oxychloride (0.3%) at 15-day intervals.",
        "en_prevention": [
            "Use certified disease-free saplings from trusted nurseries",
            "Disinfect pruning shears with 70% alcohol between cuts",
            "Prevent mechanical injury to developing fruits during harvest",
        ],
        "voice_text": {
            "en": "Mango bacterial canker detected with cracking fruit lesions. Spray streptocycline with copper fungicide.",
            "ta": "மாம்பழத்தில் பாக்டீரியா புண் நோய் கண்டறியப்பட்டுள்ளது. பழங்களில் வெடிப்பு புள்ளிகள் உள்ளன. ஸ்ட்ரெப்டோமைசின் மற்றும் தாமிர பூஞ்சைக் கொல்லியைத் தெளிக்கவும்.",
            "si": "අඹ බැක්ටීරියා කැන්කර් රෝගය හඳුනාගෙන ඇත. ස්ට්‍රෙප්ටොමයිසින් සමඟ තඹ දිලීර නාශක යොදන්න.",
        },
    },
    "Mango___Cutting_Weevil": {
        "en_name": "Mango Leaf Cutting Weevil",
        "severity": "medium",
        "en_symptoms": "Tender young leaves neatly cut off across the blade, severely defoliating new shoots.",
        "en_solution": "Spray Chlorpyrifos 20% EC (2ml/L) or Dimethoate (1.5ml/L) on tender new flushes.",
        "en_prevention": [
            "Collect and destroy fallen severed leaves beneath the canopy",
            "Rake soil around tree trunk to expose pupae to sun and natural predators",
            "Band tree trunk with sticky grease bands to prevent weevil crawl",
        ],
        "voice_text": {
            "en": "Mango leaf cutting weevil detected cutting young shoots. Spray recommended insecticide on tender flushes.",
            "ta": "மாமரத்தில் இலை வெட்டு வண்டு தாக்கியுள்ளது. புதிய தளிர்களில் பரிந்துரைக்கப்பட்ட பூச்சிக்கொல்லியைத் தெளிக்கவும்.",
            "si": "අඹ කොළ කපන කුරුමිණි හානිය හඳුනාගෙන ඇත. අලුත් දළු මත නිර්දේශිත කෘමිනාශක යොදන්න.",
        },
    },
    "Mango___Die_Back": {
        "en_name": "Mango Die Back",
        "severity": "high",
        "en_symptoms": "Drying and withering of branches from tip downwards; leaves turn brown and drop prematurely.",
        "en_solution": "Prune affected branches 3 inches below the dead wood and apply Bordeaux paste on cut surfaces. Spray Carbendazim (1g/L).",
        "en_prevention": [
            "Maintain balanced potassium nutrition to improve disease resistance",
            "Control stem borer pests that provide entry wounds",
            "Prune trees regularly in dry weather to promote vigor",
        ],
        "voice_text": {
            "en": "Mango dieback detected with tip-drying branches. Prune 3 inches into healthy wood and apply protective paste.",
            "ta": "மாமரத்தில் நுனிக் கருகல் நோய் கண்டறியப்பட்டுள்ளது. காய்ந்த கிளைகளை 3 அங்குலம் கீழே கவாத்து செய்து போர்டோ பசையைத் தடவவும்.",
            "si": "අඹ අතු අග සිට මැරීයාමේ රෝගය හඳුනාගෙන ඇත. ආසාදිත අතු කපා බෝඩෝ ආලේපය ගල්වන්න.",
        },
    },
    "Mango___Gall_Midge": {
        "en_name": "Mango Gall Midge",
        "severity": "medium",
        "en_symptoms": "Wart-like swollen galls on leaves, blossom buds, and young fruits; causes leaf distortion and premature fall.",
        "en_solution": "Spray Imidacloprid (0.5ml/L) or Thiamethoxam (0.5g/L) during early vegetative flush.",
        "en_prevention": [
            "Deep plow tree basin in summer to expose hibernating pupae",
            "Remove severely infested twigs and burn them immediately",
            "Conserve natural parasitic wasps that attack midge larvae",
        ],
        "voice_text": {
            "en": "Mango gall midge detected causing leaf galls. Spray systemic insecticide during early flush.",
            "ta": "மா இலைகளில் தழும்பு புழு நோய் கண்டறியப்பட்டுள்ளது. இலைகளில் கொப்புளங்கள் உள்ளன. இமிடாக்ளோப்ரிட் பூச்சிக்கொல்லியைத் தெளிக்கவும்.",
            "si": "අඹ ගැටිති මැස්සාගේ හානිය හඳුනාගෙන ඇත. පත්‍ර මත ගැටිති දැකිය හැක. පද්ධතිමය කෘමිනාශක යොදන්න.",
        },
    },
    "Mango___Healthy": {
        "en_name": "Mango (Healthy)",
        "severity": "none",
        "en_symptoms": "Mango foliage and fruit display deep green, glossy, unblemished appearance with vigorous new growth.",
        "en_solution": "No chemical treatment required. Maintain standard organic compost application and balanced irrigation.",
        "en_prevention": [
            "Apply balanced NPK fertilizer (12:12:17) during pre-monsoon",
            "Mulch the root zone to conserve moisture in dry periods",
            "Monitor tree canopy monthly for early pest or disease signs",
        ],
        "voice_text": {
            "en": "Your mango tree and fruit are completely healthy. Continue routine watering and orchard maintenance.",
            "ta": "உங்கள் மாமரம் மற்றும் பழங்கள் முற்றிலும் ஆரோக்கியமாக உள்ளன. வழக்கமான நீர் மற்றும் உரப் பராமரிப்பைத் தொடரவும்.",
            "si": "ඔබගේ අඹ ගස සහ ඵල සම්පූර්ණයෙන්ම නීරෝගී තත්ත්වයේ පවතී. සාමාන්‍ය නඩත්තු කටයුතු කරගෙන යන්න.",
        },
    },
    "Mango___Powdery_Mildew": {
        "en_name": "Mango Powdery Mildew",
        "severity": "high",
        "en_symptoms": "White powdery fungal dusting covers leaves, flower panicles, and young fruitlets, causing heavy drop.",
        "en_solution": "Spray Wettable Sulphur (3g/L) or Hexaconazole (1ml/L) at panicle emergence and fruit set.",
        "en_prevention": [
            "Avoid excessive nitrogen fertilizer which causes succulent susceptible growth",
            "Prune crowded inner branches to allow sunlight and breeze penetration",
            "Apply first preventive sulphur spray when flower clusters open",
        ],
        "voice_text": {
            "en": "Mango powdery mildew detected. White fungal dusting is present. Spray wettable sulphur or hexaconazole fungicide.",
            "ta": "மாமரத்தில் சாம்பல் நோய் கண்டறியப்பட்டுள்ளது. வெள்ளை மாவு போன்ற படலம் பூக்கள் மற்றும் இலைகளில் உள்ளது. நனையும் கந்தகம் அல்லது ஹெக்சாகோனசோல் தெளிக்கவும்.",
            "si": "අඹ අළු රෝගය හඳුනාගෙන ඇත. පත්‍ර සහ මල් මත සුදු පැහැති කුඩු දැකිය හැක. සල්ෆර් හෝ හෙක්සකොනසෝල් දිලීර නාශක යොදන්න.",
        },
    },
    "Mango___Sooty_Mould": {
        "en_name": "Mango Sooty Mould",
        "severity": "medium",
        "en_symptoms": "Black velvety sooty coating over leaf and fruit surfaces following honeydew excretion by sucking pests.",
        "en_solution": "Spray boiled starch paste (20g starch/L) to flake off mould, and spray Imidacloprid to control leafhoppers.",
        "en_prevention": [
            "Control scale insects, mealybugs, and hoppers promptly",
            "Wash tree canopy with high-pressure water spray if practical",
            "Maintain proper tree hygiene and avoid dense canopies",
        ],
        "voice_text": {
            "en": "Mango sooty mould detected. Black coating covers leaves. Control sucking insects and wash with starch spray.",
            "ta": "மாமரத்தில் கரும்பூஞ்சை நோய் கண்டறியப்பட்டுள்ளது. இலைகளில் கரி போன்ற கருப்பு படலம் உள்ளது. உறிஞ்சும் பூச்சிகளைக் கட்டுப்படுத்தி கஞ்சி பசை தெளிக்கவும்.",
            "si": "අඹ කළු පුස් රෝගය හඳුනාගෙන ඇත. පත්‍ර මත කළු පැහැති ආවරණයක් දැකිය හැක. උරාබොන කෘමීන් මර්දනය කරන්න.",
        },
    },
    # --- TEA (Sri Lanka Tea Estate Diseases) ---
    "Tea___Algal_spot": {
        "en_name": "Tea Algal Leaf Spot",
        "severity": "medium",
        "en_symptoms": "Circular orange-red velvety spots on upper leaf surfaces that later turn grayish green, reducing plucking yield.",
        "en_solution": "Spray Copper Oxychloride (50% WP) at 420g/ha. Ensure proper pruning to improve sunlight aeration.",
        "en_prevention": [
            "Regulate shade trees to allow adequate morning sunlight",
            "Maintain soil drainage in heavy monsoon regions",
            "Avoid excessive pruning during damp overcast periods",
        ],
        "voice_text": {
            "en": "Tea algal leaf spot detected. Reddish orange spots present on leaves. Spray copper oxychloride and prune dense shade.",
            "ta": "தேயிலையில் பாசிப் புள்ளி நோய் கண்டறியப்பட்டுள்ளது. தாமிர பூஞ்சைக் கொல்லியைத் தெளிக்கவும் மற்றும் மர நிழலை ஒழுங்குபடுத்தவும்.",
            "si": "තේ ඇල්ගී කොළ ලප රෝගය හඳුනාගෙන ඇත. තඹ දිලීර නාශක යොදා සෙවන පාලනය කරන්න.",
        },
    },
    "Tea___Anthracnose": {
        "en_name": "Tea Anthracnose (Brown Blight)",
        "severity": "high",
        "en_symptoms": "Irregular dark brown patches on mature leaves that dry up and turn brittle with black fruiting bodies.",
        "en_solution": "Apply Mancozeb (2g/L) or Carbendazim (1g/L) after plucking cycle.",
        "en_prevention": [
            "Maintain balanced potassium nutrition to strengthen tea bushes",
            "Collect and destroy heavily infected pruning trash",
            "Disinfect shear blades between field blocks",
        ],
        "voice_text": {
            "en": "Tea anthracnose detected with brown leaf patches. Spray Mancozeb fungicide and clean up fallen infected foliage.",
            "ta": "தேயிலையில் ஆந்த்ராக்னோஸ் பழுப்பு கருகல் நோய் கண்டறியப்பட்டுள்ளது. மேன்கோசெப் பூஞ்சைக் கொல்லியைத் தெளிக்கவும்.",
            "si": "තේ ඇන්ත්‍රැක්නෝස් රෝගය හඳුනාගෙන ඇත. මැන්කොසෙබ් දිලීර නාශක යොදන්න.",
        },
    },
    "Tea___Birds_eye_spot": {
        "en_name": "Tea Bird's Eye Spot",
        "severity": "medium",
        "en_symptoms": "Small circular brown spots with grayish white centers surrounded by dark red rings on young flush leaves.",
        "en_solution": "Spray Copper Hydroxide (2g/L) or Chlorothalonil (2g/L) on affected bushes.",
        "en_prevention": [
            "Avoid harvesting overly mature coarse leaves",
            "Ensure adequate micronutrient fertilization including zinc",
            "Improve field air circulation through selective branch thinning",
        ],
        "voice_text": {
            "en": "Tea bird's eye spot detected on young flush. Apply protective copper hydroxide spray.",
            "ta": "தேயிலைத் தளிர்களில் பறவைக் கண் புள்ளி நோய் கண்டறியப்பட்டுள்ளது. தாமிர ஹைட்ராக்சைடு தெளிக்கவும்.",
            "si": "තේ කුරුළු ඇස් ලප රෝගය හඳුනාගෙන ඇත. තඹ හයිඩ්‍රොක්සයිඩ් දිලීර නාශකය යොදන්න.",
        },
    },
    "Tea___Blister_blight": {
        "en_name": "Tea Blister Blight",
        "severity": "high",
        "en_symptoms": "Circular translucent pale spots develop on young succulent leaves, bulging into blister-like depressions with powdery white fungal spores.",
        "en_solution": "Spray Copper Oxychloride (350-400g/ha) mixed with Hexaconazole (100ml/ha) at 5 to 7-day intervals during wet misty weather.",
        "en_prevention": [
            "Thin shade trees prior to monsoon season",
            "Pluck bushes at short intervals (every 5-6 days) to remove infected tips",
            "Avoid plucking wet bushes in morning mist",
        ],
        "voice_text": {
            "en": "Tea blister blight detected. Severe blister lesions on young flush. Spray copper oxychloride and hexaconazole promptly.",
            "ta": "தேயிலையில் கொப்புள நோய் தாக்கியுள்ளது. தீவிரத்தன்மை அதிகம். தாமிர பூஞ்சைக்கொல்லி மற்றும் ஹெக்சாகோனசோல் தெளிக்கவும்.",
            "si": "තේ බිබිලි රෝගය හඳුනාගෙන ඇත. තඹ දිලීර නාශක සමඟ හෙක්සකොනසෝල් කඩිනමින් යොදන්න.",
        },
    },
    "Tea___Gray_blight": {
        "en_name": "Tea Gray Blight",
        "severity": "medium",
        "en_symptoms": "Large concentric gray-brown lesions on leaf blades with minute black dots; affected leaves curl and crumble.",
        "en_solution": "Spray Carbendazim (1g/L) or Thiophanate-methyl (1g/L) following standard harvesting rounds.",
        "en_prevention": [
            "Prune weak moribund wood during resting season",
            "Maintain soil organic mulch around bush collars",
            "Protect bushes from mechanical sun-scorch injuries",
        ],
        "voice_text": {
            "en": "Tea gray blight detected. Gray concentric leaf lesions present. Apply systemic carbendazim spray.",
            "ta": "தேயிலையில் சாம்பல் கருகல் நோய் கண்டறியப்பட்டுள்ளது. கார்பென்டசிம் பூஞ்சைக் கொல்லியைத் தெளிக்கவும்.",
            "si": "තේ අළු අංගමාරය හඳුනාගෙන ඇත. කාබන්ඩසිම් දිලීර නාශකය යොදන්න.",
        },
    },
    "Tea___Healthy": {
        "en_name": "Tea (Healthy)",
        "severity": "none",
        "en_symptoms": "Tea bushes display vigorous, bright emerald-green two-leaves-and-a-bud flush free from spots, blisters, or insect distortion.",
        "en_solution": "No chemical treatment needed. Continue standard balanced T-65 or T-200 fertilizer mixture.",
        "en_prevention": [
            "Maintain standard 7-day plucking rounds",
            "Apply dolomite periodically to maintain soil pH between 4.5 and 5.5",
            "Inspect bush foliage weekly during monsoon cycles",
        ],
        "voice_text": {
            "en": "Your tea crop is completely healthy. Continue routine plucking and balanced estate nutrition.",
            "ta": "உங்கள் தேயிலைப் பயிர் முற்றிலும் ஆரோக்கியமாக உள்ளது. வழக்கமான பறிப்பு மற்றும் உரப் பராமரிப்பைத் தொடரவும்.",
            "si": "ඔබගේ තේ වගාව සම්පූර්ණයෙන්ම නීරෝගී තත්ත්වයේ පවතී. සාමාන්‍ය නඩත්තු කටයුතු කරගෙන යන්න.",
        },
    },
    "Tea___Red_leaf_spot": {
        "en_name": "Tea Red Leaf Spot",
        "severity": "medium",
        "en_symptoms": "Prominent circular crimson-red spots on mature leaves that expand into necrotic brown patches.",
        "en_solution": "Spray Copper Oxychloride (2.5g/L) after completing plucking rounds.",
        "en_prevention": [
            "Ensure balanced potash application to harden leaf tissues",
            "Prune out intertwined crossing branches within bush frame",
            "Keep soil well drained during monsoon rains",
        ],
        "voice_text": {
            "en": "Tea red leaf spot detected. Crimson spots visible on foliage. Spray protective copper fungicide.",
            "ta": "தேயிலையில் சிவப்பு இலைப்புள்ளி நோய் கண்டறியப்பட்டுள்ளது. தாமிர பூஞ்சைக் கொல்லியைத் தெளிக்கவும்.",
            "si": "තේ රතු කොළ ලප රෝගය හඳුනාගෙන ඇත. තඹ දිලීර නාශකය යොදන්න.",
        },
    },

    # --- PADDY / RICE (Sri Lanka Paddy Field Diseases) ---
    "Paddy___Bacterial_leaf_blight": {
        "en_name": "Paddy Bacterial Leaf Blight",
        "severity": "high",
        "en_symptoms": "Water-soaked stripes along leaf margins expanding into wavy yellow-white lesions; milky bacterial ooze beads appear early morning.",
        "en_solution": "Drain field temporarily for 3-4 days to aerate soil. Spray Copper Hydroxide (2g/L) or Streptocycline (100ppm). Avoid urea top-dressing during disease spread.",
        "en_prevention": [
            "Use BLB-resistant paddy varieties (such as Bg 300, Bg 352, At 362)",
            "Do not apply excessive chemical nitrogen fertilizer",
            "Ensure clean irrigation canals free from infected wild grass weeds",
        ],
        "voice_text": {
            "en": "Paddy bacterial leaf blight detected with wavy margin lesions. Stop nitrogen fertilizer and spray copper hydroxide.",
            "ta": "நெற்பயிரில் பாக்டீரியா இலைக்கருகல் நோய் கண்டறியப்பட்டுள்ளது. யூரியா உரம் இடுவதை நிறுத்தி தாமிர ஹைட்ராக்சைடு தெளிக்கவும்.",
            "si": "ගොයමේ බැක්ටීරියා කොළ අංගමාරය හඳුනාගෙන ඇත. නයිට්‍රජන් පොහොර යෙදීම නවත්වා තඹ දිලීර නාශක යොදන්න.",
        },
    },
    "Paddy___Brown_spot": {
        "en_name": "Paddy Brown Spot",
        "severity": "medium",
        "en_symptoms": "Numerous oval dark brown spots with gray or whitish centers resembling sesame seeds across leaves and grain husks.",
        "en_solution": "Apply Mancozeb (2g/L) or Tricyclazole (1g/L). Apply potash fertilizer (MOP) to correct potassium deficiency.",
        "en_prevention": [
            "Treat seeds with Carbendazim (2g/kg seed) before soaking",
            "Correct soil nutrient deficiencies especially potash and silica",
            "Maintain proper water level (2-3 inches) in the paddy field",
        ],
        "voice_text": {
            "en": "Paddy brown spot detected resembling sesame seeds. Apply mancozeb spray and correct potash nutrient deficiency.",
            "ta": "நெற்பயிரில் பழுப்புப் புள்ளி நோய் கண்டறியப்பட்டுள்ளது. மேன்கோசெப் தெளிக்கவும் மற்றும் சாம்பல் சத்து உரமிடவும்.",
            "si": "ගොයමේ දුඹුරු ලප රෝගය හඳුනාගෙන ඇත. මැන්කොසෙබ් යොදා පොටෑසියම් ඌනතාවය නිවැරදි කරන්න.",
        },
    },
    "Paddy___Leaf_blast": {
        "en_name": "Paddy Rice Blast (Leaf & Neck Blast)",
        "severity": "high",
        "en_symptoms": "Spindle-shaped or eye-shaped lesions with pointed ends, gray centers, and brown margins; lesions coalesce killing whole leaves; neck rot causes white empty panicles.",
        "en_solution": "Spray Tricyclazole 75% WP (0.6g/L) or Isoprothiolane 40% EC (1.5ml/L) immediately upon noticing spindle spots.",
        "en_prevention": [
            "Plant blast-tolerant certified seed paddy (Bg, Bw, or Ld series)",
            "Avoid high nitrogen doses especially in cool misty weather",
            "Keep paddy fields continuously flooded during tillering",
        ],
        "voice_text": {
            "en": "Rice blast detected with spindle shaped lesions. Spray tricyclazole fungicide immediately and avoid excess nitrogen.",
            "ta": "நெற்பயிரில் குலை நோய் (பிளாஸ்ட்) கண்டறியப்பட்டுள்ளது. உடனடியாக ட்ரைசைக்ளசோல் தெளிக்கவும் மற்றும் யூரியாவைத் தவிர்க்கவும்.",
            "si": "ගොයමේ කොළ අංගමාරය හඳුනාගෙන ඇත. වහාම ට්‍රයිසයික්ලසෝල් දිලීර නාශකය යොදන්න.",
        },
    },
    "Paddy___Leaf_smut": {
        "en_name": "Paddy Leaf Smut",
        "severity": "low",
        "en_symptoms": "Small slightly raised angular black spots scattered on leaf blades; spots rupture releasing black sooty spores.",
        "en_solution": "Apply Propiconazole (1ml/L) or Copper Oxychloride (2.5g/L) if heavily spreading.",
        "en_prevention": [
            "Burn infected stubble following harvest",
            "Maintain optimal field plant spacing",
            "Ensure balanced macro-nutrition (NPK)",
        ],
        "voice_text": {
            "en": "Paddy leaf smut detected with raised black spots. Apply propiconazole fungicide if spread increases.",
            "ta": "நெற்பயிரில் இலைக்கரி நோய் கண்டறியப்பட்டுள்ளது. புரோபிகோனசோல் தெளிக்கவும்.",
            "si": "ගොයමේ කොළ දැලි රෝගය හඳුනාගෙන ඇත. අවශ්‍ය නම් ප්‍රොපිකොනසෝල් දිලීර නාශකය යොදන්න.",
        },
    },
    "Paddy___Healthy": {
        "en_name": "Paddy / Rice (Healthy)",
        "severity": "none",
        "en_symptoms": "Paddy plants display lush green upright tillers, clean leaf sheaths, and robust panicle emergence free from blast or discoloration.",
        "en_solution": "No chemical treatment required. Maintain recommended water depth and scheduled split fertilizer application.",
        "en_prevention": [
            "Maintain scheduled top-dressing of urea and MOP at panicle initiation",
            "Inspect field weekly for stem borers or leaf folders",
            "Keep bunds weed-free to eliminate alternate disease hosts",
        ],
        "voice_text": {
            "en": "Your paddy crop is completely healthy with vigorous tillering. Maintain water management and split fertilization.",
            "ta": "உங்கள் நெற்பயிர் முற்றிலும் ஆரோக்கியமாக உள்ளது. சீரான நீர் மற்றும் உரப் பராமரிப்பைத் தொடரவும்.",
            "si": "ඔබගේ ගොයම් වගාව සම්පූර්ණයෙන්ම නීරෝගී තත්ත්වයේ පවතී. ජල පාලනය සහ පොහොර නිසි පරිදි යොදන්න.",
        },
    },

    # --- COCONUT (Sri Lanka Coconut Triangle Diseases) ---
    "Coconut___Bud_rot": {
        "en_name": "Coconut Bud Rot",
        "severity": "high",
        "en_symptoms": "The central spear leaf turns yellow, withers, and rots at the base; a foul odor emanates from the crown spindle causing crown collapse.",
        "en_solution": "Clean away rotten tissues from crown heart and pour 1% Bordeaux mixture or Copper Oxychloride paste (10g in 100ml water) into the central spear bud.",
        "en_prevention": [
            "Apply prophylactic Bordeaux paste to crowns before monsoon rains",
            "Cut and burn severely collapsed dead palms to prevent beetle vectoring",
            "Ensure adequate spacing (26 x 26 feet) between palm seedlings",
        ],
        "voice_text": {
            "en": "Coconut bud rot detected. Critical crown infection. Clean rotting spindle and apply copper oxychloride paste into bud heart.",
            "ta": "தென்னையில் குருத்தழுகல் நோய் கண்டறியப்பட்டுள்ளது. தீவிரத்தன்மை அதிகம். குருத்து பாகத்தை சுத்தம் செய்து தாமிர பூஞ்சை பசையிடவும்.",
            "si": "පොල් ගසේ ගොබ කුණුවීමේ රෝගය හඳුනාගෙන ඇත. කුණු වූ කොටස් ඉවත් කර තඹ දිලීර නාශක ආලේපය ගොබයට යොදන්න.",
        },
    },
    "Coconut___Leaf_rot": {
        "en_name": "Coconut Leaf Rot",
        "severity": "medium",
        "en_symptoms": "Blackening and rotting of distended leaflet tips on younger fronds; leaflets break off giving fronds a frayed ragged fan appearance.",
        "en_solution": "Cut off rotten leaflet tips and spray crown leaves with Contaf (Hexaconazole 5% EC at 2ml/L) or Copper Oxychloride.",
        "en_prevention": [
            "Apply balanced fertilizer (APN mixture: Urea, Rock phosphate, MOP, Dolomite)",
            "Control rhinoceros beetle attacks which create fungal entry wounds",
            "Provide regular summer irrigation to alleviate moisture stress",
        ],
        "voice_text": {
            "en": "Coconut leaf rot detected with ragged leaflet tips. Prune rotted tips and spray hexaconazole on palm canopy.",
            "ta": "தென்னையில் இலை அழுகல் நோய் கண்டறியப்பட்டுள்ளது. அழுகிய பாகங்களை வெட்டி ஹெக்சாகோனசோல் தெளிக்கவும்.",
            "si": "පොල් කොළ කුණුවීමේ රෝගය හඳුනාගෙන ඇත. ආසාදිත කොටස් කපා හෙක්සකොනසෝල් දිලීර නාශකය යොදන්න.",
        },
    },
    "Coconut___Leaf_spot": {
        "en_name": "Coconut Leaf Spot (Grey Blight)",
        "severity": "medium",
        "en_symptoms": "Oval yellow-bordered brown spots on older fronds that turn grayish white with dark borders; causes premature leaf senescence.",
        "en_solution": "Spray older fronds with Mancozeb (2g/L) or Copper Oxychloride (3g/L).",
        "en_prevention": [
            "Apply potassium and magnesium fertilizers (MOP and Kieserite/Dolomite)",
            "Remove and burn heavily dried lower fronds during plantation sanitation",
            "Maintain soil organic moisture with coconut husk burying in basins",
        ],
        "voice_text": {
            "en": "Coconut leaf spot detected on older fronds. Apply mancozeb spray and fertilize with potassium and magnesium.",
            "ta": "தென்னை ஓலைகளில் இலைப்புள்ளி நோய் கண்டறியப்பட்டுள்ளது. மேன்கோசெப் தெளிக்கவும் மற்றும் பொட்டாஷ் உரமிடவும்.",
            "si": "පොල් කොළ ලප රෝගය හඳුනාගෙන ඇත. මැන්කොසෙබ් යොදා පොටෑසියම් සහ මැග්නීසියම් පොහොර යොදන්න.",
        },
    },
    "Coconut___Pest_damage": {
        "en_name": "Coconut Beetle / Mite Pest Damage",
        "severity": "high",
        "en_symptoms": "V-shaped geometric cuts on opened fronds caused by Rhinoceros Beetle or triangular necrotic scars and cracking on young button nuts caused by Coconut Mites.",
        "en_solution": "Place naphthalene balls (3-4 balls) mixed with sand in top leaf axils for beetles. Spray Azadirachtin / Neem oil garlic emulsion (2%) on button nuts for mites.",
        "en_prevention": [
            "Incorporate Metarhizium fungal green muscardine culture into compost breeding pits",
            "Keep palm crowns free from decaying matter",
            "Release beneficial predatory mites for biological control",
        ],
        "voice_text": {
            "en": "Coconut pest infestation detected causing crown or nut damage. Place naphthalene balls in frond axils and spray neem oil.",
            "ta": "தென்னையில் வண்டு அல்லது சிலந்திப் பூச்சி தாக்குதல் கண்டறியப்பட்டுள்ளது. மட்டையின் இடுக்குகளில் நாப்தலின் உருண்டைகள் வைக்கவும்.",
            "si": "පොල් කුරුමිණි හෝ මයිටා හානිය හඳුනාගෙන ඇත. කොළ කෝණි තුළ නැප්තලීන් පෙති තබා කොහොඹ තෙල් යොදන්න.",
        },
    },
    "Coconut___Yellowing": {
        "en_name": "Coconut Frond Yellowing (Nutrient Deficiency / Wilt)",
        "severity": "medium",
        "en_symptoms": "Golden yellow discoloration across lower fronds, tapering stems, and reduced button nut retention due to magnesium/potassium deficiency or root wilt.",
        "en_solution": "Apply 1kg Magnesium Sulphate or 2kg Dolomite per palm annually. Apply full CRI adult palm fertilizer mixture.",
        "en_prevention": [
            "Establish green manure cover crops (such as Mucuna or Gliricidia) in palm basins",
            "Ensure regular irrigation during dry drought months",
            "Aerate soil through inter-cultivation plowing every 2 years",
        ],
        "voice_text": {
            "en": "Coconut frond yellowing detected indicating nutrient deficiency. Apply magnesium sulphate and dolomite fertilizer.",
            "ta": "தென்னை மட்டைகள் மஞ்சள் நிறமடைதல் கண்டறியப்பட்டுள்ளது. மெக்னீசியம் சல்பேட் மற்றும் டோலமைட் உரமிடவும்.",
            "si": "පොල් කොළ කහවීමේ රෝග ලක්ෂණ හඳුනාගෙන ඇත. මැග්නීසියම් සල්ෆේට් සහ ඩොලමයිට් පොහොර යොදන්න.",
        },
    },
    "Coconut___Healthy": {
        "en_name": "Coconut (Healthy)",
        "severity": "none",
        "en_symptoms": "Palm crown forms a complete spherical rosette of 30-35 dark green fronds with healthy flowering spadices and heavy nut bunches.",
        "en_solution": "No chemical treatment required. Continue standard biannual CRI fertilizer mixture.",
        "en_prevention": [
            "Apply 3kg CRI adult palm fertilizer mixture per tree twice a year",
            "Bury coconut husks in semi-circular trenches around palm base to conserve water",
            "Monitor crown regularly for early beetle boring",
        ],
        "voice_text": {
            "en": "Your coconut palm is completely healthy with vigorous crown growth. Maintain annual fertilizer schedule.",
            "ta": "உங்கள் தென்னை மரம் முற்றிலும் ஆரோக்கியமாக உள்ளது. வழக்கமான உரப் பராமரிப்பைத் தொடரவும்.",
            "si": "ඔබගේ පොල් ගස සම්පූර්ණයෙන්ම නීරෝගී තත්ත්වයේ පවතී. නියමිත පොහොර යෙදීම කරගෙන යන්න.",
        },
    },

    # --- BANANA (Leaf & Fruit Diseases) ---
    "Banana___Black_sigatoka": {
        "en_name": "Banana Black Sigatoka",
        "severity": "high",
        "en_symptoms": "Dark reddish-brown to black linear streaks on leaves that expand into large oval necrotic patches with yellow halos, causing complete leaf dry-up.",
        "en_solution": "Deleaf heavily infected leaves and spray systemic Azoxystrobin (1ml/L) or Propiconazole (1ml/L) mixed with mineral oil.",
        "en_prevention": [
            "Plant Sigatoka-tolerant cultivars (e.g. FHIA hybrids)",
            "Maintain wide plant spacing (8 x 8 feet) and de-sucker regularly",
            "Ensure field drains remove standing rainwater quickly",
        ],
        "voice_text": {
            "en": "Banana black sigatoka detected with severe necrotic leaf streaks. Deleaf dead foliage and spray propiconazole with mineral oil.",
            "ta": "வாழையில் கருப்பு சிகடோகா நோய் கண்டறியப்பட்டுள்ளது. காய்ந்த இலைகளை அகற்றி புரோபிகோனசோல் பூஞ்சைக் கொல்லியைத் தெளிக்கவும்.",
            "si": "කෙසෙල් කළු සිගටෝකා රෝගය හඳුනාගෙන ඇත. ආසාදිත කොළ කපා ඉවත් කර ප්‍රොපිකොනසෝල් දිලීර නාශකය යොදන්න.",
        },
    },
    "Banana___Cordana_leaf_spot": {
        "en_name": "Banana Cordana Leaf Spot",
        "severity": "medium",
        "en_symptoms": "Large oval or diamond-shaped pale brown spots with bright yellow borders along leaf edges, exhibiting concentric rings.",
        "en_solution": "Spray Copper Oxychloride (2.5g/L) or Mancozeb (2g/L). Remove severely spotted leaf margins.",
        "en_prevention": [
            "Maintain optimal clump density by pruning excess suckers",
            "Avoid planting beneath dense shade",
            "Improve soil drainage and potassium nutrition",
        ],
        "voice_text": {
            "en": "Banana cordana leaf spot detected with oval banded margins. Apply protective copper fungicide spray.",
            "ta": "வாழை இலையில் கார்டானா புள்ளி நோய் கண்டறியப்பட்டுள்ளது. தாமிர பூஞ்சைக் கொல்லியைத் தெளிக்கவும்.",
            "si": "කෙසෙල් කොර්ඩානා කොළ ලප රෝගය හඳුනාගෙන ඇත. තඹ දිලීර නාශක යොදන්න.",
        },
    },
    "Banana___Panama_disease": {
        "en_name": "Banana Panama Disease (Fusarium Wilt)",
        "severity": "high",
        "en_symptoms": "Older leaves turn bright yellow along margins, collapse at petiole base forming a skirt around pseudostem; vascular strands show reddish-brown discoloration inside stem.",
        "en_solution": "No chemical cure once infected. Uproot and burn diseased mat. Drench planting pit with 2% bleaching powder or Carbendazim (2g/L).",
        "en_prevention": [
            "Plant tissue-culture pathogen-free certified suckers",
            "Treat suckers with Carbendazim (2g/L) before field planting",
            "Avoid sharing farm tools between infected and clean fields",
        ],
        "voice_text": {
            "en": "Banana Panama wilt detected. Fatal soil-borne disease. Uproot infected clump and drench soil with disinfectant.",
            "ta": "வாழையில் பனாமா வாடல் நோய் கண்டறியப்பட்டுள்ளது. பாதிக்கப்பட்ட வாழையை வேரோடு அகற்றி நிலத்தில் கிருமிநாசினி இடவும்.",
            "si": "කෙසෙල් පැනමා රෝගය හඳුනාගෙන ඇත. ආසාදිත ගස් මුලින් උදුරා විනාශ කර පස විෂබීජහරණය කරන්න.",
        },
    },
    "Banana___Yellow_sigatoka": {
        "en_name": "Banana Yellow Sigatoka",
        "severity": "medium",
        "en_symptoms": "Small yellowish green streaks parallel to veins that enlarge into elliptical spots with light gray depressed centers and yellow halos.",
        "en_solution": "Spray Chlorothalonil (2g/L) or Carbendazim (1g/L). Cut off affected leaf tips.",
        "en_prevention": [
            "Perform regular desuckering, leaving only mother plant and one follower",
            "Keep plantation weeded to reduce micro-climate humidity",
            "Apply balanced fertilizer including adequate potash",
        ],
        "voice_text": {
            "en": "Banana yellow sigatoka detected. Spray chlorothalonil fungicide and remove excess daughter suckers.",
            "ta": "வாழையில் மஞ்சள் சிகடோகா நோய் கண்டறியப்பட்டுள்ளது. குளோரோதலோனில் பூஞ்சைக் கொல்லியைத் தெளிக்கவும்.",
            "si": "කෙසෙල් කහ සිගටෝකා රෝගය හඳුනාගෙන ඇත. ක්ලෝරොතලොනිල් දිලීර නාශකය යොදන්න.",
        },
    },
    "Banana___Healthy": {
        "en_name": "Banana (Healthy)",
        "severity": "none",
        "en_symptoms": "Banana plant displays broad lush green undamaged leaves, sturdy erect pseudostem, and healthy fruit bunch free from blemishes.",
        "en_solution": "No chemical treatment required. Maintain scheduled sucker management and organic mulching.",
        "en_prevention": [
            "Provide weekly irrigation during dry weather",
            "Apply balanced NPK fertilizer every 2 months during vegetative phase",
            "Cover developing fruit bunch with blue polyethylene sleeves to protect fruit skin",
        ],
        "voice_text": {
            "en": "Your banana plant and fruit bunch are completely healthy. Continue routine irrigation and sucker pruning.",
            "ta": "உங்கள் வாழை மரம் மற்றும் வாழைக் தார் முற்றிலும் ஆரோக்கியமாக உள்ளன. வழக்கமான நீர் மற்றும் உரப் பராமரிப்பைத் தொடரவும்.",
            "si": "ඔබගේ කෙසෙල් ගස සහ කෙසෙල් කැණ සම්පූර්ණයෙන්ම නීරෝගී තත්ත්වයේ පවතී. සාමාන්‍ය නඩත්තු කටයුතු කරගෙන යන්න.",
        },
    },

    # --- GUAVA / KOYA (Leaf & Fruit Diseases) ---
    "Guava___Anthracnose": {
        "en_name": "Guava Anthracnose (Leaf & Fruit Rot)",
        "severity": "high",
        "en_symptoms": "Dark brown sunken circular lesions on maturing guava fruits with pink spore masses; leaves show dieback of branch tips.",
        "en_solution": "Spray Copper Oxychloride (3g/L) or Carbendazim (1g/L) before fruit maturation. Prune dead twigs.",
        "en_prevention": [
            "Bag immature fruits with paper or cloth bags on tree",
            "Prune tree canopy annually to permit sunlight penetration",
            "Harvest fruits promptly once mature green",
        ],
        "voice_text": {
            "en": "Guava anthracnose detected affecting fruit and leaves. Spray copper oxychloride and prune blackened twigs.",
            "ta": "கொய்யா பழங்கள் மற்றும் இலைகளில் ஆந்த்ராக்னோஸ் அழுகல் நோய் கண்டறியப்பட்டுள்ளது. தாமிர பூஞ்சைக் கொல்லியைத் தெளிக்கவும்.",
            "si": "පේර ඇන්ත්‍රැක්නෝස් ඵල කුණුවීමේ රෝගය හඳුනාගෙන ඇත. තඹ දිලීර නාශක යොදන්න.",
        },
    },
    "Guava___Canker": {
        "en_name": "Guava Fruit & Leaf Canker",
        "severity": "high",
        "en_symptoms": "Round raised corky brown scabby sores with crater-like centers on guava fruit skin; angular spots on leaves.",
        "en_solution": "Spray Copper Hydroxide (2g/L) or Bordeaux mixture (1%) at 15-day intervals during fruit development.",
        "en_prevention": [
            "Control fruit-boring insect vectors that spread fungal spores",
            "Prune infected branches after harvesting season",
            "Avoid overhead sprinkler irrigation",
        ],
        "voice_text": {
            "en": "Guava canker detected with corky sores on fruit skin. Apply copper hydroxide fungicide during fruit growth.",
            "ta": "கொய்யாப் பழத்தில் சொறி புண் நோய் கண்டறியப்பட்டுள்ளது. பழங்களில் தழும்பு உள்ளது. தாமிர ஹைட்ராக்சைடு தெளிக்கவும்.",
            "si": "පේර කැන්කර් රෝගය හඳුනාගෙන ඇත. ඵල මත ලප දැකිය හැක. තඹ හයිඩ්‍රොක්සයිඩ් දිලීර නාශකය යොදන්න.",
        },
    },
    "Guava___Dot": {
        "en_name": "Guava Dot Disease (Fruit & Leaf Spot)",
        "severity": "medium",
        "en_symptoms": "Minute pinpoint purplish-brown specks speckling fruit skin and leaves, reducing commercial fruit grade.",
        "en_solution": "Spray Mancozeb (2g/L) or Chlorothalonil (2g/L) during early fruit enlargement.",
        "en_prevention": [
            "Maintain clean orchard floor free from mummified fallen fruit",
            "Thin congested inner foliage to improve aeration",
            "Provide balanced potassium and micronutrient nutrition",
        ],
        "voice_text": {
            "en": "Guava dot disease detected on fruit skin. Spray mancozeb to maintain spotless commercial fruit quality.",
            "ta": "கொய்யாப் பழத்தில் புள்ளி நோய் கண்டறியப்பட்டுள்ளது. மேன்கோசெப் பூஞ்சைக் கொல்லியைத் தெளிக்கவும்.",
            "si": "පේර තිත් රෝගය හඳුනාගෙන ඇත. මැන්කොසෙබ් දිලීර නාශකය යොදන්න.",
        },
    },
    "Guava___Rust": {
        "en_name": "Guava Rust",
        "severity": "high",
        "en_symptoms": "Bright yellow pustules erupt on leaves, shoots, and young fruits that turn powdery brownish-yellow; causes severe defoliation and fruit malformation.",
        "en_solution": "Apply Azoxystrobin (1ml/L) or Wettable Sulphur (3g/L) on early symptoms.",
        "en_prevention": [
            "Prune and burn infected shoots immediately",
            "Avoid working in orchard when leaves are wet",
            "Apply preventative sulfur spray during warm humid spells",
        ],
        "voice_text": {
            "en": "Guava rust detected with yellow fungal pustules. Spray azoxystrobin or wettable sulphur promptly.",
            "ta": "கொய்யாவில் துரு நோய் கண்டறியப்பட்டுள்ளது. இலைகளில் மஞ்சள் பொடி படலம் உள்ளது. நனையும் கந்தகம் தெளிக்கவும்.",
            "si": "පේර මලකඩ රෝගය හඳුනාගෙන ඇත. කහ පැහැති කුඩු දැකිය හැක. සල්ෆර් දිලීර නාශක යොදන්න.",
        },
    },
    "Guava___Healthy": {
        "en_name": "Guava (Healthy)",
        "severity": "none",
        "en_symptoms": "Guava foliage displays smooth glossy green leaves and developing fruits show clean unblemished skin with vigorous terminal shoot growth.",
        "en_solution": "No chemical treatment required. Maintain standard organic manuring and irrigation.",
        "en_prevention": [
            "Apply farmyard manure and balanced fertilizer biannually",
            "Mulch tree basin with organic dry leaves to preserve moisture",
            "Inspect developing fruits monthly for fruit fly protection",
        ],
        "voice_text": {
            "en": "Your guava tree and fruit are completely healthy. Continue routine watering and organic manuring.",
            "ta": "உங்கள் கொய்யா மரம் மற்றும் பழங்கள் முற்றிலும் ஆரோக்கியமாக உள்ளன. வழக்கமான நீர் மற்றும் உரப் பராமரிப்பைத் தொடரவும்.",
            "si": "ඔබගේ පේර ගස සහ ඵල සම්පූර්ණයෙන්ම නීරෝගී තත්ත්වයේ පවතී. සාමාන්‍ය නඩත්තු කටයුතු කරගෙන යන්න.",
        },
    },
    "Apple___Apple_scab": {
        "en_name": "Apple Scab",
        "severity": "high",
        "en_symptoms": "Olive-green to black velvety spots appear on leaves and fruit, causing premature leaf yellowing and fruit drop.",
        "en_solution": "Apply Captan or Mancozeb fungicide during early budding. Rake and dispose of fallen infected leaves.",
        "en_prevention": [
            "Plant scab-resistant apple cultivars",
            "Prune trees annually to improve sunlight and air circulation",
            "Avoid overhead irrigation that wets foliage",
        ],
        "voice_text": {
            "en": "Apple scab detected. Olive-green to black spots are present on leaves. Spray Captan fungicide and remove infected leaves.",
            "ta": "ஆப்பிள் ஸ்கேப் நோய் கண்டறியப்பட்டுள்ளது. இலைகளில் ஆலிவ்-பச்சை மற்றும் கருப்பு புள்ளிகள் உள்ளன. கேப்டான் பூஞ்சைக் கொல்லியைத் தெளிக்கவும் மற்றும் பாதிக்கப்பட்ட இலைகளை அகற்றவும்.",
            "si": "ඇපල් කොළ ලප රෝගය හඳුනාගෙන ඇත. පත්‍ර මත කළු සහ තද කොළ පැහැති ලප දැකිය හැක. කැප්ටාන් දිලීර නාශකය යොදා රෝගී පත්‍ර ඉවත් කරන්න.",
        },
    },
    "Apple___Black_rot": {
        "en_name": "Apple Black Rot",
        "severity": "high",
        "en_symptoms": "Purple-bordered circular brown leaf spots, branch cankers, and rotting fruit with concentric black rings.",
        "en_solution": "Prune out dead wood and cankers during winter. Apply copper or thiophanate-methyl fungicides.",
        "en_prevention": [
            "Remove mummified fruit hanging on the tree",
            "Disinfect pruning tools with 70% alcohol",
            "Ensure proper orchard drainage and soil health",
        ],
        "voice_text": {
            "en": "Apple black rot detected. Concentric dark spots are spreading. Prune infected wood and apply thiophanate-methyl fungicide.",
            "ta": "ஆப்பிள் கருப்பு அழுகல் நோய் கண்டறியப்பட்டுள்ளது. பாதிக்கப்பட்ட கிளைகளை கவாத்து செய்து தயோபனேட்-மீத்தைல் பூஞ்சைக் கொல்லியைத் தெளிக்கவும்.",
            "si": "ඇපල් කළු කුණුවීමේ රෝගය හඳුනාගෙන ඇත. ආසාදිත අතු කපා ඉවත් කර දිලීර නාශක යොදන්න.",
        },
    },
    "Apple___Cedar_apple_rust": {
        "en_name": "Apple Cedar Apple Rust",
        "severity": "medium",
        "en_symptoms": "Bright yellow-orange or reddish spots on leaf upper surfaces. Small cup-shaped fungal structures emerge underneath.",
        "en_solution": "Apply Myclobutanil fungicide when flower buds begin to show pink. Repeat every 7 to 10 days until petal fall.",
        "en_prevention": [
            "Remove nearby Eastern red cedar and juniper hosts within 500 meters",
            "Plant rust-resistant apple varieties",
            "Inspect trees frequently in moist spring weather",
        ],
        "voice_text": {
            "en": "Cedar apple rust detected. Bright orange rust spots visible on leaves. Apply Myclobutanil fungicide before petal fall.",
            "ta": "சிடார் ஆப்பிள் துரு நோய் கண்டறியப்பட்டுள்ளது. இலைகளில் பிரகாசமான ஆரஞ்சு துரு புள்ளிகள் உள்ளன. மைக்ளோபுட்டானில் பூஞ்சைக் கொல்லியைப் பயன்படுத்தவும்.",
            "si": "සීඩාර් ඇපල් මලකඩ රෝගය හඳුනාගෙන ඇත. පත්‍ර මත තැඹිලි පැහැති ලප දැකිය හැක. මයික්ලෝබියුටැනිල් දිලීර නාශකය යොදන්න.",
        },
    },
    "Apple___healthy": {
        "en_name": "Apple (Healthy)",
        "severity": "none",
        "en_symptoms": "Leaves are vibrant green, intact, and completely free from fungal spots, chlorosis, or insect damage.",
        "en_solution": "No chemical treatment needed. Maintain regular watering, balanced NPK fertilization, and preventive pest monitoring.",
        "en_prevention": [
            "Maintain adequate tree spacing and aeration",
            "Mulch soil around base to preserve root moisture",
            "Scout orchard weekly for early pest signs",
        ],
        "voice_text": {
            "en": "Your apple tree is completely healthy. Continue routine balanced watering and nutrient management.",
            "ta": "உங்கள் ஆப்பிள் மரம் ஆரோக்கியமாக உள்ளது. எந்த சிகிச்சையும் தேவையில்லை. வழக்கமான நீர்ப்பாசனத்தைத் தொடரவும்.",
            "si": "ඔබගේ ඇපල් ගස ඉතා නීරෝගී තත්ත්වයේ පවතී. සාමාන්‍ය නඩත්තු කටයුතු ඉදිරියට කරගෙන යන්න.",
        },
    },

    # --- BLUEBERRY (1 class) ---
    "Blueberry___healthy": {
        "en_name": "Blueberry (Healthy)",
        "severity": "none",
        "en_symptoms": "Foliage displays deep rich green color with no leaf spotting, leaf burns, or stem cankers.",
        "en_solution": "No treatment required. Maintain acidic soil pH between 4.5 and 5.2 and mulch with pine needles or bark.",
        "en_prevention": [
            "Keep soil pH acidic with elemental sulfur",
            "Provide regular drip irrigation without pooling",
            "Ensure 6 to 8 hours of daily direct sunlight",
        ],
        "voice_text": {
            "en": "Your blueberry plant is healthy and vigorous. Maintain acidic soil pH and consistent moisture.",
            "ta": "உங்கள் ப்ளூபெர்ரி செடி ஆரோக்கியமாக உள்ளது. அமிலத்தன்மை கொண்ட மண்ணை பராமரிக்கவும்.",
            "si": "ඔබගේ බ්ලූබෙරි ශාකය නීරෝගීව පවතී. පසෙහි ආම්ලිකතාවය නිසි ලෙස පවත්වා ගන්න.",
        },
    },

    # --- CHERRY (2 classes) ---
    "Cherry_(including_sour)___Powdery_mildew": {
        "en_name": "Cherry Powdery Mildew",
        "severity": "medium",
        "en_symptoms": "White powdery fungal coating on young leaves and twigs, leading to curled, distorted leaf margins and stunted growth.",
        "en_solution": "Apply sulfur-based spray or potassium bicarbonate fungicide. Prune dense crowns to increase air circulation.",
        "en_prevention": [
            "Avoid high nitrogen fertilizer that spurs succulent tender growth",
            "Irrigate at ground level rather than from overhead sprinklers",
            "Prune diseased twigs in early spring",
        ],
        "voice_text": {
            "en": "Cherry powdery mildew detected. White powdery coating visible on leaves. Spray sulfur-based fungicide and prune crowded branches.",
            "ta": "செர்ரி சாம்பல் நோய் கண்டறியப்பட்டுள்ளது. இலைகளில் வெள்ளை மாவு பூச்சு உள்ளது. கந்தக பூஞ்சைக் கொல்லியைத் தெளிக்கவும்.",
            "si": "චෙරි අළු පුස් රෝගය හඳුනාගෙන ඇත. පත්‍ර මත සුදු පැහැති පිටි වැනි කුඩු දක්නට ලැබේ. සල්ෆර් දිලීර නාශකය යොදන්න.",
        },
    },
    "Cherry_(including_sour)___healthy": {
        "en_name": "Cherry (Healthy)",
        "severity": "none",
        "en_symptoms": "Leaves are broad, shiny green, pliable, and show no signs of spotting, fungal growth, or insect feeding.",
        "en_solution": "No treatment needed. Keep soil evenly moist and apply balanced fruit-tree fertilizer in early spring.",
        "en_prevention": [
            "Annual dormant oil sprays to repel overwintering mites",
            "Mulch canopy zone to regulate soil moisture",
            "Regular scouting during blooming periods",
        ],
        "voice_text": {
            "en": "Your cherry tree is healthy. Keep soil evenly moist and maintain seasonal care.",
            "ta": "உங்கள் செர்ரி மரம் ஆரோக்கியமாக உள்ளது. மண் ஈரப்பதத்தை தொடர்ந்து பராமரிக்கவும்.",
            "si": "ඔබගේ චෙරි ශාකය නීරෝගීව පවතී. සාමාන්‍ය පරිදි වතුර සහ පොහොර ලබා දෙන්න.",
        },
    },

    # --- CORN (4 classes) ---
    "Corn_(maize)___Cercospora_leaf_spot Gray_leaf_spot": {
        "en_name": "Corn Gray Leaf Spot",
        "severity": "high",
        "en_symptoms": "Rectangular, narrow grayish-brown lesions delimited by leaf veins, coalescing to cause extensive leaf blighting.",
        "en_solution": "Apply strobilurin or triazole fungicides at tassel emergence. Harvest early if disease pressure is severe.",
        "en_prevention": [
            "Rotate crops away from corn for at least 1 to 2 years",
            "Till residue under soil to accelerate breakdown of fungal spores",
            "Select hybrid corn varieties with gray leaf spot resistance",
        ],
        "voice_text": {
            "en": "Corn gray leaf spot detected. Rectangular gray lesions visible between leaf veins. Spray triazole fungicide and practice crop rotation.",
            "ta": "மக்காச்சோள சாம்பல் இலைப்புள்ளி நோய் கண்டறியப்பட்டுள்ளது. இலை நரம்புகளுக்கு இடையே சாம்பல் நிற புள்ளிகள் உள்ளன. ட்ரையசோல் பூஞ்சைக் கொல்லியைப் பயன்படுத்தவும்.",
            "si": "ඉරිඟු අළු පත්‍ර ලප රෝගය හඳුනාගෙන ඇත. පත්‍ර නහර අතර අළු පැහැති ලප දැකිය හැක. දිලීර නාශක යොදා බෝග මාරුව සිදු කරන්න.",
        },
    },
    "Corn_(maize)___Common_rust_": {
        "en_name": "Corn Common Rust",
        "severity": "medium",
        "en_symptoms": "Golden-brown to cinnamon-brown pustules erupt on both upper and lower leaf surfaces, releasing powdery spores.",
        "en_solution": "Apply foliar fungicide such as Pyraclostrobin if pustules cover greater than 10% of ear leaves before silking.",
        "en_prevention": [
            "Plant rust-resistant hybrids",
            "Plant early in the season to evade peak rust spore flights",
            "Avoid late summer high-humidity nitrogen surges",
        ],
        "voice_text": {
            "en": "Corn common rust detected. Cinnamon-brown powdery pustules on foliage. Apply Pyraclostrobin fungicide if widespread.",
            "ta": "மக்காச்சோள துரு நோய் கண்டறியப்பட்டுள்ளது. இலைகளில் பழுப்பு நிற தடிப்புகள் உள்ளன. பைராக்ளோஸ்ட்ரோபின் பூஞ்சைக் கொல்லியைத் தெளிக்கவும்.",
            "si": "ඉරිඟු සාමාන්‍ය මලකඩ රෝගය හඳුනාගෙන ඇත. දුඹුරු පැහැති කුඩු සහිත බිබිලි දක්නට ලැබේ. දිලීර නාශක යොදන්න.",
        },
    },
    "Corn_(maize)___Northern_Leaf_Blight": {
        "en_name": "Corn Northern Leaf Blight",
        "severity": "high",
        "en_symptoms": "Large cigar-shaped elongated gray-green to tan lesions (1 to 6 inches long) progressing from lower to upper canopy.",
        "en_solution": "Apply systemic fungicide (Azoxystrobin or Propiconazole) during early silking if lower leaves show extensive lesions.",
        "en_prevention": [
            "Incorporate resistant hybrid seeds",
            "Practice minimum 2-year crop rotation",
            "Bury crop debris deep into soil after harvest",
        ],
        "voice_text": {
            "en": "Northern corn leaf blight detected. Long cigar-shaped tan lesions on leaves. Apply Azoxystrobin fungicide promptly.",
            "ta": "மக்காச்சோள வடக்கு இலைக்கருகல் நோய் கண்டறியப்பட்டுள்ளது. சுருட்டு வடிவ பெரிய கருகல் புள்ளிகள் உள்ளன. அசாக்ஸிஸ்ட்ரோபின் பூஞ்சைக் கொல்லியைப் பயன்படுத்தவும்.",
            "si": "ඉරිඟු උතුරු පත්‍ර අංගමාරය හඳුනාගෙන ඇත. දිගටි අළු පැහැති ලප දැකිය හැක. වහාම දිලීර නාශක ප්‍රතිකාර කරන්න.",
        },
    },
    "Corn_(maize)___healthy": {
        "en_name": "Corn (Healthy)",
        "severity": "none",
        "en_symptoms": "Broad deep green leaves with clean venation and sturdy stalk development without discoloration or lesions.",
        "en_solution": "No chemical intervention required. Continue balanced nitrogen, phosphorus, and potassium fertilization.",
        "en_prevention": [
            "Maintain uniform crop spacing",
            "Ensure sufficient soil moisture throughout tasseling and silking",
            "Routine pest monitoring for armyworms and stem borers",
        ],
        "voice_text": {
            "en": "Your corn crop is healthy and strong. Maintain timely irrigation and nitrogen schedules.",
            "ta": "உங்கள் மக்காச்சோள பயிர் நலமாக உள்ளது. முறையான நீர்ப்பாசனம் மற்றும் உர நிர்வாகத்தைத் தொடரவும்.",
            "si": "ඔබගේ ඉරිඟු බෝගය ඉතා සරුසාරව නීරෝගීව පවතී. නියමිත පරිදි පොහොර සහ ජලය සපයන්න.",
        },
    },

    # --- GRAPE (4 classes) ---
    "Grape___Black_rot": {
        "en_name": "Grape Black Rot",
        "severity": "high",
        "en_symptoms": "Small reddish-brown circular spots on leaves; berries turn brown, shrivel into hard black mummies covered with pycnidia.",
        "en_solution": "Spray Mancozeb, Captan, or Myclobutanil fungicides starting at early shoot growth (3 to 5 inches) through veraison.",
        "en_prevention": [
            "Remove and destroy all mummified grape clusters from vines and ground",
            "Prune grape canopies to allow air drying and sun penetration",
            "Manage weeds beneath trellis lines to decrease humidity",
        ],
        "voice_text": {
            "en": "Grape black rot detected. Shriveled black berries and leaf spots. Spray Mancozeb fungicide and remove mummified fruit.",
            "ta": "திராட்சை கருப்பு அழுகல் நோய் கண்டறியப்பட்டுள்ளது. இலைப்புள்ளிகள் மற்றும் உலர்ந்த திராட்சைக் கொத்துகள் உள்ளன. மான்கோசெப் பூஞ்சைக் கொல்லியைத் தெளிக்கவும்.",
            "si": "මිදි කළු කුණුවීමේ රෝගය හඳුනාගෙන ඇත. වියළී ගිය මිදි ගෙඩි ඉවත් කර මැන්කොසෙබ් දිලීර නාශකය යොදන්න.",
        },
    },
    "Grape___Esca_(Black_Measles)": {
        "en_name": "Grape Esca (Black Measles)",
        "severity": "high",
        "en_symptoms": "Tiger-stripe patterns of yellow and brown interveinal necrosis on leaves; berries show dark speckling and cracking.",
        "en_solution": "No direct chemical cure exists. Prune out decayed wood well below cankers, and seal wounds with pruning sealant.",
        "en_prevention": [
            "Avoid heavy pruning during rainy periods to prevent spore entry",
            "Disinfect pruning shears regularly between vine cuts",
            "Remove severely infected vines to safeguard surrounding vineyard",
        ],
        "voice_text": {
            "en": "Grape Esca detected. Tiger-stripe necrosis on leaves. Prune infected wood cleanly and seal all cut wounds.",
            "ta": "திராட்சை எஸ்கா நோய் கண்டறியப்பட்டுள்ளது. இலைகளில் புலி வரி வடிவ கருகல் காணப்படுகிறது. பாதிக்கப்பட்ட பகுதிகளை கவாத்து செய்து வெட்டு காயங்களை மூடவும்.",
            "si": "මිදි එස්කා රෝගය හඳුනාගෙන ඇත. පත්‍ර මත ඉරි සහිත වියළීම් දැකිය හැක. ආසාදිත අතු කපා තුවාල ආලේපන යොදන්න.",
        },
    },
    "Grape___Leaf_blight_(Isariopsis_Leaf_Spot)": {
        "en_name": "Grape Leaf Blight",
        "severity": "medium",
        "en_symptoms": "Irregular brown necrotic lesions on foliage with dark margins, causing leaf scorching and premature defoliation.",
        "en_solution": "Spray copper oxychloride or Dithane M-45 after fruit harvest or during early symptom manifestation.",
        "en_prevention": [
            "Prune old foliage after harvest to reduce fungal spore count",
            "Improve canopy ventilation with trellis wire adjustments",
            "Apply protective copper spray before onset of rainy spells",
        ],
        "voice_text": {
            "en": "Grape leaf blight detected. Brown necrotic leaf spots are spreading. Spray copper oxychloride fungicide.",
            "ta": "திராட்சை இலைக்கருகல் நோய் கண்டறியப்பட்டுள்ளது. இலைகளில் பழுப்பு நிற கருகல் புள்ளிகள் உள்ளன. காப்பர் ஆக்ஸிகுளோரைடு பூஞ்சைக் கொல்லியைப் பயன்படுத்தவும்.",
            "si": "මිදි පත්‍ර අංගමාරය හඳුනාගෙන ඇත. පත්‍ර මත දුඹුරු ලප හටගනී. කොපර් දිලීර නාශක යොදන්න.",
        },
    },
    "Grape___healthy": {
        "en_name": "Grape (Healthy)",
        "severity": "none",
        "en_symptoms": "Foliage is lush, uniformly green, free from spots or mildew, and vines display vigorous shoot elongation.",
        "en_solution": "No chemical treatment needed. Maintain canopy management, vine training, and drip irrigation.",
        "en_prevention": [
            "Maintain summer shoot positioning and tucking",
            "Mulch vineyard floor to suppress weeds",
            "Monitor vine mineral balance with annual petiole testing",
        ],
        "voice_text": {
            "en": "Your grapevines are healthy and thriving. Continue balanced watering and canopy training.",
            "ta": "உங்கள் திராட்சை கொடி ஆரோக்கியமாக உள்ளது. கொடிகளை ஒழுங்காக கட்டி நீர்ப்பாசனத்தைப் பராமரிக்கவும்.",
            "si": "ඔබගේ මිදි වැල ඉතා නීරෝගී තත්ත්වයේ පවතී. සාමාන්‍ය වැල් පුහුණු කිරීම් හා නඩත්තු ඉදිරියට ගෙන යන්න.",
        },
    },

    # --- ORANGE (1 class) ---
    "Orange___Haunglongbing_(Citrus_greening)": {
        "en_name": "Orange Huanglongbing (Citrus Greening)",
        "severity": "high",
        "en_symptoms": "Asymmetrical yellow blotching across leaf veins, small lopsided bitter fruits that stay green at the bottom, and twig dieback.",
        "en_solution": "There is no cure for bacterial HLB. Remove and destroy infected trees to prevent psyllid vector spread. Control citrus psyllids with imidacloprid.",
        "en_prevention": [
            "Plant certified disease-free citrus nursery stock",
            "Aggressively control Asian Citrus Psyllids using insecticidal soaps or systemic insecticides",
            "Quarantine orchard against outside untreated citrus plant material",
        ],
        "voice_text": {
            "en": "Citrus greening disease detected. Asymmetric yellowing on leaves. Control psyllid insect vectors and remove infected branches.",
            "ta": "ஆரஞ்சு சிட்ரஸ் கிரீனிங் நோய் கண்டறியப்பட்டுள்ளது. இலைகளில் சமச்சீரற்ற மஞ்சள் நிறம் உள்ளது. பூச்சி வெக்டர்களைக் கட்டுப்படுத்தி பாதிக்கப்பட்ட மரங்களை அகற்றவும்.",
            "si": "දොඩම් කොළවීමේ රෝගය හඳුනාගෙන ඇත. පත්‍ර මත අසමමිතික කහ පැහැයක් ගනී. කෘමි මර්ධනය සිදු කර රෝගී අතු ඉවත් කරන්න.",
        },
    },

    # --- PEACH (2 classes) ---
    "Peach___Bacterial_spot": {
        "en_name": "Peach Bacterial Spot",
        "severity": "high",
        "en_symptoms": "Angular, water-soaked dark lesions on leaf tips and margins that turn purple-brown and drop out, leaving a shot-hole appearance.",
        "en_solution": "Apply preventive oxytetracycline or copper bactericide sprays at dormant season and petal fall. Avoid over-fertilizing with nitrogen.",
        "en_prevention": [
            "Select peach varieties with high bacterial spot tolerance",
            "Install windbreaks to minimize sandblasting wind injury to leaves",
            "Prune during dry sunny weather only",
        ],
        "voice_text": {
            "en": "Peach bacterial spot detected. Shot-hole dark lesions on leaves. Apply copper bactericide spray before harvest.",
            "ta": "பீச் பாக்டீரியா புள்ளி நோய் கண்டறியப்பட்டுள்ளது. இலைகளில் துளைகளுடன் கூடிய கரும் புள்ளிகள் உள்ளன. காப்பர் பாக்டீரியா நாசினியைத் தெளிக்கவும்.",
            "si": "පීච් බැක්ටීරියා ලප රෝගය හඳුනාගෙන ඇත. පත්‍ර මත සිදුරු සහිත ලප දැකිය හැක. කොපර් ප්‍රතිකාර යොදන්න.",
        },
    },
    "Peach___healthy": {
        "en_name": "Peach (Healthy)",
        "severity": "none",
        "en_symptoms": "Clean, smooth spear-shaped bright green leaves without spotting, gumming, or curl symptoms.",
        "en_solution": "No chemical spray needed. Maintain proper fruit thinning, soil mulching, and irrigation schedule.",
        "en_prevention": [
            "Thin fruit clusters to prevent branch breakage",
            "Apply dormant copper sprays in late fall to prevent leaf curl",
            "Paint tree trunks white to safeguard against winter sunscald",
        ],
        "voice_text": {
            "en": "Your peach tree is completely healthy. Continue routine pruning and moisture management.",
            "ta": "உங்கள் பீச் மரம் ஆரோக்கியமாக உள்ளது. சீரான நீர்ப்பாசனம் மற்றும் கவாத்து முறைகளை தொடரவும்.",
            "si": "ඔබගේ පීච් ගස ඉතා නීරෝගී තත්ත්වයේ ඇත. සාමාන්‍ය නඩත්තු කටයුතු කරගෙන යන්න.",
        },
    },

    # --- PEPPER (2 classes) ---
    "Pepper,_bell___Bacterial_spot": {
        "en_name": "Pepper Bacterial Spot",
        "severity": "high",
        "en_symptoms": "Small, circular to irregular water-soaked spots on leaves that turn dark brown with yellow borders, causing severe leaf drop.",
        "en_solution": "Spray copper hydroxide mixed with Mancozeb every 7 to 10 days during warm, damp periods. Discard severely infected seedlings.",
        "en_prevention": [
            "Use certified pathogen-free or hot-water treated seeds",
            "Avoid handling wet plants during field operations",
            "Implement drip irrigation rather than overhead sprinklers",
        ],
        "voice_text": {
            "en": "Pepper bacterial spot detected. Water-soaked brown spots on foliage. Spray copper hydroxide with Mancozeb.",
            "ta": "குடைமிளகாய் பாக்டீரியா புள்ளி நோய் கண்டறியப்பட்டுள்ளது. இலைகளில் பழுப்பு புள்ளிகள் உள்ளன. காப்பர் ஹைட்ராக்சைடு மற்றும் மான்கோசெப் தெளிக்கவும்.",
            "si": "බෙල් පෙපර් බැක්ටීරියා ලප රෝගය හඳුනාගෙන ඇත. පත්‍ර මත තෙත සහිත දුඹුරු ලප දැකිය හැක. කොපර් දිලීර නාශක යොදන්න.",
        },
    },
    "Pepper,_bell___healthy": {
        "en_name": "Pepper (Healthy)",
        "severity": "none",
        "en_symptoms": "Broad glossy green leaves with strong branching, healthy white blossoms, and zero discoloration.",
        "en_solution": "No treatment required. Maintain steady moisture and provide balanced calcium and magnesium nutrients.",
        "en_prevention": [
            "Provide consistent watering to prevent blossom end rot",
            "Stake pepper plants early to support heavy fruit load",
            "Scout regularly for aphids and whiteflies",
        ],
        "voice_text": {
            "en": "Your pepper plant is healthy and flourishing. Keep soil consistently moist.",
            "ta": "உங்கள் மிளகாய் செடி ஆரோக்கியமாக உள்ளது. சீரான ஈரப்பதத்தைப் பராமரிக்கவும்.",
            "si": "ඔබගේ මිරිස් ශාකය ඉතා නීරෝගීව පවතී. පසෙහි තෙතමනය නිසි පරිදි පවත්වා ගන්න.",
        },
    },

    # --- POTATO (3 classes) ---
    "Potato___Early_blight": {
        "en_name": "Potato Early Blight",
        "severity": "high",
        "en_symptoms": "Target-board dark brown spots with concentric rings starting on older bottom leaves, causing yellowing and dieback.",
        "en_solution": "Apply chlorothalonil or Mancozeb fungicide sprays at first spot detection. Remove diseased lower foliage.",
        "en_prevention": [
            "Plant certified disease-free seed tubers",
            "Rotate solanaceous crops on a 3-year cycle",
            "Avoid nitrogen deficiency that weakens plant immunity",
        ],
        "voice_text": {
            "en": "Potato early blight detected. Concentric target rings on lower leaves. Spray chlorothalonil fungicide and remove infected leaves.",
            "ta": "உருளைக்கிழங்கு முன் பருவ கருகல் நோய் கண்டறியப்பட்டுள்ளது. இலைகளில் வளைய வடிவ புள்ளிகள் உள்ளன. குளோரோதலோனில் பூஞ்சைக் கொல்லியைப் பயன்படுத்தவும்.",
            "si": "අර්තාපල් මුල් අංගමාරය හඳුනාගෙන ඇත. පත්‍ර මත වළලු ආකාර ලප දක්නට ලැබේ. ක්ලෝරෝතැලොනිල් දිලීර නාශකය යොදන්න.",
        },
    },
    "Potato___Late_blight": {
        "en_name": "Potato Late Blight",
        "severity": "high",
        "en_symptoms": "Rapidly spreading dark water-soaked leaf lesions with white fungal down on leaf undersides in humid cool weather.",
        "en_solution": "Apply systemic fungicides such as Metalaxyl, Ridomil Gold, or Cymoxanil immediately. Destroy severely blighted hills.",
        "en_prevention": [
            "Destroy volunteer potatoes and cull piles before planting season",
            "Maintain well-hilled soil ridges to safeguard tubers from spore wash",
            "Spray protective fungicides ahead of prolonged cool rains",
        ],
        "voice_text": {
            "en": "Potato late blight detected. Dangerous water-soaked lesions spreading rapidly. Apply Ridomil Gold systemic fungicide immediately.",
            "ta": "உருளைக்கிழங்கு பின் பருவ கருகல் நோய் கண்டறியப்பட்டுள்ளது. நீர் கோர்த்த கரும் புள்ளிகள் உள்ளன. உடனடியாக ரிடோமில் கோல்ட் பூஞ்சைக் கொல்லியைத் தெளிக்கவும்.",
            "si": "අර්තාපල් පසු අංගමාරය හඳුනාගෙන ඇත. පත්‍ර මත තෙත් වූ කළු ලප වේගයෙන් පැතිරේ. වහාම රිඩොමිල් ගෝල්ඩ් දිලීර නාශකය යොදන්න.",
        },
    },
    "Potato___healthy": {
        "en_name": "Potato (Healthy)",
        "severity": "none",
        "en_symptoms": "Lush dark green canopy, robust compound leaves with smooth edges and no blight spots or leaf rolling.",
        "en_solution": "No chemical spray needed. Maintain proper hilling around stems and keep soil evenly moist.",
        "en_prevention": [
            "Hill soil around potato stems periodically as plants grow",
            "Avoid excessive overhead irrigation near harvest time",
            "Monitor for Colorado potato beetles and aphids",
        ],
        "voice_text": {
            "en": "Your potato crop is healthy and vigorous. Continue proper hilling and watering.",
            "ta": "உங்கள் உருளைக்கிழங்கு பயிர் ஆரோக்கியமாக உள்ளது. செடிகளைச் சுற்றி மண் அணைத்து நீர் பாய்ச்சவும்.",
            "si": "ඔබගේ අර්තාපල් බෝගය ඉතා නීරෝගී තත්ත්වයේ ඇත. නියමිත පරිදි පස් ගොඩගසා ජලය සපයන්න.",
        },
    },

    # --- RASPBERRY (1 class) ---
    "Raspberry___healthy": {
        "en_name": "Raspberry (Healthy)",
        "severity": "none",
        "en_symptoms": "Vibrant serrated green leaflets with silvery undersides, strong upright canes, and no spur blight or rust symptoms.",
        "en_solution": "No treatment required. Prune old fruited floricanes after summer harvest and trellis new primocanes.",
        "en_prevention": [
            "Remove dead two-year-old fruiting canes at ground level",
            "Maintain wide row spacing for cross-ventilation",
            "Keep mulch 2 inches away from cane bases",
        ],
        "voice_text": {
            "en": "Your raspberry plants are healthy and robust. Continue regular cane pruning and trellis support.",
            "ta": "உங்கள் ராஸ்பெர்ரி செடி ஆரோக்கியமாக உள்ளது. காய்ந்த கிளைகளை அகற்றி ஆதரவு கம்புகளை அமைக்கவும்.",
            "si": "ඔබගේ රාස්ප්බෙරි ශාකය නීරෝගීව පවතී. පැරණි වියළි කඳන් ඉවත් කර නඩත්තු කරන්න.",
        },
    },

    # --- SOYBEAN (1 class) ---
    "Soybean___healthy": {
        "en_name": "Soybean (Healthy)",
        "severity": "none",
        "en_symptoms": "Trifoliate leaves are uniformly green, broad, and unblemished by mosaic mottling, fungal pustules, or bacterial lesions.",
        "en_solution": "No treatment necessary. Maintain weed-free field borders and watch for pod borer emergence.",
        "en_prevention": [
            "Inoculate seeds with Rhizobium bacteria prior to planting",
            "Rotate crops with non-legume crops like maize",
            "Control broadleaf weeds that harbor viral vector pests",
        ],
        "voice_text": {
            "en": "Your soybean crop is in great health. Maintain weed suppression and standard field monitoring.",
            "ta": "உங்கள் சோயாபீன் பயிர் ஆரோக்கியமாக உள்ளது. களைகளை அகற்றி தொடர் கண்காணிப்பு செய்யவும்.",
            "si": "ඔබගේ සෝයාබෝංචි බෝගය ඉතා නීරෝගීව පවතී. වල් මර්ධනය හා නිසි නඩත්තුව කරගෙන යන්න.",
        },
    },

    # --- SQUASH (1 class) ---
    "Squash___Powdery_mildew": {
        "en_name": "Squash Powdery Mildew",
        "severity": "medium",
        "en_symptoms": "White powdery talcum-like spots expanding across both leaf surfaces and petioles, leading to premature leaf browning and drying.",
        "en_solution": "Spray neem oil, potassium bicarbonate, or sulfur fungicide at the first appearance of white powder.",
        "en_prevention": [
            "Select powdery mildew resistant squash cultivars",
            "Space vine hills widely for adequate air movement and direct sunlight",
            "Water with soaker hoses at base rather than spraying vines overhead",
        ],
        "voice_text": {
            "en": "Squash powdery mildew detected. White powdery spots spreading on leaves. Spray potassium bicarbonate or neem oil spray.",
            "ta": "பூசணி சாம்பல் நோய் கண்டறியப்பட்டுள்ளது. இலைகளில் வெள்ளை மாவு புள்ளிகள் உள்ளன. வேப்பெண்ணெய் அல்லது பொட்டாசியம் பைகார்பனேட் தெளிக்கவும்.",
            "si": "වට්ටක්කා අළු පුස් රෝගය හඳුනාගෙන ඇත. පත්‍ර මත සුදු පිටි වැනි ලප දක්නට ලැබේ. පොටෑසියම් බයිකාබනේට් හෝ කොහොඹ තෙල් යොදන්න.",
        },
    },

    # --- STRAWBERRY (2 classes) ---
    "Strawberry___Leaf_scorch": {
        "en_name": "Strawberry Leaf Scorch",
        "severity": "medium",
        "en_symptoms": "Numerous small irregular dark purple or brown spots on leaves that enlarge and cause entire leaf margins to look burnt or scorched.",
        "en_solution": "Apply captan or copper-based fungicide spray after harvest. Mow and remove old foliage in renovated beds.",
        "en_prevention": [
            "Plant certified disease-free strawberry runners",
            "Thin runners to avoid overcrowded dense plant mats",
            "Use drip tape under plastic mulch to keep leaves completely dry",
        ],
        "voice_text": {
            "en": "Strawberry leaf scorch detected. Purple-brown spots and scorched leaf edges. Apply copper-based fungicide spray.",
            "ta": "ஸ்ட்ராபெர்ரி இலை தீக்கல் நோய் கண்டறியப்பட்டுள்ளது. இலை விளிம்புகள் கருகியுள்ளன. காப்பர் பூஞ்சைக் கொல்லியைத் தெளிக்கவும்.",
            "si": "ස්ට්‍රෝබෙරි පත්‍ර පිලිස්සුම් රෝගය හඳුනාගෙන ඇත. පත්‍ර දාර දුඹුරු පැහැ වී පිලිස්සී ඇත. කොපර් දිලීර නාශක යොදන්න.",
        },
    },
    "Strawberry___healthy": {
        "en_name": "Strawberry (Healthy)",
        "severity": "none",
        "en_symptoms": "Glossy, deep green trifoliate leaves with vibrant crown development and zero purple spots or leaf curl.",
        "en_solution": "No treatment required. Maintain clean straw mulch under developing berries to keep fruit off moist soil.",
        "en_prevention": [
            "Renew beds every 3 to 4 years to maintain vigor",
            "Apply pine straw mulch to protect crowns through winter",
            "Monitor for spider mites and slugs under mulch",
        ],
        "voice_text": {
            "en": "Your strawberry plants are healthy and thriving. Maintain clean straw mulch and consistent drip watering.",
            "ta": "உங்கள் ஸ்ட்ராபெர்ரி செடி ஆரோக்கியமாக உள்ளது. வைக்கோல் மூடாக்கு அமைத்து சொட்டு நீர்ப்பாசனம் செய்யவும்.",
            "si": "ඔබගේ ස්ට්‍රෝබෙරි ශාකය ඉතා නීරෝගීව පවතී. පිදුරු වසුන් යොදා බිංදු ජල සම්පාදනය කරන්න.",
        },
    },

    # --- TOMATO (10 classes) ---
    "Tomato___Bacterial_spot": {
        "en_name": "Tomato Bacterial Spot",
        "severity": "high",
        "en_symptoms": "Small, greasy, water-soaked dark brown circular spots with yellow rings on leaves, causing defoliation and fruit scabbing.",
        "en_solution": "Apply copper hydroxide spray mixed with Mancozeb fungicide. Avoid working in fields when foliage is wet.",
        "en_prevention": [
            "Use certified pathogen-free seeds and disease-free transplants",
            "Implement 2 to 3 year rotation away from peppers and tomatoes",
            "Utilize drip irrigation to keep canopy dry",
        ],
        "voice_text": {
            "en": "Tomato bacterial spot detected. Water-soaked dark spots with yellow halos on leaves. Spray copper hydroxide with Mancozeb.",
            "ta": "தக்காளி பாக்டீரியா புள்ளி நோய் கண்டறியப்பட்டுள்ளது. இலைகளில் மஞ்சள் வளையங்களுடன் கூடிய கருப்பு புள்ளிகள் உள்ளன. காப்பர் ஹைட்ராக்சைடு தெளிக்கவும்.",
            "si": "තක්කාලි බැක්ටීරියා ලප රෝගය හඳුනාගෙන ඇත. කහ වළලු සහිත කළු ලප දක්නට ලැබේ. කොපර් හයිඩ්‍රොක්සයිඩ් යොදන්න.",
        },
    },
    "Tomato___Early_blight": {
        "en_name": "Tomato Early Blight",
        "severity": "high",
        "en_symptoms": "Circular brown spots with yellow halos and characteristic concentric ring pattern, starting on lowest leaves and moving up.",
        "en_solution": "Apply Mancozeb or Chlorothalonil fungicide spray. Prune and remove infected bottom leaves immediately.",
        "en_prevention": [
            "Practice crop rotation avoiding solanaceous crops",
            "Mulch heavily around tomato base to prevent soil splash",
            "Water at the base with drip hoses",
        ],
        "voice_text": {
            "en": "Tomato Early Blight was detected in your crop. Brown circular spots with concentric rings are on leaves. Apply Mancozeb fungicide and remove infected leaves.",
            "ta": "தக்காளி ஆரம்ப கால கருகல் நோய் கண்டறியப்பட்டுள்ளது. இலைகளில் வளைய வடிவிலான பழுப்பு புள்ளிகள் உள்ளன. மான்கோசெப் பூஞ்சைக் கொல்லியைத் தெளித்து பாதிக்கப்பட்ட இலைகளை அகற்றவும்.",
            "si": "තක්කාලි මුල් අංගමාර රෝගය හඳුනාගෙන ඇත. පත්‍ර මත වළලු ආකාර දුඹුරු ලප දැකිය හැක. මැන්කොසෙබ් දිලීර නාශකය යොදා රෝගී පත්‍ර ඉවත් කරන්න.",
        },
    },
    "Tomato___Late_blight": {
        "en_name": "Tomato Late Blight",
        "severity": "high",
        "en_symptoms": "Large, irregular water-soaked dark lesions on foliage with white fungal growth on leaf undersides, rapid wilting and brown fruit rot.",
        "en_solution": "Apply systemic fungicide such as Metalaxyl or Ridomil Gold immediately. Bag and safely dispose of heavily infected plants.",
        "en_prevention": [
            "Plant late-blight resistant tomato varieties",
            "Destroy any volunteer tomato or potato plants nearby",
            "Provide maximum plant spacing for rapid air drying",
        ],
        "voice_text": {
            "en": "Tomato late blight detected. Fast spreading dark water-soaked lesions. Spray Ridomil Gold systemic fungicide immediately.",
            "ta": "தக்காளி பின் பருவ கருகல் நோய் கண்டறியப்பட்டுள்ளது. நீர் கோர்த்த கரும் புள்ளிகள் வேகமாக பரவுகின்றன. உடனடியாக ரிடோமில் கோல்ட் பூஞ்சைக் கொல்லியைப் பயன்படுத்தவும்.",
            "si": "තක්කාලි පසු අංගමාරය හඳුනාගෙන ඇත. තෙත් වූ කළු ලප වේගයෙන් පැතිරේ. වහාම රිඩොමිල් ගෝල්ඩ් දිලීර නාශකය යොදන්න.",
        },
    },
    "Tomato___Leaf_Mold": {
        "en_name": "Tomato Leaf Mold",
        "severity": "medium",
        "en_symptoms": "Pale green to yellow spots on upper leaf surfaces, with olive-green to gray velvety mold growing on corresponding undersides.",
        "en_solution": "Apply copper-based or chlorothalonil fungicides. Increase greenhouse or field ventilation and reduce relative humidity below 85%.",
        "en_prevention": [
            "Prune lower sucker branches to increase airflow",
            "Avoid late afternoon watering so foliage dries before evening",
            "Sterilize greenhouse structures between crop cycles",
        ],
        "voice_text": {
            "en": "Tomato leaf mold detected. Yellow spots with velvety mold underneath. Spray copper fungicide and improve ventilation.",
            "ta": "தக்காளி இலை பூஞ்சை நோய் கண்டறியப்பட்டுள்ளது. இலைகளின் கீழ் ஆலிவ்-பச்சை நிற பூஞ்சை உள்ளது. காப்பர் பூஞ்சைக் கொல்லியைப் பயன்படுத்தவும்.",
            "si": "තක්කාලි පත්‍ර පුස් රෝගය හඳුනාගෙන ඇත. පත්‍ර යට අළු පැහැති පුස් හටගනී. වාතාශ්‍රය වැඩි කර කොපර් දිලීර නාශක යොදන්න.",
        },
    },
    "Tomato___Septoria_leaf_spot": {
        "en_name": "Tomato Septoria Leaf Spot",
        "severity": "medium",
        "en_symptoms": "Numerous small circular spots (1 to 3 mm) with gray or white centers and dark brown margins, sprinkled with tiny black pycnidia specks.",
        "en_solution": "Apply Chlorothalonil, Maneb, or copper fungicides. Strip off infected lower foliage and burn or dispose safely.",
        "en_prevention": [
            "Stake or cage tomato plants to hold foliage above ground",
            "Mulch soil beneath plants to seal resting fungal spores",
            "Maintain 2 to 3 year crop rotation intervals",
        ],
        "voice_text": {
            "en": "Tomato Septoria leaf spot detected. Tiny circular spots with gray centers. Spray Chlorothalonil fungicide and prune bottom leaves.",
            "ta": "தக்காளி செப்டோரியா இலைப்புள்ளி நோய் கண்டறியப்பட்டுள்ளது. சாம்பல் மையத்துடன் கூடிய சிறிய வட்டப் புள்ளிகள் உள்ளன. குளோரோதலோனில் தெளிக்கவும்.",
            "si": "තක්කාලි සෙප්ටෝරියා පත්‍ර ලප රෝගය හඳුනාගෙන ඇත. අළු පැහැති කුඩා ලප දැකිය හැක. ක්ලෝරෝතැලොනිල් දිලීර නාශකය යොදන්න.",
        },
    },
    "Tomato___Spider_mites Two-spotted_spider_mite": {
        "en_name": "Tomato Two-Spotted Spider Mites",
        "severity": "high",
        "en_symptoms": "Yellow or white stippling on leaf surfaces, fine silken webbing across shoots, leading to bronzed, brittle, desiccated foliage.",
        "en_solution": "Apply insecticidal soap, neem oil, or specific miticides (Abamectin). Introduce predatory mites (Phytoseiulus persimilis) in greenhouses.",
        "en_prevention": [
            "Keep field dust down by wetting access pathways",
            "Spray undersides of leaves with strong streams of water",
            "Avoid broad-spectrum pyrethroid insecticides that exterminate beneficial predator insects",
        ],
        "voice_text": {
            "en": "Tomato spider mites detected. Fine webbing and yellow leaf stippling present. Spray neem oil or insecticidal soap on leaf undersides.",
            "ta": "தக்காளி சிலந்திப் பூச்சிகள் கண்டறியப்பட்டுள்ளன. இலைகளில் வலைகள் மற்றும் மஞ்சள் புள்ளிகள் உள்ளன. இலைகளின் அடிப்பகுதியில் வேப்பெண்ணெய் தெளிக்கவும்.",
            "si": "තක්කාලි මයිටා උවදුර හඳුනාගෙන ඇත. පත්‍ර මත සියුම් දැල් සහ කහ ලප දක්නට ලැබේ. කොහොඹ තෙල් හෝ කෘමිනාශක සබන් යොදන්න.",
        },
    },
    "Tomato___Target_Spot": {
        "en_name": "Tomato Target Spot",
        "severity": "medium",
        "en_symptoms": "Brown circular lesions on leaves with light brown centers and prominent dark concentric zones, causing leaf blight and sunken fruit spots.",
        "en_solution": "Spray azoxystrobin or chlorothalonil fungicides. Prune crowded tomato growth to encourage quick leaf drying.",
        "en_prevention": [
            "Implement adequate inter-row spacing",
            "Clear away all crop residues immediately post-harvest",
            "Refrain from overhead sprinkler irrigation",
        ],
        "voice_text": {
            "en": "Tomato target spot detected. Brown zoned circular spots on leaves. Apply azoxystrobin or chlorothalonil fungicide spray.",
            "ta": "தக்காளி இலக்கு புள்ளி நோய் கண்டறியப்பட்டுள்ளது. வட்ட வடிவ பழுப்பு புள்ளிகள் உள்ளன. அசோக்ஸிஸ்ட்ரோபின் பூஞ்சைக் கொல்லியைப் பயன்படுத்தவும்.",
            "si": "තක්කාලි ඉලක්ක ලප රෝගය හඳුනාගෙන ඇත. තද දුඹුරු වළලු සහිත ලප දක්නට ලැබේ. දිලීර නාශක යොදන්න.",
        },
    },
    "Tomato___Tomato_Yellow_Leaf_Curl_Virus": {
        "en_name": "Tomato Yellow Leaf Curl Virus",
        "severity": "high",
        "en_symptoms": "Upward curling and severe yellowing of leaf margins, stunted bushy plant growth, and massive floral abortion with zero fruit set.",
        "en_solution": "No chemical cure exists for viral infection. Uproot and bag infected plants. Control the whitefly insect vector with imidacloprid or yellow sticky cards.",
        "en_prevention": [
            "Plant TYLCV-resistant tomato cultivars",
            "Install fine 50-mesh insect netting in greenhouses",
            "Deploy yellow sticky traps to trap and monitor whitefly populations",
        ],
        "voice_text": {
            "en": "Tomato Yellow Leaf Curl Virus detected. Upward curled yellow leaves with severe stunting. Control whitefly insect vectors and remove infected plants.",
            "ta": "தக்காளி மஞ்சள் இலை சுருள் வைரஸ் நோய் கண்டறியப்பட்டுள்ளது. இலைகள் மேல்நோக்கி சுருண்டு மஞ்சளாகியுள்ளன. வெள்ளை ஈக்களைக் கட்டுப்படுத்தி நோயுற்ற செடிகளை அகற்றவும்.",
            "si": "තක්කාලි කහ පත්‍ර කොඩවීම් වෛරසය හඳුනාගෙන ඇත. පත්‍ර ඉහළට හැකිලී කහ පැහැ වේ. සුදු මැස්සන් මර්ධනය කර රෝගී පැළ ඉවත් කරන්න.",
        },
    },
    "Tomato___Tomato_mosaic_virus": {
        "en_name": "Tomato Mosaic Virus",
        "severity": "high",
        "en_symptoms": "Mottled alternating light and dark green patterns on leaves, puckered fern-like strap leaves, and uneven internal browning of fruits.",
        "en_solution": "No chemical spray can cure viruses. Remove and destroy infected plants. Wash hands and tools with 10% trisodium phosphate or nonfat dry milk.",
        "en_prevention": [
            "Grow certified mosaic-resistant varieties",
            "Never use tobacco products near tomato crops to prevent mechanical transfer",
            "Disinfect all stakes, tools, and greenhouse benches before transplanting",
        ],
        "voice_text": {
            "en": "Tomato Mosaic Virus detected. Mottled light and dark green leaf patterns. Remove infected plants and disinfect hands and tools.",
            "ta": "தக்காளி மொசைக் வைரஸ் நோய் கண்டறியப்பட்டுள்ளது. இலைகளில் வெளிறிய மற்றும் கரும் பச்சை மொசைக் கோலங்கள் உள்ளன. பாதிக்கப்பட்ட செடிகளை அகற்றி கருவிகளை கிருமி நீக்கம் செய்யவும்.",
            "si": "තක්කාලි මොසැයික් වෛරසය හඳුනාගෙන ඇත. පත්‍ර මත ලා සහ තද කොළ පැහැති පුල්ලි දක්නට ලැබේ. රෝගී පැළ ඉවත් කර උපකරණ විෂබීජහරණය කරන්න.",
        },
    },
    "Tomato___healthy": {
        "en_name": "Tomato (Healthy)",
        "severity": "none",
        "en_symptoms": "Foliage is lush, deep green, robust, and shows zero curling, spots, powdery mold, or pest stippling.",
        "en_solution": "No treatment required. Maintain even soil moisture, prune suckers, and provide balanced tomato fertilizer.",
        "en_prevention": [
            "Support plants with stakes or cages to keep vines off soil",
            "Apply organic mulch to retain root moisture and even temperature",
            "Inspect underside of leaves weekly for early insect or fungal signs",
        ],
        "voice_text": {
            "en": "Your tomato crop is completely healthy. Keep soil consistently watered and maintain regular staking.",
            "ta": "உங்கள் தக்காளி பயிர் முற்றிலும் ஆரோக்கியமாக உள்ளது. சீரான நீர்ப்பாசனம் மற்றும் பராமரிப்பைத் தொடரவும்.",
            "si": "ඔබගේ තක්කාලි බෝගය ඉතා නීරෝගී තත්ත්වයේ ඇත. නියමිත පරිදි ජලය සපයා රඳවනයන් යොදන්න.",
        },
    },
}


def get_disease_info(disease_key: str) -> Dict[str, Any]:
    """
    Returns disease metadata for a given class key.
    If the class is not pre-registered in DISEASE_DATA, automatically
    synthesizes a structured entry with clean English names and TTS voice explanations.
    """
    if disease_key in DISEASE_DATA:
        return DISEASE_DATA[disease_key]

    # Auto-synthesize metadata for newly added custom crops / diseases
    parts = disease_key.split("___") if "___" in disease_key else [disease_key, "Condition"]
    crop_name = parts[0].replace("_", " ").strip()
    disease_name = parts[1].replace("_", " ").strip() if len(parts) > 1 else "Condition"

    is_healthy = "healthy" in disease_name.lower() or "healthy" in crop_name.lower()

    if is_healthy:
        formatted_name = f"{crop_name} (Healthy)"
        severity = "none"
        symptoms = f"The {crop_name} foliage is healthy, vibrant, and shows no visible signs of pathogen infection or pest distress."
        solution = f"No chemical treatment required. Continue standard balanced watering, weed management, and soil aeration."
        prevention = [
            f"Maintain proper spacing and air circulation around {crop_name} plants",
            "Monitor foliage regularly for early disease or insect symptoms",
            "Ensure proper drainage and avoid water stagnation at the roots",
        ]
        voice_en = f"Your {crop_name} plant is completely healthy. Continue routine watering and balanced nutrition."
        voice_ta = f"உங்கள் {crop_name} பயிர் முற்றிலும் ஆரோக்கியமாக உள்ளது. வழக்கமான பராமரிப்பைத் தொடரவும்."
        voice_si = f"ඔබගේ {crop_name} බෝගය නීරෝගී තත්ත්වයේ පවතී. සාමාන්‍ය නඩත්තු කටයුතු කරගෙන යන්න."
    else:
        formatted_name = f"{crop_name} {disease_name}".strip()
        severity = "medium"
        symptoms = f"Leaf discoloration, spots, or lesions consistent with {disease_name} observed on {crop_name} foliage."
        solution = f"Isolate affected foliage to prevent spread. Apply recommended protective spray for {disease_name} and consult local agricultural guidance."
        prevention = [
            "Practice crop rotation with non-host species",
            "Disinfect pruning tools and remove infected plant debris",
            "Water at the base using drip irrigation to keep leaves dry",
        ]
        voice_en = f"{formatted_name} was detected on your {crop_name} crop. Isolate infected leaves and apply appropriate protective treatment."
        voice_ta = f"{crop_name} பயிரில் {disease_name} நோய் கண்டறியப்பட்டுள்ளது. பாதிக்கப்பட்ட இலைகளை அகற்றி தகுந்த பாதுகாப்பு மருந்தை இடவும்."
        voice_si = f"{crop_name} බෝගයේ {disease_name} රෝග ලක්ෂණ හඳුනාගෙන ඇත. ආසාදිත පත්‍ර ඉවත් කර සුදුසු ප්‍රතිකාර යොදන්න."

    return {
        "en_name": formatted_name,
        "severity": severity,
        "en_symptoms": symptoms,
        "en_solution": solution,
        "en_prevention": prevention,
        "voice_text": {
            "en": voice_en,
            "ta": voice_ta,
            "si": voice_si,
        },
    }
