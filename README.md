# Profit Management App

A comprehensive Flutter-based profit management application for tracking sales, orders, products, and employee performance with real-time analytics and MongoDB backend integration.

## 🚀 Features

### Employee Features
- **Authentication**: Secure login/signup with session persistence
- **Order Management**: Create and track orders with customer details
- **Product Catalog**: Browse and select products for orders
- **Profile Management**: View personal info and track performance metrics (orders created, revenue, commission)
- **Commission Tracking**: Automatic commission calculation per order

### Admin Features
- **Dashboard**: Real-time analytics with daily/monthly/yearly reports
- **Product Management**: Full CRUD operations with image support
- **Order Management**: View and manage all orders with profit tracking
- **Employee Management**: Add, edit, and manage team members with commission rates
- **Analytics**: Comprehensive charts and reports (Sales trends, profit analysis, product categories, inventory)
- **Database Viewer**: Built-in tool to inspect and manage local data

### Backend (Optional)
- **REST API**: Node.js/Express server with full CRUD operations
- **MongoDB Integration**: Persistent cloud or local database storage
- **Postman Ready**: Complete collection for API testing
- **Auto-Fallback**: Uses API when available, falls back to local storage

## 📦 Tech Stack

**Frontend:**
- Flutter (Dart)
- Provider (State Management)
- SharedPreferences (Local Storage)
- HTTP (API Communication)
- FL Chart (Analytics Visualization)

**Backend:**
- Node.js & Express
- MongoDB & Mongoose
- CORS enabled
- Environment-based configuration

## 🛠️ Setup & Installation

### Prerequisites
- Flutter SDK (>=3.0.0)
- Node.js (v16 or higher) - Optional for backend
- MongoDB (local or Atlas cloud) - Optional for backend

### Flutter App Setup

```bash
# Clone the repository
git clone <repository-url>
cd ordinary-glow

# Install dependencies
flutter pub get

# Run the app
flutter run -d chrome
```

### Backend Server Setup

```bash
# Navigate to server directory
cd server

# Install dependencies
npm install

# Configure MongoDB
# Edit server/.env and set your MONGODB_URI

# Start the server
npm run dev
```

### Run with API Integration

```bash
flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:4000/api
```

## 🔑 Default Credentials

**Admin Login:**
- Email: `admin@glowiva.com`
- Password: `admin123`

**User Login:**
- Any email/password (demo mode)

## 📡 API Endpoints

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | /health | Server health check |
| GET/POST/PUT/DELETE | /api/products | Product operations |
| GET/POST/PUT/DELETE | /api/orders | Order operations |
| GET/POST/PUT/DELETE | /api/employees | Employee operations |

**Base URL:** http://localhost:4000

## 🧪 Testing with Postman

1. Install Postman
2. Import collection: `server/Ordinary_Glow_API.postman_collection.json`
3. Test endpoints (server must be running)

## 📁 Project Structure

```
ordinary_glow/
├── lib/
│   ├── main.dart              # App entry point
│   ├── models/                # Data models
│   ├── providers/             # State management
│   ├── screens/               # UI screens
│   └── services/              # API services
├── server/
│   ├── src/
│   │   ├── server.js          # Server entry
│   │   ├── models/            # MongoDB schemas
│   │   └── routes/            # API routes
│   ├── .env                   # Environment config
│   └── package.json
├── assets/
│   └── images/                # Product images
└── pubspec.yaml               # Flutter dependencies
```

## 🎯 Quick Start Guide

### 1. Start Backend Server
```bash
cd server
npm run dev
```
Server runs at: http://localhost:4000

### 2. Run Flutter App
```bash
flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:4000/api
```

### 3. Login as Admin
- Email: admin@glowiva.com
- Password: admin123

### 4. Test Features
- Add/Edit/Delete products
- View analytics
- Manage employees
- Access Database Viewer (Storage icon in admin panel)

### 5. Test with Postman
- Import collection from `server/Ordinary_Glow_API.postman_collection.json`
- Test all endpoints

## 📚 Documentation

- **[Quick Start Guide](QUICK_START.md)** - Get up and running quickly
- **[Server Documentation](server/README.md)** - Full API documentation
- **[Database Guide](DATABASE_README.md)** - Data persistence explained
- **[Testing Guide](TESTING_GUIDE.md)** - Test admin features

## 🔧 Configuration

### Environment Variables (server/.env)
```env
PORT=4000
MONGODB_URI=mongodb://localhost:27017/profit_management
NODE_ENV=development
```

### Flutter Build Modes
```bash
# Development with local storage
flutter run -d chrome

# Development with API
flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:4000/api

# Production build
flutter build web --release
```

## 🎨 Features Highlight

### Real-Time Analytics
- Daily, monthly, and yearly sales reports
- Profit margin analysis
- Top-performing products tracking
- Employee performance metrics

