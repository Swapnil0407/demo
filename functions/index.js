/**
 * Firebase Cloud Functions for AgriSmart AI
 * Backend proxy for Gemini API to bypass CORS restrictions
 */

const { onRequest } = require("firebase-functions/v2/https");
const { GoogleGenerativeAI } = require("@google/generative-ai");
const cors = require("cors")({ origin: true });

// Initialize Gemini AI with your API key
// Store API key in Firebase Functions environment
const GEMINI_API_KEY = process.env.GEMINI_API_KEY;
const genAI = new GoogleGenerativeAI(GEMINI_API_KEY);

// Single source of truth for model name — must match AppConstants.geminiModel in Flutter
// Change this ONE constant to upgrade model across all endpoints
const GEMINI_DEFAULT_MODEL = "gemini-2.0-flash";

// Accepted model prefixes — used to reject invalid/mistyped model names early
const VALID_MODEL_PREFIXES = ["gemini-"];

/** Validate model name and return it or throw a clear error */
function resolveModel(requestedModel) {
  const model = (requestedModel || GEMINI_DEFAULT_MODEL).trim();
  const isValid = VALID_MODEL_PREFIXES.some((prefix) => model.startsWith(prefix));
  if (!isValid) {
    throw Object.assign(new Error(`Invalid model name: "${model}". Must start with one of: ${VALID_MODEL_PREFIXES.join(", ")}`), { statusCode: 400 });
  }
  return model;
}

/**
 * Analyze Image with Gemini AI
 * POST /analyzeImage
 * Body: { imageBase64: string, prompt: string, model?: string }
 */
exports.analyzeImage = onRequest({ 
  cors: true,
  timeoutSeconds: 300,
  memory: "512MiB",
  secrets: ["GEMINI_API_KEY"]
}, async (req, res) => {
  // Enable CORS
  return cors(req, res, async () => {
    const startTime = Date.now();
    try {
      console.log("=== analyzeImage called ===");
      
      // Only allow POST
      if (req.method !== "POST") {
        console.error("Method not allowed:", req.method);
        return res.status(405).json({ error: "Method not allowed" });
      }

      const { imageBase64, prompt, model: requestedModel } = req.body;
      const model = resolveModel(requestedModel);

      // Validate input
      if (!imageBase64 || !prompt) {
        console.error("Missing required fields");
        return res.status(400).json({ 
          error: "Missing required fields: imageBase64, prompt" 
        });
      }

      console.log(`Image size: ${imageBase64.length} chars (base64)`);
      console.log(`Prompt length: ${prompt.length}`);
      console.log(`Model: ${model}`);

      // Initialize model
      const generativeModel = genAI.getGenerativeModel({
        model: model,
        generationConfig: {
          temperature: 0.1,
          topK: 20,
          topP: 0.8,
          maxOutputTokens: 2048,
        },
      });

      // Convert base64 to buffer
      const imageBuffer = Buffer.from(imageBase64, "base64");

      // Detect MIME type
      let mimeType = "image/jpeg";
      if (imageBuffer[0] === 0x89 && imageBuffer[1] === 0x50) {
        mimeType = "image/png";
      } else if (imageBuffer[0] === 0x52 && imageBuffer[1] === 0x49) {
        mimeType = "image/webp";
      } else if (imageBuffer[0] === 0x47 && imageBuffer[1] === 0x49) {
        mimeType = "image/gif";
      }

      console.log(`Image: ${mimeType}, ${imageBuffer.length} bytes (${(imageBuffer.length / 1024).toFixed(1)} KB)`);

      // Call Gemini API
      console.log("Calling Gemini API...");
      const result = await generativeModel.generateContent([
        {
          inlineData: {
            mimeType: mimeType,
            data: imageBase64,
          },
        },
        { text: prompt },
      ]);

      const response = await result.response;
      const text = response.text();

      const duration = Date.now() - startTime;
      console.log(`✓ Gemini response received in ${duration}ms`);
      console.log(`Response length: ${text.length} chars`);
      console.log(`Response preview: ${text.substring(0, 300)}...`);
      
      // Parse and validate the response
      try {
        const cleaned = text.trim().replace(/```json\n?/g, '').replace(/```/g, '').trim();
        const json = JSON.parse(cleaned);
        console.log(`Parsed crop/soil: ${json.type} - ${json.name} (confidence: ${json.confidence})`);
        
        // Reject "Unknown" responses - force Gemini to provide real identification
        if (json.name && (json.name.toLowerCase().includes('unknown') || json.name.toLowerCase().includes('unidentified'))) {
          console.warn(`⚠️ Gemini returned "${json.name}" - this should not happen!`);
        }
      } catch (e) {
        console.warn('Could not parse response as JSON for validation:', e.message);
      }

      // Return result
      return res.status(200).json({
        success: true,
        result: text,
        model: model,
        processingTime: duration,
      });

    } catch (error) {
      const duration = Date.now() - startTime;
      console.error("=== Gemini API ERROR ===");
      console.error("Error type:", error.constructor.name);
      console.error("Error message:", error.message);
      console.error("Time elapsed:", duration, "ms");
      if (error.stack) console.error("Stack:", error.stack);
      
      // Return pre-tagged status codes (e.g. from resolveModel)
      if (error.statusCode) {
        return res.status(error.statusCode).json({ error: error.message });
      }

      // Check for rate limit
      const errorMsg = error.message?.toLowerCase() || "";
      if (errorMsg.includes("429") || errorMsg.includes("quota") || errorMsg.includes("rate limit")) {
        console.error("RATE LIMIT DETECTED");
        return res.status(429).json({
          error: "Rate limit exceeded. Please try again in a moment.",
          retryAfter: 60,
        });
      }

      // Check for unknown/unavailable model
      if (errorMsg.includes("404") || errorMsg.includes("not found") || errorMsg.includes("not supported")) {
        console.error(`MODEL NOT AVAILABLE: ${model}`);
        return res.status(404).json({
          error: `Model "${model}" is not available. Check GEMINI_DEFAULT_MODEL in index.js.`,
        });
      }

      // Check for timeout
      if (errorMsg.includes("timeout") || errorMsg.includes("deadline")) {
        console.error("TIMEOUT DETECTED");
        return res.status(504).json({
          error: "Request timeout. Please try with a smaller image.",
        });
      }

      return res.status(500).json({
        error: error.message || "Failed to analyze image",
        details: process.env.NODE_ENV === "development" ? error.stack : undefined,
      });
    }
  });
});

