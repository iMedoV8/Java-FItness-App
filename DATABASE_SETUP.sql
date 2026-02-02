-- ============================================
-- FITNESS APP DATABASE SETUP SCRIPT
-- Database: FitnessApp
-- SQL Server (MSSQL) Edition
-- ============================================

-- Create the database if it doesn't exist
IF NOT EXISTS (SELECT * FROM sys.databases WHERE name = 'FitnessApp')
BEGIN
    CREATE DATABASE FitnessApp;
END
GO

USE FitnessApp;
GO

-- ============================================
-- TABLE 1: users
-- Stores user authentication and basic info
-- ============================================
IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'users')
BEGIN
    CREATE TABLE users (
        user_id UNIQUEIDENTIFIER PRIMARY KEY DEFAULT NEWID(),
        username NVARCHAR(100) NOT NULL,
        email NVARCHAR(255) NOT NULL UNIQUE,
        password_hash NVARCHAR(255) NOT NULL,
        created_at DATETIME DEFAULT GETDATE(),
        updated_at DATETIME DEFAULT GETDATE()
    );
END
GO

-- ============================================
-- TABLE 2: profiles
-- Stores user physical information and fitness details
-- ============================================
IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'profiles')
BEGIN
    CREATE TABLE profiles (
        profile_id NVARCHAR(100) PRIMARY KEY,
        user_id UNIQUEIDENTIFIER NOT NULL,
        height_cm DECIMAL(5,2) NOT NULL,
        current_weight_kg DECIMAL(5,2) NOT NULL,
        start_weight_kg DECIMAL(5,2) NOT NULL,
        gender NVARCHAR(10) NOT NULL CHECK (gender IN ('MALE', 'FEMALE', 'OTHER')),
        goal NVARCHAR(20) NOT NULL CHECK (goal IN ('LOSE_WEIGHT', 'GAIN_MUSCLE', 'MAINTAIN')),
        fitness_level NVARCHAR(20) NOT NULL CHECK (fitness_level IN ('BEGINNER', 'INTERMEDIATE', 'ADVANCED')),
        date_of_birth DATE NOT NULL,
        last_adjusted_week INT DEFAULT 0,
        created_at DATETIME DEFAULT GETDATE(),
        FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE
    );
END
GO

-- ============================================
-- TABLE 3: diet_plans
-- Stores nutrition plans for users
-- ============================================
IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'diet_plans')
BEGIN
    CREATE TABLE diet_plans (
        plan_id INT IDENTITY(1,1) PRIMARY KEY,
        profile_id NVARCHAR(100) NOT NULL,
        plan_name NVARCHAR(255) NOT NULL,
        target_calories INT NOT NULL,
        protein_grams INT NOT NULL,
        carbs_grams INT NOT NULL,
        fats_grams INT NOT NULL,
        start_date DATE NOT NULL,
        end_date DATE,
        plan_type NVARCHAR(20) NOT NULL CHECK (plan_type IN ('WEIGHT_LOSS', 'MUSCLE_GAIN', 'MAINTAIN')),
        is_active BIT DEFAULT 1,
        created_at DATETIME DEFAULT GETDATE(),
        FOREIGN KEY (profile_id) REFERENCES profiles(profile_id) ON DELETE CASCADE
    );
END
GO

-- ============================================
-- TABLE 4: daily_weight_logs
-- Tracks daily body weight entries
-- ============================================
IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'daily_weight_logs')
BEGIN
    CREATE TABLE daily_weight_logs (
        log_id NVARCHAR(100) PRIMARY KEY DEFAULT NEWID(),
        profile_id NVARCHAR(100) NOT NULL,
        log_date DATE NOT NULL,
        weight_kg DECIMAL(5,2) NOT NULL,
        logged_at DATETIME DEFAULT GETDATE(),
        FOREIGN KEY (profile_id) REFERENCES profiles(profile_id) ON DELETE CASCADE,
        UNIQUE (profile_id, log_date) -- One entry per day per user
    );
END
GO

-- ============================================
-- TABLE 5: weekly_weight_averages
-- Stores calculated weekly weight averages
-- ============================================
IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'weekly_weight_averages')
BEGIN
    CREATE TABLE weekly_weight_averages (
        avg_id INT IDENTITY(1,1) PRIMARY KEY,
        profile_id NVARCHAR(100) NOT NULL,
        week_number INT NOT NULL,
        average_weight_kg DECIMAL(5,2) NOT NULL,
        recorded_at DATE NOT NULL,
        FOREIGN KEY (profile_id) REFERENCES profiles(profile_id) ON DELETE CASCADE,
        UNIQUE (profile_id, week_number) -- One average per week per user
    );
END
GO

-- ============================================
-- TABLE 6: exercises
-- Catalog of available exercises
-- ============================================
IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'exercises')
BEGIN
    CREATE TABLE exercises (
        exercise_id INT IDENTITY(1,1) PRIMARY KEY,
        name NVARCHAR(255) NOT NULL UNIQUE,
        target_muscle NVARCHAR(50) NOT NULL CHECK (target_muscle IN ('CHEST', 'BACK', 'SHOULDERS', 'ARMS', 'LEGS', 'CORE', 'FULL_BODY')),
        description NVARCHAR(MAX),
        created_at DATETIME DEFAULT GETDATE()
    );
