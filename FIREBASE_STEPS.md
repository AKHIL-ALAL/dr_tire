# Firebase Configuration & Data Verification Guide

You are close! The app is code-complete, but it needs your unique **Firebase Keys** to talk to the Google servers. Without these, it cannot send OTPs, log you in, or save data.

## Step 1: Get Your Keys (2 Minutes)
1.  Open the [Firebase Console](https://console.firebase.google.com/) in your browser.
2.  Click on your **Dr. Tire** project.
3.  Click the **Gear Icon** ⚙️ (Project Settings) at the top left.
4.  Scroll down to the "Your apps" section.
    *   **If you see a Web App (</> icon):** Click it to inspect.
    *   **If not:** Click "Add app", select the **Web (</>)** icon, name it "Dr Tire Web", and register it.
5.  **Select "Config"** (do NOT select "npm" or "CDN").
6.  You will see a code block `const firebaseConfig = { ... }`.
7.  **COPY** the values inside the curly braces.

## Step 2: Paste Keys into Code
1.  Go to your code editor.
2.  Open the file: `lib/firebase_options.dart`.
3.  Replace the placeholder text (`YOUR_API_KEY_HERE`, etc.) with the values you just copied.
    *   `apiKey`
    *   `authDomain`
    *   `projectId`
    *   ...and the rest.
4.  **Save the file.**

## Step 3: Enable Authentication Methods
1.  Back in Firebase Console, go to **Build > Authentication** in the left menu.
2.  Click the **Sign-in method** tab.
3.  Ensure **Phone** is enabled.
4.  Ensure **Google** is enabled.
5.  **Click "edit" (pencil icon) on the Google provider.**
6.  Look for **"Web SDK configuration"**.
7.  Copy the **Web client ID**. (It looks like `1234...apps.googleusercontent.com`).

## Step 6: Enable "People API" (Crucial for Google Sign-In)
**This is the error you just saw.** Google needs explicit permission to read the "User Profile" (Name/Photo).

1.  Click this exact link (it matches your project ID):
    [Enable People API for Project 338700369584](https://console.developers.google.com/apis/api/people.googleapis.com/overview?project=338700369584)
2.  Click the blue **ENABLE** button.
3.  Wait 1-2 minutes for it to propagate.

## Step 7: Restart & Test
1.  Restart the app (`R` in terminal).
2.  Try "Continue with Google" again.
3.  It should now work perfectly!

## Step 4: Create Database (Free Mode)
1.  Go to **Build > Firestore Database**.
2.  Click **Create Database**.
3.  **Location**: Keep default (e.g., `nam5` or `us-central`).
4.  **Security Rules**: Select **Start in test mode**. (This is critical to avoid billing/permission issues for now).
5.  Click **Create**.

## Step 5: Enable Storage (For Warranty Photos)
1.  Go to **Build > Storage**.
2.  Click **Get Started**.
3.  **Test Mode**: Select **Start in test mode**.
4.  Click **Next** -> **Done**.

## Step 6: Enable "People API" (Crucial for Google Sign-In)
**This is the error you just saw.** Google needs explicit permission to read the "User Profile" (Name/Photo).
