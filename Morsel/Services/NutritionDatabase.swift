import Foundation

@Observable
@MainActor
final class NutritionDatabase {
    private(set) var foods: [FoodItem] = []
    private(set) var isLoaded = false

    func loadIfNeeded() {
        guard !isLoaded else { return }
        if let url = Bundle.main.url(forResource: "Foods", withExtension: "json"),
           let data = try? Data(contentsOf: url),
           let decoded = try? JSONDecoder().decode([FoodItem].self, from: data) {
            foods = decoded
        } else {
            foods = Self.seedFoods
        }
        isLoaded = true
    }

    func search(_ query: String) -> [FoodItem] {
        let q = query.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !q.isEmpty else { return Array(foods.prefix(20)) }
        return foods.filter { food in
            food.name.lowercased().contains(q)
                || food.keywords.contains(where: { $0.lowercased().contains(q) })
        }
    }

    func bestMatch(forLabels labels: [(identifier: String, confidence: Double)]) -> (FoodItem, Double)? {
        var best: (FoodItem, Double)?
        for label in labels {
            let tokens = label.identifier
                .replacingOccurrences(of: "_", with: " ")
                .lowercased()
                .split(separator: " ")
                .map(String.init)

            for food in foods {
                let hay = ([food.name] + food.keywords).joined(separator: " ").lowercased()
                let hits = tokens.filter { hay.contains($0) }.count
                guard hits > 0 else { continue }
                let score = (Double(hits) / Double(max(tokens.count, 1))) * label.confidence
                if score > (best?.1 ?? 0) {
                    best = (food, min(score, 0.95))
                }
            }
        }
        return best
    }

    func food(id: String) -> FoodItem? {
        foods.first { $0.id == id }
    }

