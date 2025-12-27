# Ordinary Glow API Server

REST API server for Ordinary Glow app with MongoDB integration. Test with Postman or connect your Flutter app.

## 🚀 Quick Start

### 1. Install Node.js
Download from: https://nodejs.org/ (LTS version recommended)

### 2. Install MongoDB
**Option A: MongoDB Atlas (Cloud - Recommended)**
1. Go to https://www.mongodb.com/cloud/atlas
2. Create free account
3. Create a cluster (free tier available)
4. Get connection string

**Option B: Local MongoDB**
1. Download: https://www.mongodb.com/try/download/community
2. Install and run MongoDB locally

### 3. Setup Server

```powershell
# Navigate to server directory
cd "C:\Ordinary Glow\server"

# Install dependencies
npm install

# Create .env file
copy .env.example .env

# Edit .env and add your MongoDB connection string
notepad .env
```

### 4. Configure MongoDB Connection

Edit `.env` file:

```env
PORT=4000

# For MongoDB Atlas:
MONGODB_URI=mongodb+srv://username:password@cluster.mongodb.net/ordinary_glow?retryWrites=true&w=majority

# For Local MongoDB:
# MONGODB_URI=mongodb://localhost:27017/ordinary_glow
```

### 5. Start Server

```powershell
# Development mode (auto-restart on changes)
npm run dev

# Production mode
npm start
```

Server will run at: **http://localhost:4000**

## 📡 API Endpoints

### Health Check
```
GET http://localhost:4000/health
```

### Products

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | /api/products | Get all products |
| GET | /api/products/:id | Get single product |
| POST | /api/products | Create product |
| PUT | /api/products/:id | Update product |
| DELETE | /api/products/:id | Delete product |

### Orders

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | /api/orders | Get all orders |
| GET | /api/orders/:id | Get single order |
| POST | /api/orders | Create order |
| PUT | /api/orders/:id | Update order |
| DELETE | /api/orders/:id | Delete order |

### Employees

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | /api/employees | Get all employees |
| GET | /api/employees/:id | Get single employee |
| POST | /api/employees | Create employee |
| PUT | /api/employees/:id | Update employee |
| DELETE | /api/employees/:id | Delete employee |

## 🔧 Postman Setup

### 1. Install Postman
Download from: https://www.postman.com/downloads/

### 2. Import Collection

Create a new collection in Postman with these requests:

#### GET All Products
```
GET http://localhost:4000/api/products
```

#### POST Create Product
```
POST http://localhost:4000/api/products
Headers:
  Content-Type: application/json

Body (raw JSON):
{
  "name": "Ordinary Glow Serum",
  "sku": "OG-SERUM-001",
  "category": "Skincare",
  "cost": 450,
  "price": 850,
  "sellingPrice": 850,
  "stock": 50,
  "imageUrl": ""
}
```

#### PUT Update Product
```
PUT http://localhost:4000/api/products/{product_id}
Headers:
  Content-Type: application/json

Body (raw JSON):
{
  "name": "Updated Product Name",
  "stock": 100
}
```

#### DELETE Product
```
DELETE http://localhost:4000/api/products/{product_id}
```

### 3. Test Example Flow

1. **Start Server**
   ```powershell
   cd "C:\Ordinary Glow\server"
   npm run dev
   ```

2. **Health Check in Postman**
   - Method: GET
   - URL: `http://localhost:4000/health`
   - Click "Send"
   - You should see: `{ "ok": true, "message": "..." }`

3. **Create a Product**
   - Method: POST
   - URL: `http://localhost:4000/api/products`
   - Headers: `Content-Type: application/json`
   - Body:
   ```json
   {
     "name": "Test Product",
     "sku": "TEST-001",
     "category": "Lotion",
     "cost": 100,
     "price": 200,
     "sellingPrice": 200,
     "stock": 10,
     "imageUrl": "https://via.placeholder.com/100"
   }
   ```
   - Click "Send"
   - Copy the `_id` from response

