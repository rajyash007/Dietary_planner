% =========================================================================
%  Dietary Planner - Optimized Meal Planner using Linear Programming
%  Author  : Yash Raj
%  Version : 2.0
%  Description:
%    Recommends an optimal daily diet plan that minimizes cost while
%    satisfying all nutritional requirements for the user's age group
%    and gender. Uses MATLAB's linprog (Linear Programming) solver.
%
%  Nutritional Requirements source: ICMR-NIN Dietary Reference Values
%  Inputs  : Gender, Age, Budget (INR), Dietary Preference, Lactose Flag
%  Outputs : Optimized daily meal plan with cost and nutrient breakdown
% =========================================================================

clc;
clear;
close all;

fprintf('============================================================\n');
fprintf('       DIETARY PLANNER - Optimized Daily Meal Planner       \n');
fprintf('============================================================\n\n');

% -------------------------------------------------------------------------
%  SECTION 1 : FOOD DATABASE (30 items)
%  Columns   : [cost(INR), protein(g), calories(kcal), carbs(g), fat(g), fiber(g)]
%  isVeg     : 1 = vegetarian, 0 = non-vegetarian
%  hasLactose: 1 = contains lactose, 0 = lactose-free
% -------------------------------------------------------------------------
foods = {
    'Apple',          'Banana',        'Chicken Breast', 'Brown Rice',    'Milk (250ml)',   ...
    'Eggs (2)',        'Broccoli',      'Wheat Bread',    'Yogurt (100g)', 'Tuna Fish',      ...
    'Lentils (Dal)',   'Paneer (100g)', 'Spinach',        'Sweet Potato',  'Oats (100g)',    ...
    'Almonds (30g)',   'Orange',        'Tomato',         'Kidney Beans',  'Tofu (100g)',    ...
    'Mutton (100g)',   'Carrot',        'Peas (100g)',     'Corn (100g)',   'Watermelon',     ...
    'Cheese (30g)',    'Soya Chunks',   'Groundnuts(30g)','Cucumber',      'Cauliflower'
};

%               Cost  Protein  Calories  Carbs   Fat    Fiber
nutrition = [
    25,    0.5,   95,    25,    0.3,   4.4;   % Apple
     6,    1.1,  105,    27,    0.3,   3.1;   % Banana
   200,   31.0,  165,     0,    3.6,   0.0;   % Chicken Breast
    30,    2.6,  216,    45,    1.8,   3.5;   % Brown Rice
    18,    8.0,  150,    12,    8.0,   0.0;   % Milk
    14,   12.5,  143,     1,    9.5,   0.0;   % Eggs (2)
    50,    2.8,   55,    11,    0.6,   5.1;   % Broccoli
     5,    3.6,   69,    12,    1.1,   1.9;   % Wheat Bread
    25,    3.5,   59,     3,    3.3,   0.0;   % Yogurt
   120,   29.9,  179,     0,    5.8,   0.0;   % Tuna Fish
    15,    9.0,  230,    40,    0.8,  16.0;   % Lentils (Dal)
    50,   18.3,  265,     4,   20.8,   0.0;   % Paneer
    10,    2.9,   23,     4,    0.4,   2.2;   % Spinach
    12,    1.6,   86,    20,    0.1,   3.0;   % Sweet Potato
    25,   16.9,  389,    66,    6.9,  10.6;   % Oats
    25,    6.0,  164,     6,   14.0,   3.5;   % Almonds
    10,    0.9,   47,    12,    0.1,   2.4;   % Orange
     8,    0.9,   18,     4,    0.2,   1.2;   % Tomato
    20,    8.7,  127,    23,    0.5,   7.4;   % Kidney Beans
    18,    8.0,   76,     2,    4.8,   0.3;   % Tofu
   180,   25.6,  294,     0,   21.0,   0.0;   % Mutton
     8,    0.9,   41,    10,    0.2,   2.8;   % Carrot
    15,    5.4,   81,    14,    0.4,   5.1;   % Peas
    10,    3.4,   96,    21,    1.4,   2.7;   % Corn
    12,    0.6,   30,     8,    0.2,   0.4;   % Watermelon
    25,    7.0,  120,     0,    9.0,   0.0;   % Cheese
    30,   54.0,  345,    26,    0.5,  13.0;   % Soya Chunks
    20,    7.3,  170,     5,   14.0,   2.4;   % Groundnuts
     5,    0.7,   16,     4,    0.1,   0.5;   % Cucumber
    12,    2.0,   25,     5,    0.3,   2.0;   % Cauliflower
];

