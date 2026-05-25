# Firebase Functions Backend for Gemini AI

This backend proxy allows your Flutter web app to call Gemini AI without CORS restrictions.

## Features

- ✅ Bypasses CORS restrictions for web apps
- ✅ Secure API key storage on backend
- ✅ Rate limiting protection
- ✅ Image analysis endpoint
- ✅ Text generation endpoint
- ✅ Health check endpoint

## Setup Instructions

### 1. Install Firebase CLI

```bash
npm install -g firebase-tools
firebase login
```

### 2. Initialize Firebase Functions

```bash
cd d:\Flutter\agridose
firebase init functions
```

Select:
- Use existing project: `agridose` (or your project ID)
- Language: JavaScript
- ESLint: Yes (optional)
- Install dependencies: Yes

### 3. Install Dependencies

```bash
cd functions
npm install
```

### 4. Set Environment Variables (Optional but Recommended)

Store your Gemini API key securely:

```bash
firebase functions:config:set gemini.api_key="AIzaSyAs40G0aBTA0hcpVcH3k6AM5gsextgnTWs"
```

Then update `functions/index.js` line 10:
```javascript
const GEMINI_API_KEY = functions.config().gemini?.api_key || "YOUR_FALLBACK_KEY";
```

### 5. Test Locally (Optional)

```bash
cd functions
npm run serve
```

This starts the Firebase emulator at `http://127.0.0.1:5001`

### 6. Deploy to Firebase

```bash
firebase deploy --only functions
```

Wait 2-3 minutes for deployment. You'll get URLs like:
```
✔ functions[analyzeImage] Deployed!
   https://us-central1-YOUR-PROJECT.cloudfunctions.net/analyzeImage

✔ functions[generateText] Deployed!
   https://us-central1-YOUR-PROJECT.cloudfunctions.net/generateText

✔ functions[health] Deployed!
   https://us-central1-YOUR-PROJECT.cloudfunctions.net/health
```

### 7. Update Flutter App

Edit `lib/services/backend_api_service.dart` line 16:

```dart
static const String _baseUrl = 'https://us-central1-YOUR-PROJECT.cloudfunctions.net';
```

### 8. Use Backend API in Your App

Replace `GeminiService` calls with `BackendApiService`:

```dart
// OLD (Direct Gemini - CORS issues on web)
final gemini = GeminiService();
gemini.initialize();
final result = await gemini.analyzeWithPrompt(imageBytes, prompt);

// NEW (Backend proxy - works on web!)
final backend = BackendApiService();
final result = await backend.analyzeImage(
  imageBytes: imageBytes,
  prompt: prompt,
);
```

## API Endpoints

### POST /analyzeImage
Analyze image with Gemini AI

**Request:**
```json
{
  "imageBase64": "base64_encoded_image_data",
  "prompt": "Your prompt here",
  "model": "gemini-2.5-flash"  // optional
}
```

**Response:**
```json
{
  "success": true,
  "result": "JSON response from Gemini",
  "model": "gemini-2.5-flash"
}
```

### POST /generateText
Generate text with Gemini AI

**Request:**
```json
{
  "prompt": "Your prompt here",
  "model": "gemini-2.5-flash"  // optional
}
```

**Response:**
```json
{
  "success": true,
  "result": "Generated text from Gemini",
  "model": "gemini-2.5-flash"
}
```

### GET /health
Check backend health

**Response:**
```json
{
  "status": "healthy",
  "timestamp": "2026-02-19T10:30:00.000Z",
  "geminiConfigured": true
}
```

## Cost Considerations

### Firebase Functions Pricing
- **Free tier**: 2M invocations/month, 400k GB-seconds, 200k CPU-seconds
- **Blaze plan** (pay-as-you-go): $0.40 per million invocations

### Gemini API Pricing
- **Free tier**: 1,500 requests/day
- Rate limit: 15 RPM (requests per minute)

For your app usage, you'll likely stay within free tiers!

## Testing

Test your deployed functions:

```bash
# Health check
curl https://us-central1-YOUR-PROJECT.cloudfunctions.net/health

# Analyze image (replace with your actual base64 image)
curl -X POST https://us-central1-YOUR-PROJECT.cloudfunctions.net/analyzeImage \
  -H "Content-Type: application/json" \
  -d '{
    "imageBase64": "iVBORw0KG...",
    "prompt": "Identify this plant"
  }'
```

## Troubleshooting

**Error: CORS not enabled**
- Make sure `cors: true` is set in function options
- Check Firebase Functions logs: `firebase functions:log`

**Error: API key not configured**
- Set environment variable: `firebase functions:config:set gemini.api_key="YOUR_KEY"`
- Or hardcode it in `index.js` (not recommended for production)

**Error: Rate limit exceeded**
- Implement rate limiting on your Flutter side
- Wait 60 seconds between requests when you see 429 errors
- Consider upgrading to Gemini Pro tier

**Deployment fails**
- Check Node.js version: `node --version` (should be 18+)
- Update Firebase CLI: `npm install -g firebase-tools@latest`
- Check billing is enabled on Firebase Console

## Next Steps

1. Deploy functions: `firebase deploy --only functions`
2. Copy your function URL
3. Update `backend_api_service.dart` with the URL
4. Test on web: `flutter run -d chrome`
5. All AI features will work! 🎉

## Support

- Firebase Functions docs: https://firebase.google.com/docs/functions
- Gemini API docs: https://ai.google.dev/docs
- Issue? Check logs: `firebase functions:log`
