# OlahRasa Mobile — Tracker & Achievement

## 1. Module Overview

OlahRasa is a mobile application designed to promote healthier eating habits and encourage university students to cook independently.

The **Tracker & Achievement** module enables users to monitor their cooking activities, track nutritional intake, manage weekly nutrition targets, and earn achievements based on their cooking progress.

This module integrates with the Django backend through REST APIs and collaborates with the Authentication, Recipe, and Voting & Bookmark modules.

## 2. Features

| Feature | Description |
|---|---|
| Cooking Streak | Displays current and longest consecutive cooking streaks. |
| Weekly Activity | Visualizes cooking activities from Monday to Sunday. |
| Nutrition Progress | Tracks weekly protein, carbohydrate, and fat intake. |
| Nutrition Target | Supports creating, viewing, updating, and deleting weekly nutrition targets. |
| Cooking History | Displays recently completed recipes and their nutritional information. |
| Achievements | Displays earned achievements and progress toward locked achievements. |
| Bookmarked Recipes | Displays saved recipes and provides navigation to recipe details. |

All personalized Tracker data is retrieved from the backend using authenticated API requests.

## 3. Technology Stack

- **Frontend:** Flutter, Dart, Material Design, Google Fonts (Sen).
- **Backend:** Django, Django REST Framework, Django ORM.
- **Authentication:** Token-based authentication.
- **Integration:** REST API and HTTP package.
- **Version Control:** Git and GitHub.
- **CI/CD:** GitHub Actions.
- **Backend Deployment:** Platform Web Service (PWS).

## 4. Weekly Development and Setup Instructions

The following stages describe the recommended setup and verification process for each development week.

### Week 1 — Project Setup and UI Implementation

**Development scope:**

- Initialize the Flutter development environment.
- Implement the Tracker dashboard layout.
- Develop reusable Tracker widgets.
- Apply the application's color palette and Sen typography.
- Integrate the Tracker page with the navigation system.

**Setup instructions:**

```bash
git clone https://github.com/Tugas-Kelompok-PBP-D-10/OlahRasa_mobile.git
cd OlahRasa_mobile
flutter doctor
flutter pub get
dart run build_runner build --delete-conflicting-outputs
```

**Expected outcome:**

The Flutter project can be launched, and the Tracker dashboard is accessible through the application's navigation system.

### Week 2 — Backend and REST API Integration

**Development scope:**

- Implement Tracker REST API endpoints.
- Develop Dart models for API responses.
- Integrate cooking streaks and weekly activities.
- Integrate nutrition progress and cooking history.
- Implement nutrition target CRUD operations.
- Integrate token-based authentication.

**Backend setup:**

```bash
git clone https://github.com/Tugas-Kelompok-PBP-D-10/main.git OlahRasa_backend
cd OlahRasa_backend
python -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
python manage.py migrate
python manage.py check
python manage.py runserver 8000
```

For Windows, activate the virtual environment using:

```bash
.venv\Scripts\activate
```

**Frontend setup:**

Open a separate terminal in the Flutter project directory:

```bash
flutter pub get
flutter run -d chrome \
  --web-hostname=127.0.0.1 \
  --web-port=3000 \
  --dart-define=API_BASE_URL=http://127.0.0.1:8000 \
  --dart-define=AUTH_API_URL=http://127.0.0.1:8000
```

**Expected outcome:**

Authenticated users can access personalized Tracker data and manage their weekly nutrition targets.

### Week 3 — Cross-Module Integration and Deployment

**Development scope:**

- Integrate Complete Cooking from the Recipe module.
- Integrate bookmarked recipes from the Voting & Bookmark module.
- Update cooking history, streaks, nutrition progress, and achievements.
- Implement loading, empty, and error states.
- Perform integration testing.
- Contribute to CI/CD configuration and APK build compatibility.

**Update the project:**

```bash
git switch main
git pull --ff-only origin main
flutter pub get
dart run build_runner build --delete-conflicting-outputs
```

**Run quality checks:**

```bash
dart format --set-exit-if-changed lib test
flutter analyze
flutter test
```

**Run with the deployed backend:**

```bash
flutter run -d chrome \
  --dart-define=API_BASE_URL=https://hafiza-nurul-olahrasa.pws.cs.ui.ac.id \
  --dart-define=AUTH_API_URL=https://hafiza-nurul-olahrasa.pws.cs.ui.ac.id
```

**Build the Android APK:**

```bash
flutter build apk --release \
  --dart-define=API_BASE_URL=https://hafiza-nurul-olahrasa.pws.cs.ui.ac.id
```

The generated APK is located at:

```text
build/app/outputs/flutter-apk/app-release.apk
```

**Expected outcome:**

The Tracker module works with other application modules, retrieves data from the deployed backend, and is compatible with the Android release build.

## 5. Project Structure

```text
lib/
├── config/
│   └── api_config.dart
├── models/
│   ├── tracker_dashboard.dart
│   ├── cooking_history.dart
│   └── nutrition_target.dart
├── pages/
│   └── tracker_page.dart
├── services/
│   ├── tracker_api.dart
│   ├── auth_state.dart
│   └── voting_api.dart
└── widgets/
    └── tracker/
        ├── weekly_activity_card.dart
        ├── nutrition_progress_card.dart
        ├── cooking_history_card.dart
        ├── achievement_card.dart
        └── bookmarked_recipes_card.dart
```

## 6. API Documentation

