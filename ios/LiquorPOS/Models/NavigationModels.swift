import Foundation

struct MobileNavigationPayload: Decodable {
    let platform: String
    let permissionVersion: Int
    let modules: [MobileNavigationModule]
    let menus: [MobileNavigationMenu]
    let routes: [MobileNavigationRoute]

    enum CodingKeys: String, CodingKey {
        case platform, modules, menus, routes
        case permissionVersion = "permission_version"
    }

    var visibleMenuCodes: Set<String> {
        func collect(_ rows: [MobileNavigationMenu], into result: inout Set<String>) {
            for row in rows {
                result.insert(row.code)
                collect(row.children, into: &result)
            }
        }
        var result = Set<String>()
        collect(menus, into: &result)
        return result
    }
}

struct MobileNavigationModule: Decodable, Identifiable {
    let code: String
    let name: String
    let icon: String
    let sortOrder: Int
    var id: String { code }

    enum CodingKeys: String, CodingKey {
        case code, name, icon
        case sortOrder = "sort_order"
    }
}

struct MobileNavigationMenu: Decodable, Identifiable {
    let code: String
    let name: String
    let route: String
    let icon: String
    let sortOrder: Int
    let children: [MobileNavigationMenu]
    var id: String { code }

    enum CodingKeys: String, CodingKey {
        case code, name, route, icon, children
        case sortOrder = "sort_order"
    }
}

struct MobileNavigationRoute: Decodable {
    let code: String
    let route: String
    let sortOrder: Int

    enum CodingKeys: String, CodingKey {
        case code, route
        case sortOrder = "sort_order"
    }
}


struct MobileHomePayload: Decodable {
    let quickActions: [MobileQuickAction]
    let maxQuickActions: Int
    let permissionVersion: Int

    enum CodingKeys: String, CodingKey {
        case quickActions = "quick_actions"
        case maxQuickActions = "max_quick_actions"
        case permissionVersion = "permission_version"
    }
}

struct MobileQuickAction: Decodable, Identifiable {
    let code: String
    let name: String
    let route: String
    let icon: String
    let requiredPermission: String
    let sortOrder: Int
    var id: String { code }

    enum CodingKeys: String, CodingKey {
        case code, name, route, icon
        case requiredPermission = "required_permission"
        case sortOrder = "sort_order"
    }
}
