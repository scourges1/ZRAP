# Char7 détaillé: Step 6 – Analytical Query `ZHK_C_OpenItemAgingQry`

Had l-fichier kayjma3 Step 6a, 6b w 6c f blassa wa7da: l-fikra, l-code l-kamel l-final, char7 stmar b stmar, l-errors li tla3o lik w 7loulhom, w l-résultat li khassk tchouf.

**Fihrist**
1. [Chnou hiya Query w 3lach kan7tajouha](#1-chnou-hiya-query)
2. [Excel Pivot ↔ CDS Query](#2-excel-pivot--cds-query)
3. [L-code l-final kamel](#3-l-code-l-final-kamel)
4. [Header: transient view entity](#4-header-transient-view-entity)
5. [6a: Rows, Columns, Totals](#5-6a-rows-columns-totals)
6. [6b: Restricted Measures (Altersklassen)](#6-6b-restricted-measures)
7. [6c: Calculated Measure (Überfällig %)](#7-6c-calculated-measure)
8. [Résultat final](#8-résultat-final)
9. [Errors li tla3o w 7loul](#9-errors-li-tla3o-w-7loul)
10. [Kifach tchecki bla preview (SQL Console)](#10-kifach-tchecki-bla-preview)
11. [Ach t3allemti f Step 6](#11-ach-t3allemti)
12. [Glossaire](#12-glossaire)

---

## 1. Chnou hiya Query

F Step 5, l-cube 3tana **15 ligne** (kol offener Posten bou7do). Hadi data "khama" (raw). L-Chef dial Buchhaltung bgha **report mlakhkhas**:

| Typ | Partner | Nicht fällig | 1–30 | 31–60 | 61–90 | > 90 | Total | Überfällig % |
|---|---|---|---|---|---|---|---|---|
| D | C003 Rheinwerk | | 15.400 | | | 47.600 | 63.000 | 100 % |

**Query** = "wasfa" dial had report:
- Chnou f **rows** (lignes)?
- Chnou f **columns**?
- Ina **measures** w kifach yt7sbo (m7doudin b chorout? formulas?)
- Ina **totals**?

L-**Analytical engine** kayqra had l-wasfa, kayqra data men cube, kayjma3, w kay7sseb. Nta ma katktb ta `GROUP BY` wla `SUM`.

**Fin kat'ban query?** F SAP Fiori (app "Analytical Query Preview" / "Design Studio"), **SAP Analytics Cloud** (SAC), **Analysis for Office** (Excel add-in), wla ay tool kayhder **InA protocol**.

**Tab9a f VDM:**
```
Tables ─► Basic view ─► Cube ─► QUERY (C_)  ◄── hna
                          ▲
               Dimensions ┘
```
`C_` = **Consumption**: akhir tab9a, li kaychoufha l-user.

---

## 2. Excel Pivot ↔ CDS Query

| Excel Pivot Table | CDS Analytical Query |
|---|---|
| Source data (15 ligne) | Cube (`as projection on ZHK_I_OpenItemCube`) |
| Rows | `@AnalyticsDetails.query.axis: #ROWS` |
| Columns | `@AnalyticsDetails.query.axis: #COLUMNS` |
| Filters | `@AnalyticsDetails.query.axis: #FREE` (l-user y9der yzido) |
| Values: Sum of ... | Measure men cube (`@Aggregation.default: #SUM`) |
| Grand Total / Subtotals | `totals: #SHOW` |
| SUMIF | **Restricted measure**: `case when ... then measure else null end` |
| Calculated Field | **Calculated measure**: `@Aggregation.default: #FORMULA` |

---

## 3. L-code l-final kamel

Hada howa l-code dial query b 6a + 6b + 6c + l-fix dial `CompanyCodeCurrency`:

```
@AccessControl.authorizationCheck: #NOT_ALLOWED
@EndUserText.label: 'Open Items Aging (AR/AP)'
@ObjectModel: {
  supportedCapabilities: [ #ANALYTICAL_QUERY ],
  modelingPattern: #ANALYTICAL_QUERY
}
define transient view entity ZHK_C_OpenItemAgingQry
  provider contract analytical_query
  as projection on ZHK_I_OpenItemCube
{
  // Rows
  @AnalyticsDetails.query: { axis: #ROWS, totals: #SHOW }
  FinancialAccountType,

  @AnalyticsDetails.query: { axis: #ROWS, totals: #SHOW }
  BusinessPartner,

  CompanyCodeCurrency,

  // Measures
  @AnalyticsDetails.query.axis: #COLUMNS
  @Semantics.amount.currencyCode: 'CompanyCodeCurrency'
  @EndUserText.label: 'Total Open'
  curr_to_decfloat_amount( OpenAmount ) as TotalOpenAmount,

  virtual CurrencyNotDue : abap.cuky,
  @AnalyticsDetails.query.axis: #COLUMNS
  @Semantics.amount.currencyCode: 'CurrencyNotDue'
  @EndUserText.label: 'Not Due'
  case when AgingBucket = '0' then curr_to_decfloat_amount( OpenAmount ) else null end as NotDueAmount,

  virtual Currency1To30 : abap.cuky,
  @AnalyticsDetails.query.axis: #COLUMNS
  @Semantics.amount.currencyCode: 'Currency1To30'
  @EndUserText.label: '1-30 Days'
  case when AgingBucket = '1' then curr_to_decfloat_amount( OpenAmount ) else null end as Overdue1To30Amount,

  virtual Currency31To60 : abap.cuky,
  @AnalyticsDetails.query.axis: #COLUMNS
  @Semantics.amount.currencyCode: 'Currency31To60'
  @EndUserText.label: '31-60 Days'
  case when AgingBucket = '2' then curr_to_decfloat_amount( OpenAmount ) else null end as Overdue31To60Amount,

  virtual Currency61To90 : abap.cuky,
  @AnalyticsDetails.query.axis: #COLUMNS
  @Semantics.amount.currencyCode: 'Currency61To90'
  @EndUserText.label: '61-90 Days'
  case when AgingBucket = '3' then curr_to_decfloat_amount( OpenAmount ) else null end as Overdue61To90Amount,

  virtual CurrencyOver90 : abap.cuky,
  @AnalyticsDetails.query.axis: #COLUMNS
  @Semantics.amount.currencyCode: 'CurrencyOver90'
  @EndUserText.label: '> 90 Days'
  case when AgingBucket = '4' then curr_to_decfloat_amount( OpenAmount ) else null end as OverdueOver90Amount,

  virtual CurrencyOverdue : abap.cuky,
  @Consumption.hidden: true
  @Semantics.amount.currencyCode: 'CurrencyOverdue'
  @EndUserText.label: 'Overdue Total'
  case when AgingBucket <> '0' then curr_to_decfloat_amount( OpenAmount ) else null end as OverdueAmount,

  abap.unit'%' as PercentUnit,
  @Aggregation.default: #FORMULA
  @AnalyticsDetails.query.axis: #COLUMNS
  @Semantics.quantity.unitOfMeasure: 'PercentUnit'
  @EndUserText.label: 'Overdue Share'
  ratio_of( portion => $projection.OverdueAmount, total => $projection.TotalOpenAmount ) * 100 as OverdueSharePercent,

  @AnalyticsDetails.query.axis: #COLUMNS
  NumberOfOpenItems
}
```

**Structure dial query (5 blokat):**
```
1. Header annotations         (authorization, label, role)
2. define transient view ...  (nou3 + contract + source)
3. Rows                       (FinancialAccountType, BusinessPartner)
4. Helper                     (CompanyCodeCurrency)
5. Measures                   (Total, 5 buckets, hidden Overdue, %, Count)
```

---

## 4. Header: transient view entity

```
@AccessControl.authorizationCheck: #NOT_ALLOWED
```
- F queries, **Berechtigungen ma kaykounouch hna**. Kaykounou f **cube** (DCL 3la cube). Query katwarthhom men cube.
- `#NOT_ALLOWED` = mamnou3 tdir DCL 3la had view. Hadi **qa3ida dial SAP** l analytical queries.

```
@EndUserText.label: 'Open Items Aging (AR/AP)'
```
- Titre dial report (kayban f SAC / Analysis for Office).

```
@ObjectModel: {
  supportedCapabilities: [ #ANALYTICAL_QUERY ],
  modelingPattern: #ANALYTICAL_QUERY
}
```
- Role dial view = **analytical query**.

```
define transient view entity ZHK_C_OpenItemAgingQry
```
- **`transient`** = "mo2a9at / ma kaytkhznch". Kat3ni:
  - **Ma kaynach SQL view f database** (b7al views lokhrin).
  - Ma tqderch dir `SELECT * FROM ZHK_C_OpenItemAgingQry` f ABAP wla SQL Console.
  - F8 (Data Preview 3adi) ma kaykhdemch: ADT kay7ell **browser** (Analytical Query Preview f Fiori Launchpad).
  - Ghir **Analytical engine** li kayfhemha.
- 3lach? 7it query machi SQL 3adi: fiha formulas mn ba3d l-jam3, totals, restricted measures... 7wayej ma kaynch f SQL.

```
  provider contract analytical_query
```
- **Provider contract** = "l-3a9d" dial view: kay9oul l-compiler chmen qawa3id ytbbe3. `analytical_query` = qawa3id dial queries (ex. `virtual`, `ratio_of`, `#FORMULA` msmo7in).
- Contracts okhrin: `transactional_query` (RAP, Phase 2!), `transactional_interface`.

```
  as projection on ZHK_I_OpenItemCube
```
- **Projection** = "khtiyar men" cube: kat7ded ina champs bghiti, w tqder tzid calculated/restricted measures.
- Ma tqderch t'joini tables okhrin hna. Kolchi khass ykoun f cube.

---

## 5. 6a: Rows, Columns, Totals

```
  // Rows
  @AnalyticsDetails.query: { axis: #ROWS, totals: #SHOW }
  FinancialAccountType,

  @AnalyticsDetails.query: { axis: #ROWS, totals: #SHOW }
  BusinessPartner,
```
- **`axis: #ROWS`**: had dimension f **rows**. Tartib mohim: `FinancialAccountType` l-awel (D/K), w dakhlo `BusinessPartner`.
- **`totals: #SHOW`**: werri **subtotal** l kol groupe (Total D, Total K) w **grand total**.
- Options dial `axis`: `#ROWS`, `#COLUMNS`, `#FREE` (ma kayban ghir ila l-user zado, "drill-down"), `#NONE`.
- **Text automatique**: 7it f cube drna `@ObjectModel.foreignKey.association: '_BusinessPartner'`, l-engine kaywerri `C003 Rheinwerk Maschinenbau KG`, machi ghir `C003`.

```
  CompanyCodeCurrency,
```
- **Helper field**: bla `axis`, ma kaybanch ka row/column.
- 3lach darouri? `OpenAmount` f cube 3ndo `@Semantics.amount.currencyCode: 'CompanyCodeCurrency'`. Ila khdina amount bla currency f query → error (chouf §9).

```
  @AnalyticsDetails.query.axis: #COLUMNS
  @Semantics.amount.currencyCode: 'CompanyCodeCurrency'
  @EndUserText.label: 'Total Open'
  curr_to_decfloat_amount( OpenAmount ) as TotalOpenAmount,
```
- **Measure f columns**.
- `curr_to_decfloat_amount( ... )`: kat7awwel **CURR** l **DECFLOAT34** (ra9m 3achari dqiq).
  - 3lach? CURR f SAP dima mkhzoun b 2 decimals, 7tta l currencies li ma 3ndhomch decimals (JPY) wla 3ndhom 3 (KWD). Had function katdir **decimal shift** s7i7.
  - W formulas (ratio_of, division) ma kaykhdmouch mzyan m3a CURR. SAP kat'recommandi: **dir `curr_to_decfloat_amount` 3la kol amounts f query**.
- `@Semantics.amount.currencyCode: 'CompanyCodeCurrency'`: résultat dial function ma kaybqach fih currency, donc kan3awdo n3tiwh.
- `as TotalOpenAmount`: smiya jdida (khass alias l expressions).

```
  @AnalyticsDetails.query.axis: #COLUMNS
  NumberOfOpenItems
```
- Measure men cube kif ma hiya (SUM dial 1 = 3adad Posten).

---

## 6. 6b: Restricted Measures

### 6.1 L-fikra
**Restricted measure** (BW: *eingeschränkte Kennzahl*) = measure **m7doud b charṭ 3la dimension**. B7al `SUMIF` f Excel:
```
=SUMIF(AgingBucket; "1"; OpenAmount)
```

### 6.2 L-pattern f CDS
```
case when <charṭ 3la dimension> then <measure> else null end
```
- Ila ligne kat7a99e9 charṭ → kat3ti measure.
- Ila la → `null`.
- L-engine mn ba3d kayjma3 (SUM): `null` ma kaythsebch.

### 6.3 Mithal b C003
| Rechnung | AgingBucket | OpenAmount | NotDue | 1–30 | 31–60 | 61–90 | > 90 |
|---|---|---|---|---|---|---|---|
| 0000000008 | 1 | 15.400 | null | **15.400** | null | null | null |
| 0000000007 | 4 | 47.600 | null | null | null | null | **47.600** |
| **SUM** | | 63.000 | – | 15.400 | – | – | 47.600 |

### 6.4 L-code stmar b stmar
```
  virtual Currency1To30 : abap.cuky,
  @AnalyticsDetails.query.axis: #COLUMNS
  @Semantics.amount.currencyCode: 'Currency1To30'
  @EndUserText.label: '1-30 Days'
  case when AgingBucket = '1' then curr_to_decfloat_amount( OpenAmount ) else null end as Overdue1To30Amount,
```
- **`virtual Currency1To30 : abap.cuky`**: **virtual element**: champ ma kaynch f cube, w ma 3ndo ta 9ima f database. Kay3emmro l-engine f runtime (b currency dial data, EUR).
  - 3lach kol restricted measure 3ndha virtual currency dialha? Hada **pattern dial SAP** (f SAP samples `/DMO/ANA_C_RKF_*`): l-engine kay3ti l kol measure currency dialha mn ba3d l-filter. Ila bghiti fhem ktar: tkhayyel restricted measure 3la Debitoren b EUR w USD: kol column ymken currency dialha tkoun mkhtalfa.
- **`@Semantics.amount.currencyCode: 'Currency1To30'`**: had measure currency dialo f had virtual field.
- **`@EndUserText.label: '1-30 Days'`**: header dial column.
- **`case when AgingBucket = '1'`**: charṭ: ghir bucket 1 (1–30 yom überfällig).
- `AgingBucket` ma 3tinahch f query ka row/column: **tqder tsta3mel dimension f charṭ bla ma tkhrejha**.

**Kol buckets:**
| Column | Charṭ | Ma3na |
|---|---|---|
| Not Due | `AgingBucket = '0'` | Nicht fällig |
| 1-30 Days | `= '1'` | 1–30 Tage überfällig |
| 31-60 Days | `= '2'` | 31–60 Tage |
| 61-90 Days | `= '3'` | 61–90 Tage |
| > 90 Days | `= '4'` | > 90 Tage |

**Check:** Not Due + 1–30 + 31–60 + 61–90 + > 90 = **Total Open** dima.

---

## 7. 6c: Calculated Measure

### 7.1 L-fikra
```
Überfällig % = Überfällig Betrag / Total Open × 100
```
**Calculated measure** (BW: *berechnete Kennzahl* / Formel) = measure kayt7sseb **men measures okhrin**.

### 7.2 ⚠️ L-qa3ida l-mohima: 7sseb mn ba3d l-jam3
| | Total | Überfällig | % |
|---|---|---|---|
| C001 | 20.800 | 8.300 | 39,9 % |
| C002 | 29.400 | 23.800 | 81,0 % |
| C003 | 63.000 | 63.000 | 100 % |
| C004 | 3.200 | 0 | 0 % |
| C005 | 26.000 | 18.700 | 71,9 % |
| **Total D** | **142.400** | **113.800** | **79,9 %** ✅ |

- **S7i7:** % dial total = 113.800 / 142.400 = **79,9 %** (ratio of sums).
- **Ghalaṭ:** tjma3 l-% = 39,9 + 81 + 100 + 0 + 71,9 = **292,8 %** ❌ (sum of ratios).
- **Ghalaṭ ta:** moyenne dial l-% = 292,8 / 5 = 58,6 % ❌ (C003 3ndo 63.000, C004 ghir 3.200: ma3ndhomch nfs l-wazn).

**`@Aggregation.default: #FORMULA`** = "ma tjma3ch had column. 3awed 7sseb formula 3la kol ligne w kol total, b measures **mjmou3in**". Hadi l-farq l-kbir bin query w SQL 3adi.

### 7.3 L-code stmar b stmar
```
  virtual CurrencyOverdue : abap.cuky,
  @Consumption.hidden: true
  @Semantics.amount.currencyCode: 'CurrencyOverdue'
  @EndUserText.label: 'Overdue Total'
  case when AgingBucket <> '0' then curr_to_decfloat_amount( OpenAmount ) else null end as OverdueAmount,
```
- Restricted measure: kol buckets **ma3da** '0' (`<>` = "machi kif") = kolchi überfällig.
- **`@Consumption.hidden: true`**: ma kaybanch l user. Helper l formula ghir (deja 3ndna columns dial kol bucket).

```
  abap.unit'%' as PercentUnit,
```
- **Typed literal** dial type `UNIT` b 9ima `%`. Champ sghir kay3ti l-unit l ra9m dial %.

```
  @Aggregation.default: #FORMULA
  @AnalyticsDetails.query.axis: #COLUMNS
  @Semantics.quantity.unitOfMeasure: 'PercentUnit'
  @EndUserText.label: 'Overdue Share'
  ratio_of( portion => $projection.OverdueAmount, total => $projection.TotalOpenAmount ) * 100 as OverdueSharePercent,
```
- **`#FORMULA`**: calculated measure (chouf 7.2).
- **`@Semantics.quantity.unitOfMeasure: 'PercentUnit'`**: ra9m b unit `%` → kayban `79,9 %`.
- **`ratio_of( portion => A, total => B )`** = A / B. Function khassa b queries:
  - Ila `B = 0` → katrj3 null (machi error "division by zero"). Mithal: ila chi Kunde ma 3ndo ta OP.
  - Résultat bla unit (amount / amount = ra9m safi).
- **`$projection.OverdueAmount`**: kat3ayyet 3la **measure dial had query** (machi cube). F formulas, measures dial query dima b `$projection.`.
- **`* 100`**: 0,799 → 79,9.
- Functions okhrin f queries: `deviation_ratio( portion, total )` = (portion − total) / total (ghadi nsta3mlouha f Plan/Ist!), `currency_conversion(...)`, `get_numeric_value(...)`.

### 7.4 3lach % dial Kreditoren positif?
−16.550 / −25.300 = **+0,654** (négatif / négatif = positif). Donc **65,4 %** dial Verbindlichkeiten überfällig.

---

## 8. Résultat final

(Stichtag 27.11.2026)

| Typ | Partner | Not Due | 1–30 | 31–60 | 61–90 | > 90 | Total Open | Overdue % | Items |
|---|---|---|---|---|---|---|---|---|---|
| D | C001 Nordlicht Handel GmbH | 12.500 | 8.300 | | | | 20.800 | 39,9 % | 2 |
| D | C002 Alpen Logistik AG | 5.600 | | | 23.800 | | 29.400 | 81,0 % | 2 |
| D | C003 Rheinwerk Maschinenbau KG | | 15.400 | | | 47.600 | 63.000 | 100,0 % | 2 |
| D | C004 Sonnenfeld Bio GmbH | 3.200 | | | | | 3.200 | 0,0 % | 1 |
| D | C005 Hafen Digital GmbH | 7.300 | | | | 18.700 | 26.000 | 71,9 % | 2 |
| **D** | **Total Debitoren** | **28.600** | **23.700** | | **23.800** | **66.300** | **142.400** | **79,9 %** | **9** |
| K | S001 Buerobedarf Weber OHG | −1.450 | | | | | −1.450 | 0,0 % | 1 |
| K | S002 Immobilien Kranz GmbH | | −8.000 | | | | −8.000 | 100,0 % | 1 |
| K | S003 CloudOps Solutions GmbH | −5.500 | | | −6.200 | | −11.700 | 53,0 % | 2 |
| K | S004 Reisebuero Sonnenschein | −1.800 | | | | −2.350 | −4.150 | 56,6 % | 2 |
| **K** | **Total Kreditoren** | **−8.750** | **−8.000** | | **−6.200** | **−2.350** | **−25.300** | **65,4 %** | **6** |

**Interprétation (BWL):**
- **Forderungen:** 80 % überfällig, w **46,6 %** (66.300) > 90 yom → risque 3ali. C003 (47.600, 120 yom) w C005 (18.700, 95 yom): Mahnstufe 3 / Inkasso, w f Jahresabschluss **Einzelwertberichtigung**.
- **C004** n9i (0 %), **C001** mazal ma khatirch.
- **Verbindlichkeiten:** Miete S002 (8.000) überfällig 5 yom → khass tkhelles daba. S004 (2.350, 100 yom) → khass ytchecka (wach Rechnung fiha mochkil? Reklamation?).
- **31–60** khawi: jouj Rechnungat dial had l-periode (C001 4.100, C004 9.900, w S001 980) t'khelsou f Step 2.

---

## 9. Errors li tla3o w 7loul

### 9.1 "Reference field COMPANYCODECURRENCY does not exist locally"
```
DDLS ZHK_C_OPENITEMAGINGQRY was not activated
Reference field COMPANYCODECURRENCY does not exist locally
```
- **Sabab:** `OpenAmount` f cube 3ndo reference l `CompanyCodeCurrency`. F query khdina amount walakin ma khdinach currency.
- **"locally"** = f had view (query), machi f cube.
- **7al:** zid `CompanyCodeCurrency,` f select list (bla axis).
- **Qa3ida:** **amount bla currency = error**, f kol tab9a (table, basic view, cube, query).

### 9.2 F8 kay7ell browser w "Seite nicht erreichbar"
- **Sabab:** query `transient` ma kaynach f DB, donc preview kaydar f **Fiori Launchpad** (`http://s4h2023.sapdemo.com:8104/sap/bc/ui2/flp?...#AnalyticQuery-preview`). Had port (HTTP 8104) ma kayt7ellch men network dialk. ADT kaykhdem 7it kaydouz men tari9 okhra (SAP Logon / SAProuter).
- **Machi error f code**: activation dazet ✅.
- **7al:** swl l-provider dial système 3la VPN / web access. F had l-wa9t: SQL Console (§10).

### 9.3 Errors okhrin mumkin
| Error | Sabab | 7al |
|---|---|---|
| "Element X not found in ZHK_I_OpenItemCube" | Champ ma kaynch f cube | Zido f cube 9bel |
| "$projection.X unknown" f formula | Alias ghalet | Sla7 alias |
| "Annotation @Aggregation.default: #FORMULA not allowed" | Formula 3la champ machi calculé | Sta3mel ghir 3la expressions |
| "Virtual element ... not used" | Virtual currency ma m3ayyetch 3liha | Zid `@Semantics.amount.currencyCode: '<virtual>'` |

---

## 10. Kifach tchecki bla preview

Query transient ma tqderch t'executiha b SQL. Walakin tqder **tsimuli** chnou kaydir engine 3la cube f **SQL Console** (right-click 3la cube > Open With > SQL Console):

```sql
SELECT FinancialAccountType, BusinessPartner,
  SUM( CASE WHEN AgingBucket = '0' THEN OpenAmount END ) AS NotDue,
  SUM( CASE WHEN AgingBucket = '1' THEN OpenAmount END ) AS d1_30,
  SUM( CASE WHEN AgingBucket = '2' THEN OpenAmount END ) AS d31_60,
  SUM( CASE WHEN AgingBucket = '3' THEN OpenAmount END ) AS d61_90,
  SUM( CASE WHEN AgingBucket = '4' THEN OpenAmount END ) AS d90plus,
  SUM( OpenAmount ) AS Total,
  SUM( CASE WHEN AgingBucket <> '0' THEN OpenAmount END ) * 100 / SUM( OpenAmount ) AS OverduePct,
  SUM( NumberOfOpenItems ) AS Items
FROM ZHK_I_OpenItemCube
GROUP BY FinancialAccountType, BusinessPartner
ORDER BY FinancialAccountType, BusinessPartner
```

| Query (engine) | SQL simulation |
|---|---|
| Rows | `GROUP BY` |
| Measure `#SUM` | `SUM(...)` |
| Restricted measure | `SUM( CASE WHEN ... THEN ... END )` |
| `#FORMULA` | Expression 3la `SUM(...)` (mn ba3d l-jam3) |
| `totals: #SHOW` | (ma kaynch f had SQL. Tqder tzid `GROUP BY FinancialAccountType` bou7do l subtotals) |

---

## 11. Ach t3allemti

- **Analytical query** = wasfa dial report (rows, columns, measures, totals).
- **`define transient view entity ... provider contract analytical_query as projection on <cube>`**.
- **Axis** (`#ROWS`, `#COLUMNS`, `#FREE`) w **totals**.
- **Restricted measures** (`case when ... then ... else null end`) = SUMIF.
- **Calculated measures** (`#FORMULA`, `ratio_of`, `$projection.`) = 7isab mn ba3d l-jam3.
- **`curr_to_decfloat_amount`** w **virtual currency** (pattern dial SAP).
- **Debugging:** 9ra error message, fhem "locally", w checki b SQL Console.

F l-entretien d l-khedma, tqder tgoul: *"I built an AR/AP aging analysis as a CDS analytical query on top of a cube with restricted and calculated measures, following SAP's VDM layering."* 💪

---

## 12. Glossaire

| Terme | Ma3na |
|---|---|
| Analytical query | View `C_` li kat'wsef report l Analytical engine |
| Transient view entity | View ma kaytkhznch f DB, ghir l engine |
| Provider contract | Qawa3id li view kat'tbbe3hom (`analytical_query`, `transactional_query`...) |
| Projection | Khtiyar champs men view okhra |
| Axis | Fin kayban champ: rows, columns, free |
| Restricted measure | Measure m7doud b charṭ (eingeschränkte Kennzahl) |
| Calculated measure | Measure m7soub men measures okhrin (berechnete Kennzahl) |
| `#FORMULA` | 7isab mn ba3d l-jam3 |
| `ratio_of` | Ta9sim portion / total (safe men ÷0) |
| `deviation_ratio` | (portion − total) / total |
| `curr_to_decfloat_amount` | CURR → DECFLOAT34 m3a decimal shift |
| Virtual element | Champ ma kaynch f source, kay3emmro engine |
| InA | Information Access: protocol dial SAP l Analytics (SAC, AfO) |
| SAC | SAP Analytics Cloud |

---

**Step jaya:** GitHub professionnel (repo n9i l portfolio), w mn ba3d **Step 7: Plan/Ist-Vergleich dial Kostenstellen**.