END
GO

-- ============================================
-- TABLE 7: workout_plans
-- Stores workout plans for users
-- ============================================
IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'workout_plans')
BEGIN
    CREATE TABLE workout_plans (
        plan_id INT IDENTITY(1,1) PRIMARY KEY,
        profile_id NVARCHAR(100) NOT NULL,
        goal NVARCHAR(20) NOT NULL CHECK (goal IN ('LOSE_WEIGHT', 'GAIN_MUSCLE', 'MAINTAIN')),
        is_active BIT DEFAULT 1,
        created_at DATETIME DEFAULT GETDATE(),
        FOREIGN KEY (profile_id) REFERENCES profiles(profile_id) ON DELETE CASCADE
    );
END
GO

-- ============================================
-- TABLE 8: workout_days
-- Individual days within a workout plan
-- ============================================
IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'workout_days')
BEGIN
    CREATE TABLE workout_days (
        day_id INT IDENTITY(1,1) PRIMARY KEY,
        plan_id INT NOT NULL,
        day_index INT NOT NULL, -- Day 1, Day 2, etc.
        split_type NVARCHAR(50), -- e.g., 'PUSH', 'PULL', 'LEGS', 'FULL_BODY'
        FOREIGN KEY (plan_id) REFERENCES workout_plans(plan_id) ON DELETE CASCADE
    );
END
GO

-- ============================================
-- TABLE 9: workout_exercises
-- Exercises assigned to specific workout days
-- ============================================
IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'workout_exercises')
BEGIN
    CREATE TABLE workout_exercises (
        workout_exercise_id INT IDENTITY(1,1) PRIMARY KEY,
        day_id INT NOT NULL,
        exercise_id INT NOT NULL,
        sets INT NOT NULL,
        min_reps INT NOT NULL,
        max_reps INT NOT NULL,
        order_index INT NOT NULL, -- Order of exercise in the workout
        FOREIGN KEY (day_id) REFERENCES workout_days(day_id) ON DELETE CASCADE,
        FOREIGN KEY (exercise_id) REFERENCES exercises(exercise_id)
    );
END
GO

-- ============================================
-- TABLE 10: plan_contexts
-- Stores workout plan metadata and preferences
-- ============================================
IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'plan_contexts')
BEGIN
    CREATE TABLE plan_contexts (
        context_id INT IDENTITY(1,1) PRIMARY KEY,
        profile_id NVARCHAR(100) NOT NULL,
        training_split NVARCHAR(50) NOT NULL, -- e.g., 'FULL_BODY', 'UPPER_LOWER', etc.
        training_days INT NOT NULL, -- Number of training days per week
        difficulty NVARCHAR(20) DEFAULT 'INTERMEDIATE',
        created_at DATETIME DEFAULT GETDATE(),
        FOREIGN KEY (profile_id) REFERENCES profiles(profile_id) ON DELETE CASCADE
    );
END
GO

-- ============================================
-- TABLE 11: context_weak_points
-- Muscle groups marked as weak points for focused training
-- ============================================
IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'context_weak_points')
BEGIN
    CREATE TABLE context_weak_points (
        weak_point_id INT IDENTITY(1,1) PRIMARY KEY,
        context_id INT NOT NULL,
        muscle_group NVARCHAR(50) NOT NULL,
        FOREIGN KEY (context_id) REFERENCES plan_contexts(context_id) ON DELETE CASCADE
    );
END
GO

-- ============================================
-- TABLE 12: context_restrictions (Optional)
-- User equipment/exercise restrictions
-- ============================================
IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'context_restrictions')
BEGIN
    CREATE TABLE context_restrictions (
        restriction_id INT IDENTITY(1,1) PRIMARY KEY,
        context_id INT NOT NULL,
        restriction_text NVARCHAR(255) NOT NULL,
        FOREIGN KEY (context_id) REFERENCES plan_contexts(context_id) ON DELETE CASCADE
    );
END
GO

-- ============================================
-- INDEXES for Performance Optimization
-- ============================================

-- Index on email for fast login lookups
IF NOT EXISTS (SELECT * FROM sys.indexes WHERE name = 'idx_users_email')
    CREATE INDEX idx_users_email ON users(email);
GO

-- Index on profile_id for diet plans
IF NOT EXISTS (SELECT * FROM sys.indexes WHERE name = 'idx_diet_plans_profile')
    CREATE INDEX idx_diet_plans_profile ON diet_plans(profile_id);
GO

-- Index on profile_id and date for weight logs
IF NOT EXISTS (SELECT * FROM sys.indexes WHERE name = 'idx_weight_logs_profile_date')
    CREATE INDEX idx_weight_logs_profile_date ON daily_weight_logs(profile_id, log_date);
GO

-- Index on profile_id for workout plans
IF NOT EXISTS (SELECT * FROM sys.indexes WHERE name = 'idx_workout_plans_profile')
    CREATE INDEX idx_workout_plans_profile ON workout_plans(profile_id);
GO

PRINT 'Database schema created successfully!';
PRINT 'Database Name: FitnessApp';
PRINT 'Total Tables: 12';
GO
