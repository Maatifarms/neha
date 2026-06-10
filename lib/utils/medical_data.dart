class MedicalData {
  // Simple mapping of disease to safe/expected medicine categories
  static const Map<String, List<String>> diseaseToCategories = {
    'Diabetes': ['Anti-dibetic', 'Insulin', 'Sugar Control'],
    'Fever': ['Antipyretic', 'Painkiller', 'Antibiotic'],
    'Hypertension': ['Blood Pressure', 'Antihypertensive'],
    'Infection': ['Antibiotic', 'Antifungal', 'Antiviral'],
    'Asthma': ['Inhaler', 'Bronchodilator'],
  };

  // Common medicines and their expected categories/indications
  static const Map<String, Map<String, dynamic>> medicines = {
    'Metformin': {
      'category': 'Anti-dibetic',
      'indication': 'Diabetes',
      'hindi': 'यह दवा शुगर (Diabetes) को कंट्रोल करने के लिए है।',
    },
    'Paracetamol': {
      'category': 'Antipyretic',
      'indication': 'Fever',
      'hindi': 'यह दवा बुखार और दर्द कम करने के लिए है।',
    },
    'Crocin': {
      'category': 'Antipyretic',
      'indication': 'Fever',
      'hindi': 'यह दवा बुखार और दर्द कम करने के लिए है।',
    },
    'Amlodipine': {
      'category': 'Blood Pressure',
      'indication': 'Hypertension',
      'hindi': 'यह दवा ब्लड प्रेशर को कंट्रोल करने के लिए है।',
    },
    'Insulin': {
      'category': 'Insulin',
      'indication': 'Diabetes',
      'hindi': 'यह इंजेक्शन शुगर को कंट्रोल करने के लिए है।',
    },
    'Amoxicillin': {
      'category': 'Antibiotic',
      'indication': 'Infection',
      'hindi': 'यह एक एंटीबायोटिक है जो इन्फेक्शन को ठीक करती है।',
    },
  };
}
