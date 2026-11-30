# 👕 CIMS-POS — Clothing Inventory Management System with Point of Sale

A **Java 21 console application** developed by **Group 1** as our **Programming (Java) NC III — Capstone Project II** at Joysis Tech Voc Inc. CIMS-POS is designed for small clothing boutiques and independent apparel retailers to manage their product catalog, monitor stock, process cash sales, and review sales reports in one system.

We organized the application using a **three-tier architecture** to separate console interaction, business logic, and database access. **This repository documents the completed final Capstone II version, which our group successfully presented and passed.**

## Table of Contents

- [Features](#features)
- [Tech Stack](#tech-stack)
- [Architecture](#architecture)
- [Project Structure](#project-structure)
- [Database Design](#database-design)
- [Use Cases and Roles](#use-cases-and-roles)
- [Getting Started](#getting-started)
- [Running the App](#running-the-app)
- [Sample Usage](#sample-usage)
- [Design Decisions](#design-decisions)
- [Testing Notes and Optional Future Enhancements](#testing-notes-and-optional-future-enhancements)
- [Team Collaboration](#team-collaboration)
- [Troubleshooting](#troubleshooting)
- [Project Team and Acknowledgements](#project-team-and-acknowledgements)

## Features

### Product Catalog and Account Management (`ADMIN`)

- **Manage cashier accounts:** create, view, update, archive, and restore account records through the Admin menus. Account restoration is included in the final capstone version.
- **Manage categories and products:** create, view/search, edit, and archive clothing records.
- **Manage product variants:** handle sizes, colors, unique SKUs, prices, available quantities, reorder levels, and archive/restore operations.
- **Protect historical data:** use `is_archived` instead of permanently deleting records referenced by past sales.
- **Control category archiving:** do not archive a category while it still contains an unarchived product.

### Inventory Management (`ADMIN`)

- **Restock inventory** and make positive or negative stock adjustments.
- **Track stock movements** with the responsible user, quantity change, movement type, reason, and time.
- **View low-stock alerts** based on each variant's reorder level.
- **View current stock, stock summaries, and most-stocked variants.**
- Use the movement types `RESTOCK`, `ADJUSTMENT`, and `SALE`.

### Point of Sale (`ADMIN` and `USER` / Cashier)

- **Browse products** and check stock for specific size/color variants.
- **Process cash transactions** with item quantities, subtotals, grand total, cash received, and change.
- **Record completed sales** together with their sale items and inventory movements within a JDBC transaction.
- **Display and reprint receipts** for completed sales, even if the original receipt display fails after the sale was saved.
- **Cashier cart:** add, remove, or clear items; review the cart before checkout. The cart is cleared when the session ends.
- **Admin sales workflow:** process a new cash sale directly through the Sales / Checkout menu. This differs from the Cashier's separate Manage Cart and Cash Checkout options.

### Sales History and Reports

- **Cashier:** view only their own completed sales and reprint authorized receipts.
- **Admin:** view all completed sales, including sales handled by cashiers.
- **Admin reports:** daily, weekly, and monthly sales; top-selling products by quantity sold.
- **Inventory analytics:** stock summary and most-stocked variants are available under **Inventory Management**.
- **Weekly reports** use **Monday through Sunday**, based on the store's local reporting dates.

### Authentication and Console Experience

- **BCrypt password verification** with `jBCrypt`; archived users cannot sign in.
- **Role-Based Access Control (RBAC)** for `ADMIN` and `USER`, including authorization checks within services.
- **Different dashboards** for store owners and cashiers.
- **Validated console input,** numbered menus, reusable output formatting, readable tables, and back/logout navigation using `0`.
- **Parameterized JDBC queries** using `PreparedStatement` for database operations that accept values.

> **Important:** There is **no self-registration option** on the current login screen. The first Admin is created manually in the database using a BCrypt-hashed password; the Admin can then manage cashier accounts.

## Tech Stack

| Area | Technology |
|---|---|
| Programming language | Java 21 |
| Application interface | Console / Command-Line Interface (CLI) |
| Database | MySQL / MariaDB — `clothing_retail_db` |
| Database connectivity | JDBC, SQL, `PreparedStatement` |
| Build and dependencies | Apache Maven (`pom.xml`) |
| Authentication | jBCrypt (`org.mindrot:jbcrypt:0.4`) |
| IDE | IntelliJ IDEA |
| Version control | Git and GitHub |
| Automated testing | JUnit 5 is **not included** in the final inspected Maven project (optional future enhancement) |

The current Maven file declares the MySQL JDBC connector and jBCrypt dependencies. Monetary values are stored with SQL `DECIMAL(12,2)`; checkout calculations use Java `BigDecimal`. Some catalog-layer models use `double` for prices; using `BigDecimal` consistently is an optional future refinement.

## Architecture

We followed a **three-tier architecture** to keep each layer responsible for a specific part of the application.

```mermaid
flowchart TD
    A["User / Console"] --> V["Presentation Layer<br/>view — menus, prompts, tables, receipts"]
    V --> S["Service Layer<br/>service — validation, permissions, transactions"]
    S --> R["Data Access Layer<br/>repository — JDBC and SQL"]
    R --> D[("MySQL / MariaDB<br/>clothing_retail_db")]
```

The `model` package represents application and database entities, while `config/DbConnection.java` opens database connections. **`App.java`** is the application entry point that connects the repositories, services, and views.

### Key Principles We Applied

- **Separation of Concerns:** console interaction belongs in Views, business rules in Services, and SQL in Repositories.
- **Layered Architecture:** the application follows the `View → Service → Repository → Database` flow.
- **Abstraction through interfaces:** repository and service interfaces define operations separately from their implementations.
- **Composition:** `App.java` wires the application components together instead of relying on complex inheritance.
- **DRY (Don't Repeat Yourself):** `ConsoleInput` and `ConsoleOutput` centralize common input and display behavior.
- **Validation and guard clauses:** invalid input, inactive records, and unauthorized operations are checked before continuing.
- **Database transactions:** checkout groups the sale record, line items, stock updates, and stock movements into one commit or rollback.

## Project Structure

```text
b426-csp2-group1/
├── pom.xml
├── README.md
├── database/
│   └── clothing_retail_test_db.sql       # Destructive local test reset + seed
├── docs/                                 # Diagrams included with this README package
│   └── diagrams/
│       ├── level-0-high-level-use-cases.png
│       └── level-1-detailed-use-cases.png
├── src/main/java/com/joysistvi/clothingretailapp/
│   ├── App.java                          # Main application entry point
│   ├── config/
│   │   └── DbConnection.java             # JDBC connection configuration
│   ├── model/                            # Users, catalog, sales, stock and receipts
│   ├── repository/                       # Interfaces and JDBC implementations
│   ├── service/                          # Business logic, checkout and reporting rules
│   └── view/                             # Console menus, input, output and reports
├── .idea/                                # IntelliJ configuration (partly tracked)
├── META-INF/MANIFEST.MF                  # IntelliJ artifact main class
└── out/artifacts/                        # Tracked IntelliJ-built JAR (not source)
```


## Database Design

**Database name:** `clothing_retail_db`  
**Core entities:** seven tables, with **no `suppliers` table**.

| Table | Purpose / Important Fields |
|---|---|
| `users` | User ID, username, BCrypt password hash, full name, `ADMIN`/`USER` role, archive status |
| `categories` | Clothing category ID, name, description, archive status |
| `products` | Product ID, category foreign key, name, description, archive status |
| `product_variants` | Variant ID, product foreign key, unique SKU, size, color, price, stock, reorder level, archive status |
| `sales` | Sale ID, cashier/owner foreign key, date and time, total, cash received, change, status |
| `sale_items` | Sale ID, variant ID, quantity, unit-price snapshot, subtotal |
| `stock_movements` | Variant ID, user ID, optional sale ID, movement type, signed quantity change, reason, timestamp |

### Entity Relationship Diagram

```mermaid
erDiagram
    CATEGORIES ||--o{ PRODUCTS : contains
    PRODUCTS ||--o{ PRODUCT_VARIANTS : has
    USERS ||--o{ SALES : processes
    SALES ||--o{ SALE_ITEMS : contains
    PRODUCT_VARIANTS ||--o{ SALE_ITEMS : sold_as
    USERS ||--o{ STOCK_MOVEMENTS : records
    PRODUCT_VARIANTS ||--o{ STOCK_MOVEMENTS : affects
    SALES o|--o{ STOCK_MOVEMENTS : linked_to

    USERS {
        int user_id PK
        string username UK
        string password_hash
        string full_name
        string role
        boolean is_archived
    }
    CATEGORIES {
        int category_id PK
        string name UK
        boolean is_archived
    }
    PRODUCTS {
        int product_id PK
        int category_id FK
        string name
        boolean is_archived
    }
    PRODUCT_VARIANTS {
        int variant_id PK
        int product_id FK
        string sku UK
        string size
        string color
        decimal unit_price
        int stock_quantity
        int reorder_level
        boolean is_archived
    }
    SALES {
        int sale_id PK
        int user_id FK
        datetime sale_datetime
        decimal total_amount
        decimal cash_received
        decimal change_amount
        string status
    }
    SALE_ITEMS {
        int sale_item_id PK
        int sale_id FK
        int variant_id FK
        int quantity
        decimal unit_price
        decimal subtotal
    }
    STOCK_MOVEMENTS {
        int movement_id PK
        int variant_id FK
        int user_id FK
        int sale_id FK
        string movement_type
        int quantity_change
        string reason
    }
```

### Important Data Rules

- `users.username`, `categories.name`, and `product_variants.sku` are unique. A variant also has a unique `(product_id, size, color)` combination.
- `is_archived = 0` means active; `is_archived = 1` means archived for users, categories, products, and variants.
- Archived categories, products, or variants must not be sold. Category archiving is blocked until all its products are archived.
- Stock cannot become negative. Low stock is defined as `stock_quantity <= reorder_level`.
- `RESTOCK` adds stock, `SALE` subtracts stock and links to a sale, and `ADJUSTMENT` records a positive or negative correction.
- Completed sales keep their historical line-item prices and related records.


## Use Cases and Roles

CIMS-POS supports two authenticated roles: **`ADMIN` (Owner)** and **`USER` (Cashier / Staff)**.

| Use Case | `ADMIN` | `USER` / Cashier |
|---|:---:|:---:|
| Login and logout | ✓ | ✓ |
| Search/view catalog and variant stock | ✓ | ✓ |
| Manage cashier accounts | ✓ | — |
| Manage categories, products and variants | ✓ | — |
| Restock, adjust and audit inventory | ✓ | — |
| View low-stock alerts and stock analytics | ✓ | — |
| Process cash sales and view/reprint receipts | ✓ | ✓ |
| View own sales | ✓ | ✓ |
| View all cashiers' sales | ✓ | — |
| Daily, weekly and monthly sales reports | ✓ | — |
| Top-selling products | ✓ | — |

### Level 0 — High-Level Use Cases

The high-level view groups the main functions that the Owner and Cashier can access.

![CIMS-POS Level 0 — High-Level Use Cases](docs/diagrams/level-0-high-level-use-cases.png)

### Level 1 — Detailed Use Cases

The detailed view expands account management, catalog operations, inventory actions, the cart/checkout/receipt flow, and reports.

![CIMS-POS Level 1 — Detailed Use Cases](docs/diagrams/level-1-detailed-use-cases.png)

These diagrams document the **functional scope of our final Capstone II project**. They are retained as part of our project documentation and presentation materials.

## Getting Started

### Prerequisites

- **JDK 21**
- **Apache Maven**
- **MySQL or MariaDB** (for example, a local MariaDB installation through XAMPP)
- **IntelliJ IDEA**, or another Java IDE with Maven support
- **Git**

### 1. Clone the Repository

```bash
git clone https://github.com/DFimman/b426-csp2-group1.git
cd b426-csp2-group1
```

Open the folder as a **Maven project** in IntelliJ IDEA and allow Maven to load the dependencies.

### 2. Prepare the Database

If `clothing_retail_db` already exists with the correct seven-table schema, you can use it without re-importing anything. Verify it with:

```sql
SHOW DATABASES LIKE 'clothing_retail_db';
USE clothing_retail_db;
SHOW TABLES;
```

For a **new, disposable team-testing environment**, the repository includes:

```text
database/clothing_retail_test_db.sql
```

> **WARNING — DESTRUCTIVE DATABASE RESET:** Despite its name, this script executes `DROP DATABASE IF EXISTS clothing_retail_db` and recreates the **same database name**. It deletes all existing users, products, sales, and stock movements before restoring the shared sample data. **Back up your work and run it only on your own local/disposable test database. Never run it against a shared or production database.**

**Import through phpMyAdmin:** Start MySQL/MariaDB, open phpMyAdmin, choose the server-level **Import** tab, select `database/clothing_retail_test_db.sql`, and import it. The script creates and selects its database itself.

**Or use MySQL/MariaDB Command Prompt / Bash:**

```bash
mysql -u root -p < database/clothing_retail_test_db.sql
```

**From PowerShell**, use the MySQL client's `source` command:

```powershell
mysql -u root -p -e "source database/clothing_retail_test_db.sql"
```

The fixture is intended to produce a common team dataset with **11 categories, 20 products, 43 variants, 3 users, 2 original sales, 2 sale items, and 44 stock movements**. These are expected fixture counts, not independent proof that an import succeeded. You can check them after importing:

```sql
USE clothing_retail_db;
SELECT COUNT(*) FROM categories;
SELECT COUNT(*) FROM products;
SELECT COUNT(*) FROM product_variants;
SELECT COUNT(*) FROM users;
SELECT COUNT(*) FROM sales;
SELECT COUNT(*) FROM sale_items;
SELECT COUNT(*) FROM stock_movements;
```

The fixture contains **test accounts and password hashes**. Do not reuse those accounts or passwords in a real environment. A separate **non-destructive, empty-database schema installer** is not yet provided in the inspected repository.

### 3. Configure the Database Connection

Open:

```text
src/main/java/com/joysistvi/clothingretailapp/config/DbConnection.java
```

The current source uses these local development defaults:

```java
public final static String URL = "jdbc:mysql://localhost:3306/clothing_retail_db";
public final static String USERNAME = "root";
public final static String PASSWORD = "";
```

Change these **locally** if your server host, port, username, or password differs. This configuration is currently hard-coded; externalizing credentials is a planned security improvement. **Never commit real database passwords or credentials to this public repository.**

### 4. Set Up an Admin Account

The application has **Login** and **Exit**, but **not Register**. For a clean database installation, the first `ADMIN` account must be inserted by a database administrator with a **pre-generated BCrypt hash**, not a plaintext password.

Example of the required record shape (replace the placeholders before running):

```sql
INSERT INTO users (username, password_hash, full_name, role, is_archived)
VALUES ('your_admin_username', '<BCrypt hash generated locally>', 'Store Owner', 'ADMIN', 0);
```

Use a trusted local BCrypt implementation such as the project's `jBCrypt` dependency (`BCrypt.hashpw(password, BCrypt.gensalt())`) to generate the hash. Do not store the password or hash-generation secret in project documentation. If you imported the team test fixture, it already includes **test accounts**, so do not insert duplicates. The Admin can create cashier accounts through the application.

**OR** use existing admin test account:

```
username: admin
password: admin123
```

## Running the App

### Option A: IntelliJ IDEA (Recommended)

1. Open the cloned project and load its `pom.xml`.
2. Make sure the Project SDK and Maven runner use **Java 21**.
3. Start your local MySQL/MariaDB server and check the database connection settings.
4. Open `src/main/java/com/joysistvi/clothingretailapp/App.java`.
5. Run the `main()` method in **`com.joysistvi.clothingretailapp.App`**.
6. For screen clearing, enable terminal emulation / ANSI output support when available.

### Option B: Compile or Package with Maven

```bash
mvn -version
mvn clean compile
mvn clean package
```

The `pom.xml` sets the source/target version to **Java 21**. These commands compile/package the code but **do not imply** the generated Maven JAR is directly executable with `java -jar`. The repository does not configure Maven Shade or an executable JAR manifest through Maven; use the IntelliJ artifact instructions below for the existing packaged JAR.

### Option C: IntelliJ JAR Artifact

The repository tracks an IntelliJ artifact configuration named **`b426-csp2-group1:jar`**. In IntelliJ IDEA, select **Build → Build Artifacts**, rebuild the artifact, then run its generated JAR:

```bash
java -jar out/artifacts/b426_csp2_group1_jar/b426-csp2-group1.jar
```

This command uses the **IntelliJ artifact**, not a default Maven-packaged JAR. Rebuild the artifact after changing the Java source; its dependencies must be available and correctly bundled.

## Sample Usage

These examples reflect the **current top-level menus in `App.java`**. The records shown after entering an option depend on the connected database.

```text
===== CIMS-POS =====
1. Login
0. Exit
Choose an option: 1

===== LOGIN =====
Username: ...
Password: ...

===== ADMIN DASHBOARD =====
1. Manage Cashier Accounts
2. Manage Product
3. Browse Catalog
4. Process Sales
5. Inventory Management
6. Sales Reports and Stock Analytics
0. Logout

===== CASHIER DASHBOARD =====
1. Browse Catalog
2. Manage Cart
3. Cash Checkout
4. View My Sales
5. Reprint Receipt
0. Logout
```

The Admin's **Manage Product** menu contains category, product, and variant management. **Inventory Management** contains restocking/adjustments, low-stock alerts, stock viewing, and stock summaries. The Cashier uses **Manage Cart** before **Cash Checkout**.

## Design Decisions

- **Console-first capstone:** we use Java 21 and a CLI rather than a web app or GUI.
- **Three-tier separation:** console Views do not directly issue SQL; business rules are handled by Services and database operations by Repositories.
- **Two roles:** an `ADMIN` handles staff, catalog, inventory, and reporting; a `USER` handles catalog browsing and cash sales.
- **Seven-table model:** we removed supplier management from the MVP. Restocking uses movement records and reasons, not supplier accounts.
- **Archive instead of hard delete:** records remain available for history. A category cannot be archived while it contains active products; product and variant restoration is supported with active-parent restrictions.
- **Cash-only checkout:** total, payment, and change are computed with `BigDecimal`; line-item sale prices are saved as snapshots.
- **Completed sale protection:** a receipt display error after the database commit does not undo the transaction; authorized users can reprint it.
- **Monday–Sunday reporting:** a reporting week starts on Monday and ends on Sunday.
- **Role-scoped history:** Cashiers can view their own sales only; Admins can view all completed sales.
- **Team branch and PR workflow:** contributors develop on personal branches, while changes to `main` are proposed through pull requests for owner review.


## Testing Notes

**CIMS-POS is the finished version of our Capstone II project, and our presentation has been passed.** The following notes are provided for anyone who wants to run, maintain, or extend the application after the academic submission. They are **not unfinished requirements for our completed capstone**.

### Suggested Verification Scenarios

When setting up a fresh local copy or extending the system, useful checks include:

- Log in with valid and invalid credentials; verify that archived accounts are rejected.
- Confirm that a Cashier cannot use Admin-only features.
- Create, edit, search, archive, and restore applicable catalog and account records.
- Check that active products prevent category archiving and that archived catalog items cannot be sold.
- Restock and adjust inventory; review stock movement history and low-stock alerts.
- Manage a cart, check prices and totals, and process cash received and change.
- Try invalid or insufficient-stock checkouts and confirm that no partial sale is saved.
- Verify rollback behavior, sales history permissions, and receipt reprinting.
- Compare daily, Monday–Sunday weekly, and monthly reports against sample sales.
- Run `mvn clean compile` using JDK 21 in the local development environment.



## Team Collaboration

During development, we used **personal feature branches** to keep work separate and review changes before they reached `main`. The workflow below can also be followed for any optional changes after the completed capstone.

```bash
# Start from the cloned repository
git switch main
git pull origin main

# Create your own branch
git switch -c your-branch-name

# Work, then commit your changes
git add .
git commit -m "docs: update project documentation"
git push -u origin your-branch-name
```

When your branch is ready, **open a pull request into `main`** for review; do not directly merge your own changes into `main`. Before continuing work later, update your local `main`, switch back to your branch, and merge the updated `main` into it:

```bash
git switch main
git pull origin main
git switch your-branch-name
git merge main
```

Resolve any conflicts on your branch, continue development there, and push updates to your PR. The repository owner reviews and approves merges. GitHub branch protection must be configured separately to technically enforce this policy; a README alone does not restrict merge permissions.

## Troubleshooting

| Problem | What to Check |
|---|---|
| `Unknown database 'clothing_retail_db'` | Confirm the database exists and you are connecting to the correct name. Use the reset fixture **only** on a disposable database. |
| `Access denied for user` | Check the host, database username, and password in `DbConnection.java`. |
| `Communications link failure` | Make sure MySQL/MariaDB is running and listening on the configured port, normally `3306`. |
| `No suitable driver found` | Reload the Maven project and ensure MySQL Connector/J is on the runtime classpath. |
| Login fails for a manually inserted Admin | Verify the account role, `is_archived` flag, username, and **BCrypt** password hash. Plaintext passwords will not work. |
| Java version / compilation errors | Use **JDK 21** for the Project SDK and Maven runner; check `mvn -version`, reload the Maven project, and recompile. |
| The console does not clear correctly | Run in an ANSI-compatible terminal or enable terminal emulation in IntelliJ. |
| Recent source changes do not appear in the JAR | Rebuild the IntelliJ JAR artifact before running it. |
| Foreign-key error when removing a record | Related historical rows may prevent deletion. Use the supported archive operation instead. |

## Project Team and Acknowledgements

**Group 1 — Capstone Project II**  
**Programming (Java) NC III — Joysis Tech Voc Inc.**  
**Final status: Completed; Capstone II presentation passed (confirmed as of November 30, 2026).**  
Repository maintained by [@DFimman](https://github.com/DFimman). See the [GitHub contributors page](https://github.com/DFimman/b426-csp2-group1/graphs/contributors) for repository contributors.

Special thanks to **Sir Jareth Ronquillo** and **Joysis Tech Voc Inc.** for the Java lessons, activities, and project guidance.

---