% Vegetarian flag (1=veg, 0=non-veg)
isVeg      = [1,1,0,1,1, 1,1,1,1,0, 1,1,1,1,1, 1,1,1,1,1, 0,1,1,1,1, 1,1,1,1,1];

% Lactose flag (1=contains lactose, 0=lactose-free)
hasLactose = [0,0,0,0,1, 0,0,0,1,0, 0,1,0,0,0, 0,0,0,0,0, 0,0,0,0,0, 1,0,0,0,0];

nFoods = length(foods);

% -------------------------------------------------------------------------
%  SECTION 2 : NUTRITIONAL REQUIREMENTS BY AGE GROUP AND GENDER
%  Format: [protein(g), calories(kcal), carbs(g), fat(g), fiber(g)]
%  Source: ICMR-NIN Recommended Dietary Allowances (India)
% -------------------------------------------------------------------------
Requirements = struct();

%                          Protein  Calories  Carbs  Fat   Fiber
Requirements.M.Young  = [  60,      2400,     300,   65,   38  ];  % Male   19-30
Requirements.M.Adult  = [  60,      2200,     275,   60,   34  ];  % Male   31-50
Requirements.M.Senior = [  56,      2000,     250,   56,   30  ];  % Male   51+

Requirements.F.Young  = [  55,      1900,     230,   55,   30  ];  % Female 19-30
Requirements.F.Adult  = [  55,      1800,     225,   50,   25  ];  % Female 31-50
Requirements.F.Senior = [  50,      1600,     200,   44,   21  ];  % Female 51+

% -------------------------------------------------------------------------
%  SECTION 3 : USER INPUT WITH VALIDATION
% -------------------------------------------------------------------------

% --- Gender ---
while true
    gender = upper(strtrim(input('\nEnter gender (M = Male / F = Female): ', 's')));
    if strcmp(gender, 'M') || strcmp(gender, 'F')
        break;
    end
    fprintf('  [!] Invalid input. Please enter M or F.\n');
end

% --- Age ---
age = -1;
while age < 19 || age > 100
    age = input('Enter age (19-100): ');
    if ~isnumeric(age) || isempty(age) || age < 19 || age > 100
        fprintf('  [!] Please enter a valid age between 19 and 100.\n');
        age = -1;
    end
end

% --- Budget ---
budget = -1;
while budget <= 0
    budget = input('Enter daily food budget in INR: ');
    if ~isnumeric(budget) || isempty(budget) || budget <= 0
        fprintf('  [!] Please enter a positive budget value.\n');
        budget = -1;
    end
end

% --- Dietary Preference ---
while true
    preference = upper(strtrim(input('Dietary preference (V = Vegetarian / N = Non-Vegetarian): ', 's')));
    if strcmp(preference, 'V') || strcmp(preference, 'N')
        break;
    end
    fprintf('  [!] Invalid input. Please enter V or N.\n');
end

% --- Lactose Intolerance ---
while true
    lactoseFree = upper(strtrim(input('Are you Lactose Intolerant? (Y = Yes / N = No): ', 's')));
    if strcmp(lactoseFree, 'Y') || strcmp(lactoseFree, 'N')
        break;
    end
    fprintf('  [!] Invalid input. Please enter Y or N.\n');
end

% -------------------------------------------------------------------------
%  SECTION 4 : DETERMINE AGE GROUP AND REQUIREMENTS
% -------------------------------------------------------------------------
if age >= 19 && age <= 30
    ageGroup = 'Young';
    ageLabel = '19-30';
elseif age >= 31 && age <= 50
    ageGroup = 'Adult';
    ageLabel = '31-50';
else
    ageGroup = 'Senior';
    ageLabel = '51+';
end

req        = Requirements.(gender).(ageGroup);
minProtein = req(1);
targetCal  = req(2);
minCarbs   = req(3);
maxFat     = req(4);
minFiber   = req(5);

