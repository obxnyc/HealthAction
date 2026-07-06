import Foundation

/// A nutrition-database hit, normalized to per-serving macros ready to log.
struct FoodHit: Identifiable, Hashable {
    var id = UUID()
    var name: String
    var brand: String?
    var servingLabel: String
    var calories: Double
    var protein: Double
    var carbs: Double
    var fat: Double

    var savedFood: SavedFood {
        SavedFood(name: displayName, servingLabel: servingLabel,
                  calories: calories, protein: protein, carbs: carbs, fat: fat)
    }

    var displayName: String {
        if let brand, !brand.isEmpty { return "\(name) (\(brand))" }
        return name
    }
}

/// Looks up foods from Open Food Facts — free, no key required. Search by name
/// or fetch a single product by barcode. Values are normalized to a per-serving
/// basis where the product provides one; otherwise a 100 g basis is used.
enum FoodDatabase {
    enum LookupError: Error { case notFound, network }

    private static let session = URLSession.shared

    static func search(_ query: String) async throws -> [FoodHit] {
        let terms = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !terms.isEmpty,
              var components = URLComponents(string: "https://world.openfoodfacts.org/cgi/search.pl") else {
            return []
        }
        components.queryItems = [
            URLQueryItem(name: "search_terms", value: terms),
            URLQueryItem(name: "search_simple", value: "1"),
            URLQueryItem(name: "action", value: "process"),
            URLQueryItem(name: "json", value: "1"),
            URLQueryItem(name: "page_size", value: "25"),
            URLQueryItem(name: "fields", value: "product_name,brands,serving_size,nutriments")
        ]
        guard let url = components.url else { return [] }
        let (data, _) = try await session.data(from: url)
        let decoded = try JSONDecoder().decode(SearchResponse.self, from: data)
        return decoded.products.compactMap { $0.hit }
    }

    static func product(barcode: String) async throws -> FoodHit {
        let code = barcode.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let url = URL(string: "https://world.openfoodfacts.org/api/v2/product/\(code).json?fields=product_name,brands,serving_size,nutriments") else {
            throw LookupError.notFound
        }
        let (data, _) = try await session.data(from: url)
        let decoded = try JSONDecoder().decode(ProductResponse.self, from: data)
        guard decoded.status == 1, let hit = decoded.product?.hit else {
            throw LookupError.notFound
        }
        return hit
    }

    // MARK: - Decoding

    private struct SearchResponse: Decodable { let products: [Product] }
    private struct ProductResponse: Decodable {
        let status: Int
        let product: Product?
    }

    private struct Product: Decodable {
        let product_name: String?
        let brands: String?
        let serving_size: String?
        let nutriments: Nutriments?

        var hit: FoodHit? {
            guard let name = product_name?.trimmingCharacters(in: .whitespaces), !name.isEmpty,
                  let n = nutriments else { return nil }

            // Prefer per-serving values when the product reports them.
            if let cal = n.energyKcalServing, cal > 0 {
                return FoodHit(name: name,
                               brand: brands,
                               servingLabel: serving_size ?? "1 serving",
                               calories: cal.rounded(),
                               protein: (n.proteinsServing ?? 0).rounded(),
                               carbs: (n.carbsServing ?? 0).rounded(),
                               fat: (n.fatServing ?? 0).rounded())
            }
            // Fall back to a 100 g basis.
            if let cal = n.energyKcal100g, cal > 0 {
                return FoodHit(name: name,
                               brand: brands,
                               servingLabel: "100 g",
                               calories: cal.rounded(),
                               protein: (n.proteins100g ?? 0).rounded(),
                               carbs: (n.carbs100g ?? 0).rounded(),
                               fat: (n.fat100g ?? 0).rounded())
            }
            return nil
        }
    }

    /// Open Food Facts uses hyphenated keys and is inconsistent about whether
    /// values arrive as numbers or strings, so each field is decoded leniently.
    private struct Nutriments: Decodable {
        let energyKcal100g: Double?
        let proteins100g: Double?
        let carbs100g: Double?
        let fat100g: Double?
        let energyKcalServing: Double?
        let proteinsServing: Double?
        let carbsServing: Double?
        let fatServing: Double?

        enum CodingKeys: String, CodingKey {
            case energyKcal100g = "energy-kcal_100g"
            case proteins100g = "proteins_100g"
            case carbs100g = "carbohydrates_100g"
            case fat100g = "fat_100g"
            case energyKcalServing = "energy-kcal_serving"
            case proteinsServing = "proteins_serving"
            case carbsServing = "carbohydrates_serving"
            case fatServing = "fat_serving"
        }

        init(from decoder: Decoder) throws {
            let c = try decoder.container(keyedBy: CodingKeys.self)
            func number(_ key: CodingKeys) -> Double? {
                if let d = try? c.decodeIfPresent(Double.self, forKey: key) { return d }
                if let s = try? c.decodeIfPresent(String.self, forKey: key) { return Double(s) }
                return nil
            }
            energyKcal100g = number(.energyKcal100g)
            proteins100g = number(.proteins100g)
            carbs100g = number(.carbs100g)
            fat100g = number(.fat100g)
            energyKcalServing = number(.energyKcalServing)
            proteinsServing = number(.proteinsServing)
            carbsServing = number(.carbsServing)
            fatServing = number(.fatServing)
        }
    }
}
