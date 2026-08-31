# 📚 Book Exchange Analytics Dashboard

A full-stack analytics dashboard built for a peer-to-peer book exchange platform. The project analyzes book listings, exchange requests, users, genres, locations, and exchange completion data through a Python/FastAPI backend and an interactive Flutter dashboard.

## 🎯 Project Overview

The Book Exchange Analytics Dashboard transforms book-exchange data into meaningful visual insights.

It provides an overview of:

- 👥 User activity

- 📚 Book listings

- 🔄 Exchange requests

- 📈 Monthly request trends

- 📖 Popular book genres

- 🌍 Request activity by location
 
- 🏆 Most requested books
 
- 👤 Most active users
 
- ⏱️ Exchange completion performance

## 🏗️ Architecture

CSV Dataset

    ↓
    
Python + Pandas

    ↓
    
Data Analysis & Validation

    ↓
    
FastAPI REST API

    ↓
    
Flutter Dashboard

    ↓
    
Interactive Charts & KPIs

## 📊 Dashboard Features

### KPI Overview

- Total Users
- Total Books
- Total Exchange Requests
- Completion Rate

### Analytics

- Monthly Exchange Requests
- Books by Genre
- Request Status Distribution
- Requests by Location
- Top Requested Books
- Most Active Users
- Average Completion Time
- Completed Exchanges

## 🛠️ Technologies Used

### Data Analysis

- Python
- Pandas
- Jupyter Notebook

### Backend

- FastAPI
- Uvicorn
- REST API

### Frontend

- Flutter
- Dart
- fl_chart

### Development Tools

- Anaconda
- Visual Studio Code
- Git & GitHub

## 🔌 API Endpoints

Method| Endpoint| Purpose

GET| "/"| API home

GET| "/api/summary"| Dashboard summary

GET| "/api/genres"| Genre analytics

GET| "/api/locations"| Location analytics

GET| "/api/monthly-trends"| Monthly request trends

GET| "/api/requests"| Exchange request details

GET| "/api/books"| Book analytics

## 📁 Flutter Project Structure

lib/

├── models/
│   └── dashboard_data.dart

│
├── screens/
│   └── dashboard_screen.dart

│
├── services/
│   └── api_service.dart

│
└── main.dart

## ▶️ Running the Project

1. Start the FastAPI backend

Open Anaconda Prompt and navigate to the backend directory.

Run:

python -m uvicorn main:app --reload

The API will be available at:

http://127.0.0.1:8000

Interactive API documentation:

http://127.0.0.1:8000/docs

2. Run the Flutter dashboard

Open PowerShell in:

E:\FlutterProjects\book_exchange_dashboard

Run:

flutter pub get
flutter run -d chrome

The dashboard will open in Chrome.

## 🧪 Data Validation

The dataset was validated before being connected to the dashboard.

Validation checks included:

- Requests occurring before book listing dates
- Completion dates occurring before request dates
- Completed requests without completion dates

All three validation checks returned:

0 invalid records

## 📈 Key Dataset Statistics

Total Users: 500
Total Books: 1500
Total Exchange Requests: 2000
Completed Exchanges: 503
Completion Rate: 25.15%
Average Completion Time: 6.25 days
Most Listed Genre: Self-Help (410 books)
Most Active City: Faisalabad

## 💡 Project Highlights

This project demonstrates an end-to-end data analytics workflow:

Data → Analysis → API → Visualization

The backend exposes processed analytical results through REST APIs, while the Flutter frontend consumes those APIs and presents the results through interactive charts and responsive dashboard components.

## 🚀 Future Improvements

Possible future enhancements include:

- Authentication and user roles
- Advanced filtering
- Date-range filters
- Export analytics to CSV/PDF
- Deployment to a cloud platform
- Database integration
- Mobile-responsive improvements
- Real-time analytics

## 👩‍💻 Author

### Hifza Abid

Computer Science Student | Data Analytics & Flutter Development

---

⭐ If you find this project useful, feel free to explore the repository and its analytics workflow.
