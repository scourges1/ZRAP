# ZRAP – FI Analytics with ABAP CDS

A hands-on SAP portfolio project that models **financial accounting (FI) and controlling (CO)** data with modern ABAP Cloud techniques:

- **CDS view entities** in a layered virtual data model (basic → dimension → cube → query)
- **Embedded analytics**: analytical cubes and **transient analytical queries** with restricted and calculated measures
- **ABAP Unit** tests with the **CDS Test Double Framework**
- Ready for **abapGit** on the SAP BTP ABAP Environment (trial)

Phase 2 (planned): a **RAP** business object for supplier invoice approval (*Rechnungsfreigabe*) on the same data model.

## Business scenarios

| Query | Question it answers | Business concept |
|---|---|---|
| `ZHK_C_OpenItemAgingQry` | Which customers and suppliers have open items, and how overdue are they? | Accounts receivable / payable aging (*OP-Altersstrukturanalyse*): not due, 1–30, 31–60, 61–90, > 90 days, overdue share in % |
| `ZHK_C_CCPlanActualQry` | Which cost centers are over or under budget? | Cost center plan/actual comparison (*Plan/Ist-Vergleich*) with absolute and relative variance |

## Data model

```
 Tables (ACDOCA-like demo data)          Dimensions                 Cubes                        Queries
 ─────────────────────────────          ──────────                 ─────                        ───────
 ZHK_JRNL_ITEM ──► ZHK_I_JournalEntryItem ─────────────────────► ZHK_I_OpenItemCube ───────► ZHK_C_OpenItemAgingQry
       │                (basic view)       ZHK_I_CompanyCode
       │                                   ZHK_I_GLAccount
       └──────┐                            ZHK_I_BusinessPartner
 ZHK_CC_PLAN ─┴──► ZHK_I_CCPlanActual ──────────────────────────► ZHK_I_CCPlanActualCube ───► ZHK_C_CCPlanActualQry
                     (union: ACT + PLN)    ZHK_I_CostCenter
 ZHK_COMPCODE, ZHK_GLACCOUNT, ZHK_PARTNER, ZHK_COSTCENTER  ──►  dimension views
```

`ZHK_JRNL_ITEM` mirrors the key fields of the S/4HANA Universal Journal (ACDOCA): company code, fiscal year, document, line item, account type (D/K/S), debit/credit indicator, signed amount in company code currency, net due date and clearing date. The SAP trial has no FI data, so the project brings its own, generated relative to today by `ZCL_HK_FI_DEMO_DATA`.

## Objects

| Object | Type | Purpose |
|---|---|---|
| `ZHK_JRNL_ITEM`, `ZHK_CC_PLAN`, `ZHK_COMPCODE`, `ZHK_GLACCOUNT`, `ZHK_PARTNER`, `ZHK_COSTCENTER` | Tables | Demo persistence |
| `ZHK_I_JournalEntryItem` | CDS basic view | Semantic names, associations |
| `ZHK_I_CompanyCode`, `ZHK_I_GLAccount`, `ZHK_I_BusinessPartner`, `ZHK_I_CostCenter` | CDS dimensions | Master data with texts |
| `ZHK_I_OpenItemCube` | CDS cube | Uncleared D/K items, days overdue, aging bucket |
| `ZHK_I_CCPlanActual` | CDS union view | Actuals (aggregated journal) and plan on one granularity |
| `ZHK_I_CCPlanActualCube` | CDS cube | Plan/actual analytics |
| `ZHK_C_OpenItemAgingQry`, `ZHK_C_CCPlanActualQry` | Transient analytical queries | Restricted measures, formulas, `ratio_of`, `deviation_ratio` |
| `ZCL_HK_FI_DEMO_DATA` | Class (F9) | Generates balanced demo documents; local tests check *Soll = Haben* |
| `ZTC_HK_OPEN_ITEM_CUBE`, `ZTC_HK_CC_PLAN_ACTUAL_CUBE` | Test classes | CDS Test Double Framework tests for cube logic |

## Getting started

1. Get an SAP BTP trial account with the ABAP environment and connect Eclipse ADT.
2. Install the abapGit plugin for ADT.
3. Create package `ZHK_FI_ANALYTICS` under `ZLOCAL`.
4. Link this repository to the package with abapGit and pull. Activate all objects.
5. Run `ZCL_HK_FI_DEMO_DATA` with **F9** to create demo data.
6. Preview the cubes in ADT (**Data Preview**), and run the unit tests (**Ctrl+Shift+F10**).
7. To view the queries, create a service definition that exposes them and an **InA – UI** service binding, or use the analytical data preview in ADT.

## Learning path

This repository is built step by step. The guides (in Moroccan Darija) are in [`docs/steps`](docs/steps).

## Tooling

[abaplint](https://abaplint.org) checks the ABAP and CDS sources (`abaplint.json`, ABAP Cloud language version).