    // Curated USDA-style subset used when Foods.json is missing.
    static let seedFoods: [FoodItem] = [
        FoodItem(id: "usda-chicken-breast", name: "Chicken breast, grilled", brand: nil, keywords: ["chicken", "poultry", "breast", "meat"], servingGrams: 100, calories: 165, protein: 31, carbs: 0, fat: 3.6, fiber: 0),
        FoodItem(id: "usda-salmon", name: "Salmon, baked", brand: nil, keywords: ["salmon", "fish", "seafood"], servingGrams: 100, calories: 208, protein: 20, carbs: 0, fat: 13, fiber: 0),
        FoodItem(id: "usda-egg", name: "Egg, whole, cooked", brand: nil, keywords: ["egg", "eggs", "breakfast"], servingGrams: 50, calories: 78, protein: 6.3, carbs: 0.6, fat: 5.3, fiber: 0),
        FoodItem(id: "usda-rice", name: "White rice, cooked", brand: nil, keywords: ["rice", "grain", "bowl"], servingGrams: 100, calories: 130, protein: 2.7, carbs: 28, fat: 0.3, fiber: 0.4),
        FoodItem(id: "usda-brown-rice", name: "Brown rice, cooked", brand: nil, keywords: ["brown rice", "rice", "grain"], servingGrams: 100, calories: 123, protein: 2.7, carbs: 25.6, fat: 1, fiber: 1.6),
        FoodItem(id: "usda-avocado", name: "Avocado", brand: nil, keywords: ["avocado", "fruit", "guacamole"], servingGrams: 100, calories: 160, protein: 2, carbs: 8.5, fat: 14.7, fiber: 6.7),
        FoodItem(id: "usda-banana", name: "Banana", brand: nil, keywords: ["banana", "fruit"], servingGrams: 118, calories: 105, protein: 1.3, carbs: 27, fat: 0.4, fiber: 3.1),
        FoodItem(id: "usda-apple", name: "Apple", brand: nil, keywords: ["apple", "fruit"], servingGrams: 182, calories: 95, protein: 0.5, carbs: 25, fat: 0.3, fiber: 4.4),
        FoodItem(id: "usda-broccoli", name: "Broccoli, steamed", brand: nil, keywords: ["broccoli", "vegetable", "greens"], servingGrams: 100, calories: 35, protein: 2.4, carbs: 7.2, fat: 0.4, fiber: 3.3),
        FoodItem(id: "usda-salad", name: "Garden salad", brand: nil, keywords: ["salad", "lettuce", "greens", "vegetable"], servingGrams: 100, calories: 33, protein: 1.8, carbs: 6.1, fat: 0.3, fiber: 2.2),
        FoodItem(id: "usda-pasta", name: "Pasta, cooked", brand: nil, keywords: ["pasta", "spaghetti", "noodles", "carb"], servingGrams: 100, calories: 131, protein: 5, carbs: 25, fat: 1.1, fiber: 1.8),
        FoodItem(id: "usda-pizza", name: "Cheese pizza", brand: nil, keywords: ["pizza", "cheese", "slice"], servingGrams: 100, calories: 266, protein: 11, carbs: 33, fat: 10, fiber: 2.3),
        FoodItem(id: "usda-burger", name: "Beef burger patty", brand: nil, keywords: ["burger", "beef", "hamburger", "meat"], servingGrams: 100, calories: 250, protein: 17, carbs: 0, fat: 20, fiber: 0),
        FoodItem(id: "usda-fries", name: "French fries", brand: nil, keywords: ["fries", "potato", "chips"], servingGrams: 100, calories: 312, protein: 3.4, carbs: 41, fat: 15, fiber: 3.8),
        FoodItem(id: "usda-toast", name: "Whole wheat toast", brand: nil, keywords: ["toast", "bread", "wheat"], servingGrams: 28, calories: 69, protein: 3.6, carbs: 11.6, fat: 1.1, fiber: 1.9),
        FoodItem(id: "usda-oatmeal", name: "Oatmeal, cooked", brand: nil, keywords: ["oatmeal", "oats", "porridge", "breakfast"], servingGrams: 100, calories: 71, protein: 2.5, carbs: 12, fat: 1.5, fiber: 1.7),
        FoodItem(id: "usda-yogurt", name: "Greek yogurt, plain", brand: nil, keywords: ["yogurt", "greek", "dairy"], servingGrams: 100, calories: 97, protein: 9, carbs: 3.6, fat: 5, fiber: 0),
        FoodItem(id: "usda-milk", name: "Milk, 2%", brand: nil, keywords: ["milk", "dairy", "drink"], servingGrams: 244, calories: 122, protein: 8.1, carbs: 11.7, fat: 4.8, fiber: 0),
        FoodItem(id: "usda-coffee", name: "Coffee, black", brand: nil, keywords: ["coffee", "espresso", "drink"], servingGrams: 240, calories: 2, protein: 0.3, carbs: 0, fat: 0, fiber: 0),
        FoodItem(id: "usda-steak", name: "Steak, grilled", brand: nil, keywords: ["steak", "beef", "meat"], servingGrams: 100, calories: 271, protein: 25, carbs: 0, fat: 19, fiber: 0),
        FoodItem(id: "usda-tofu", name: "Tofu, firm", brand: nil, keywords: ["tofu", "soy", "plant"], servingGrams: 100, calories: 144, protein: 17, carbs: 2.8, fat: 8.7, fiber: 2.3),
        FoodItem(id: "usda-sweet-potato", name: "Sweet potato, baked", brand: nil, keywords: ["sweet potato", "potato", "vegetable"], servingGrams: 100, calories: 90, protein: 2, carbs: 20.7, fat: 0.2, fiber: 3.3),
        FoodItem(id: "usda-quinoa", name: "Quinoa, cooked", brand: nil, keywords: ["quinoa", "grain", "bowl"], servingGrams: 100, calories: 120, protein: 4.4, carbs: 21.3, fat: 1.9, fiber: 2.8),
        FoodItem(id: "usda-smoothie", name: "Fruit smoothie", brand: nil, keywords: ["smoothie", "drink", "fruit", "berry"], servingGrams: 250, calories: 160, protein: 2.5, carbs: 36, fat: 1, fiber: 4),
        FoodItem(id: "usda-sushi", name: "Sushi roll, mixed", brand: nil, keywords: ["sushi", "roll", "rice", "fish"], servingGrams: 100, calories: 150, protein: 5.5, carbs: 28, fat: 2.2, fiber: 1),
        FoodItem(id: "usda-burrito", name: "Bean burrito", brand: nil, keywords: ["burrito", "wrap", "mexican", "bean"], servingGrams: 200, calories: 380, protein: 14, carbs: 55, fat: 12, fiber: 9),
        FoodItem(id: "usda-soup", name: "Vegetable soup", brand: nil, keywords: ["soup", "broth", "vegetable"], servingGrams: 245, calories: 90, protein: 3, carbs: 15, fat: 2, fiber: 3),
        FoodItem(id: "usda-chocolate", name: "Dark chocolate", brand: nil, keywords: ["chocolate", "dessert", "cocoa"], servingGrams: 28, calories: 155, protein: 1.5, carbs: 13, fat: 11, fiber: 3),
        FoodItem(id: "usda-almonds", name: "Almonds", brand: nil, keywords: ["almond", "nuts", "snack"], servingGrams: 28, calories: 164, protein: 6, carbs: 6, fat: 14, fiber: 3.5),
        FoodItem(id: "usda-plate", name: "Mixed plate meal", brand: nil, keywords: ["plate", "meal", "dinner", "lunch", "food"], servingGrams: 350, calories: 520, protein: 28, carbs: 48, fat: 22, fiber: 6)
    ]
}
