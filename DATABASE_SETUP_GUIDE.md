# Database Setup Guide for Fitness App

## Overview
This guide provides complete instructions for setting up the database for your JavaFX Fitness Application.

---

## Database Information

### **Database Name**
```
12ProjectOOP
```

### **Database Server**
- **Type**: Microsoft SQL Server (MSSQL)
- **Instance**: SQLEXPRESS (default) or your custom instance
- **Authentication**: SQL Server Authentication
- **Username**: `sa` (or your SQL Server user)
- **Password**: Set in `src/config/db.properties`

---

## Quick Setup Steps

### 1. Install SQL Server
If you don't have SQL Server Express installed:
1. Download [SQL Server Express](https://www.microsoft.com/en-us/sql-server/sql-server-downloads)
2. Install with default settings
3. Remember your `sa` password during installation

### 2. Install SQL Server Management Studio (SSMS)
1. Download [SSMS](https://learn.microsoft.com/en-us/sql/ssms/download-sql-server-management-studio-ssms)
2. Install and launch SSMS
3. Connect to `localhost\SQLEXPRESS` using SQL Server Authentication

### 3. Create the Database Schema

**Option A: Using SSMS (Recommended)**
1. Open SSMS
2. Connect to your SQL Server instance
3. Click **File → Open → File**
4. Navigate to and open `DATABASE_SETUP.sql`
5. Click **Execute** (or press F5)
6. Verify success message in the output

**Option B: Using Command Line**
```cmd
sqlcmd -S localhost\SQLEXPRESS -U sa -P YourPassword -i "DATABASE_SETUP.sql"
```

### 4. Run Stored Procedures
After creating the schema, run the stored procedures:
1. Open `src/Queries/Q.sql` in SSMS
2. Execute the entire script
3. This creates 4 stored procedures for data retrieval

### 5. Update Database Connection
Edit `src/config/db.properties` if needed:
```properties
db.url=jdbc:sqlserver://localhost\\SQLEXPRESS;databaseName=12ProjectOOP;encrypt=true;trustServerCertificate=true
db.user=sa
db.password=YourActualPassword
```

---

## Database Schema

### Tables Overview

| # | Table Name | Purpose |
|---|------------|---------|
| 1 | `users` | User accounts (login credentials) |
| 2 | `profiles` | User physical info & fitness details |
| 3 | `diet_plans` | Nutrition plans (calories, macros) |
| 4 | `daily_weight_logs` | Daily body weight tracking |
| 5 | `weekly_weight_averages` | Calculated weekly weight averages |
| 6 | `exercises` | Exercise catalog |
| 7 | `workout_plans` | User workout plans |
| 8 | `workout_days` | Individual workout days |
| 9 | `workout_exercises` | Exercises within workout days |
| 10 | `plan_contexts` | Workout preferences & metadata |
| 11 | `context_weak_points` | Muscle groups needing focus |
| 12 | `context_restrictions` | Equipment/exercise restrictions |

### Key Relationships
```
users (1) → (1) profiles
profiles (1) → (Many) diet_plans
profiles (1) → (Many) daily_weight_logs
profiles (1) → (Many) weekly_weight_averages
profiles (1) → (Many) workout_plans
workout_plans (1) → (Many) workout_days
workout_days (1) → (Many) workout_exercises
exercises (1) → (Many) workout_exercises
profiles (1) → (Many) plan_contexts
plan_contexts (1) → (Many) context_weak_points
plan_contexts (1) → (Many) context_restrictions
```

---

## Stored Procedures

### 1. **getUserInformation**
Retrieves user and profile data by email.
```sql
EXEC getUserInformation @email = 'user@example.com';
```

### 2. **GetUserNutritionPlan**
Fetches the active nutrition plan for a user.
```sql
EXEC GetUserNutritionPlan @email = 'user@example.com';
```

### 3. **GetUserWeeklyAverages**
Returns weekly weight averages with date ranges.
```sql
EXEC GetUserWeeklyAverages @email = 'user@example.com';
```

### 4. **GetUserCurrentWorkoutPlan**
Retrieves the complete active workout plan with exercises.
```sql
EXEC GetUserCurrentWorkoutPlan @email = 'user@example.com';
```

---

## Important Features

### **Enum Values (Check Constraints)**

**Gender:**
- `MALE`
- `FEMALE`
- `OTHER`

**Goal:**
- `LOSE_WEIGHT`
- `GAIN_MUSCLE`
- `MAINTAIN`

**Fitness Level:**
- `BEGINNER`
- `INTERMEDIATE`
- `ADVANCED`

**Target Muscle Groups:**
- `CHEST`
- `BACK`
- `SHOULDERS`
- `ARMS`
- `LEGS`
- `CORE`
- `FULL_BODY`

### **Automatic Features**
- ✅ **Auto-generated IDs** using `IDENTITY` and `NEWID()`
- ✅ **Timestamps** with `DEFAULT GETDATE()`
- ✅ **Cascade Deletes** to maintain referential integrity
- ✅ **Unique Constraints** on email, daily logs, weekly averages
- ✅ **Performance Indexes** on frequently queried columns

---

## Testing the Setup

After setup, verify everything works:

### Test 1: Check Tables
```sql
USE 12ProjectOOP;
SELECT TABLE_NAME FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_TYPE = 'BASE TABLE';
```
**Expected**: Should list 12 tables

### Test 2: Check Stored Procedures
```sql
SELECT name FROM sys.procedures;
```
**Expected**: Should list 4 procedures

### Test 3: Insert Test User
```sql
-- Insert test user
INSERT INTO users (user_id, username, email, password_hash)
VALUES (NEWID(), 'TestUser', 'test@example.com', 'hashedpassword123');

-- Get the user_id
DECLARE @userId UNIQUEIDENTIFIER;
SELECT @userId = user_id FROM users WHERE email = 'test@example.com';

-- Insert test profile
INSERT INTO profiles (profile_id, user_id, height_cm, current_weight_kg, start_weight_kg, gender, goal, fitness_level, date_of_birth)
VALUES ('test-profile-1', @userId, 175.0, 75.0, 75.0, 'MALE', 'MAINTAIN', 'INTERMEDIATE', '1995-01-01');

-- Verify
EXEC getUserInformation @email = 'test@example.com';
```

---

## Troubleshooting

### Problem: Can't connect to database
- ✅ Verify SQL Server is running (check Windows Services)
- ✅ Check instance name (might be `localhost` instead of `localhost\SQLEXPRESS`)
- ✅ Verify SQL Server Authentication is enabled
- ✅ Check credentials in `db.properties`

### Problem: "Database already exists" error
- ✅ The script checks for existence - safe to re-run
- ✅ Or manually drop: `DROP DATABASE 12ProjectOOP;` then re-run

### Problem: Foreign key constraint errors
- ✅ Run `DATABASE_SETUP.sql` in the correct order
- ✅ Don't manually delete parent records without children

### Problem: Stored procedures not found
- ✅ Make sure to run `src/Queries/Q.sql` after creating tables
- ✅ Check you're connected to the correct database

---

## Files Reference

| File | Location | Purpose |
|------|----------|---------|
| Database Schema | `DATABASE_SETUP.sql` | Creates all tables |
| Stored Procedures | `src/Queries/Q.sql` | Query procedures |
| Connection Config | `src/config/db.properties` | Database credentials |
| Repository Classes | `src/model/*/repository/*.java` | Java-DB interaction |

---

## Next Steps

1. ✅ Create database using `DATABASE_SETUP.sql`
2. ✅ Run stored procedures from `src/Queries/Q.sql`
3. ✅ Update `db.properties` with your password
4. ✅ Run your JavaFX app with `.\run_app.bat`
5. ✅ Sign up as a new user to test the system

---

**Need Help?** The database schema is fully designed and ready. Just execute the SQL files in order! 🚀
