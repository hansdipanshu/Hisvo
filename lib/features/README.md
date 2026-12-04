# Feature modules — screen catalog (UI flows)

Screens **1–60** from the product spec are wired as routes + module hubs (placeholders until Firebase).

## 1. Authentication (1–7)
Splash, Welcome, Login, Registration, Verification, Forgot/Reset password — real screens at app entry (`app_router.dart`).

## 2. Company management (8–15)
Company selection, create company, edit details, profile hub, settings, **manage users**, add employee, **roles & permissions** — Profile → Company profile + onboarding routes.

## 3. Dashboard (16–21)
| # | Screen | Route |
|---|--------|--------|
| 16 | Main dashboard | `/home` |
| 17 | Business overview | `/flow/business-overview` |
| 18–21 | Sales/purchase/outstanding/recent | `/flow/sales-summary` … |

## 4. Sales & billing (22–38)
**Hub:** Sales tab → Sales dashboard (`/flow/sales-dashboard`) with links to invoices, quotations, estimates, proforma, customers, payments, returns, sales history.

## 5. Purchase (39–47)
**Hub:** Purchases tab → Purchase dashboard — bills, suppliers, payments, returns, history.

## 6. Inventory (48–60)
**Hub:** Inventory tab → Inventory dashboard — products, categories, units, stock, warehouses, movement history.

## 7–12 Extended catalog (screens 61–118)

| Section | Hub |
|--------|-----|
| **61–68** Customers & suppliers | More → Customers / Suppliers (`/customers/hub`, `/suppliers/hub`) |
| **69–80** Accounting & finance | Accounts tab → `/accounting` |
| **81–92** GST & tax | More → GST (`/gst`) |
| **93–98** E-Way bills | More → E-Way (`/eway`) |
| **99–109** Reports | Reports tab + `/flow/reports-dashboard` |
| **110–118** Documents | More → Documents (`/documents`) |

## 13–16 (screens 119–143 + navigation)

| Screens | Entry |
|--------|--------|
| **119–126** Import / export | More → **Data import** (`/data`, `/data/import-dashboard`) |
| **127–128** Notifications | Home bell → `/notifications` |
| **129–133** Help & support | More → **Help & support** |
| **134–143** Profile | More → **Settings** (`/profile`), logout at `/profile/logout` |
| **16** Navigation map | More → **Main navigation** (`/system/main-navigation`) |

**Pattern:** Each step is a `ModuleFlowScreen` registered via `flow_pages.dart` + `buildModuleFlowRoutes()`.