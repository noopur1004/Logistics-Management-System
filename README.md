
# 🚚 Logistics & Shipment Management System

## 📌 Project Overview

The **Logistics & Shipment Management System** is a web-based application developed using Java, JSP, Servlets, and MySQL/MariaDB. It is designed to simplify product purchasing, order processing, payment management, and shipment tracking through a centralized platform.

The application provides two primary user roles: **Customer and Seller**, each with dedicated dashboards and functionalities.

Customers can browse products, add items to their shopping cart, place orders, make payments, and track shipments. Sellers can manage their products, handle incoming orders, generate shipment tracking IDs, update delivery statuses, and monitor sales.

The main objective of this project is to provide an organized and user-friendly platform that connects customers and sellers while streamlining the complete order-to-shipment process.

---

## ✨ Key Features

### 👤 1. Customer Module

- Customer registration and login.
- Browse products listed by different sellers.
- View product details and prices.
- Add products to the shopping cart.
- Update product quantities and remove cart items.
- Place orders for selected products.
- Make payments using multiple payment methods.
- View order history and payment details.
- Track order and shipment progress.
- Update personal profile information.

### 🏪 2. Seller Module

- Seller registration and login.
- Dedicated seller dashboard.
- Add, update, and delete products.
- Manage product prices and available stock.
- View incoming customer orders.
- Accept or reject customer orders.
- Generate unique shipment tracking IDs.
- Update shipment status.
- View sales analytics.
- Manage seller profile information.

### 💳 3. Payment Management

The system provides multiple payment options:

- Credit/Debit Card
- UPI
- Net Banking
- Digital Wallet

Additional functionalities:

- Unique transaction ID generation.
- Payment status management (Success/Failed).
- Payment history and transaction details.
- Masked card number storage.
- Payment method identification.

*Note: Payment processing is implemented as an application-level simulation and is not connected to a live payment gateway.*

### 📦 4. Shipment Management

- Automatic tracking ID generation when an order is accepted.
- Shipment status management.
- Seller-controlled shipment updates.
- Customer-side shipment tracking.
- Order and delivery status monitoring.

---

## 🔄 Working of the Project

The application follows a structured workflow connecting customers, sellers, orders, payments, and shipments.

### Step 1: User Registration and Login

- Customers and sellers register by providing their required details.
- Users log in using their registered credentials.
- The system identifies the user's role and redirects them to the appropriate dashboard.

### Step 2: Product Management

- Sellers add products with their names, prices, and available quantities.
- Customers browse the available products.
- Product information is retrieved from the database.

### Step 3: Shopping Cart and Order Placement

- Customers add selected products to their shopping cart.
- They can update quantities or remove products.
- Once ready, customers proceed to place their orders.
- Order details and associated products are stored in the database.

### Step 4: Order Processing

- Sellers receive incoming customer orders.
- Sellers can accept or reject orders.
- Accepted orders are assigned unique shipment tracking IDs.

### Step 5: Payment Processing

- Customers select their preferred payment method.
- The application processes the payment through its simulated payment workflow.
- Transaction details and payment status are stored in the database.

### Step 6: Shipment Tracking

- Sellers update shipment statuses as the order progresses.
- Customers can view the latest available shipment status through their dashboard.

### Shipment Status Flow

`PLACED → CONFIRMED → SHIPPED → IN TRANSIT → DELIVERED`

---

## 🛠️ Technologies Used

| Technology | Purpose |
|---|---|
| Java | Backend development |
| JSP | Dynamic web pages |
| Java Servlets | Request handling and business logic |
| JDBC | Database connectivity |
| MySQL / MariaDB | Database management |
| HTML5 | Web page structure |
| CSS3 | Styling and layout |
| JavaScript | Client-side interactions |
| Bootstrap | Responsive user interface |
| BCrypt | Password hashing |
| Apache Tomcat | Web application server |
| Eclipse IDE | Development environment |

---

## 🏗️ Project Architecture

The project follows a layered architecture to separate user interface, business logic, and database operations.

