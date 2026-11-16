# Project Context & Handoff: Provenderie La Grâce

## 1. Project Overview & Requirements
* **Project Name**: Provenderie La Grâce
* **Project Location**: `C:\Users\M.c\Documents\Side projects\Provenderie la grace`
* **Domain**: Management and point-of-sale system for a local animal feed business (provenderie).
* **Payment Model**: 100% Cash-only payments (all digital payment gateways like mobile money / card were explicitly removed per business requirement).

---

## 2. Key Architecture & Features Completed
1. **Operator Profile**:
   * Changeable avatar for the operator profile.
   * Model: `lib/models/operator_profile.dart`.
   * UI: `lib/features/profile/profile_screen.dart`.
2. **Audit Logging**:
   * Track transactions and operations with `lib/models/audit_entry.dart`.
3. **Cash Flow & Order Basket**:
   * Removed online payment methods; introduced local basket checkout flow with physical cash collection confirmation.
4. **Backend Architecture Diagrams**:
   * SVG diagrams created comparing Firebase & Supabase schema models for offline/local sync.

---

## 3. Working File Set (Touchpoints)
* `lib/models/operator_profile.dart`
* `lib/features/profile/profile_screen.dart`
* `lib/models/audit_entry.dart`
* Cart & Basket controllers

---

## 4. Version History & Checkpoints
* Checkpoint ID: `2726623714`
* **Total Git Commits Tracked**: **391 commits**
* Full version history and git bundle available in `git_checkpoints/`.