fprintf('\n------------------------------------------------------------\n');
fprintf(' Profile   : %s, Age %d (%s), Budget INR %.0f\n', gender, age, ageLabel, budget);
fprintf(' Diet      : %s | Lactose Intolerant: %s\n', preference, lactoseFree);
fprintf('------------------------------------------------------------\n');
fprintf(' Daily Nutritional Requirements:\n');
fprintf('   Protein  >= %.0f g\n', minProtein);
fprintf('   Calories ~= %.0f kcal\n', targetCal);
fprintf('   Carbs    >= %.0f g\n', minCarbs);
fprintf('   Fat      <= %.0f g\n', maxFat);
fprintf('   Fiber    >= %.0f g\n', minFiber);
fprintf('------------------------------------------------------------\n\n');

% -------------------------------------------------------------------------
%  SECTION 5 : FILTER AVAILABLE FOODS BASED ON PREFERENCES
% -------------------------------------------------------------------------
available = true(1, nFoods);

if strcmp(preference, 'V')
    available = available & (isVeg == 1);
end

if strcmp(lactoseFree, 'Y')
    available = available & (hasLactose == 0);
end

availIdx  = find(available);
nAvail    = length(availIdx);

if nAvail == 0
    error('No foods available after applying your dietary filters. Please relax constraints.');
end

subNutrition = nutrition(availIdx, :);
subFoods     = foods(availIdx);

cost_vec  = subNutrition(:, 1);
prot_vec  = subNutrition(:, 2);
cal_vec   = subNutrition(:, 3);
carb_vec  = subNutrition(:, 4);
fat_vec   = subNutrition(:, 5);
fiber_vec = subNutrition(:, 6);

% -------------------------------------------------------------------------
%  SECTION 6 : LINEAR PROGRAMMING OPTIMIZATION
%
%  Minimize  : total food cost
%  Subject to:
%    protein   >= minProtein
%    calories  in [85%, 115%] of targetCal
%    carbs     >= minCarbs
%    fat       <= maxFat
%    fiber     >= minFiber
%    total cost <= budget
%    0 <= servings <= 5 per food item
% -------------------------------------------------------------------------
fprintf(' Optimizing your meal plan using Linear Programming...\n\n');

f = cost_vec;   % Objective: minimize cost

A_ub = [
   -prot_vec';          % protein  >= minProtein
   -cal_vec';           % calories >= 0.85 * targetCal
    cal_vec';           % calories <= 1.15 * targetCal
   -carb_vec';          % carbs    >= minCarbs
    fat_vec';           % fat      <= maxFat
   -fiber_vec';         % fiber    >= minFiber
    cost_vec';          % cost     <= budget
];

b_ub = [
   -minProtein;
   -targetCal * 0.85;
    targetCal * 1.15;
   -minCarbs;
    maxFat;
   -minFiber;
    budget;
];

lb = zeros(nAvail, 1);
ub = 5 * ones(nAvail, 1);

options = optimoptions('linprog', 'Display', 'none');
[x, totalCost, exitFlag] = linprog(f, A_ub, b_ub, [], [], lb, ub, options);

