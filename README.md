# ZRAP – Accounts Receivable/Payable Aging with ABAP CDS Analytics

[![abaplint](https://github.com/scourges1/ZRAP/actions/workflows/abaplint.yml/badge.svg)](https://github.com/scourges1/ZRAP/actions/workflows/abaplint.yml)
![ABAP Cloud syntax](https://img.shields.io/badge/ABAP-Cloud%20syntax-blue)
![SAP S/4HANA 2023](https://img.shields.io/badge/SAP%20S%2F4HANA-2023-0FAAFF)
![License: MIT](https://img.shields.io/badge/License-MIT-green)

An **open item aging analysis** (*Altersstrukturanalyse der offenen Posten*) for customers and suppliers, built with **ABAP CDS view entities** and **embedded analytics** on SAP S/4HANA 2023.

The project combines a business administration / financial accounting background (FI-AR, FI-AP, CO) with modern ABAP development: a layered **Virtual Data Model (VDM)**, an analytical **cube**, and a **transient analytical query** with restricted and calculated measures.

---

## Business problem

Finance teams need to know at a glance:

- **Who** still owes us money (customers) and whom we still owe (suppliers)?
- **How much** is open?
- **How overdue** is it?

Overdue receivables are a credit risk: they drive dunning (*Mahnwesen*), collection and, at year end, valuation allowances (*Einzelwertberichtigung*). For payables, overdue items mean late-payment risk and missed cash discounts.

## Result

The query `ZHK_C_OpenItemAgingQry` returns the following report (demo data, evaluated on 27.11.2026):

| Type | Business Partner | Not Due | 1–30 | 31–60 | 61–90 | > 90 | Total Open | Overdue % |
|---|---|---:|---:|---:|---:|---:|---:|---:|
| D | C001 Nordlicht Handel GmbH | 12,500 | 8,300 | | | | 20,800 | 39.9 % |
| D | C002 Alpen Logistik AG | 5,600 | | | 23,800 | | 29,400 | 81.0 % |
| D | C003 Rheinwerk Maschinenbau KG | | 15,400 | | | 47,600 | 63,000 | 100.0 % |
| D | C004 Sonnenfeld Bio GmbH | | 3,200 | | | | 3,200 | 100.0 % |
| D | C005 Hafen Digital GmbH | 7,300 | | | | 18,700 | 26,000 | 71.9 % |
| **D** | **Total receivables** | **25,400** | **26,900** | | **23,800** | **66,300** | **142,400** | **82.2 %** |
| **K** | **Total payables** | **−8,750** | **−8,000** | | **−6,200** | **−2,350** | **−25,300** | **65.4 %** |

Amounts in EUR. D = customer (*Debitor*), K = supplier (*Kreditor*). Payables are negative because they are posted on the credit side.
Days overdue are calculated against the current system date, so the buckets shift as time passes; re-running the demo data generator resets the dates relative to today.

## Screenshots

| | |
|---|---|
| **Package in ADT** | **Open item cube (data preview)** |
| ![Project Explorer](docs/screenshots/01-project-explorer.png) | ![Cube data preview](docs/screenshots/02-cube-data-preview.png) |
| **Aging result per business partner** | **Analytical query source** |
| ![Aging result](docs/screenshots/03-aging-result.png) | ![Query source](docs/screenshots/04-query-source.png) |

## Architecture

```mermaid
flowchart LR
    subgraph DB[Database tables]
        T1[ZHK_JRNL_ITEM<br/>journal entry items<br/>ACDOCA-like]
        T2[ZHK_COMPCODE]
        T3[ZHK_GLACCOUNT]
        T4[ZHK_PARTNER]
        T5[ZHK_COSTCENTER]
    end
    subgraph DIM[Dimension views]
        D1[ZHK_I_CompanyCode]
        D2[ZHK_I_GLAccount]
        D3[ZHK_I_BusinessPartner]
        D4[ZHK_I_CostCenter]
    end
    B[ZHK_I_JournalEntryItem<br/>basic view]
    C[ZHK_I_OpenItemCube<br/>analytical cube]
    Q[ZHK_C_OpenItemAgingQry<br/>analytical query]

    T1 --> B
    T2 --> D1
    T3 --> D2
    T4 --> D3
    T5 --> D4
    B --> C --> Q
    D1 -. association .-> B
    D2 -. association .-> B
    D3 -. association .-> B
    D4 -. association .-> B
    D3 -. foreign key .-> C
```

| Layer | Object | Purpose |
|---|---|---|
| Persistence | `ZHK_JRNL_ITEM` | Journal entry line items modeled on the Universal Journal (ACDOCA): company code, fiscal year, document, line item, account type (D/K/S), debit/credit code, signed amount, net due date, clearing date |
| Persistence | `ZHK_COMPCODE`, `ZHK_GLACCOUNT`, `ZHK_PARTNER`, `ZHK_COSTCENTER`, `ZHK_CC_PLAN` | Master data and cost center plan |
| Data generation | `ZCL_HK_FI_DEMO_DATA` | Creates balanced demo postings (invoices, payments with clearing, monthly costs) relative to today. Run with F9 |
| Dimensions | `ZHK_I_CompanyCode`, `ZHK_I_GLAccount`, `ZHK_I_BusinessPartner`, `ZHK_I_CostCenter` | `@Analytics.dataCategory: #DIMENSION` with text elements |
| Basic view | `ZHK_I_JournalEntryItem` | Semantic field names (as in SAP's `I_JournalEntryItem`) and associations to the dimensions |
| Cube | `ZHK_I_OpenItemCube` | Uncleared customer/supplier items, days overdue (`dats_days_between`), aging bucket, measures with `@Aggregation.default: #SUM` |
| Query | `ZHK_C_OpenItemAgingQry` | `define transient view entity … provider contract analytical_query`: rows, restricted measures per aging bucket, overdue share with `ratio_of` (`#FORMULA`) |

## Techniques used

- CDS **view entities** (no DDIC-based views), ABAP Cloud–compatible syntax
- VDM layering: basic → dimension → cube → query, SAP naming conventions (`I_`, `C_`)
- **Associations** with cardinalities, `$projection`, association exposure, path expressions
- `@ObjectModel.foreignKey.association` and `@ObjectModel.text.element` for analytical dimensions
- `CASE` expressions, SQL functions (`dats_days_between`), session variables (`$session.system_date`), typed literals
- **Restricted measures** (`case when … then … else null end`) and **calculated measures** (`ratio_of`, `@Aggregation.default: #FORMULA`) with `curr_to_decfloat_amount` and virtual currency elements
- Modern ABAP in the data generator: constructor expressions (`VALUE`, `COND`, `CONV`), inline declarations, string templates, field symbols, `if_oo_adt_classrun`
- Static code checks with **abaplint** in GitHub Actions

## Run it yourself

1. Create package `ZHK_FI_ANALYTICS` in your system (S/4HANA 2022+ or SAP BTP ABAP Environment).
2. Pull this repository with [abapGit](https://abapgit.org) and activate all objects.
3. Run `ZCL_HK_FI_DEMO_DATA` with **F9** to generate demo data.
4. Open `ZHK_I_OpenItemCube` with **F8** (Data Preview) to see the open items.
5. Open `ZHK_C_OpenItemAgingQry` with **F8** to launch the analytical query preview (Fiori launchpad), or consume it in SAP Analytics Cloud / Analysis for Office.

## Roadmap

- [x] Data model, demo data, dimensions, basic view
- [x] Open item cube and aging query
- [ ] Cost center plan/actual comparison (*Plan/Ist-Vergleich*): union view, cube, query with `deviation_ratio`
- [ ] ABAP Unit tests with the CDS Test Double Framework
- [ ] Phase 2: RAP business object for supplier invoice approval (*Rechnungsfreigabe*) with validations, actions, draft and a Fiori Elements UI

## License

[MIT](LICENSE)