- **Presentation Layer:** JSP pages provide the user interface.
- **Controller Layer:** Java Servlets handle incoming requests and application operations.
- **DAO Layer:** Data Access Objects define database operations.
- **DAO Implementation Layer:** Executes SQL queries using JDBC.
- **Model Layer:** Java classes represent application entities such as User, Product, Order, and Payment.
- **Database Layer:** MySQL/MariaDB stores application information.

---

## 🗄️ Database Setup

The project uses **MySQL / MariaDB** as its database management system.

### 1. Prerequisites

Install or configure the following:

- XAMPP (with MySQL/MariaDB) or MySQL Server.
- MySQL Workbench or phpMyAdmin.
- MySQL JDBC Connector.

### 2. Start the Database Server

**Using XAMPP:**

1. Open XAMPP Control Panel.
2. Start Apache and MySQL.
3. Ensure that the MySQL module remains running.

**Using MySQL Workbench:**

1. Start the MySQL Server service.
2. Open MySQL Workbench.
3. Connect to your local MySQL instance.

### 3. Create the Database

The project includes an SQL script for creating the database and its required tables.

1. Navigate to the `database` folder in the project.
2. Open `logistics_ndb.sql`.
3. Open phpMyAdmin (`http://localhost/phpmyadmin`) or MySQL Workbench.
4. Open the SQL editor.
5. Copy and execute the complete SQL script.

The script creates the database:

`logistics_ndb`

### 4. Database Tables

The database contains the following six tables:

| Table Name | Description |
|---|---|
| `users` | Stores customer and seller details. |
| `products` | Stores product information and seller references. |
| `orders` | Stores customer orders and shipment information. |
| `order_items` | Stores products associated with individual orders. |
| `cart` | Stores customer shopping cart information. |
| `payments` | Stores payment and transaction details. |

### 5. Database Connectivity Configuration

After creating the database, configure the database connection in `DBConnection.java`.

Update the following details according to your local MySQL/MariaDB configuration:

| Configuration | Value |
|---|---|
| Database Name | `logistics_ndb` |
| Username | `root` (default) |
| Password | Your configured database password |
| Port | `3306` (default) |

Ensure that the MySQL JDBC Connector is included in the project libraries.

### 6. Verify Database Setup

- Confirm that the `logistics_ndb` database exists.
- Verify that all six tables have been created.
- Ensure that the database server is running.
- Check that the Java application can establish a database connection.

**Note:** The provided SQL script creates the database structure. Sample records can be inserted separately for testing.

---

## 🔐 Security Features

- BCrypt-based password hashing.
- Session-based user authentication.
- Role-based access for customers and sellers.
- Authentication filters for protected resources.
- Prepared statements for database operations.
- Masked card number storage.

---

## 📂 Project Structure

```text
Logistics_SMS/
│
├── src/
│   ├── controller/
│   ├── dao/
│   ├── daoimpl/
│   ├── model/
│   └── util/
│
├── WebContent/
│   ├── css/
│   ├── js/
│   ├── images/
│   └── JSP Files
│
├── database/
│   └── logistics_ndb.sql
│
├── README.md
└── Project Configuration Files
```

*Note: The folder structure above represents the suggested organization; adjust it to match the actual repository structure.*

---

## 🚀 Future Enhancements

- Integration with real payment gateways such as Razorpay.
- Real-time shipment tracking using logistics APIs.
- Email and SMS notifications for order updates.
- Advanced sales and shipment analytics.
- Admin dashboard for centralized management.
- Improved payment verification and security.
- Automated delivery status updates.

---

## 🎯 Project Objective

The primary objective of this project is to develop a centralized logistics and shipment management platform that simplifies product purchasing, seller operations, payment processing, and shipment tracking.

The project demonstrates practical implementation of Java web development, JSP, Servlets, JDBC connectivity, relational database management, session handling, CRUD operations, and real-world e-commerce workflows.

---

## 👩‍💻 Project Information

**Project Name:** Logistics & Shipment Management System

**Project Domain:** Web Application Development

**Backend:** Java (JSP & Servlets)

**Database:** MySQL / MariaDB

**Server:** Apache Tomcat

**IDE:** Eclipse

---

⭐ If you find this project useful, feel free to explore the repository and contribute!
