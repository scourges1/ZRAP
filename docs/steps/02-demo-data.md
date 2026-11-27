# Step 2: Demo data (class b F9)

## 3lach had l-step?
Tables dialk daba khawyin. Bla data, ma tqderch tchouf wach l-views w l-cubes kaykhdmo. F system 7a9i9i, l-Buchungen kayjiw men FB60/FB70 wla men MIRO. Hna ghadi nktbo **class** katsna3 Buchungen realistic:
- Rechnungen dial Debitoren (Ausgangsrechnungen) w Kreditoren (Eingangsrechnungen), b Fälligkeiten mkhtalfin (ba3dhom overdue).
- Zahlungen li kat'ausgleichi chi Rechnungen (clearing).
- Kosten chhriya 3la Kostenstellen + Plan dial 12 chhar.

Kolchi **relative l-lyoum**, donc l-Altersstruktur dima fiha kol l-buckets.

## 2.1 Create class
1. Right-click 3la package `ZHK_FI_ANALYTICS` > **New > ABAP Class**.
2. Name: `ZCL_HK_FI_DEMO_DATA`, Description: `FI demo data` > Finish.
3. Ms7 l-code kollo w 7et l-code men hna (Ctrl+A, Ctrl+C):
   https://raw.githubusercontent.com/scourges1/ZRAP/claude/project-thread-u0l1wn/src/zcl_hk_fi_demo_data.clas.abap
4. Ctrl+S w Ctrl+F3.

## 2.2 L-concepts l-mohimin f l-code
- `INTERFACES if_oo_adt_classrun`: kaykhallik tkhddem class b **F9** w tchouf l-output f "Console". Hadi tari9a dial ABAP Cloud f blast SE38 reports.
- `cl_abap_context_info=>get_system_date( )`: f ABAP Cloud ma kansta3mlouch `sy-datum` direct; kansta3mlo released APIs.
- `VALUE #( ( ... ) ( ... ) )`: constructor expression bach t3emmer internal table f stmar wa7ed.
- `add_document`: kol Beleg 3ndo jouj positions: **Soll +** w **Haben −**. Majmou3hom = 0.
  - Ausgangsrechnung: Forderungen (D, Soll) an Umsatzerlöse (S, Haben)
  - Eingangsrechnung: Aufwand + Kostenstelle (S, Soll) an Verbindlichkeiten (K, Haben)
  - Zahlung: Bank an Forderungen / Verbindlichkeiten an Bank
- `clear_items`: kay3emmer `clearing_date` w `clearing_doc` f Rechnung w f Zahlung. Hadi hiya "Ausgleich" (F-32/F-44).
- `DELETE FROM` + `INSERT ... FROM TABLE @...` + `COMMIT WORK`: kanms7o data l-9dima w kandkhlo l-jdida, donc tqder tkhddem F9 bzaf d lmerrat.

## 2.3 Run
F class, dbr **F9**. F Console khassk tchouf:
```
Demo data created (key date 2026-11-27):
  1 company codes
  8 G/L accounts
  9 customers/suppliers
  4 cost centers
  ... journal entry items
  96 plan values
```

## 2.4 Check
- Data Preview 3la `ZHK_JRNL_ITEM`: chouf Beleg wa7ed (filter 3la `ACCOUNTING_DOC`), w t'akked bli majmou3 `AMOUNT` = 0.
- Filter `ACCOUNT_TYPE = D`: hadou positions dial Debitoren. Chkoun fihom 3ndo `CLEARING_DATE`?
- Data Preview 3la `ZHK_CC_PLAN`: 12 périodes l kol Kostenstelle/Konto.

## 2.5 Unit tests (bonus)
F class, kayna tab **Test Classes** l-te7t f l-editor. Copy men:
https://raw.githubusercontent.com/scourges1/ZRAP/claude/project-thread-u0l1wn/src/zcl_hk_fi_demo_data.clas.testclasses.abap
Mn ba3d **Ctrl+Shift+F10**. Ghadi ykhddmo 6 tests, mnhom `every_document_balances` (Soll = Haben). Hadi awel tajriba dialk m3a ABAP Unit.
