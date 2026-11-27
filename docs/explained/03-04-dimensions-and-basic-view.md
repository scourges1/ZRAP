# Char7 détaillé: Step 3 (Dimension views) w Step 4 (Basic view + associations)

Had l-fichier kaychr7 kol stmar dial l-CDS views li dertihom f Step 3 w 4: chnou howa, chnou kaydir, w 3lach drnah hakka. L-mosttala7at t-technique b English/German, w l-char7 b Darija.

**Fihrist**
1. [Chnou howa CDS w 3lach kansta3mlouh](#1-chnou-howa-cds)
2. [VDM: l-tabaqat dial views (I_, C_...)](#2-vdm-l-tabaqat-dial-views)
3. [Dimension vs Measure](#3-dimension-vs-measure)
4. [Step 3: `ZHK_I_CompanyCode` stmar b stmar](#4-step-3-zhk_i_companycode-stmar-b-stmar)
5. [Step 3: L-3 dimensions lokhrin](#5-step-3-l-3-dimensions-lokhrin)
6. [Step 4: `ZHK_I_JournalEntryItem` stmar b stmar](#6-step-4-zhk_i_journalentryitem-stmar-b-stmar)
7. [Associations b tafsil](#7-associations-b-tafsil)
8. [Syntax dial CDS: cheat sheet](#8-syntax-dial-cds-cheat-sheet)
9. [Ghaltat li kayw93o bzaf](#9-ghaltat-li-kayw93o-bzaf)
10. [Glossaire](#10-glossaire)

---

## 1. Chnou howa CDS

**CDS = Core Data Services.** Hiya lugha bach tdefini **data models** f SAP: views fo9 tables, b ma3loumat semantic (annotations) w rawabit (associations).

**3lach CDS w machi ghir `SELECT` f ABAP?**

| `SELECT` f ABAP (l-9dim) | CDS view |
|---|---|
| L-logique kat'koun f kol programme (kat3awedha) | L-logique katktbha **mra wa7da** f view, w kolchi kaysta3melha |
| Kat'jib data l ABAP server w t7sseb tmma | L-7isab kaytkhddem **f database (HANA)** = "Code-to-Data", as-ra3 bzaf |
| Ghir data | Data + **semantic** (hada amount, hada text, hada dimension...) |
| Ma katsta3melch direct l Fiori/Analytics | Nfs l-view kat'khddem l **Analytics, RAP, OData, Fiori** |

F S/4HANA, kolchi mbni 3la CDS: `I_JournalEntryItem`, `I_CompanyCode`, `I_CostCenter`... Hna kanbniw nfs l-7aja b Z-views dialna.

**View entity vs DDIC-based view:**
- **L-9dim (`define view`)**: kan khass `@AbapCatalog.sqlViewName: 'ZV...'`, ya3ni jouj objets (CDS + SQL view f DDIC). Deprecated.
- **L-jdid (`define view entity`)**: objet wa7ed, checks as-ram, as-ra3 f activation. F ABAP Cloud, ghir hada li msmo7. Kolchi dialna `view entity`.

---

## 2. VDM: l-tabaqat dial views

**VDM = Virtual Data Model.** SAP kat9ssem views l tabaqat (layers), w kol tab9a 3ndha role:

```
   C_  Consumption views / Queries     ← Step 5-6: ZHK_C_OpenItemAgingQry ...
          ▲   (ach kaychouf l-user: report, Fiori app)
   I_  Composite views / Cubes         ← Step 5: ZHK_I_OpenItemCube
          ▲   (jam3 w 7isab: aging, plan/ist)
   I_  Basic views / Dimensions        ← Step 3-4: ZHK_I_JournalEntryItem, ZHK_I_CompanyCode...
          ▲   (smiyat semantic, associations, 1:1 m3a table)
   Tables                               ← Step 1: ZHK_JRNL_ITEM ...
```

**Qawa3id:**
- **Basic view**: katqra men table wa7da, katbeddel smiyat, katzid associations. Ma fihach logique m3a9da.
- **Dimension view**: basic view dial Stammdaten (b `@Analytics.dataCategory: #DIMENSION`).
- **Cube**: kayqra men basic view, fih measures (`@Aggregation.default: #SUM`) w l-7isabat.
- **Query (`C_`)**: kat'7ded chnou yban l user (rows, columns, filters).
- Kol tab9a katqra **ghir men tab9a li ta7tha**. Ma kandirouch query direct 3la table.

**Naming convention dialna:** `ZHK_` (prefix dialk) + `I_` / `C_` + smiya CamelCase. B7al SAP: `I_CompanyCode` → `ZHK_I_CompanyCode`.

---

## 3. Dimension vs Measure

F Analytics (b7al Excel Pivot wla BW), kol champ ya ima:

| | **Dimension** (Merkmal / Characteristic) | **Measure** (Kennzahl / Key Figure) |
|---|---|---|
| Soual | Chkoun? Fin? Imta? B chmen? | Ch7al? |
| Mithal | Buchungskreis, Debitor, Kostenstelle, Période | Betrag, 3adad dial Posten |
| Kat'jma3 (aggregate)? | La, katfer9 bih (group by) | Iyeh: SUM, MIN, MAX, COUNT |
| F l-report | Rows / Columns / Filter | Values f l-cellules |

**Mithal:** "Ch7al (measure) 3and kol Debitor (dimension) f kol Altersklasse (dimension)?"

**Dimension view** = view li kat3ti l-Stammdaten dial dimension: key + text + attributs (b7al Country, City). Mnin l-cube kayrbet `BusinessPartner` b `ZHK_I_BusinessPartner`, l-report kay9der ywerri `C003 Rheinwerk Maschinenbau KG` w y'filtri b Country.

---

## 4. Step 3: `ZHK_I_CompanyCode` stmar b stmar

```
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Company Code'
@Analytics.dataCategory: #DIMENSION
@ObjectModel.representativeKey: 'CompanyCode'
@ObjectModel: {
  supportedCapabilities: [ #ANALYTICAL_DIMENSION, #SQL_DATA_SOURCE, #CDS_MODELING_DATA_SOURCE ],
  modelingPattern: #ANALYTICAL_DIMENSION
}
define view entity ZHK_I_CompanyCode
  as select from zhk_compcode
{
      @ObjectModel.text.element: [ 'CompanyCodeName' ]
      @EndUserText.label: 'Company Code'
  key company_code as CompanyCode,

      @Semantics.text: true
      @EndUserText.label: 'Company Name'
      company_name as CompanyCodeName,

      @EndUserText.label: 'Country'
      country      as Country,

      @EndUserText.label: 'Company Code Currency'
      currency     as CompanyCodeCurrency
}
```

### 4.1 Header annotations (l-fo9 dial `define`)

Annotations li 9bel `define` kaykounou **entity annotations** (3la view kamla). Li dakhel `{ }` 9bel champ kaykounou **element annotations** (3la dak l-champ).

#### `@AccessControl.authorizationCheck: #NOT_REQUIRED`
- F SAP, kol data 3ndha **Berechtigungen**: user ma khasso ychouf ghir Buchungskreise dialo (Berechtigungsobjekt `F_BKPF_BUK`).
- F CDS, l-Berechtigungen kaytktbo f objet smito **DCL** (Data Control Language) / **Access Control**: `define role ... grant select on ZHK_I_... where CompanyCode = aspect pfcg_auth(...)`.
- Had l-annotation kat9oul wach l-view kat'checki DCL:

| 9ima | Ma3na |
|---|---|
| `#CHECK` | Khass ykoun DCL. Ila ma kanch, warning. (Default f views dial transaction data) |
| `#NOT_REQUIRED` | Ma kayn7tajch DCL. (Hna: portfolio, bla Berechtigungen) |
| `#NOT_ALLOWED` | Mamnou3 DCL. (Kansta3mlouha f queries `C_`, 7it l-check kaykoun f cube) |
| `#PRIVILEGED_ONLY` | Ghir access privileged |

> F projet 7a9i9i: dimension `ZHK_I_CompanyCode` ymken tb9a `#NOT_REQUIRED` (Stammdaten 3amma), walakin `ZHK_I_JournalEntryItem` khassha `#CHECK` + DCL 3la CompanyCode.

#### `@EndUserText.label: 'Company Code'`
- Description dial view. Kat'ban f ADT, f Analytics tools (SAC, Analysis for Office), w f F4-help. Max 60 caractère.

#### `@Analytics.dataCategory: #DIMENSION`
- **L-annotation l-mohima.** Kat9oul l **Analytical engine**: "had view hiya Stammdaten dial dimension". 
- Options:

| 9ima | Role | Fin ghadi tsta3melha |
|---|---|---|
| `#DIMENSION` | Stammdaten dial Merkmal | Step 3 (hna) |
| `#CUBE` | Data dial Bewegungen m3a measures | Step 5 |
| `#FACT` | Ghir measures, bla associations (rare) | – |
| `#TEXT` | View dial textes (multi-langue) | – |
| `#HIERARCHY` | Hiérarchie (ex. Kostenstellengruppe) | – |

#### `@ObjectModel.representativeKey: 'CompanyCode'`
- F dimension, kat9oul ina champ howa **l-key l-ra2isi** li kaymettel l-objet.
- Hna l-key fih champ wa7ed, donc wad7. Walakin f dimension b key mrakkab (ex. `ControllingArea + CostCenter`), kat9oul l-engine ina wa7ed howa "l-Kostenstelle" w ina wa7ed ghir context.

#### `@ObjectModel: { supportedCapabilities: [...], modelingPattern: ... }`
- `{ }` = **annotation structure**: tari9a bach tkteb bzaf d sub-annotations m3a ba3dhom. Hadi kifkif m3a:
  ```
  @ObjectModel.supportedCapabilities: [ ... ]
  @ObjectModel.modelingPattern: #ANALYTICAL_DIMENSION
  ```
- `[ ... ]` = **array** (liste dial 9iyam).
- `supportedCapabilities`: kat9oul **fin** tqder tsta3mel had view:
  - `#ANALYTICAL_DIMENSION`: ka dimension f Analytics.
  - `#SQL_DATA_SOURCE`: f `SELECT` 3adi f ABAP.
  - `#CDS_MODELING_DATA_SOURCE`: ka source l views okhrin (ex. f association).
- `modelingPattern: #ANALYTICAL_DIMENSION`: kat9oul **ina pattern** (role ra2isi). View 3ndha pattern wa7ed, walakin bzaf d capabilities.
- Had jouj annotations jdad (S/4HANA 2020+). Homa documentation + kaysta3mlouhom tools (b7al SAC) bach ykhtaro views.

### 4.2 `define view entity ZHK_I_CompanyCode as select from zhk_compcode`

- `define view entity`: type dial objet (view entity, l-jil l-jdid).
- `ZHK_I_CompanyCode`: smiya. **Max 30 caractère.** CamelCase mzyan l-9raya, walakin SAP kaykhznha b MAJUSCULE (`ZHK_I_COMPANYCODE`). F ABAP SQL tqder tkteb `zhk_i_companycode` wla `ZHK_I_CompanyCode`, kifkif.
- `as select from zhk_compcode`: **data source** = table. Tqder ta tdir `select from` view okhra.
- F blast `select from` kaynin: `as projection on` (projection views, RAP / queries), `select from ... union ...`, `as select from ... join ...`.

### 4.3 Select list `{ ... }`

```
  key company_code as CompanyCode,
```
- `key`: had champ jouz men **key dial view**. Key dial view machi dima khass ykoun nfs key dial table, walakin hna kifkif. F view entity, key elements khasshom ykounou **f l-awel** dial liste.
- `company_code`: champ dial table.
- `as CompanyCode`: **alias** (smiya jdida). Mn daba, l-3alam l-barrani kaychouf ghir `CompanyCode`.
- `,`: kol champ kayfr9o b virgule (ma3da l-akhir).
- `client` ma kandkhlouhch f view: **CDS view entity kat'gérer client automatique**. Ila zedtih, katji error.

```
      @ObjectModel.text.element: [ 'CompanyCodeName' ]
      @EndUserText.label: 'Company Code'
  key company_code as CompanyCode,
```
- **Element annotations** kaykounou **9bel** l-champ li kaykhoussouh.
- `@ObjectModel.text.element: [ 'CompanyCodeName' ]`: "l-**text** dial had key kayn f champ `CompanyCodeName`". Natija f l-report:
  - Bla annotation: `1000`
  - B annotation: `1000 ZRAP Demo GmbH` (wla ghir text, 3la 7sab `@UI.textArrangement`).
- Smiya l-champ katktbha b **alias** (`CompanyCodeName`), machi b smiya f table.

```
      @Semantics.text: true
      @EndUserText.label: 'Company Name'
      company_name as CompanyCodeName,
```
- `@Semantics.text: true`: kat9oul "had champ howa **text/description**" (machi code). Khass ykoun jouz m3a `text.element`.
- `@EndUserText.label`: label dial column f l-report (header).

```
      @EndUserText.label: 'Company Code Currency'
      currency     as CompanyCodeCurrency
```
- **Attribute** (Attribut): ma3louma zayda 3la dimension. F report, tqder tzid Country wla Currency ka column, wla t'filtri bihom.
- Akhir champ **bla virgule**.

---

## 5. Step 3: L-3 dimensions lokhrin

Nfs structure. Ghir l-farq:

### `ZHK_I_GLAccount`
```
      // A = Asset, L = Liability, E = Expense, R = Revenue
      @EndUserText.label: 'Account Class'
      account_class   as AccountClass
```
- `//` = **commentaire** f CDS (stmar wa7ed). Tqder ta tsta3mel `/* ... */` l bzaf d stour.
- `AccountClass` attribut: f l-mosta9bal tqder t'filtri "ghir Aufwandskonten" (`E`) f Plan/Ist.

### `ZHK_I_BusinessPartner`
- View wa7da l Debitoren w Kreditoren (`BusinessPartnerRole` = `C` wla `S`), b7al **Business Partner** f S/4HANA (BUT000 + roles).
- 3lach? (1) b7al S/4, (2) f l-Altersstruktur, column wa7da "Customer / Supplier", (3) code a9al.
- `C`/`S` (role f Stammdaten) ≠ `D`/`K` (account_type f Buchung).

### `ZHK_I_CostCenter`
- F S/4 7a9i9i, `I_CostCenter` 3ndha key mrakkab: `ControllingArea` + `CostCenter` + `ValidityEndDate` (Kostenstellen time-dependent). Hna sahhalnaha: key = CostCenter bou7do.
- `PersonResponsible` w `CostCenterCategory` = attributs.

---

## 6. Step 4: `ZHK_I_JournalEntryItem` stmar b stmar

```
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Journal Entry Item'
@ObjectModel.usageType: {
  serviceQuality: #A,
  sizeCategory: #L,
  dataClass: #TRANSACTIONAL
}
define view entity ZHK_I_JournalEntryItem
  as select from zhk_jrnl_item

  association [1..1] to ZHK_I_CompanyCode     as _CompanyCode on $projection.CompanyCode = _CompanyCode.CompanyCode
  association [0..1] to ZHK_I_GLAccount       as _GLAccount   on $projection.GLAccount = _GLAccount.GLAccount
  association [0..1] to ZHK_I_BusinessPartner as _Customer    on $projection.Customer = _Customer.BusinessPartner
  association [0..1] to ZHK_I_BusinessPartner as _Supplier    on $projection.Supplier = _Supplier.BusinessPartner
  association [0..1] to ZHK_I_CostCenter      as _CostCenter  on $projection.CostCenter = _CostCenter.CostCenter
{
  key company_code   as CompanyCode,
  ...
      _CompanyCode,
      _GLAccount,
      _Customer,
      _Supplier,
      _CostCenter
}
```

### 6.1 Structure dial view (3 blayss)

```
define view entity <smiya>
  as select from <source>          ← 1) mnin kanqraw
  association ... as _X on ...     ← 2) definitions dial associations (bin source w { )
{
  champs ...                       ← 3) select list: chnou kaykhrej
  _X                               ←    + exposure dial associations
}
where ...                          ← (optional) filter
group by ...                       ← (optional) aggregation
```

### 6.2 `@ObjectModel.usageType`
Kaywesf l-view l **performance** (documentation li kaysta3mlouha tools w developers):

| Sub-annotation | 9ima dialna | Ma3na | Options |
|---|---|---|---|
| `dataClass` | `#TRANSACTIONAL` | Bewegungsdaten (Buchungen) | `#MASTER` (Stammdaten), `#CUSTOMIZING`, `#ORGANIZATIONAL`, `#MIXED`, `#META` |
| `sizeCategory` | `#L` | Ch7al men ligne mtwa9e3a | `#S` < 1.000, `#M` < 100.000, `#L` < 10 mlyoun, `#XL` < 100 mlyoun, `#XXL` ktar |
| `serviceQuality` | `#A` | Qualité/performance | `#A` (basic, sri3a), `#B`, `#C` (m3a9da), `#D` (analytics thqila), `#X`, `#P` |

> F S/4, ACDOCA katwsel l mlayr dial lignes, donc `I_JournalEntryItem` 3ndha `#XXL`. Hna `#L` kafi.

### 6.3 Champs dial select list

| Champ f table | Alias f view | Smiya f SAP standard | 3lach had smiya |
|---|---|---|---|
| `company_code` | `CompanyCode` | `CompanyCode` | nfs SAP |
| `fiscal_year` | `FiscalYear` | `FiscalYear` | |
| `accounting_doc` | `AccountingDocument` | `AccountingDocument` | BELNR |
| `doc_item` | `AccountingDocumentItem` | `AccountingDocumentItem` | BUZEI |
| `posting_date` | `PostingDate` | `PostingDate` | BUDAT |
| `fiscal_period` | `FiscalPeriod` | `FiscalPeriod` | POPER |
| `gl_account` | `GLAccount` | `GLAccount` | RACCT |
| `account_type` | `FinancialAccountType` | `FinancialAccountType` | KOART |
| `customer` | `Customer` | `Customer` | KUNNR |
| `supplier` | `Supplier` | `Supplier` | LIFNR |
| `cost_center` | `CostCenter` | `CostCenter` | RCNTR |
| `debit_credit` | `DebitCreditCode` | `DebitCreditCode` | DRCRK |
| `amount` | `AmountInCompanyCodeCurrency` | `AmountInCompanyCodeCurrency` | HSL |
| `currency` | `CompanyCodeCurrency` | `CompanyCodeCurrency` | RHCUR |
| `net_due_date` | `NetDueDate` | `NetDueDate` | NETDT |
| `clearing_date` | `ClearingDate` | `ClearingDate` | AUGDT |
| `clearing_doc` | `ClearingAccountingDocument` | `ClearingAccountingDocument` | AUGBL |

**3lach nfs smiyat SAP?** Ila chi wa7ed khddam b S/4 chaf l-code dialk, ghadi yfhem direct. W ila bghiti mn ba3d tbeddel source l `I_JournalEntryItem` dial SAP (f S/4 7a9i9i), l-cubes dialk ghadi ykhdmo b chwiya d tbdil. Hadi **portfolio point** mzyan.

### 6.4 Amount w currency

```
      @Semantics.amount.currencyCode: 'CompanyCodeCurrency'
      amount         as AmountInCompanyCodeCurrency,
      currency       as CompanyCodeCurrency,
```
- F table, `amount` 3ndo reference l `currency` (`@Semantics.amount.currencyCode : 'zhk_jrnl_item.currency'`).
- F **view entity**, khass t3awed tgoulha: reference katkoun l **alias** dial champ currency f nfs view (`'CompanyCodeCurrency'`), machi l table.
- Bla had annotation: error "amount field without currency reference".
- **Mohim:** champ currency khass ykoun f select list. Ila 7iyditih, katji error.

---

## 7. Associations b tafsil

### 7.1 Syntax

```
association [0..1] to ZHK_I_BusinessPartner as _Customer on $projection.Customer = _Customer.BusinessPartner
│           │         │                      │            │
│           │         │                      │            └─ ON condition: kifach kanrbto
│           │         │                      └─ alias dial association (kaybda b _)
│           │         └─ target: l-view li kanrbto biha
│           └─ cardinality: ch7al men ligne f target
└─ keyword
```

### 7.2 `$projection`
- `$projection.Customer` = champ **`Customer` f select list dial had view** (b l-alias).
- Bla `$projection`, khass tkteb smiya dial table: `on zhk_jrnl_item.customer = _Customer.BusinessPartner`. Hadi ta khddama, walakin `$projection` as-ra7 w kat'b9a s7i7a ila bddelti table.
- **Charṭ:** l-champ li kat'3ayyet 3lih b `$projection` khass ykoun f select list.

### 7.3 Cardinality

| Cardinality | Ma3na | Mithal dialna |
|---|---|---|
| `[1..1]` | Dima wa7ed, exactement | `_CompanyCode`: kol Buchung 3ndha Buchungskreis |
| `[0..1]` | 0 wla 1 | `_CostCenter`, `_Customer`, `_Supplier`, `_GLAccount` |
| `[0..*]` wla `[*]` | 0 wla bzaf | Ex. Buchungskreis → kol Buchungen dialo (to-many) |
| `[1..*]` | 1 wla bzaf | Ex. Beleg → positions dialo |

**3lach mohim?**
1. **Optimizer**: HANA kay9der y7iyd JOIN li ma 3ndo ta ta2thir.
2. **To-many associations** (`*`) f path expression kay9der ykherrjo lignes mkerrin (duplicates). Dakchi 3lach CDS kay3tik warning ila sta3melti `[*]` f select list.
3. **Documentation**: li ghadi y9ra l-code kayfhem l-model.

### 7.4 Jouj associations l nfs target

```
  association [0..1] to ZHK_I_BusinessPartner as _Customer on $projection.Customer = _Customer.BusinessPartner
  association [0..1] to ZHK_I_BusinessPartner as _Supplier on $projection.Supplier = _Supplier.BusinessPartner
```
- Nfs view, walakin **jouj roles**: wa7da 3bar champ `Customer`, w l-okhra 3bar `Supplier`.
- Hadi 3adiya f SAP: ex. f Sales Order, `_SoldToParty` w `_ShipToParty` b jouj kaymchiw l `I_Customer`.

### 7.5 Exposure (f l-akhir dial select list)

```
      _CompanyCode,
      _GLAccount,
      _Customer,
      _Supplier,
      _CostCenter
```
- Kat"7ell" associations l l-3alam l-barrani. Views li kaybniw 3la had view (cube f Step 5) y9dro ysta3mlouhom: `_Customer.BusinessPartnerName`, wla y3awdo y'exposiwhom.
- Bla exposure: association kat'b9a **private** l had view.
- F Data Preview, "Follow Association" kaykhdem ghir 3la associations exposed.

### 7.6 Association vs JOIN

| | JOIN | Association |
|---|---|---|
| Imta kaytkhddem | **Dima** | Ghir mnin tsta3melha (path expression, follow, OData `$expand`) |
| Type | Li ktebti (INNER, LEFT OUTER...) | **LEFT OUTER** (par défaut f path expression) |
| Reuse | Ghir f had view | Tqder t'exposiha l views okhrin, RAP, OData |
| Lecture | SQL classique | Model semantic (b7al ERD) |

**Path expression** (f select list):
```
      _Customer.BusinessPartnerName as CustomerName,
```
- Kat'walli f SQL: `LEFT OUTER JOIN zhk_partner AS _Customer ON zhk_jrnl_item.customer = _Customer.partner`, w katjib `partner_name`.
- Tqder tmchi bzaf d mrat: `_Customer._Country.CountryName` (ila kanet association f `ZHK_I_BusinessPartner` l `I_Country`).

**3lach 7iydna `CustomerName` men basic view?** Basic view khassha tb9a **n9iya**: 1:1 m3a table + associations. Smiyat kayjiw men **dimensions** f cube / query (b `@ObjectModel.foreignKey.association` f Step 5). Ila zedti kol smiyat f basic view, kol `SELECT` ghadi ydir JOINs bla 7aja.

---

## 8. Syntax dial CDS: cheat sheet

| Syntax | Ma3na |
|---|---|
| `@Annotation: value` | Metadata |
| `@A: { b: x, c: y }` | Annotation structure (= `@A.b: x` + `@A.c: y`) |
| `[ #X, #Y ]` | Array |
| `#VALUE` | Enum value (9ima mn liste mo7adada) |
| `'text'` | String literal |
| `key` | Key element |
| `champ as Alias` | Alias |
| `$projection.Alias` | Champ f select list dial had view |
| `_Assoc.Champ` | Path expression |
| `//` w `/* */` | Commentaire |
| `,` | Fasila bin champs (ma3da l-akhir) |

**Shortcuts f ADT:**
| Shortcut | Chnou kaydir |
|---|---|
| Ctrl+S | Save |
| Ctrl+F3 | Activate |
| F8 | Data Preview |
| Ctrl+Space | Code completion (smiyat champs, annotations) |
| F2 | Info 3la element (ex. type dial champ) |
| F3 | Navigate l definition (ex. Ctrl+click 3la `ZHK_I_CompanyCode`) |
| Ctrl+Shift+F | Pretty printer (formatting) |
| Right-click > Open With > Dependency Analyzer | Chouf chkoun kaysta3mel chkoun |

---

## 9. Ghaltat li kayw93o bzaf

| Error | Sabab | 7al |
|---|---|---|
| "Field CLIENT ... not allowed" | Zedti `client` f view entity | 7iydo, CDS kat'gérer client automatique |
| "Amount ... has no currency reference" | Nsiti `@Semantics.amount.currencyCode` wla champ currency machi f view | Zid annotation + champ currency |
| "$projection.X unknown" | `X` machi f select list (wla alias ghalet) | Zid champ wla sla7 alias |
| "Key elements must be at the beginning" | Champ `key` mn ba3d champ 3adi | 7et keys f l-awel |
| "Entity ZHK_I_... does not exist" f association | Target view mazal ma t'activatch | Activi dimensions 9bel (dakchi 3lach Step 3 9bel Step 4) |
| Warning "authorizationCheck #CHECK without DCL" | Default kaytleb DCL | Sta3mel `#NOT_REQUIRED` (portfolio) wla dir DCL |

---

## 10. Glossaire

| Terme | Ma3na |
|---|---|
| CDS | Core Data Services: lugha l data models f SAP |
| View entity | Nou3 jdid dial CDS view (objet wa7ed, bla SQL view f DDIC) |
| VDM | Virtual Data Model: tabaqat views dial SAP (basic, composite, consumption) |
| Basic view | View 1:1 m3a table, smiyat semantic + associations |
| Dimension (Merkmal) | Champ li kanfer9o bih (chkoun, fin, imta) |
| Measure (Kennzahl) | Ra9m li kanjm3oh (ch7al) |
| Attribute | Ma3louma zayda 3la dimension (Country, City) |
| Annotation | Metadata 3la view wla champ (`@...`) |
| Entity annotation | Annotation 3la view kamla (9bel `define`) |
| Element annotation | Annotation 3la champ (9bel l-champ) |
| Alias | Smiya jdida l champ (`as ...`) |
| Association | Definition dial rabṭ m3a view okhra, kaytkhddem ghir mnin t7tajo |
| Cardinality | Ch7al men ligne f target (`[0..1]`, `[1..1]`, `[0..*]`) |
| `$projection` | Reference l champ f select list dial nfs view |
| Path expression | Sti3mal association: `_Assoc.Champ` |
| Exposure | Kharjan association f select list bach views okhrin ysta3mlouha |
| DCL | Data Control Language: Berechtigungen f CDS |
| Data Preview (F8) | Chouf natija dial view f ADT |

---

**Step jaya (Step 5):** awel **Cube**: `ZHK_I_OpenItemCube`. Ghadi nfiltriw offene Posten (D/K, bla Ausgleich), n7sbo **ch7al men nhar t'akhrou** (`dats_days_between`), nqssmohom l **Altersklassen** b `case`, w n3arfo **measures** b `@Aggregation.default: #SUM`.
