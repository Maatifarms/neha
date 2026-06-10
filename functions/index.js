const { onCall, HttpsError } = require("firebase-functions/v2/https");
const { defineSecret } = require("firebase-functions/params");
const OpenAI = require("openai");

const openaiKey = defineSecret("OPENAI_API_KEY");

// Proxy: analyze a medical report via OCR text
exports.analyzeReport = onCall({ secrets: [openaiKey] }, async (request) => {
  if (!request.auth) {
    throw new HttpsError("unauthenticated", "Must be signed in.");
  }

  const { text, language } = request.data;
  if (!text || !language) {
    throw new HttpsError("invalid-argument", "text and language are required.");
  }

  const openai = new OpenAI({ apiKey: openaiKey.value() });

  const prompt = `Analyze this medical report text. Provide a simple explanation in ${language} for a caretaker. Identify abnormal values and explain their daily life impact.
FORMAT: JSON { summary, alerts: [{parameter, value, status, explanation}], tips: [] }`;

  const completion = await openai.chat.completions.create({
    model: "gpt-3.5-turbo-0125",
    response_format: { type: "json_object" },
    messages: [
      {
        role: "system",
        content: `You are a medical analyst for Indian caretakers. Always reply in ${language}. Include disclaimer: "This is for informational purposes only. Please consult a doctor." in ${language}.`,
      },
      { role: "user", content: `${prompt}\n\nReport Text: ${text}` },
    ],
  });

  return JSON.parse(completion.choices[0].message.content);
});

// Proxy: explain a medicine name in Hindi
exports.getMedicineExplanation = onCall({ secrets: [openaiKey] }, async (request) => {
  if (!request.auth) {
    throw new HttpsError("unauthenticated", "Must be signed in.");
  }

  const { medicineName } = request.data;
  if (!medicineName) {
    throw new HttpsError("invalid-argument", "medicineName is required.");
  }

  const openai = new OpenAI({ apiKey: openaiKey.value() });

  const completion = await openai.chat.completions.create({
    model: "gpt-3.5-turbo",
    messages: [
      {
        role: "system",
        content: "You are a medical assistant for caretakers in India. Explain what a medicine is used for in one simple, clear sentence in Hindi. Use friendly tone. Do not give dosage advice. Start with \"यह दवा...\"",
      },
      { role: "user", content: `Explain this medicine: ${medicineName}` },
    ],
    temperature: 0.7,
  });

  return completion.choices[0].message.content;
});

// Proxy: get disease knowledge
exports.getDiseaseKnowledge = onCall({ secrets: [openaiKey] }, async (request) => {
  if (!request.auth) {
    throw new HttpsError("unauthenticated", "Must be signed in.");
  }

  const { disease, language } = request.data;
  if (!disease || !language) {
    throw new HttpsError("invalid-argument", "disease and language are required.");
  }

  const openai = new OpenAI({ apiKey: openaiKey.value() });

  const prompt = `Explain the disease '${disease}' for a caretaker in simple ${language}.
Sections: What is it, Symptoms, Do's and Don'ts, Diet.
FORMAT: JSON { title, whatIsIt, symptoms: [], dos: [], donts: [], diet: [] }`;

  const completion = await openai.chat.completions.create({
    model: "gpt-3.5-turbo-0125",
    response_format: { type: "json_object" },
    messages: [
      {
        role: "system",
        content: `You are a healthcare knowledge assistant. Reply in simple ${language}. Include disclaimer.`,
      },
      { role: "user", content: prompt },
    ],
  });

  return JSON.parse(completion.choices[0].message.content);
});
