# 🌍 Smart Trip Planner

**A collaborative, all-in-one travel companion app designed to make group trip planning effortless.**

Smart Trip Planner helps friends and families organize every detail of their adventures in one place. From creating day-by-day itineraries and splitting expenses to voting on activities and chatting in real-time, this app eliminates the chaos of group travel.

![App Screenshot](https://images.unsplash.com/photo-1469854523086-cc02fe5d8800?w=1280&h=720&fit=crop)

## ✨ Key Features

*   **📅 Interactive Itinerary**: Plan your trip hour-by-hour with a clean, drag-and-drop friendly interface.
*   **💰 Expense Tracking**: Built-in splitwise-style expense manager. Log costs, split bills automatically, and track who owes whom.
*   **📊 Group Polls**: Democratize decision-making. Vote on destinations, hotels, or restaurants effectively.
*   **💬 Integrated Chat**: Discuss plans directly within the app without switching to other messengers.
*   **🎨 AI-Enhanced Visuals**: Dynamic trip cover images powered by AI and Unsplash integration for a premium aesthetic.
*   **💎 Modern UI/UX**: Features a "Glassmorphism" design, dark mode support, and smooth animations inspired by top-tier travel apps.

## 🛠️ Tech Stack

*   **Frontend**: Flutter (Mobile & Web)
*   **Backend**: Django Rest Framework (Python)
*   **State Management**: Bloc / Cubit
*   **Database**: SQLite (Development) / PostgreSQL (Production ready)
*   **Authentication**: JWT (JSON Web Tokens)

## 🚀 Getting Started

Follow these instructions to set up the project locally.

### Prerequisites
*   [Flutter SDK](https://flutter.dev/docs/get-started/install)
*   [Python 3.8+](https://www.python.org/downloads/)
*   [Git](https://git-scm.com/)

### 1. Backend Setup

Navigate to the backend directory and set up the virtual environment.

```bash
# internal backend
cd backend

# Create virtual environment
python -m venv venv

# Activate virtual environment
# Windows:
..\venv\Scripts\activate
# Mac/Linux:
source ../venv/bin/activate

# Install dependencies
pip install -r requirements.txt

# Run Migrations
python manage.py migrate

# Start the server
python manage.py runserver
```
*The backend runs on `http://127.0.0.1:8000/`*

### 2. Frontend Setup

Open a new terminal and navigate to the frontend directory.

```bash
cd frontend

# Get Flutter dependencies
flutter pub get

# Run the app (Web recommended for development)
flutter run -d chrome
```

## 📂 Project Structure

```
smarttrip/
├── backend/            # Django Backend
│   ├── api/           # API Endpoints
│   ├── trips/         # Trip Management App
│   └── users/         # Authentication App
│
└── frontend/           # Flutter Frontend
    ├── lib/
    │   ├── core/      # Services, Theme, Utils
    │   ├── features/  # Auth, Trips, Chat, Expenses
    │   └── main.dart  # Entry point
    └── pubspec.yaml   # Dependencies
```

## 🤝 Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

1.  Fork the project
2.  Create your Feature Branch (`git checkout -b feature/AmazingFeature`)
3.  Commit your Changes (`git commit -m 'Add some AmazingFeature'`)
4.  Push to the Branch (`git push origin feature/AmazingFeature`)
5.  Open a Pull Request

## 📄 License

This project is open-source and available under the [MIT License](LICENSE).
