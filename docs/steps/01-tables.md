# Step 1: Tables dial l-Buchhaltung (Datenmodell)

**Hadaf:** tcreé l-tables li ghadi ykhzno l-data dial FI/CO. Hadi hiya l-asas dial kolchi: CDS views, cubes, queries, w mn ba3d RAP.

## 3lach tables dialna w machi ACDOCA?
F S/4HANA, l-Buchungen kaykounou f **ACDOCA** (Universal Journal). F BTP trial ma kaynach ACDOCA, w f ABAP Cloud ma3endekch l-7e9 tqra mnha direct. Donc ghadi ndiro table **b7al ACDOCA** (nfs l-champs l-mohimin), w hakka l-model kaybqa realistic.

| Table | Chnou fiha | Ka-yshbah l |
|---|---|---|
| `ZHK_JRNL_ITEM` | Positions dial Buchungen (Soll/Haben) | ACDOCA / BSEG |
| `ZHK_COMPCODE` | Buchungskreise | T001 |
| `ZHK_GLACCOUNT` | Sachkonten | SKA1/SKAT |
| `ZHK_PARTNER` | Debitoren w Kreditoren | KNA1/LFA1 |
| `ZHK_COSTCENTER` | Kostenstellen | CSKS |
| `ZHK_CC_PLAN` | Plan dial Kostenstellen per période | COSP (Plan) |

## 1.0 Package
1. F ADT, right-click 3la project > **New > ABAP Package**.
2. Name: `ZHK_FI_ANALYTICS`, Description: `FI Analytics (CDS)`, Superpackage: `ZLOCAL`.
3. Software component `ZLOCAL`, w transport request khalliha khawya ila ma tlebhach.

## 1.1 Table l-kbira: `ZHK_JRNL_ITEM`
Right-click 3la package > **New > Other ABAP Repository Object > Dictionary > Database Table**.
Name: `ZHK_JRNL_ITEM`, Description: `Journal Entry Item, ACDOCA-like (demo)`. Mn ba3d 3awd l-code kollo b hada:

```abap
@EndUserText.label : 'Journal Entry Item, ACDOCA-like (demo)'
@AbapCatalog.enhancement.category : #NOT_EXTENSIBLE
@AbapCatalog.tableCategory : #TRANSPARENT
@AbapCatalog.deliveryClass : #A
@AbapCatalog.dataMaintenance : #RESTRICTED
define table zhk_jrnl_item {

  key client         : abap.clnt not null;
  key company_code   : abap.char(4) not null;
  key fiscal_year    : abap.numc(4) not null;
  key accounting_doc : abap.char(10) not null;
  key doc_item       : abap.numc(3) not null;
  posting_date       : abap.dats;
  fiscal_period      : abap.numc(3);
  gl_account         : abap.char(10);
  account_type       : abap.char(1);
  customer           : abap.char(10);
  supplier           : abap.char(10);
  cost_center        : abap.char(10);
  debit_credit       : abap.char(1);
  @Semantics.amount.currencyCode : 'zhk_jrnl_item.currency'
  amount             : abap.curr(23,2);
  currency           : abap.cuky;
  net_due_date       : abap.dats;
  clearing_date      : abap.dats;
  clearing_doc       : abap.char(10);

}
```
Save (Ctrl+S) w Activate (Ctrl+F3).

**Char7 dial l-champs l-mohimin:**
- **Key** = Buchungskreis + Geschäftsjahr + Belegnummer + Position. B7al BKPF/BSEG: kol Beleg 3ndo bzzaf d positions.
- `account_type`: `D` = Debitor, `K` = Kreditor, `S` = Sachkonto (b7al KOART f BSEG).
- `debit_credit`: `S` = Soll, `H` = Haben (SHKZG).
- `amount` signed: Soll **+**, Haben **−**. Hakka kol Beleg majmou3o = 0. Hadi nfs logique dial ACDOCA (HSL).
- `@Semantics.amount.currencyCode`: kol champ dial **CURR** khasso y3ref l-currency dialo (EUR, USD...). Bla hadi, l-activation kat7bes.
- `net_due_date` (Nettofälligkeit) w `clearing_date` (Ausgleichsdatum): hadou li ghadi n7esbo bihom **offene Posten** w **Altersstruktur**. Ila clearing_date khawi, rah l-poste mazal offen.

