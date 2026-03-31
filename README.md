# AIT - Assistance Informatique 🚀

A comprehensive, Uber-like mobile application platform for on-demand IT assistance, connecting clients with professional freelance technicians.

## Features ✨

### 👥 Three Main Roles
- **Client**: Can easily request IT interventions (Hardware, Software, Network).
- **Technician (Provider)**: Can browse available missions, submit competitive bids, or accept direct assignments.
- **Administrator**: Complete oversight with a robust Dashboard handling Clients, Technicians, financial Transactions, and manual Ticket Assignments.

### 💼 Bidding & Assignment Workflows
The platform boasts dual-matching mechanisms:
- **Direct Assignment**: Admin or system assigns a specific technician to a client's urgent ticket.
- **Open Bidding**: Client posts an open request. Technicians submit offers (price/time), and the client selects the winning bid.

### 🛡️ Technologies Used
- **Frontend App**: Flutter & Dart (Cross-platform)
- **Backend API**: Spring Boot (Java)
- **Architecture**: Clean Architecture principles on the Flutter side with robust state management and API integration.

## Project Structure 📂

The repository is modularly split into two main projects:
- `ait_app/`: The Flutter Mobile Application.
- `backend_api/`: The Spring Boot RESTful API.

## Getting Started 🛠️

### Prerequisites
- [Flutter SDK](https://docs.flutter.dev/get-started/install) (latest stable)
- [Java 17+](https://adoptium.net/) & Maven (for the backend)
- Database configuration (Check backend API `application.properties`)

### Running the Backend (`backend_api`)
```sh
cd backend_api
./mvnw spring-boot:run
```

### Running the Mobile App (`ait_app`)
```sh
cd ait_app
flutter pub get
flutter run
```

## Author
Developed for the Mobile Development Project.