/**
 * Generate Text with Gemini AI (for crop calendar, etc.)
 * POST /generateText
 * Body: { prompt: string, model?: string }
 */
exports.generateText = onRequest({ 
  cors: true,
  secrets: ["GEMINI_API_KEY"]
}, async (req, res) => {
  return cors(req, res, async () => {
    try {
      if (req.method !== "POST") {
        return res.status(405).json({ error: "Method not allowed" });
      }

      const { prompt, model: requestedModel } = req.body;
      const model = resolveModel(requestedModel);

      if (!prompt) {
        return res.status(400).json({ error: "Missing required field: prompt" });
      }

      const generativeModel = genAI.getGenerativeModel({
        model: model,
        generationConfig: {
          temperature: 0.3,
          topK: 20,
          topP: 0.9,
          maxOutputTokens: 4096,
        },
      });

      console.log(`Generating text with model: ${model}`);

      const result = await generativeModel.generateContent(prompt);
      const response = await result.response;
      const text = response.text();

      console.log("Text generation successful");

      return res.status(200).json({
        success: true,
        result: text,
        model: model,
      });

    } catch (error) {
      console.error("Text generation error:", error);
      return res.status(500).json({
        error: error.message || "Failed to generate text",
      });
    }
  });
});

/**
 * Health check endpoint
 * GET /health
 */
exports.health = onRequest({ cors: true }, (req, res) => {
  return cors(req, res, async () => {
    res.status(200).json({
      status: "healthy",
      timestamp: new Date().toISOString(),
      geminiConfigured: !!GEMINI_API_KEY && GEMINI_API_KEY !== "YOUR_API_KEY",
    });
  });
});
