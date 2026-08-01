# 🚌 ShubhYatra — Bus Ticket Booking App

<p align="center">
  <img src="https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white"/>
  <img src="https://img.shields.io/badge/Node.js-339933?style=for-the-badge&logo=nodedotjs&logoColor=white"/>
  <img src="https://img.shields.io/badge/MySQL-4479A1?style=for-the-badge&logo=mysql&logoColor=white"/>
  <img src="https://img.shields.io/badge/Firebase-FFCA28?style=for-the-badge&logo=firebase&logoColor=black"/>
  <img src="https://img.shields.io/badge/Express.js-000000?style=for-the-badge&logo=express&logoColor=white"/>
</p>

<p align="center">
  <b>A full-stack Android application that digitizes the bus ticket booking experience for Indian travelers.</b><br/>
  Built with Flutter, Node.js, Express, and MySQL — featuring real-time seat selection, dynamic pricing, and dual-role architecture.
</p>

---

## ✨ Features

### 👤 Traveler Side
- 🔐 Firebase Authentication — Register, Login, Forgot Password
- 🔍 Search buses by Source, Destination & Date
- 💺 Interactive real-time seat selection grid
- 💰 Dynamic pricing based on live seat occupancy
- 📲 Multiple payment options — UPI, Card, Wallet
- 🎫 Digital E-Ticket with unique PNR generation
- 📋 Booking history with cancellation support
- 🔔 Push notifications for booking confirmation
- 👤 Edit profile — name, phone, gender, password

### 🛠️ Admin Side
- 📊 Live dashboard — revenue, bookings, occupancy stats
- 🚌 Manage buses — Add, Edit, Delete
- 🗓️ Manage schedules with driver assignment
- 👥 View and manage all registered users
- 📑 Reports & Analytics — Today, Weekly, Monthly
- ❌ Cancel or remove bookings

---

## 🏗️ Tech Stack

| Layer | Technology |
|-------|-----------|
| Frontend | Flutter (Dart) |
| Backend | Node.js + Express.js |
| Database | MySQL 8.0 |
| Authentication | Firebase Auth |
| Notifications | flutter_local_notifications |
| HTTP Client | http (Dart package) |
| State Management | setState + StatefulWidget |
| Version Control | Git + GitHub |

---

## 📂 Project Structure

```
shubh-yatra/
├── backend/
│   ├── server.js           # Node.js + Express REST API
│   ├── package.json
│   └── .gitignore
│
└── shubh_yatra/            # Flutter App
    └── lib/
        ├── main.dart                     # Entry point + Splash screen
        ├── api_service.dart              # All REST API calls
        ├── login_screen.dart             # Login + Forgot Password
        ├── new_acc.dart                  # Registration
        ├── home_screen.dart              # Bus search + results
        ├── seat_selection_screen.dart    # Seat grid + booking
        ├── payment_screen.dart           # Payment processing
        ├── notifications_screen.dart     # Notifications
        ├── profile_option_screens.dart   # Profile, History, Help
        ├── admin_dashboard_screen.dart   # Admin home
        ├── manage_buses_screen.dart      # Bus CRUD
        ├── manage_schedules_screen.dart  # Schedule CRUD
        ├── manage_users_screen.dart      # User management
        └── reports_screen.dart           # Analytics
```

---

## ⚙️ Dynamic Pricing Logic

| Seat Occupancy | Price Multiplier |
|:--------------:|:----------------:|
| 0% – 49% | 1.0x (Base Price) |
| 50% – 69% | 1.1x |
| 70% – 84% | 1.2x |
| 85% – 94% | 1.3x |
| 95% – 100% | 1.5x |

> Prices update automatically as seats fill up — encouraging early bookings and maximizing operator revenue.

---

## 🗄️ Database Schema

| Table | Purpose |
|-------|---------|
| `users` | Traveler and admin accounts |
| `buses` | Bus fleet details |
| `schedules` | Routes, timings, base price |
| `bookings` | Seat bookings with PNR & ticket ID |
| `drivers` | Driver assigned per schedule |

---

## 🚀 Getting Started

### Prerequisites
- Flutter SDK 3.0+
- Node.js 18+
- MySQL 8.0
- Firebase project (for Auth)

### 1. Clone the repository
```bash
git clone https://github.com/EC-Roshan/shubh-yatra.git
cd shubh-yatra
```

### 2. Setup Backend
```bash
cd backend
npm install
```

Create a `.env` file inside `/backend`:
```env
PORT=5000
DB_HOST=localhost
DB_USER=root
DB_PASSWORD=your_mysql_password
DB_NAME=shubh_yatra_db
```

Start the server:
```bash
node server.js
```

### 3. Setup Flutter App
```bash
cd shubh_yatra
flutter pub get
```

Update `lib/api_service.dart` with your machine's local IP:
```dart
static const String baseUrl = "http://YOUR_LOCAL_IP:5000";
```

Run the app:
```bash
flutter run
```

---

## 📋 Hardware Requirements

| Component | Requirement |
|-----------|------------|
| RAM | Minimum 4 GB |
| Storage | 50–100 MB |
| Processor | Multi-core 1.6GHz+ |
| OS | Android 8.0 (Oreo) or above |

---

## 👨‍💻 Developer

**Roshan Maddeshiya**
- 🎓 MCA Student — KIET Group of Institutions, Ghaziabad
- 🎓 BCA — University of Allahabad 
- 💼 Skills: Flutter, Kotlin, Jetpack Compose, Node.js, MySQL, Firebase

---

## 📄 License

This project is developed for educational purposes as part of the BCA curriculum at University of Allahabad.

---

<p align="center">
  Made with ❤️ for Indian travelers by Roshan Maddeshiya
</p>