### Security
- Secure authentication with session management
- Role-based access control (Admin/Employee)
- Data validation and sanitization
- Encrypted password storage

### Commission System
- Automatic commission calculation per order
- Configurable commission rates per employee
- Real-time commission tracking
- Performance-based incentives

## 🌟 Key Features Explained

### Data Persistence
- **Local**: SharedPreferences for offline-first approach
- **Cloud**: MongoDB for centralized data with API access
- **Hybrid**: Auto-switches between API and local storage

### Admin Panel
- Real-time dashboard with analytics
- Product management with image upload (base64)
- Order tracking with profit calculations
- Employee management with commission tracking
- Built-in database viewer for debugging

### API Integration
- RESTful architecture
- CORS enabled for web apps
- Error handling with fallbacks
- Mongoose ODM for MongoDB

## 🚧 Development

### Add New Features
1. Create model in `lib/models/`
2. Add provider in `lib/providers/`
3. Create screen in `lib/screens/`
4. Add API service in `lib/services/`
5. Create backend model/routes in `server/src/`

### Database Schema
- Products: name, SKU, category, cost, price, stock, imageUrl
- Orders: orderNumber, items, totalAmount, status, customer info
- Employees: name, phoneNumber, position, commission, hireDate

## 📱 Supported Platforms

- ✅ Web (Chrome, Firefox, Safari, Edge)
- ✅ Android
- ✅ iOS
- ✅ Windows
- ✅ macOS
- ✅ Linux

## 🐛 Troubleshooting

**Server won't start:**
```bash
# Check if port 4000 is in use
# Kill the process or change PORT in .env
```

**MongoDB connection failed:**
```bash
# Verify MONGODB_URI in .env
# For Atlas: whitelist your IP
# For local: ensure MongoDB service is running
```

**Flutter build errors:**
```bash
flutter clean
flutter pub get
flutter run
```

## 📄 License

This project is proprietary software for Ordinary Glow business use.

## 👥 Team

Developed for Ordinary Glow skincare and makeup company.

---

**Server Status:** http://localhost:4000/health
**API Base:** http://localhost:4000/api
**Documentation:** See `server/README.md` for full API docs
- **Recent Orders**: View last 5 orders created

## Project Structure

```
lib/
├── main.dart                    # App entry point
├── models/
│   ├── user.dart               # User model
│   ├── product.dart            # Product model
│   └── order.dart              # Order and OrderItem models
├── providers/
│   ├── auth_provider.dart      # Authentication state management
│   ├── order_provider.dart     # Order state management
│   ├── product_provider.dart   # Product state management
│   └── profile_provider.dart   # Profile state management
└── screens/
    ├── login_page.dart         # Login screen
    ├── signup_page.dart        # Sign up screen
    ├── home_page.dart          # Main navigation screen
    ├── my_orders_page.dart     # Orders listing screen
    ├── create_order_page.dart  # Order creation screen
    ├── products_page.dart      # Product catalog screen
    └── profile_page.dart       # User profile screen
```

## Getting Started

### Prerequisites
- Flutter SDK (3.0.0 or higher)
- Dart SDK (2.17.0 or higher)
- Android Studio / VS Code with Flutter extensions

### Installation

1. Clone the repository or navigate to the project directory:
```bash
cd "c:\Ordinary Glow"
```

2. Install dependencies:
```bash
flutter pub get
```

3. Run the app:
```bash
flutter run
```

## Dependencies

- **provider**: State management
- **shared_preferences**: Local data persistence
- **http**: API communication (for future backend integration)
- **intl**: Date formatting and internationalization

## Design Features

- **Color Scheme**: 
  - Primary: Indigo/Purple gradient (#6366F1, #7C3AED)
  - Background: Light purple (#F5F5FF)
  - Accent: Green for success, Red for errors

- **Typography**: Clean, modern design with Inter font family
- **UI Components**: Material Design with custom styling
- **Responsive**: Adapts to different screen sizes

## State Management

The app uses Provider for state management with four main providers:
- **AuthProvider**: Handles user authentication and session
- **OrderProvider**: Manages order creation and retrieval
- **ProductProvider**: Handles product catalog and filtering
- **ProfileProvider**: Manages user profile and performance data

## Future Enhancements

- [ ] Backend API integration
- [ ] Real-time order tracking
- [ ] Push notifications
- [ ] Order history with detailed views
- [ ] Analytics dashboard
- [ ] Multi-language support
- [ ] Dark mode
- [ ] Export reports (PDF/Excel)

## Screenshots

The app includes the following screens:
1. Login Page - Email and password authentication
2. Sign Up Page - New account creation
3. My Orders - Order listing with create button
4. Products - Grid view of product catalog with search and filters
5. Profile - Personal information and performance metrics

## License

This project is developed for Ordinary Glow company's internal use.

## Support

For support or questions, please contact the development team.
