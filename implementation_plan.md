# Implementation Plan - Razorpay Donation Integration

Integrate a "Hindi-first, emotional" donation experience into Project NEHA using Razorpay for payments and Firebase Cloud Functions for secure backend verification.

## User Review Required

> [!IMPORTANT]
> **Razorpay Credentials**: You will need to provide your Razorpay **Key ID** and **Key Secret**. These should be added to your Firebase project's secrets or environment configuration.
> **Deployment**: Since I cannot deploy Cloud Functions for you, you will need to run `firebase deploy --only functions` after I create the function files.

## Proposed Changes

### 1. Flutter App Configuration

#### [MODIFY] [pubspec.yaml](file:///c:/Users/ojhar/dream%20one/pubspec.yaml)
- Add `razorpay_flutter: ^1.3.7`
- Add `cloud_functions: ^5.0.0`

### 2. Backend Logic (Firebase Cloud Functions)

#### [NEW] [functions/index.js](file:///c:/Users/ojhar/dream%20one/functions/index.js)
- Implement `createDonationOrder`: Generates a Razorpay Order ID.
- Implement `verifyDonationPayment`: Validates the `razorpay_signature` and saves the full record to Firestore.

#### [NEW] [functions/package.json](file:///c:/Users/ojhar/dream%20one/functions/package.json)
- Add dependencies: `firebase-functions`, `firebase-admin`, `razorpay`.

### 3. Frontend UI & Logic

#### [NEW] [lib/services/donation_service.dart](file:///c:/Users/ojhar/dream%20one/lib/services/donation_service.dart)
- Handle Razorpay events (`SUCCESS`, `ERROR`, `EXTERNAL_WALLET`).
- Connect to Cloud Functions for order creation and verification.

#### [MODIFY] [home_screen.dart](file:///c:/Users/ojhar/dream%20one/lib/screens/home_screen.dart)
- Add the donation impact card in Hindi:
  - "यह ऐप सभी के लिए मुफ्त है" (This app is free for everyone)
  - "आप चाहें तो सहायता कर सकते हैं" (You can help if you wish)
  - "₹100 = 1 मरीज की मदद 7 दिन" (Impact message)
- Implementation of the "Support" button.

### 4. Data Storage Structure
A new collection `donations` will be used with the following fields:
- `amount`: Number (in paise/INR)
- `userId`: String (Auth UID)
- `paymentId`: String (Razorpay Payment ID)
- `orderId`: String (Razorpay Order ID)
- `signature`: String (Verification signature)
- `status`: String ('captured' or 'verified')
- `createdAt`: Timestamp

## Verification Plan

### Automated/Manual Verification
1. **Mock Flow**: Test the UI rendering on `HomeScreen`.
2. **Order Creation**: Verify that `createDonationOrder` returns a valid `order_id`.
3. **Razorpay Checkout**: Trigger the Razorpay UI (requires real/test Key ID).
4. **Backend Verification**: Validate that the signature check works and data is correctly written to Firestore.
5. **Language Check**: Ensure all Hindi strings are accurately rendered.

## Open Questions

> [!IMPORTANT]
> 1. Do you already have a Razorpay account and have you generated the API keys?
> 2. Should we offer multiple donation amounts (e.g., ₹100, ₹500, ₹1000) or stick to a single default option as mentioned in your example?