4. **Get All Products**
   - Method: GET
   - URL: `http://localhost:4000/api/products`
   - Click "Send"
   - You should see your created product

5. **Update Product**
   - Method: PUT
   - URL: `http://localhost:4000/api/products/{_id}`
   - Body: `{ "stock": 25 }`
   - Click "Send"

6. **Delete Product**
   - Method: DELETE
   - URL: `http://localhost:4000/api/products/{_id}`
   - Click "Send"

## 🔌 Connect Flutter App to API

The Flutter app automatically tries to connect to the API first, then falls back to local storage if unavailable.

### Run Flutter App with API

```powershell
# In your main terminal
cd "C:\Ordinary Glow"

# Run with API URL
flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:4000/api
```

### Test the Connection

1. Start the server: `npm run dev` in server folder
2. Run Flutter app: `flutter run -d chrome`
3. Login as admin
4. Add/Edit products - they'll be saved to MongoDB!
5. Check in Postman: `GET http://localhost:4000/api/products`

## 📊 View MongoDB Data

### Option 1: MongoDB Compass (GUI)
1. Download: https://www.mongodb.com/try/download/compass
2. Connect using your connection string
3. Navigate to `ordinary_glow` database
4. View collections: products, orders, employees

### Option 2: MongoDB Atlas Dashboard
1. Login to https://cloud.mongodb.com
2. Click "Browse Collections"
3. View your data

### Option 3: Postman
- Use GET endpoints to view data as JSON

## 🛠️ Troubleshooting

### Server won't start
```powershell
# Make sure Node.js is installed
node --version

# Make sure dependencies are installed
npm install

# Check .env file exists
dir .env
```

### Can't connect to MongoDB
```
# Check your MONGODB_URI in .env
# For Atlas: Make sure your IP is whitelisted
# For Local: Make sure MongoDB service is running

# Test connection
npm start
# Look for "✅ MongoDB connected successfully"
```

### Flutter app not connecting to API
```
# Make sure server is running
# Check URL in console logs
# Try: flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:4000/api
```

### Postman shows connection refused
```
# Make sure server is running on port 4000
# Check: http://localhost:4000/health in browser
# If port 4000 is busy, change PORT in .env
```

## 📁 Project Structure

```
server/
├── src/
│   ├── server.js          # Main server file
│   ├── models/
│   │   ├── Product.js     # Product schema
│   │   ├── Order.js       # Order schema
│   │   └── Employee.js    # Employee schema
│   └── routes/
│       ├── products.js    # Product endpoints
│       ├── orders.js      # Order endpoints
│       └── employees.js   # Employee endpoints
├── .env                   # Environment variables (create this)
├── .env.example          # Example environment file
├── package.json          # Dependencies
└── .gitignore           # Git ignore file
```

## 🔑 Environment Variables

| Variable | Description | Example |
|----------|-------------|---------|
| PORT | Server port | 4000 |
| MONGODB_URI | MongoDB connection string | mongodb://localhost:27017/ordinary_glow |

## 📦 Dependencies

- **express**: Web framework
- **mongoose**: MongoDB ODM
- **cors**: Enable CORS
- **dotenv**: Environment variables
- **morgan**: HTTP logger

## 🎯 Next Steps

1. ✅ Server is running
2. ✅ Can test with Postman
3. ✅ Flutter app connected
4. ✅ Data saved to MongoDB

### Optional Enhancements:
- Add authentication/JWT
- Add validation middleware
- Add rate limiting
- Deploy to cloud (Heroku, Railway, etc.)
- Add image upload to cloud storage

## 📞 Support

If you encounter issues:
1. Check server console for errors
2. Check Postman response messages
3. Check Flutter console logs
4. Verify MongoDB connection

---

**Server Status**: http://localhost:4000/health
**API Base**: http://localhost:4000/api
