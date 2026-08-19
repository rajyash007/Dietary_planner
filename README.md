# 🥗 Dietary Planner — Optimized Daily Meal Planner

A MATLAB-based dietary planning tool that uses **Linear Programming (LP)** to recommend a cost-minimized daily meal plan tailored to your gender, age group, dietary preferences, and budget — while meeting all nutritional requirements.

---

## 📌 Features

- ✅ **Linear Programming optimization** using MATLAB's `linprog` solver (Optimization Toolbox)
- ✅ **30-item food database** with full nutritional profiles (protein, calories, carbs, fat, fiber)
- ✅ **Personalized plans** based on gender (M/F) and age group (19–30 / 31–50 / 51+)
- ✅ **Dietary filters**: Vegetarian / Non-Vegetarian and Lactose Intolerance support
- ✅ **Budget-aware**: minimizes cost while satisfying all nutritional goals
- ✅ **Rich output**: formatted meal plan table + nutrient summary with pass/fail indicators
- ✅ **Visualization**: bar charts showing daily servings and nutrient goal coverage

---

## 📋 Nutritional Requirements

Requirements are based on **ICMR-NIN (Indian Council of Medical Research – National Institute of Nutrition)** Recommended Dietary Allowances:

| Group         | Protein (g) | Calories (kcal) | Carbs (g) | Fat (g) | Fiber (g) |
|---------------|:-----------:|:---------------:|:---------:|:-------:|:---------:|
| Male 19–30    | 60          | 2400            | 300       | 65      | 38        |
| Male 31–50    | 60          | 2200            | 275       | 60      | 34        |
| Male 51+      | 56          | 2000            | 250       | 56      | 30        |
| Female 19–30  | 55          | 1900            | 230       | 55      | 30        |
| Female 31–50  | 55          | 1800            | 225       | 50      | 25        |
| Female 51+    | 50          | 1600            | 200       | 44      | 21        |

---

## 🚀 How to Run

### Requirements
- MATLAB R2018b or later
- **Optimization Toolbox** (for `linprog`)

### Steps
1. Clone or download this repository
2. Open MATLAB and navigate to the project folder
3. Run the script:
   ```matlab
   dietary_planner
   ```
4. Enter your details when prompted:
   ```
   Enter gender (M = Male / F = Female): M
   Enter age (19-100): 22
   Enter daily food budget in INR: 300
   Dietary preference (V = Vegetarian / N = Non-Vegetarian): V
   Are you Lactose Intolerant? (Y = Yes / N = No): N
   ```

---

## 📊 Sample Output

```
============================================================
       DIETARY PLANNER - Optimized Daily Meal Planner       
============================================================

 Profile   : M, Age 22 (19-30), Budget INR 300
 Diet      : V | Lactose Intolerant: N
------------------------------------------------------------
 Daily Nutritional Requirements:
   Protein  >= 60 g
   Calories ~= 2400 kcal
   Carbs    >= 300 g
   Fat      <= 65 g
   Fiber    >= 38 g
------------------------------------------------------------

 Optimizing your meal plan using Linear Programming...

============================================================
                 OPTIMIZED DAILY MEAL PLAN                  
============================================================
Food Item               Servings   Cost(INR)   Cal(kcal)
------------------------------------------------------------
Lentils (Dal)               3.0       45.00      690.0
Brown Rice                  4.0      120.00      864.0
Oats (100g)                 0.5       12.50      194.5
Soya Chunks                 0.5       15.00      172.5
Banana                      2.0       12.00      210.0
Apple                       1.0       25.00       95.0
------------------------------------------------------------
TOTAL                              229.50      2226.0
============================================================

 NUTRITIONAL SUMMARY (Daily Total vs Requirement)
------------------------------------------------------------
  Nutrient        Achieved   Required  Cond  Status
------------------------------------------------------------
  Protein (g)        62.5       60.0  >=    [OK]
  Calories(kcal)   2226.0     2400.0  ~=    [OK]
  Carbs (g)         305.0      300.0  >=    [OK]
  Fat (g)            18.0       65.0  <=    [OK]
  Fiber (g)          40.2       38.0  >=    [OK]
------------------------------------------------------------
  Total Cost: INR 229.50  /  Budget: INR 300.00  [76.5% used]
============================================================
```

---

## 🗂 Project Structure

```
Dietary_planner/
├── dietary_planner.m       # Main MATLAB script (LP-based optimizer)
├── README.md               # This file
├── .gitignore              # MATLAB gitignore
└── docs/
    ├── MATLAB_CODE.pdf     # Printed code reference
    └── OR_Report.pdf       # Operations Research project report
```

---

## 🔧 How It Works

The optimizer solves the following **Linear Program**:

**Minimize:** `cost · x` (total daily food cost)

**Subject to:**
- `protein · x ≥ minProtein`
- `0.85 × targetCal ≤ calories · x ≤ 1.15 × targetCal`
- `carbs · x ≥ minCarbs`
- `fat · x ≤ maxFat`
- `fiber · x ≥ minFiber`
- `cost · x ≤ budget`
- `0 ≤ xᵢ ≤ 5` (max 5 servings per food)

Where `x` is the vector of serving counts for each food item.

---

## 📁 Food Database

The planner includes 30 common Indian food items:

| Category        | Items |
|----------------|-------|
| Fruits          | Apple, Banana, Orange, Watermelon, Cucumber |
| Vegetables      | Broccoli, Spinach, Tomato, Carrot, Peas, Corn, Sweet Potato, Cauliflower |
| Grains & Carbs  | Brown Rice, Wheat Bread, Oats, Corn |
| Proteins (Veg)  | Lentils (Dal), Paneer, Tofu, Kidney Beans, Soya Chunks |
| Proteins (NV)   | Chicken Breast, Tuna Fish, Mutton, Eggs |
| Dairy           | Milk, Yogurt, Cheese |
| Nuts & Seeds    | Almonds, Groundnuts |

---

## 👤 Author

**Yash Raj**  
Project inspired by the original work from [DEV0180/CV_Project](https://github.com/DEV0180/CV_Project/tree/main/DieteryPlanner)

---

## 📄 License

This project is open source and available under the [MIT License](LICENSE).