| HTTP Method | Endpoint | Description |
|---|---|---|
| GET | `/tracker/api/dashboard/` | Retrieve dashboard data |
| GET | `/tracker/api/history/` | Retrieve cooking history |
| GET | `/tracker/api/nutrition-target/` | Retrieve nutrition targets |
| POST | `/tracker/api/nutrition-target/` | Create or update nutrition targets |
| DELETE | `/tracker/api/nutrition-target/` | Delete nutrition targets |
| GET | `/api-voting/v1/bookmarks/` | Retrieve bookmarked recipes |

Protected API requests use token-based authentication:

```http
Authorization: Token <user_token>
```

## 7. Cross-Module Integration

### Authentication Module

Provides authentication tokens and user profile information. Tracker data is associated with the authenticated user.

### Recipe Module

The Complete Cooking feature records cooking activities through the backend. These activities contribute to cooking streaks, weekly activity, nutritional intake, cooking history, and achievement progress.

### Voting & Bookmark Module

Provides bookmarked recipes that are displayed on the Tracker dashboard. Users can navigate directly to recipe details from their saved recipes.

## 8. Testing Checklist

- [ ] User authentication and authorization.
- [ ] Cooking streak retrieval and updates.
- [ ] Weekly activity visualization.
- [ ] Nutrition progress calculation and display.
- [ ] Nutrition target creation.
- [ ] Nutrition target retrieval.
- [ ] Nutrition target modification.
- [ ] Nutrition target deletion.
- [ ] Cooking history retrieval.
- [ ] Achievement progress updates.
- [ ] Bookmark integration.
- [ ] Complete Cooking integration.
- [ ] Loading, empty, and error handling.
- [ ] Android APK compatibility.

## 9. AI Usage Disclosure

### AI Tools Used

**OpenAI ChatGPT** was used as an AI-assisted development and learning tool throughout the implementation of the Tracker & Achievement module.

AI assistance included technical explanations, code generation, debugging, refactoring suggestions, integration guidance, and documentation drafting.

### Prompt Strategy

An iterative and context-based prompting strategy was used to obtain suggestions relevant to the existing project architecture.

The prompts generally followed these principles:

- Provide existing source code, API responses, error messages, and UI references as context.
- Break down implementation into smaller, manageable development tasks.
- Request solutions aligned with the Platform-Based Programming course tutorials.
- Prioritize real backend integration instead of hardcoded or dummy data.
- Preserve existing working functionality when modifying source code.
- Request explanations of implementation decisions rather than relying solely on generated code.
- Refine solutions based on actual testing results and error messages.

Examples of representative prompts include:

> Help me integrate the Tracker dashboard with the existing Django REST API without using hardcoded data.

> Implement nutrition target CRUD operations while preserving the existing dashboard functionality.

> Help me integrate bookmarked recipes using the existing Voting API instead of creating a separate API.

> Analyze this GitHub Actions error and suggest a fix without breaking the existing application features.

These examples are paraphrased representations of the prompting approach rather than verbatim conversation transcripts.

### Specific AI-Assisted Components

| Component | AI Assistance |
|---|---|
| Tracker UI | Widget structure, layout suggestions, and reusable component code. |
| Data Models | JSON parsing and Dart model implementation. |
| Django REST API | Endpoint structure, serializers, permissions, and API integration guidance. |
| Cooking Streak | Integration of backend streak data into Flutter widgets. |
| Weekly Activity | Activity visualization and progress indicator implementation. |
| Nutrition Progress | Circular progress indicators and nutritional data mapping. |
| Nutrition Target CRUD | Form validation, API requests, loading states, and error handling. |
| Authentication | Token-based request headers and authenticated dashboard access. |
| Recipe Integration | Debugging Complete Cooking requests and Tracker synchronization. |
| Bookmark Integration | Reusing the existing Voting API and implementing bookmarked recipe cards. |
| Onboarding | Landing page, authentication flow, and legal page implementation guidance. |
| Git and GitHub | Branch management, commit messages, and merge conflict resolution. |
| CI/CD | Workflow configuration, formatting issues, static analysis, testing, and APK build troubleshooting. |
| Documentation | Drafting and organizing this README. |

### Human Contributions and Verification

The developer remained actively involved throughout the development process by:

- Defining module requirements and implementation priorities.
- Providing existing source code, UI references, and backend API responses.
- Selecting and adapting AI-generated suggestions.
- Implementing changes within the actual project repository.
- Running the Django backend and Flutter application locally.
- Testing API integration and reporting errors.
- Coordinating integration with other team members.
- Managing Git branches, commits, and pull requests.
- Reviewing and resolving integration issues.

AI-generated code was not assumed to be correct automatically. Suggestions were evaluated through iterative implementation, debugging, and testing.

AI assistance was used extensively, including the generation of implementation code, rather than solely for syntax correction or conceptual explanations.

The developer remains responsible for understanding, reviewing, maintaining, and verifying the final implementation.

Link AI chatbot : 
https://chatgpt.com/share/6b17cab7-d0f0-83ec-8ac0-ee2c6bc756c9

## 10. Developer Contributions

- Tracker & Achievement module implementation.
- Django REST API development and integration.
- Nutrition target CRUD functionality.
- Cooking streak, weekly activity, and cooking history integration.
- Recipe and Bookmark cross-module integration.
- Reusable navigation and Tracker widgets.
- Onboarding and legal page contributions.
- CI/CD and Android build compatibility contributions.

---

**OlahRasa — Track what you eat, Feel what you gain.**

Platform-Based Programming (PBP) Final Project.