# TalkMate AI (version 1)

## 1. Backend on Render
1. Push this folder to a new GitHub repo.
2. Render > New > Web Service > pick the repo.
3. Root directory: `backend`
4. Build command: `pip install -r requirements.txt`
5. Start command: `uvicorn main:app --host 0.0.0.0 --port $PORT`
6. Add the environment variable `GROQ_API_KEY`. Never put the key in the code.

## 2. Android app (needs Flutter and Android Studio)
In this folder run:

    flutter create --platforms=android .

Then edit `android/app/src/main/AndroidManifest.xml`. Add inside `<manifest>`:

    <uses-permission android:name="android.permission.INTERNET"/>

Inside the existing `<queries>` block add (needed for speech):

    <intent><action android:name="android.intent.action.TTS_SERVICE"/></intent>

Run with your Render address:

    flutter run --dart-define=API=https://YOUR-APP.onrender.com

Build an installable file:

    flutter build apk --dart-define=API=https://YOUR-APP.onrender.com

## Next steps
Voice input, alarms and reminders, writing practice, planner, progress, Rive animals.
