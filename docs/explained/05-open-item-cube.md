# Char7 détaillé: Step 5 – Cube `ZHK_I_OpenItemCube` (offene Posten + Altersstruktur)

Had l-fichier kaychr7 l-cube stmar b stmar, kifach kay7sseb kol ra9m, w chnou khassk tchouf f Data Preview (F8) b tafsil, ligne b ligne.

**Fihrist**
1. [L-hadaf l-comptable: Forderungsmanagement](#1-l-hadaf-l-comptable)
2. [Chnou howa Cube](#2-chnou-howa-cube)
3. [L-code stmar b stmar](#3-l-code-stmar-b-stmar)
4. [Kifach kaytkhddem f database (SQL)](#4-kifach-kaytkhddem-f-database)
5. [Résultat dial F8: kol 15 lignes](#5-résultat-dial-f8-kol-15-lignes)
6. [Résultat mjmou3 (b7al report)](#6-résultat-mjmou3)
7. [Jawab dial soual: signe w majmou3](#7-jawab-dial-soual)
8. [Ghaltat w 7loul](#8-ghaltat-w-7loul)
9. [Glossaire](#9-glossaire)

---

## 1. L-hadaf l-comptable

**Forderungsmanagement / Debitorenbuchhaltung:** kol charika khassha t3ref:
- **Chkoun** mazal ma khellesch (offene Posten)?
- **Ch7al** (Betrag)?
- **Ch7al men nhar t'akhar** (Altersstruktur / Aging)?

3lach? 7it ktar ma t'akhar l-Forderung, ktar ma kaykbar **risque** dial ma tkhlesch (Forderungsausfall). F l-Jahresabschluss, l-Forderungen l-9dima bzaf kaydiro 3lihom **Wertberichtigung** (Einzel-/Pauschalwertberichtigung, HGB §253). W l-Mahnwesen (Mahnstufen) kaybni 3la nfs l-logique.

Nfs l-7aja l **Kreditoren**: bach tkhtar chkoun tkhelles l-awel (Zahlungsprogramm F110) w tst3mel **Skonto**.

F S/4HANA, SAP 3ndha apps b7al **"Aging Analysis"** (F1733) w **"Overdue Receivables"**, w CDS views b7al `C_ARAgingAnalysis`. Hna kanbniw nfs l-fikra b ydina.

**Mafahim:**

| Terme | Ma3na |
|---|---|
| Offener Posten (OP) | Position dial Debitor/Kreditor li mazal ma t'ausgleichatch |
| Nettofälligkeit (NetDueDate) | Akhir nhar l l-khlass bla Skonto |
| Überfällig | Fallat l-Fälligkeit w mazal ma khellesch |
| Stichtag (Key date) | Nhar li kan7sbo bih (hna: lyoum) |
| Altersklasse (Aging bucket) | Taqsim 3la 7sab l-iyam dial t'akhir |

---

## 2. Chnou howa Cube

**Cube** = view li fiha:
- **Dimensions** (Merkmale): chkoun, ina compte, ina Buchungskreis, ina Altersklasse...
- **Measures** (Kennzahlen): ch7al (Betrag, 3adad).

**L-Analytical engine** (f S/4: "Analytic Engine" / InA) kayqra cube w kaydir **aggregation dynamique**: ila l-user 7ett ghir `BusinessPartner` f rows, kayjma3 b SUM l kol partner. Ila zad `AgingBucket` f columns, kayjma3 l kol partner × bucket. Hadchi kaydar **bla** ma tktb ta `GROUP BY`.

**F VDM:**
```
Tables ──► Basic view (Step 4) ──► CUBE (Step 5) ──► Query (Step 6)
                                    ▲
             Dimensions (Step 3) ───┘ (3bar foreignKey.association)
```

---

## 3. L-code stmar b stmar

### 3.1 Header annotations

```
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Open Items AR/AP'
```
- Nfs ma3na dial Step 3/4. (AR = Accounts Receivable = Debitoren, AP = Accounts Payable = Kreditoren.)

```
@Analytics: {
  dataCategory: #CUBE,
  internalName: #LOCAL
}
```
- `dataCategory: #CUBE`: kat9oul l-engine: "had view hiya **cube**: fiha measures, w dimensions kayrbto b Stammdaten". Bla had annotation, query (Step 6) ma t9derch tbni 3liha.
- `internalName: #LOCAL`: l-engine kay3ti l kol element **smiya internal** (technical name f InA protocol). `#LOCAL` = smiya 3la 7sab had view (`OpenAmount`). L-option l-okhra `#GLOBAL` (l-9dima) kat'jib smiyat men l-source. SAP kat'recommandi `#LOCAL` l cubes jdad.

```
@ObjectModel: {
  supportedCapabilities: [ #ANALYTICAL_PROVIDER, #SQL_DATA_SOURCE, #CDS_MODELING_DATA_SOURCE ],
  modelingPattern: #ANALYTICAL_CUBE
}
```
- `#ANALYTICAL_PROVIDER`: had view kat3ti data l Analytics (queries).
- `#SQL_DATA_SOURCE`: tqder ta dir `SELECT` 3liha f ABAP (hadchi li ghadi ndiro f **unit tests**).
- `modelingPattern: #ANALYTICAL_CUBE`: role ra2isi = cube.

```
/* Open (uncleared) customer and supplier items ... */
```
- **Block comment** (`/* */`) l bzaf d stour. Documentation dial buckets.

### 3.2 Source w association

```
define view entity ZHK_I_OpenItemCube
  as select from ZHK_I_JournalEntryItem
```
- Cube kayqra men **basic view** (Step 4), machi men table. 3lach?
  - Smiyat semantic deja wajdin.
  - Associations deja wajdin (`_CompanyCode`, `_GLAccount`...).
  - Ila bddelti table mn ba3d, ghir basic view li katbeddel.

```
  association [0..1] to ZHK_I_BusinessPartner as _BusinessPartner on $projection.BusinessPartner = _BusinessPartner.BusinessPartner
```
- **Association jdida** khassa b had cube. 3lach? 7it `BusinessPartner` champ **calculé** (CASE) kayn ghir f had cube. Basic view 3ndha `_Customer` w `_Supplier` mfer9in, walakin hna bghina wa7da.
- `$projection.BusinessPartner` = l-champ calculé (alias) f select list.

### 3.3 Keys

```
      @ObjectModel.foreignKey.association: '_CompanyCode'
  key CompanyCode,
  key FiscalYear,
  key AccountingDocument,
  key AccountingDocumentItem,
```
- Key dial cube = nfs key dial position (kol ligne = position wa7da).
- Ma kayn ta `as`: smiyat jayin men basic view kif homa.
- **`@ObjectModel.foreignKey.association: '_CompanyCode'`**: **l-annotation l-mohima bzaf f cubes.**
  - Kat9oul: "`CompanyCode` howa **dimension**, w Stammdaten dialo kaynin f view li 3bar association `_CompanyCode` (= `ZHK_I_CompanyCode`)".
  - Natija f report/query: l-engine kayjib text (`ZRAP Demo GmbH`) w attributs (Country, Currency) automatique.
  - L-association `_CompanyCode` jaya men basic view (exposure f Step 4). Khass tkoun exposed **7tta f had cube** (f l-akhir dial select list), sinon error.
  - Charṭ: target dial association khass ykoun `#DIMENSION`.

### 3.4 Dimensions

```
      @EndUserText.label: 'Account Type (D/K)'
      FinancialAccountType,
```
- Dimension bla Stammdaten view (ghir code `D`/`K`). F query ghadi tfer9 bih bin Debitoren w Kreditoren.

```
      @ObjectModel.foreignKey.association: '_BusinessPartner'
      @EndUserText.label: 'Customer / Supplier'
      case FinancialAccountType
        when 'D' then Customer
        else Supplier
      end                                                 as BusinessPartner,
```
- **Simple CASE**: kat9aren champ wa7ed m3a 9iyam:
  ```
  case <champ>
    when <9ima1> then <résultat1>
    when <9ima2> then <résultat2>
    else <résultat par défaut>
  end
  ```
- Hna: ila `FinancialAccountType = 'D'` → khod `Customer` (ex. `C003`). Sinon (`K`) → khod `Supplier` (ex. `S004`).
- Ma kaynch 7tta `S` hna, 7it `where` kayfiltri ghir D/K (chouf 3.7).
- `as BusinessPartner`: alias l champ calculé. **Khass** ykoun alias l champs calculés.
- `foreignKey.association: '_BusinessPartner'`: dimension → text men `ZHK_I_BusinessPartner` (`C003 Rheinwerk Maschinenbau KG`).

```
      @ObjectModel.foreignKey.association: '_GLAccount'
      GLAccount,
```
- Dimension: Forderungen LuL (`0000140000`) wla Verbindlichkeiten LuL (`0000160000`). F SAP 7a9i9i, hada howa **Abstimmkonto** (Reconciliation account) dial Debitor/Kreditor.

```
      PostingDate,
      NetDueDate,
```
- Dimensions (dates). Bla annotation `@Aggregation`, kol champ machi measure = dimension.

### 3.5 L-7isab dial iyam: `dats_days_between`

```
      @EndUserText.label: 'Days Overdue'
      dats_days_between( NetDueDate, $session.system_date ) as DaysOverdue,
```
- **`dats_days_between( date1, date2 )`** = **SQL function** f CDS: katrj3 **date2 − date1** b iyam (integer).
- **`$session.system_date`** = **session variable**: date dial lyoum f server (b7al `sy-datum`). Session variables okhrin: `$session.user` (user), `$session.client` (client), `$session.system_language`, `$session.user_date` (date f timezone dial user).
- Donc: `DaysOverdue = lyoum − NetDueDate`.

| NetDueDate | Lyoum (27.11.2026) | DaysOverdue | Ma3na |
|---|---|---|---|
| 12.11.2026 | 27.11.2026 | **15** | Fatt 15 yom → überfällig |
| 27.11.2026 | 27.11.2026 | **0** | Fällig lyoum → mazal ok |
| 17.12.2026 | 27.11.2026 | **−20** | Ba9i 20 yom |

> **Positif = überfällig. Négatif = mazal ma fatch.**

### 3.6 L-Altersklasse: searched CASE

```
      @EndUserText.label: 'Aging Bucket'
      case
        when dats_days_between( NetDueDate, $session.system_date ) <= 0  then '0'
        when dats_days_between( NetDueDate, $session.system_date ) <= 30 then '1'
        when dats_days_between( NetDueDate, $session.system_date ) <= 60 then '2'
        when dats_days_between( NetDueDate, $session.system_date ) <= 90 then '3'
        else '4'
      end                                                 as AgingBucket,
```
- **Searched CASE** (bla champ mor `case`): kol `when` fih charṭ kamel.
- Kaytchecka **b tartib**: l-awel `when` li s7i7 howa li kayrbe7, w l-ba9i kaytsalaw.

| DaysOverdue | Awel charṭ s7i7 | AgingBucket | Ma3na |
|---|---|---|---|
| −20, 0 | `<= 0` | `'0'` | Nicht fällig |
| 1 … 30 | `<= 30` | `'1'` | 1–30 Tage überfällig |
| 31 … 60 | `<= 60` | `'2'` | 31–60 Tage |
| 61 … 90 | `<= 90` | `'3'` | 61–90 Tage |
| 91 … ∞ | `else` | `'4'` | > 90 Tage |

- 3lach `'0'`, `'1'`... (texte) w machi texte twil b7al `'1-30 Tage'`? Bach f Step 6 n9edro ndiro **restricted measures** (`case when AgingBucket = '1'`) b sohoula. Labels kaykounou f query.
- 3lach 3awedna `dats_days_between(...)` f kol `when` w ma sta3melnach `DaysOverdue`? F CDS, l-alias dial champ calculé ma kaykounch disponible direct f expression okhra f nfs select list, donc a-sahl w a-damen howa t3awed l-expression. (Database optimizer kay7sbha mra wa7da.) Alternative: tdir view zayda bin basic view w cube li fiha `DaysOverdue`, w l-cube y7sseb `AgingBucket` mnha.

### 3.7 Measures

```
      CompanyCodeCurrency,

      @Semantics.amount.currencyCode: 'CompanyCodeCurrency'
      @Aggregation.default: #SUM
      @EndUserText.label: 'Open Amount'
      AmountInCompanyCodeCurrency                         as OpenAmount,
```
- **`@Aggregation.default: #SUM`** = had champ **measure**. L-engine kayjma3o b SUM 3la ay dimension li khtar l-user.
- Options okhrin: `#MIN`, `#MAX`, `#COUNT_DISTINCT`, `#NONE`, `#FORMULA` (f queries).
- `CompanyCodeCurrency` khass ykoun f cube 7it amount kay3ayyet 3lih. L-engine **ma kayjma3ch** amounts b currencies mkhtalfin (EUR + USD): kaywerrihom f lignes mfer9in wla kayktb `*`.
- `OpenAmount` signed: **Debitoren +** (Soll), **Kreditoren −** (Haben).

```
      @Aggregation.default: #SUM
      @EndUserText.label: 'Number of Open Items'
      abap.int8'1'                                        as NumberOfOpenItems,
```
- **Typed literal**: `abap.int8'1'` = ra9m `1` b type `INT8` (integer 8 byte).
- Kol ligne 3ndha `1`. SUM dial 1 = **COUNT**. Ila jm3ti 3la C003 → 1; 3la Debitoren kollhom → 9.
- 3lach `int8` w machi `int4`? Best practice f SAP samples (ma kayfoutch l-limit f cubes kbar).

### 3.8 Exposure dial associations

```
      _CompanyCode,
      _GLAccount,
      _BusinessPartner
```
- Khass ykounou exposed bach `foreignKey.association` ykhdem, w bach query (Step 6) tchoufhom.
- `_CompanyCode` w `_GLAccount` jayin men basic view (**re-exposure**). `_BusinessPartner` jdida (men had cube).

### 3.9 WHERE: filter dial offene Posten

```
where
  (
       FinancialAccountType = 'D'
    or FinancialAccountType = 'K'
  )
  and  ClearingDate is initial
```
- **Charṭ 1:** ghir positions dial Debitoren (`D`) w Kreditoren (`K`). Positions `S` (Erlöse, Bank, Aufwand) machi offene Posten.
- **Charṭ 2:** `ClearingDate is initial` = Ausgleichsdatum khawi (`00000000`) → **mazal offen**.
- **Parenthèses mohimin:** f SQL, `AND` 3ndo **priorité** 3la `OR`. Bla parenthèses:
  ```
  FinancialAccountType = 'D' or ( FinancialAccountType = 'K' and ClearingDate is initial )
  ```
  → ghadi ykhrjo **kol** positions D (7tta li t'ausgleichaw). Ghalṭa klassik!
- F WHERE kansta3mlo smiyat dial **source** (basic view), machi aliases jdad dial cube.

---

## 4. Kifach kaytkhddem f database

CDS view entity kat'tcompila l SQL f HANA. Bach tfhem, hada SQL "mbassaṭ" li kaykhrej (machi exact):

```sql
SELECT
  je.company_code              AS CompanyCode,
  je.fiscal_year               AS FiscalYear,
  je.accounting_doc            AS AccountingDocument,
  je.doc_item                  AS AccountingDocumentItem,
  je.account_type              AS FinancialAccountType,
  CASE je.account_type WHEN 'D' THEN je.customer ELSE je.supplier END AS BusinessPartner,
  je.gl_account                AS GLAccount,
  je.posting_date              AS PostingDate,
  je.net_due_date              AS NetDueDate,
  DAYS_BETWEEN(je.net_due_date, CURRENT_DATE) AS DaysOverdue,
  CASE WHEN DAYS_BETWEEN(...) <= 0  THEN '0'
       WHEN DAYS_BETWEEN(...) <= 30 THEN '1'
       ... ELSE '4' END        AS AgingBucket,
  je.currency                  AS CompanyCodeCurrency,
  je.amount                    AS OpenAmount,
  1                            AS NumberOfOpenItems
FROM zhk_jrnl_item AS je
WHERE je.client = <client dialk>                       -- automatique
  AND (je.account_type = 'D' OR je.account_type = 'K')
  AND je.clearing_date = '00000000'
```

- **Ma kayn ta JOIN** hna: associations ma kaytkhddmouch ghir mnin chi 7ed ysta3melhom (F8 → Follow Association, wla query katjib texts).
- Kolchi kaytkhddem **f HANA** (Code-to-Data). ABAP ma kay7sseb walo.

**Tqder tchouf SQL l-7a9i9i:** f ADT, right-click 3la view > **Show SQL CREATE Statement**.

---

## 5. Résultat dial F8: kol 15 lignes

**Stichtag = 27.11.2026** (ila dert F9 w F8 f nhar akhor, kol dates kaytzeh7o, walakin buckets kayb9aw nfshom, 7it data relative l nhar dial F9; chouf 8.2).

### 5.1 Debitoren (FinancialAccountType = D, GLAccount = 0000140000, AccountingDocumentItem = 001)

| # | Beleg | Partner | Smiya | PostingDate | NetDueDate | DaysOverdue | AgingBucket | OpenAmount |
|---|---|---|---|---|---|---|---|---|
| 1 | 0000000001 | C001 | Nordlicht Handel GmbH | 17.11.2026 | 17.12.2026 | −20 | 0 | 12.500,00 |
| 2 | 0000000002 | C001 | Nordlicht Handel GmbH | 13.10.2026 | 12.11.2026 | 15 | 1 | 8.300,00 |
| 3 | 0000000005 | C002 | Alpen Logistik AG | 19.08.2026 | 18.09.2026 | 70 | 3 | 23.800,00 |
| 4 | 0000000006 | C002 | Alpen Logistik AG | 02.11.2026 | 02.12.2026 | −5 | 0 | 5.600,00 |
| 5 | 0000000007 | C003 | Rheinwerk Maschinenbau KG | 30.06.2026 | 30.07.2026 | 120 | 4 | 47.600,00 |
| 6 | 0000000008 | C003 | Rheinwerk Maschinenbau KG | 03.10.2026 | 02.11.2026 | 25 | 1 | 15.400,00 |
| 7 | 0000000009 | C004 | Sonnenfeld Bio GmbH | 28.10.2026 | 27.11.2026 | 0 | 0 | 3.200,00 |
| 8 | 0000000012 | C005 | Hafen Digital GmbH | 25.07.2026 | 24.08.2026 | 95 | 4 | 18.700,00 |
| 9 | 0000000013 | C005 | Hafen Digital GmbH | 27.11.2026 | 11.01.2027 | −45 | 0 | 7.300,00 |

**Mola7aḍat:**
- **Beleg 3, 4** (C001 4.100: Rechnung + Zahlung) w **10, 11** (C004 9.900) **ma kayninch**: t'ausgleichaw (`ClearingDate` 3amer).
- **Ligne 9:** PostingDate = **lyoum** (machi 12.12.2026): l-class kat'7bes Buchungen f l-mosta9bal (`IF lv_posting_date > mv_key_date`).
- **Ligne 7:** fällig **lyoum** → DaysOverdue = 0 → bucket 0 (mazal machi überfällig).
- `NumberOfOpenItems` = 1 f kol ligne. `CompanyCodeCurrency` = EUR. `FiscalYear` = 2026.

### 5.2 Kreditoren (FinancialAccountType = K, GLAccount = 0000160000, AccountingDocumentItem = 002)

| # | Beleg | Partner | Smiya | PostingDate | NetDueDate | DaysOverdue | AgingBucket | OpenAmount |
|---|---|---|---|---|---|---|---|---|
| 10 | 0000000014 | S001 | Buerobedarf Weber OHG | 07.11.2026 | 07.12.2026 | −10 | 0 | −1.450,00 |
| 11 | 0000000017 | S002 | Immobilien Kranz GmbH | 23.10.2026 | 22.11.2026 | 5 | 1 | −8.000,00 |
| 12 | 0000000018 | S003 | CloudOps Solutions GmbH | 22.11.2026 | 22.12.2026 | −25 | 0 | −5.500,00 |
| 13 | 0000000019 | S003 | CloudOps Solutions GmbH | 24.08.2026 | 23.09.2026 | 65 | 3 | −6.200,00 |
| 14 | 0000000020 | S004 | Reisebuero Sonnenschein | 20.07.2026 | 19.08.2026 | 100 | 4 | −2.350,00 |
| 15 | 0000000021 | S004 | Reisebuero Sonnenschein | 31.10.2026 | 30.11.2026 | −3 | 0 | −1.800,00 |

**Mola7aḍat:**
- **Position 002** (machi 001): f Eingangsrechnung, position 001 = Aufwand (S), 002 = Verbindlichkeit (K).
- **Beleg 15, 16** (S001 980) ma kaynch: t'ausgleichaw.
- **Signe négatif**: Verbindlichkeit = Haben.

### 5.3 Ila jarrebti `DaysOverdue` b yeddek

`DaysOverdue = 27.11.2026 − NetDueDate`:
- Ligne 2: 27.11 − 12.11 = **15** ✓
- Ligne 5: 27.11 − 30.07 = 1 (Jul 31) + 31 (Aug) + 30 (Sep) + 31 (Okt) + 27 (Nov) = **120** ✓
- Ligne 1: 27.11 − 17.12 = **−20** ✓

---

## 6. Résultat mjmou3

L-engine kayjma3 automatique 3la 7sab dimensions li kat7tarhom. Hadchi li ghadi tchoufo f query (Step 6). Daba tqder tchoufo f Data Preview b "Group by"/sort, wla b SQL Console (right-click > Open SQL Console):

```sql
SELECT FinancialAccountType, AgingBucket,
       SUM( OpenAmount ) AS OpenAmount, SUM( NumberOfOpenItems ) AS Items
  FROM ZHK_I_OpenItemCube
  GROUP BY FinancialAccountType, AgingBucket
  ORDER BY FinancialAccountType, AgingBucket
```

### 6.1 Debitoren: Altersstruktur

| AgingBucket | Ma3na | Posten | OpenAmount (EUR) | % |
|---|---|---|---|---|
| 0 | Nicht fällig | 4 | 28.600,00 | 20,1 % |
| 1 | 1–30 Tage | 2 | 23.700,00 | 16,6 % |
| 2 | 31–60 Tage | 0 | – | 0 % |
| 3 | 61–90 Tage | 1 | 23.800,00 | 16,7 % |
| 4 | > 90 Tage | 2 | 66.300,00 | 46,6 % |
| **Total** | | **9** | **142.400,00** | 100 % |

- **Überfällig total** = 23.700 + 23.800 + 66.300 = **113.800 € (79,9 %)**.
- Bucket 2 khawi: 2 Rechnungen dialo (C001 4.100, C004 9.900) t'khelsou.
- **Interprétation BWL:** ktar men nos dial Forderungen > 90 yom (C003 w C005). F charika 7a9i9iya: Mahnstufe 3, Inkasso, w Einzelwertberichtigung f Jahresabschluss.

### 6.2 Debitoren: 3la 7sab Kunde

| Partner | Smiya | Nicht fällig | 1–30 | 61–90 | > 90 | Total |
|---|---|---|---|---|---|---|
| C001 | Nordlicht Handel | 12.500 | 8.300 | | | 20.800 |
| C002 | Alpen Logistik | 5.600 | | 23.800 | | 29.400 |
| C003 | Rheinwerk Maschinenbau | | 15.400 | | 47.600 | 63.000 |
| C004 | Sonnenfeld Bio | 3.200 | | | | 3.200 |
| C005 | Hafen Digital | 7.300 | | | 18.700 | 26.000 |
| **Total** | | **28.600** | **23.700** | **23.800** | **66.300** | **142.400** |

Hada howa **exactement** l-report li ghadi nbniw f Step 6 (query).

### 6.3 Kreditoren: Altersstruktur

| AgingBucket | Ma3na | Posten | OpenAmount (EUR) |
|---|---|---|---|
| 0 | Nicht fällig | 3 | −8.750,00 |
| 1 | 1–30 Tage | 1 | −8.000,00 |
| 3 | 61–90 Tage | 1 | −6.200,00 |
| 4 | > 90 Tage | 1 | −2.350,00 |
| **Total** | | **6** | **−25.300,00** |

- **Interprétation:** Miete dial S002 (8.000) überfällig b 5 yom → khass tkhelles daba (risque dial Mahnung/Verzugszinsen).

---

## 7. Jawab dial soual

**Soual:** 3lach OpenAmount dial Kreditoren négatif, w chnou ghadi ykoun majmou3 ila ma fer9nach D w K?

**1) 3lach négatif?**
F table dialna, l-Betrag **signed**: Soll = +, Haben = −. Eingangsrechnung katsejjel Verbindlichkeit f **Haben** (Passivkonto kayzid f Haben). Donc OP dial Kreditor = négatif. Hadi nfs logique dial ACDOCA (`HSL` signed).

**2) Majmou3 bla tfri9:**
142.400 + (−25.300) = **117.100 €**.

**3) Wach 3ndo ma3na?**
**Ghir chwiya.** Ma3nah: "Forderungen − Verbindlichkeiten" (net position dial Working Capital men OP). Walakin f **Altersstruktur**, khlit Forderungen m3a Verbindlichkeiten **ghalaṭ**: ex. f bucket 4: 66.300 − 2.350 = 63.950 → kaykhbi risque dial 66.300 Forderungen.

**Dakchi 3lach** f query (Step 6), `FinancialAccountType` ghadi ykoun **f rows** (awel dimension), bach dima D w K ykounou mfer9in, w kol wa7ed 3ndo subtotal dialo.

> **Best practice:** wla tbeddel signe dial Kreditoren f query (`* -1`) bach ywerri positif, wla dir jouj queries mfer9in (AR aging, AP aging), b7al SAP.

---

## 8. Ghaltat w 7loul

### 8.1 Errors f activation

| Error | Sabab | 7al |
|---|---|---|
| Error f `is initial` | Version dial système ma katdemmenhach f WHERE | Beddel b `ClearingDate = '00000000'` |
| "Association _CompanyCode not found" | Ma exposatich f basic view (Step 4) | Zid `_CompanyCode` f akhir basic view w activi |
| "foreignKey association must be exposed" | Nsiti `_CompanyCode` f akhir dial cube | Zidha f select list |
| "Target of foreign key association must be a dimension" | View dial Step 3 ma fihach `@Analytics.dataCategory: #DIMENSION` | Zid annotation |
| "Amount without currency" | `CompanyCodeCurrency` machi f cube | Zid champ |
| "Element BusinessPartner not found" f association | Alias ghalet f `case ... end as ...` | Sla7 alias |

### 8.2 Résultats mkhtalfin 3la tableau

| Chnou katchouf | 3lach | 7al |
|---|---|---|
| 0 lignes | Ma dertich F9 (Step 2) | Dir F9 |
| DaysOverdue mkhtalfin b chi iyam | Dert F9 f nhar w F8 f nhar akhor | Dir F9 3awed (kaybeddel data l lyoum) |
| Lignes ktar men 15 | Parenthèses ghaltin f WHERE | Chouf 3.9 |
| Dates b format YYYYMMDD | Data Preview kaywerri format dial user | 3adi |

---

## 9. Glossaire

| Terme | Ma3na |
|---|---|
| Cube | View analytique fiha dimensions + measures (`#CUBE`) |
| Analytical engine | Moteur dial SAP li kayqra cubes/queries w kayjma3 dynamiquement |
| Measure (Kennzahl) | Champ b `@Aggregation.default` (SUM...) |
| Dimension (Merkmal) | Champ li kanfer9o bih |
| `foreignKey.association` | Rbet dimension b Stammdaten dialha (text, attributs) |
| Simple CASE | `case champ when 9ima then ... end` |
| Searched CASE | `case when charṭ then ... end` |
| `dats_days_between` | SQL function: 3adad l-iyam bin jouj dates |
| `$session.system_date` | Session variable: date dial lyoum |
| Typed literal | Literal b type: `abap.int8'1'` |
| `is initial` | Champ khawi (9ima initial dial type) |
| AR / AP | Accounts Receivable (Debitoren) / Accounts Payable (Kreditoren) |
| Aging bucket | Altersklasse |
| Abstimmkonto | Reconciliation account (GL dial Debitor/Kreditor) |
| Wertberichtigung | Taqyim Forderungen mashkouk fihom f Bilanz |

---

**Step jaya (Step 6):** **Analytical query** `ZHK_C_OpenItemAgingQry` (`define transient view entity ... provider contract analytical_query`): rows = Debitor/Kreditor, columns = **restricted measures** (Nicht fällig | 1–30 | 31–60 | 61–90 | > 90), w **formula** dial "Überfällig %". Hadi l-report dial 6.2 b CDS.