% -------------------------------------------------------------------------
%  SECTION 7 : DISPLAY RESULTS
% -------------------------------------------------------------------------
if exitFlag == 1
    x    = round(x, 1);
    mask = x >= 0.1;

    totalProtein  = prot_vec'  * x;
    totalCalories = cal_vec'   * x;
    totalCarbs    = carb_vec'  * x;
    totalFat      = fat_vec'   * x;
    totalFiber    = fiber_vec' * x;

    fprintf('============================================================\n');
    fprintf('                 OPTIMIZED DAILY MEAL PLAN                  \n');
    fprintf('============================================================\n');
    fprintf('%-22s  %8s  %10s  %10s\n', 'Food Item', 'Servings', 'Cost(INR)', 'Cal(kcal)');
    fprintf('------------------------------------------------------------\n');

    for i = 1:nAvail
        if mask(i)
            fprintf('%-22s  %8.1f  %10.2f  %10.1f\n', ...
                subFoods{i}, x(i), cost_vec(i)*x(i), cal_vec(i)*x(i));
        end
    end

    fprintf('------------------------------------------------------------\n');
    fprintf('%-22s  %8s  %10.2f  %10.1f\n', 'TOTAL', '', totalCost, totalCalories);
    fprintf('============================================================\n\n');

    fprintf(' NUTRITIONAL SUMMARY (Daily Total vs Requirement)\n');
    fprintf('------------------------------------------------------------\n');
    fprintf('  %-14s  %9s  %9s  %-4s  %s\n', 'Nutrient', 'Achieved', 'Required', 'Cond', 'Status');
    fprintf('------------------------------------------------------------\n');

    printNutrient('Protein (g)',    totalProtein,   minProtein, '>=');
    printNutrient('Calories(kcal)', totalCalories,  targetCal,  '~=');
    printNutrient('Carbs (g)',      totalCarbs,     minCarbs,   '>=');
    printNutrient('Fat (g)',        totalFat,       maxFat,     '<=');
    printNutrient('Fiber (g)',      totalFiber,     minFiber,   '>=');

    fprintf('------------------------------------------------------------\n');
    fprintf('  Total Cost: INR %.2f  /  Budget: INR %.2f  [%.1f%% used]\n', ...
        totalCost, budget, (totalCost / budget) * 100);
    fprintf('============================================================\n\n');

    % --- Visualization ---
    nutrients = {'Protein', 'Calories', 'Carbs', 'Fat', 'Fiber'};
    achieved  = [totalProtein, totalCalories, totalCarbs, totalFat, totalFiber];
    required  = [minProtein,   targetCal,     minCarbs,   maxFat,   minFiber];
    coverage  = min((achieved ./ required) * 100, 150);

    figure('Name', 'Dietary Planner Results', 'NumberTitle', 'off', 'Color', 'white', ...
        'Position', [100, 100, 1100, 450]);

    subplot(1, 2, 1);
    foodLabels = subFoods(mask);
    servings   = x(mask);
    barh(servings, 'FaceColor', [0.20 0.60 0.90], 'EdgeColor', 'none');
    yticks(1:length(foodLabels));
    yticklabels(foodLabels);
    xlabel('Servings per Day', 'FontSize', 10);
    title('Recommended Daily Servings', 'FontSize', 12, 'FontWeight', 'bold');
    grid on; box off;

    subplot(1, 2, 2);
    colors = [0.20 0.70 0.30; 0.90 0.60 0.10; 0.20 0.50 0.80; 0.80 0.30 0.30; 0.50 0.30 0.70];
    b = bar(coverage, 'FaceColor', 'flat', 'EdgeColor', 'none');
    b.CData = colors;
    set(gca, 'XTickLabel', nutrients, 'XTick', 1:5, 'FontSize', 9);
    ylabel('Coverage (%)', 'FontSize', 10);
    title('Nutrient Goal Coverage', 'FontSize', 12, 'FontWeight', 'bold');
    yline(100, 'r--', 'Target 100%', 'LineWidth', 1.5, 'LabelHorizontalAlignment', 'left');
    ylim([0 160]); grid on; box off;

    sgtitle(sprintf('Dietary Plan  |  %s, Age %d (%s)  |  Budget: INR %.0f', ...
        gender, age, ageLabel, budget), 'FontSize', 13, 'FontWeight', 'bold');

    fprintf(' Chart window opened: Daily Servings + Nutrient Coverage.\n');
    fprintf(' Tip: Servings are per standard serving size per food item.\n\n');

elseif exitFlag == -2
    fprintf('\n[!] No feasible solution found within your budget and dietary filters.\n');
    fprintf('    Suggestions to fix this:\n');
    fprintf('    1. Increase your daily budget.\n');
    fprintf('    2. Allow non-vegetarian options (if currently vegetarian only).\n');
    fprintf('    3. Disable lactose intolerance filter if not strictly necessary.\n');
    fprintf('    4. Re-run the planner with relaxed preferences.\n\n');
else
    fprintf('\n[!] Optimization did not converge (exit flag: %d).\n', exitFlag);
    fprintf('    Please check inputs and try again.\n\n');
end

% =========================================================================
%  HELPER FUNCTION: printNutrient
%  Prints a formatted nutrient comparison row with pass/fail indicator
% =========================================================================
function printNutrient(name, achieved, target, op)
    switch op
        case '>='
            ok = achieved >= target * 0.95;
        case '<='
            ok = achieved <= target * 1.05;
        otherwise  % ~= (approximate match)
            ok = (achieved >= target * 0.85) && (achieved <= target * 1.15);
    end
    if ok
        status = '[OK]';
    else
        status = '[!!]';
    end
    fprintf('  %-14s  %9.1f  %9.1f  %-4s  %s\n', name, achieved, target, op, status);
end