## 1.2 L-tables lokhrin
Nfs l-tari9a. Copy l-code:

```abap
@EndUserText.label : 'Company Code (demo master data)'
@AbapCatalog.enhancement.category : #NOT_EXTENSIBLE
@AbapCatalog.tableCategory : #TRANSPARENT
@AbapCatalog.deliveryClass : #A
@AbapCatalog.dataMaintenance : #RESTRICTED
define table zhk_compcode {
  key client       : abap.clnt not null;
  key company_code : abap.char(4) not null;
  company_name     : abap.char(40);
  country          : abap.char(3);
  currency         : abap.cuky;
}
```

```abap
@EndUserText.label : 'G/L Account (demo master data)'
@AbapCatalog.enhancement.category : #NOT_EXTENSIBLE
@AbapCatalog.tableCategory : #TRANSPARENT
@AbapCatalog.deliveryClass : #A
@AbapCatalog.dataMaintenance : #RESTRICTED
define table zhk_glaccount {
  key client      : abap.clnt not null;
  key gl_account  : abap.char(10) not null;
  gl_account_name : abap.char(50);
  account_class   : abap.char(1);
}
```

```abap
@EndUserText.label : 'Business Partner: Customer/Supplier (demo)'
@AbapCatalog.enhancement.category : #NOT_EXTENSIBLE
@AbapCatalog.tableCategory : #TRANSPARENT
@AbapCatalog.deliveryClass : #A
@AbapCatalog.dataMaintenance : #RESTRICTED
define table zhk_partner {
  key client   : abap.clnt not null;
  key partner  : abap.char(10) not null;
  partner_role : abap.char(1);
  partner_name : abap.char(80);
  country      : abap.char(3);
  city         : abap.char(40);
}
```

```abap
@EndUserText.label : 'Cost Center (demo master data)'
@AbapCatalog.enhancement.category : #NOT_EXTENSIBLE
@AbapCatalog.tableCategory : #TRANSPARENT
@AbapCatalog.deliveryClass : #A
@AbapCatalog.dataMaintenance : #RESTRICTED
define table zhk_costcenter {
  key client       : abap.clnt not null;
  key cost_center  : abap.char(10) not null;
  cost_center_name : abap.char(40);
  responsible      : abap.char(40);
  category         : abap.char(1);
}
```

```abap
@EndUserText.label : 'Cost Center Plan per Period (demo)'
@AbapCatalog.enhancement.category : #NOT_EXTENSIBLE
@AbapCatalog.tableCategory : #TRANSPARENT
@AbapCatalog.deliveryClass : #A
@AbapCatalog.dataMaintenance : #RESTRICTED
define table zhk_cc_plan {
  key client        : abap.clnt not null;
  key company_code  : abap.char(4) not null;
  key fiscal_year   : abap.numc(4) not null;
  key fiscal_period : abap.numc(3) not null;
  key cost_center   : abap.char(10) not null;
  key gl_account    : abap.char(10) not null;
  @Semantics.amount.currencyCode : 'zhk_cc_plan.currency'
  plan_amount       : abap.curr(23,2);
  currency          : abap.cuky;
}
```

## 1.3 Check
- Kol table kat'activa bla errors (ma kaynch a7mar f "Problems" view).
- Right-click 3la `ZHK_JRNL_ITEM` > **Open With > Data Preview**. Ghadi tban khawya, w hadchi normal. F Step 2 ghadi n3ammrouha b demo data.

## Soual sghir (bach tchecki rasek)
3lach `client` dima key w f l-awel? W 3lach dima kandiro `amount` signed f blast champ dial Soll w champ dial Haben?

**Mnin tsali:** sift lia "Step 1 sala" (ola l-error ila tla3 lik), w nsiftlik Step 2: demo data class (`if_oo_adt_classrun`).
