# BODYWISE AI (Flutter) - first pass

Your Entire Health. One Intelligent App.

## Run
    flutter create . --platforms=android,ios   # generates android/ and ios/ folders (keeps lib/)
    flutter pub get
    flutter run
    # optional AI backend:
    flutter run --dart-define=AI_PROXY_URL=https://your-backend/ai

Camera/gallery: add `NSCameraUsageDescription` and `NSPhotoLibraryUsageDescription` to ios/Runner/Info.plist.
NOTE: this code was written without a Flutter compiler available. Run `flutter analyze` first and fix any small issues.

## Done in this pass
Onboarding (6 steps, skippable, safe calorie/protein/water targets), profile summary, 5-tab shell
(Home, Food, Activity, Reports, AI Coach), dashboard with rings, "What Should I Do Next?", water logging,
Indian food search + meal logging, photo scan flow with editable estimate, workout checklist, weekly report,
AI coach chat with medical-safety guardrails, data export (JSON) and delete, local persistence.

## Not built yet (be clear)
Login (email/mobile/Google/Apple), backend + PostgreSQL/Supabase, HealthKit / Health Connect, real food recognition and barcode scan,
push notifications, sleep and health-records screens, gamification, family profiles, weekly diet/shopping planner, localisation.
Steps, sleep and weekly charts are DEMO DATA and labelled as such in the UI.

## AI backend contract
POST AI_PROXY_URL  {system, messages:[{role,content}]} -> {reply}
POST AI_PROXY_URL/food {imageBase64} -> {name,kcal,protein,carbs,fat,fibre}
Keep model API keys on your server, never in the app.
