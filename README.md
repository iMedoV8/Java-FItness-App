# Intelligent Fitness & Nutrition Planner

An advanced, scientifically-grounded Java application designed to function as an automated personal trainer and nutritionist. This system leverages principles of progressive overload, volume management, and energy balance to generate hyper-personalized fitness and diet plans.

---

## 🚀 Core Features & Algorithms

### 1. 🏋️‍♂️ The Workout Generation Engine
The heart of the application is a sophisticated `PlanBuilder` (Builder Pattern) that constructs workouts dynamically rather than using static templates.

*   **Smart Split Architecture (A-F Rotations)**:
    *   **Full Body**: For high-frequency training (up to 6 days), the engine generates up to 6 distinct templates (A through F). This ensures that while every session is "Full Body," the emphasis shifts (e.g., *Day A: Quad Bias*, *Day B: Hinge/Glute Bias*, *Day C: Upper Power*). This prevents overuse injuries and maximizes systemic recovery.
    *   **Upper/Lower**: Implements an A/B/C rotation pair system to balance Strength (A), Hypertrophy (B), and Endurance/Stability (C) phases within a single week.
    *   **Anterior/Posterior**: Rotates between Push-Dominant and Pull-Dominant sessions with varying intensity curves.

*   **Volume & Frequency Logic**:
    *   **Frequency Cap**: Ensures muscles are hit at optimal frequencies (2-3x/week for naturals) but safeguards against "junk volume" by strictly capping weekly exercises (Max 27/week).
    *   **Automatic Scaling**: 
        *   *Beginner*: Higher reps, stable compounds, lower variation.
        *   *Advanced*: Lower reps, complex isolations, higher strategic variation.

*   **Equipment Aware**: The selector algorithm filters exercises based on available equipment (Home vs. Gym profile settings).

### 2. 🥗 Adaptive Nutrition System
Unlike static calorie calculators, this system "learns" from the user's metabolism.

*   **Baseline Calculation**: Uses the Mifflin-St Jeor equation modulated by activity level (TDEE).
*   **Goal-Specific Offsets**:
    *   *Weight Loss*: aggressive but safe deficits (-500 kcal).
    *   *Muscle Gain*: lean surplus (+300 kcal) to minimize fat gain.
*   **The Adaptive Algorithm**:
    *   The system tracks **Weekly Average Weight**, not daily fluctuations.
    *   It compares `Current Week Avg` vs `Previous 2 Weeks Avg`.
    *   **Logic**: If weight loss stalls (enters a plateau) for >2 weeks, the system automatically subtracts calories (e.g., -100kcal) dynamically without user intervention.

### 3. � Robust Progress Tracking
*   **Data Persistence**: All metrics are stored in a relational SQL database.
*   **Trend Analysis**: Focuses on long-term trends by calculating rolling averages, removing water-weight noise from decision making.

---

## 🛠️ Technical Architecture

### Tech Stack
*   **Language**: Java SE 21 (Modular, Strong Typing)
*   **Database**: Microsoft SQL Server (2019/2022)
*   **Connectivity**: JDBC (Java Database Connectivity)
*   **Versioning**: Git

### Design Principles
*   **OOP Principles**: Heavy use of Encapsulation (Domain models), Inheritance (`DietPlan` -> `WeightLossPlan`), and Polymorphism.
*   **Design Patterns**:
    *   **Builder Pattern**: `PlanBuilder` for constructing complex `WorkoutPlan` objects.
    *   **Strategy Pattern**: `IDietPlan` implementations allow swapping nutrition strategies at runtime.
    *   **Repository Pattern**: `UserRepository`, `BodyWeightRepository` decouple business logic from SQL queries.
    *   **Dependency Injection**: Service classes (e.g., `WeightTracker`) receive their dependencies, improving testability.

### Project Structure
```text
src/
├── app/
│   ├── Main.java                 # Application Entry Point & UI Controller
│   └── util/                     # Input validation and console formatting utilities
├── model/
│   ├── user/                     # User Domain
│   │   ├── domain/               # POJOs: User, Profile
│   │   ├── repository/           # SQL DAO: UserRepository
│   │   └── enums/                # GoalType, FitnessLevel
│   ├── workout/                  # Workout Engine
│   │   ├── domain/               # POJOs: WorkoutPlan, WorkoutDay, ExerciseEntry
│   │   ├── service/              # Logic: WorkoutService (Facade)
│   │   │   └── components/       # Internal logic components:
│   │   │       ├── construction/ # PlanBuilder (The generation logic)
│   │   │       ├── selection/    # ExerciseSelector (Filtering logic)
│   │   │       └── optimization/ # VolumeCalculator, RecoveryManager
│   │   └── enums/                # MuscleGroup, ExerciseLibrary
│   ├── nutrition/                # Nutrition Engine
│   │   ├── domain/               # Strategy classes: WeightLossPlan, etc.
│   │   └── logic/                # AdaptiveDietManager, CalorieCalculator
│   └── trackbodyweight/          # Tracking Subsystem
│       ├── domain/               # BodyWeightEntry
│       ├── repository/           # BodyWeightRepository
│       └── service/              # WeightTracker (Manager)
└── test/                         # Unit and Integration Tests
```

---

## ⚙️ Installation & Setup Guide

### 1. Database Configuration
You must have MS SQL Server installed.
1.  Open your SQL Management Studio (SSMS).
2.  Execute the `setup_script.sql` (located in project root) to generate the schema:
    ```sql
    CREATE DATABASE FitnessDB;
    -- (Tables for Users, Profiles, WorkoutPlans, NutritionPlans, BodyWeight)
    ```
3.  Ensure your SQL Browser service is running for TCP/IP connections.

### 2. Application Configuration
1.  Navigate to `src/model/user/repository/UserRepository.java` (and other Repositories).
2.  Update the **DB_URL** constant if needed:
    ```java
    private static final String DB_URL = "jdbc:sqlserver://localhost:1433;databaseName=FitnessDB;integratedSecurity=true;encrypt=true;trustServerCertificate=true;";
    ```

### 3. Build & Run
**Using VS Code / IntelliJ**:
1.  Open the `WholeProject` folder.
2.  Verify the `lib` folder contains the `mssql-jdbc` jar file.
3.  Add the jar to your classpath.
4.  Run `src/app/Main.java`.

**Using Command Line**:
```bash
# Navigate to src
javac -cp ".;../lib/mssql-jdbc.jar" app/Main.java
java -cp ".;../lib/mssql-jdbc.jar" app.Main
```

---

## 🔮 Future Roadmap
*   **Graphical Interface**: Transition from Console UI to JavaFX or Spring Boot Web UI.
*   **Machine Learning**: Implement ML models to predict 1RM (One Rep Max) based on training history.
*   **Social**: Add leaderboards and workout sharing features.

---

