# DIMA Project - Utility & ISP Management System

A comprehensive mobile and web application built with Flutter and Firebase, designed for utility service management and ISP operations. This project provides a robust interface for both customers and operators to manage subscriptions, payments, and support services.

## 🚀 Features

### For Customers
- **Authentication:** Secure login and sign-up powered by Firebase Auth.
- **Invoice Management:** View, track, and download invoices in PDF format.
- **Support Tickets:** Create and monitor help requests with real-time updates.
- **Payments & Recharges:** Integrated Stripe checkout for account balance recharges.
- **Service Upgrades:** Browse and switch between different service plans.
- **Profile Management:** Edit user details and preferences.

### For Operators
- **Client Management:** Access and manage client information and subscription status.
- **Task Management:** Dedicated dashboard for tracking and updating operational tasks.
- **Fault Map:** Interactive map to visualize and manage network faults and maintenance areas.
- **Maintenance Dashboard:** Real-time overview of pending issues and service status.

## 🛠️ Tech Stack

- **Framework:** [Flutter](https://flutter.dev/) (Dart)
- **Backend:** [Firebase](https://firebase.google.com/) (Firestore, Authentication, Cloud Functions)
- **State Management:** [Provider](https://pub.dev/packages/provider)
- **Payments:** [Stripe](https://stripe.com/)
- **Mapping:** [Flutter Map](https://pub.dev/packages/flutter_map)
- **Charts:** [FL Chart](https://pub.dev/packages/fl_chart)
- **Networking:** [Dio](https://pub.dev/packages/dio)

## 📁 Project Structure

```text
lib/
├── fault_map/         # Network fault visualization
├── generic/           # Reusable UI components
├── home/              # User dashboard and profile
├── invoices_area/     # Invoice listing and details
├── login/             # Auth flow (Login, AuthGate)
├── models/            # Data models (User, Invoice, Ticket, etc.)
├── operator/          # Operator-specific modules (Task/Map management)
├── recharge/          # Payment processing and Stripe integration
├── sign_up/           # Registration flow
├── tickets/           # Support ticket system
├── upgrade/           # Service plan upgrade logic
└── util/              # Helpers (Formatting, PDF generation, etc.)
```

## ⚙️ Setup and Installation

1.  **Clone the repository:**
    ```bash
    git clone https://github.com/your-username/dima_project.git
    cd dima_project
    ```

2.  **Install dependencies:**
    ```bash
    flutter pub get
    ```

3.  **Configuration and Environment Variables:**
    - Create a `.env` file from `.env.example`.
    - Add your Cloud Functions URLs and Stripe domains.
    - **Firebase:** Run `flutterfire configure` to generate your `lib/firebase_options.dart` file.

4.  **Run the app:**
    ```bash
    flutter run
    ```

## 🧪 Testing

The project includes unit and widget tests. Run them using:
```bash
flutter test
```

---
*Developed as part of the DIMA (Design and Implementation of Mobile Applications) course at Politecnico di Milano.*
