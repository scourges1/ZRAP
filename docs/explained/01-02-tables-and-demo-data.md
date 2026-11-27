# Char7 détaillé: Step 1 (Tables) w Step 2 (Demo data class)

Had l-fichier kaychr7 kol stmar dial l-code li dertih 7tta l-daba: chnou howa, chnou kaydir, w 3lach drnah hakka. L-mosttala7at t-technique b English/German, w l-char7 b Darija.

**Fihrist**
1. [L-idée dial l-projet f joj d stour](#1-lidée-dial-l-projet)
2. [Step 1: Tables](#2-step-1-tables)
   - [Annotations dial table](#21-annotations-li-l-fo9-dial-table)
   - [`define table` w l-champs](#22-define-table-w-l-champs)
   - [Built-in types (abap.char, abap.numc...)](#23-built-in-types)
   - [Key w `not null`](#24-key-w-not-null)
   - [Currency w `@Semantics.amount.currencyCode`](#25-curr-w-cuky)
   - [Table b table: chnou kat3ni kol champ](#26-table-b-table)
3. [Step 2: Class `ZCL_HK_FI_DEMO_DATA`](#3-step-2-class-zcl_hk_fi_demo_data)
   - [Structure dial class f ABAP](#31-structure-dial-class-f-abap)
   - [DEFINITION: PUBLIC SECTION](#32-public-section)
   - [DEFINITION: PRIVATE SECTION](#33-private-section)
   - [IMPLEMENTATION: method b method](#34-implementation-method-b-method)
4. [L-logique comptable dial demo data](#4-l-logique-comptable)
5. [Glossaire sghir](#5-glossaire)

---

## 1. L-idée dial l-projet

F S/4HANA, kol Buchung kat'tsejjel f **ACDOCA** (Universal Journal). Mn had l-data, l-companies kayb9iw y3erfou: chkoun mazal khasso ykhelles (offene Posten), ch7al men nhar t'akhar (Altersstruktur), w wach Kostenstellen kaykhrjou 3la l-Budget (Plan/Ist).

Hna ghadi nbniw nfs l-7aja b **CDS Analytics**: tables → views → cubes → queries. Step 1 w 2 homa l-asas: **fin kaykhzno l-data** (tables) w **data dial test** (demo class).

```
Step 1: Tables (ZHK_*)          ← l-persistence (DB)
Step 2: ZCL_HK_FI_DEMO_DATA     ← kat3emmer tables b Buchungen realistic
Step 3+: CDS views, cubes, queries, tests
```

---

## 2. Step 1: Tables

Ghadi nchr7o `ZHK_JRNL_ITEM` stmar b stmar, 7it hiya l-kbira w fiha kolchi. L-tables lokhrin kayt'bbe3o nfs l-qawa3id.

```abap
@EndUserText.label : 'Journal Entry Item, ACDOCA-like (demo)'
@AbapCatalog.enhancement.category : #NOT_EXTENSIBLE
@AbapCatalog.tableCategory : #TRANSPARENT
@AbapCatalog.deliveryClass : #A
@AbapCatalog.dataMaintenance : #RESTRICTED
define table zhk_jrnl_item {
  key client         : abap.clnt not null;
  ...
}
```

### 2.1 Annotations li l-fo9 dial table

Kol stmar kaybda b `@` smito **annotation**. Annotation hiya ma3louma zayda (metadata) li kat9oul l-système kifach yt3amel m3a l-objet. Machi code li kaytkhddem.

| Annotation | Chnou kat3ni | 3lach khtarina had l-9ima |
|---|---|---|
| `@EndUserText.label : '...'` | Description dial table (kat'ban f ADT w f SE11). | Bach ay wa7ed y3ref chnou fiha. |
| `@AbapCatalog.enhancement.category : #NOT_EXTENSIBLE` | Wach customers/partners y9edrou yzido champs b *Append Structure*. | `#NOT_EXTENSIBLE` = la. Hadi table dialna w ma bghina 7tta wa7ed yzid fiha. Options lokhrin: `#EXTENSIBLE_CHARACTER`, `#EXTENSIBLE_ANY`... |
| `@AbapCatalog.tableCategory : #TRANSPARENT` | Table "transparente" = kayna b nfs l-smiya w nfs l-champs f database (HANA). | F ABAP Cloud, ghir `#TRANSPARENT` li kayn. (Zman kanou *pool* w *cluster tables*.) |
| `@AbapCatalog.deliveryClass : #A` | **Delivery class**: chmen nou3 dial data. `A` = Application data (master w transaction data). | Buchungen w Stammdaten homa application data. `C` = Customizing, `L` = temporary... |
| `@AbapCatalog.dataMaintenance : #RESTRICTED` | Wach tqder tbeddel data b Data Preview / table maintenance. | `#RESTRICTED` = ghir 9raya (display). Data katdkhol ghir men l-code (class dialna). Hadi best practice. |

### 2.2 `define table` w l-champs

```abap
define table zhk_jrnl_item {
  key client : abap.clnt not null;
  posting_date : abap.dats;
}
```

- `define table zhk_jrnl_item`: smiya dial table. F ABAP Cloud, l-tables kaytktbo b had syntax (source code), machi b l-écran dial SE11. Smiya khassha tbda b `Z` wla `Y` (customer namespace), w max **16 caractère**.
- `{ ... }`: l-champs (fields) dial table.
- Kol champ: `smiya : type;` (b `;` f l-akhir).

### 2.3 Built-in types

F blast ma ndiro **data elements** (b7al `BUKRS`, `BELNR_D` f S/4), sta3melna **built-in types** direct. Hadi as-hal l-portfolio, walakin f projet 7a9i9i ghadi tcreé data elements bach ykoun 3ndek labels w F4-help.

| Type | Ma3na | Length f DB | Mithal f table dialna |
|---|---|---|---|
| `abap.clnt` | **Client** (Mandant), 3 caractères | 3 | `client` = `100` |
| `abap.char(n)` | Texte b length fixe *n* | n | `company_code : abap.char(4)` = `'1000'` |
| `abap.numc(n)` | **Numeric character**: ghir ar9am, b leading zeros | n | `fiscal_year : abap.numc(4)` = `'2026'`, `doc_item : abap.numc(3)` = `'001'` |
| `abap.dats` | Date f format `YYYYMMDD` | 8 | `posting_date` = `'20261127'` |
| `abap.curr(23,2)` | **Currency amount**: ra9m packed, 23 digit, 2 b3d l-fasila | 12 byte | `amount` = `12500.00` |
| `abap.cuky` | **Currency key** (EUR, USD...) | 5 | `currency` = `'EUR'` |

**3lach `numc` f `fiscal_year` w machi `int`?** 7it SAP dima kaykhzen l-3am w l-période b7al texte dial ar9am (`'2026'`, `'011'`). Hakka sorting w concatenation sahlin, w nfs l-format li f ACDOCA (`GJAHR`, `POPER`).

**3lach `fiscal_period : numc(3)`?** F SAP, l-période 3ndha 3 ar9am (`001`–`016`), 7it kaynin **Sonderperioden** 13–16 l Jahresabschluss.

### 2.4 Key w `not null`

```abap
  key client         : abap.clnt not null;
  key company_code   : abap.char(4) not null;
  key fiscal_year    : abap.numc(4) not null;
  key accounting_doc : abap.char(10) not null;
  key doc_item       : abap.numc(3) not null;
```

- `key`: had l-champs m3a ba3dhom homa **primary key**. Ma ymkench ykounou jouj lignes b nfs l-key.
- `not null`: l-key ma ykounch khawi f database. Kol key field khasso `not null`.
- **`client` dima l-awel**: SAP système fih bzaf d clients (100 = production, 200 = test...). Kol table "client-dependent" kat'bda b client bach data dial kol client tb9a m3zoula. F ABAP SQL, ma kat3tihch b ydik: l-système kayzido automatique (`WHERE client = sy-mandt`).
- **L-key dialna = Buchungskreis + Geschäftsjahr + Belegnummer + Position**. Hadi exactement logique dial BKPF/BSEG w ACDOCA (`RBUKRS`, `GJAHR`, `BELNR`, `DOCLN`): numéro dial Beleg unique ghir **dakhel** Buchungskreis w 3am.

### 2.5 CURR w CUKY

```abap
  @Semantics.amount.currencyCode : 'zhk_jrnl_item.currency'
  amount             : abap.curr(23,2);
  currency           : abap.cuky;
```

- Ra9m b7al `100` bou7do ma3ndo ta ma3na: 100 EUR? 100 JPY? Donc kol champ **CURR** khasso **reference** l champ **CUKY**.
- `@Semantics.amount.currencyCode : 'zhk_jrnl_item.currency'` = "l-currency dial `amount` kayna f champ `currency` f nfs table". Bla had l-annotation, l-activation kat3tik error.
- `curr(23,2)`: 23 digit f l-majmou3, 2 menhom decimals. B7al `HSL` f ACDOCA.
- **Amount signed**: f table dialna, Soll = **+**, Haben = **−**. Hakka `SUM(amount)` dial Beleg = 0, w `SUM` dial compte = solde. Hadi nfs l-mantiq dial ACDOCA (f BSEG l-9dim kan `WRBTR` dima positif + `SHKZG`). 7na khllina ta `debit_credit` (S/H) bach l-user ychoufo.

### 2.6 Table b table

#### `ZHK_JRNL_ITEM`: Journal Entry Item (b7al ACDOCA)

| Champ | Type | Ma3na (DE) | Equivalent f ACDOCA/BSEG | Char7 |
|---|---|---|---|---|
| `client` | clnt | Mandant | RCLNT | Client dial système |
| `company_code` | char(4) | Buchungskreis | RBUKRS | Charika (entité juridique) li dart l-Buchung. Dialna: `1000` |
| `fiscal_year` | numc(4) | Geschäftsjahr | GJAHR | 3am dial Buchung |
| `accounting_doc` | char(10) | Belegnummer | BELNR | Numéro dial Beleg |
| `doc_item` | numc(3) | Buchungszeile | BUZEI/DOCLN | Position dakhel Beleg (001, 002...) |
| `posting_date` | dats | Buchungsdatum | BUDAT | Nhar li t'sejjlat fih Buchung |
| `fiscal_period` | numc(3) | Buchungsperiode | POPER | Chhar dial Buchung (001–012) |
| `gl_account` | char(10) | Sachkonto | RACCT | Compte f Kontenplan |
| `account_type` | char(1) | Kontoart | KOART | `D` Debitor, `K` Kreditor, `S` Sachkonto |
| `customer` | char(10) | Debitor | KUNNR | 3amer ghir ila `account_type = D` |
| `supplier` | char(10) | Kreditor | LIFNR | 3amer ghir ila `account_type = K` |
| `cost_center` | char(10) | Kostenstelle | RCNTR | 3amer ghir f Aufwand-Buchungen |
| `debit_credit` | char(1) | Soll/Haben-Kennzeichen | DRCRK/SHKZG | `S` Soll, `H` Haben |
| `amount` | curr(23,2) | Betrag in Hauswährung | HSL | Signed: Soll +, Haben − |
| `currency` | cuky | Hauswährung | RHCUR | `EUR` |
| `net_due_date` | dats | Nettofälligkeit | NETDT | Nhar li khass ytkhelles fih. Mohim l Altersstruktur |
| `clearing_date` | dats | Ausgleichsdatum | AUGDT | Khawi = **offener Posten**. 3amer = **ausgeglichen** |
| `clearing_doc` | char(10) | Ausgleichsbeleg | AUGBL | Numéro dial Zahlung li khelsat l-poste |

> **Mohim:** offene Posten = positions dial D/K li `clearing_date` dialhom khawi. Hadi l-9a3ida li ghadi nbniw 3liha `ZHK_I_OpenItemCube` f Step 5.

#### `ZHK_COMPCODE`: Buchungskreis (b7al T001)

| Champ | Char7 |
|---|---|
| `company_code` (key) | `1000` |
| `company_name` | Smiya dial charika: `ZRAP Demo GmbH` |
| `country` | Bled (`DE`) |
| `currency` | **Hauswährung** dial Buchungskreis (`EUR`). Kol Buchungen f had Buchungskreis kaykounou b had l-currency. |

#### `ZHK_GLACCOUNT`: Sachkonten (b7al SKA1/SKAT)

| Champ | Char7 |
|---|---|
| `gl_account` (key) | Numéro dial compte, 10 ar9am b leading zeros (`0000140000`), b7al f SAP |
| `gl_account_name` | Smiya (`Trade Receivables (Forderungen LuL)`) |
| `account_class` | Nou3: `A` Aktiva (Asset), `L` Passiva (Liability), `E` Aufwand (Expense), `R` Ertrag (Revenue) |

#### `ZHK_PARTNER`: Debitoren w Kreditoren (b7al KNA1/LFA1, wla Business Partner f S/4)

| Champ | Char7 |
|---|---|
| `partner` (key) | `C001`… (customers), `S001`… (suppliers) |
| `partner_role` | `C` Customer (Debitor), `S` Supplier (Kreditor) |
| `partner_name`, `country`, `city` | Stammdaten 3adiyin |

F S/4HANA, Debitor w Kreditor kaykounou **Business Partner** wa7ed b roles mkhtalfin. Dakchi 3lach drna table wa7da b `partner_role`.

#### `ZHK_COSTCENTER`: Kostenstellen (b7al CSKS/CSKT)

| Champ | Char7 |
|---|---|
| `cost_center` (key) | `CC1000`… |
| `cost_center_name` | `Verwaltung`, `Vertrieb`, `Produktion`, `IT` |
| `responsible` | Verantwortlicher (li kaytsewwel 3la l-budget) |
| `category` | Kostenstellenart: `A` Verwaltung, `S` Vertrieb, `P` Produktion, `I` IT |

#### `ZHK_CC_PLAN`: Plan dial Kostenstellen (b7al Plandaten f COSP/ACDOCP)

| Champ | Char7 |
|---|---|
| Key: `company_code`, `fiscal_year`, `fiscal_period`, `cost_center`, `gl_account` | Plan l kol Kostenstelle × Kostenart (Sachkonto) × période |
| `plan_amount` | Budget dial dik l-période |
| `currency` | `EUR` |

F Step 6, ghadi njm3o `ZHK_JRNL_ITEM` (Ist) m3a `ZHK_CC_PLAN` (Plan) f **union**, w nbniw Plan/Ist-Vergleich.

---

## 3. Step 2: Class `ZCL_HK_FI_DEMO_DATA`

### 3.1 Structure dial class f ABAP

Kol class f ABAP 3ndha jouj blayss:

```abap
CLASS zcl_... DEFINITION ...      " 1) DEFINITION: chnou kayn (attributes, methods, types)
  PUBLIC SECTION.                 "    li kaychoufouh l-3alam kollo
  PROTECTED SECTION.              "    l class w subclasses
  PRIVATE SECTION.                "    ghir l class rasha
ENDCLASS.

CLASS zcl_... IMPLEMENTATION.     " 2) IMPLEMENTATION: l-code dial kol method
  METHOD ...
  ENDMETHOD.
ENDCLASS.
```

```abap
CLASS zcl_hk_fi_demo_data DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.
```
- `PUBLIC`: global class, ay objet akhor f système y9der ysta3melha.
- `FINAL`: ma ymkench t'hériti menha (ma kaynach subclass). Best practice ila ma 7tajtich inheritance.
- `CREATE PUBLIC`: ay wa7ed y9der ydir `NEW zcl_hk_fi_demo_data( )`.

### 3.2 PUBLIC SECTION

```abap
    INTERFACES if_oo_adt_classrun.
```
- **Interface** = "contrat": l-class kat'wa3ed bli ghadi tktb method `if_oo_adt_classrun~main`.
- `if_oo_adt_classrun` hiya interface dial SAP li kat3tik **F9** f ADT: l-système kaydir instance dial class w kay3eyyet 3la `main`. Output kaytla3 f **Console**. F ABAP Cloud ma kaynch SE38/reports, donc hadi hiya tari9a bach tkhddem code b ydik.

```abap
    TYPES tt_company_codes TYPE STANDARD TABLE OF zhk_compcode WITH EMPTY KEY.
    ...
    TYPES tt_journal_items TYPE STANDARD TABLE OF zhk_jrnl_item WITH EMPTY KEY.
```
- `TYPES`: kancreéw **type** jdid (machi variable).
- `tt_` = prefix l **table type** (convention).
- `STANDARD TABLE OF zhk_jrnl_item`: internal table (table f l-mémoire), kol ligne 3ndha structure dial table `ZHK_JRNL_ITEM`.
- `WITH EMPTY KEY`: had internal table ma3ndhach key. Mzyana l-tables li ghir kan3emmrouhom w kandiro `INSERT` biha.

```abap
    CONSTANTS c_company_code TYPE zhk_jrnl_item-company_code VALUE '1000'.
    CONSTANTS c_currency     TYPE zhk_jrnl_item-currency VALUE 'EUR'.
```
- `CONSTANTS`: 9ima ma kat'tbeddelch.
- `TYPE zhk_jrnl_item-company_code`: type dial constant = type dial champ f table (`char(4)`). Hakka ila bddelti table, constant kayt'bbe3.
- 3lach constants? Bach ma nkteboch `'1000'` w `'EUR'` f 20 blassa (no "magic values").

```abap
    CONSTANTS:
      BEGIN OF c_gl,
        receivables TYPE zhk_jrnl_item-gl_account VALUE '0000140000',
        payables    TYPE zhk_jrnl_item-gl_account VALUE '0000160000',
        bank        TYPE zhk_jrnl_item-gl_account VALUE '0000180000',
        office      TYPE zhk_jrnl_item-gl_account VALUE '0000610000',
        rent        TYPE zhk_jrnl_item-gl_account VALUE '0000620000',
        travel      TYPE zhk_jrnl_item-gl_account VALUE '0000630000',
        it_services TYPE zhk_jrnl_item-gl_account VALUE '0000640000',
        revenue     TYPE zhk_jrnl_item-gl_account VALUE '0000800000',
      END OF c_gl.
```
- **Constant structure**: groupe dial constants. Kansta3mlouhom b `c_gl-receivables`, `c_gl-bank`... Hakka l-code kayt9ra b7al l-fr/de: "Forderungen", "Bank".
- L-ar9am kayshbho l **Kontenplan** (14xxxx Forderungen, 16xxxx Verbindlichkeiten, 6xxxxx Aufwand, 8xxxxx Erlöse).

```abap
    CONSTANTS:
      BEGIN OF c_account_type,
        customer TYPE zhk_jrnl_item-account_type VALUE 'D',
        supplier TYPE zhk_jrnl_item-account_type VALUE 'K',
        gl       TYPE zhk_jrnl_item-account_type VALUE 'S',
      END OF c_account_type.
```
- Nfs l-fikra: `c_account_type-customer` = `'D'` (Debitor), `-supplier` = `'K'` (Kreditor), `-gl` = `'S'` (Sachkonto).

```abap
    METHODS constructor
      IMPORTING iv_key_date TYPE d OPTIONAL.
```
- `constructor`: method khassa kat'tkhddem automatique mnin kaytcreé l-objet (`NEW`).
- `IMPORTING iv_key_date TYPE d OPTIONAL`: parameter **optional** dial date ("lyoum"). 3lach? F l-unit tests, kan3tiwha date fixe (`'20261127'`) bach l-résultat ykoun dima nfso. F F9, ma kan3tiwhach, w kanakhdo date dial système.
- **Naming:** `iv_` = importing value, `rv_` = returning value, `rt_` = returning table, `lv_` = local variable, `ls_` = local structure, `lt_` = local table, `mv_`/`mt_` = member (attribute) variable/table.

```abap
    METHODS get_company_codes RETURNING VALUE(rt_result) TYPE tt_company_codes.
    ...
    METHODS get_plan_values   RETURNING VALUE(rt_result) TYPE tt_plan_values.
```
- Methods **functional**: kayrj3o 9ima (`RETURNING VALUE(...)`). Tqder tsta3melhom f expression: `DATA(lt) = get_partners( )`.
- 3lach `PUBLIC`? Bach l-unit tests y9dro y3eytou 3lihom w ychekiw data **bla** ma nktbo f database.

### 3.3 PRIVATE SECTION

```abap
    TYPES:
      BEGIN OF ty_line,
        gl_account   TYPE zhk_jrnl_item-gl_account,
        account_type TYPE zhk_jrnl_item-account_type,
        customer     TYPE zhk_jrnl_item-customer,
        supplier     TYPE zhk_jrnl_item-supplier,
        cost_center  TYPE zhk_jrnl_item-cost_center,
        amount       TYPE zhk_jrnl_item-amount,
        net_due_date TYPE zhk_jrnl_item-net_due_date,
      END OF ty_line,
      tt_lines TYPE STANDARD TABLE OF ty_line WITH EMPTY KEY.
```
- `ty_line`: structure dial **position** wa7da (ghir l-champs li kaytbeddlo men position l position). L-champs l-mochtarakin (Buchungskreis, date, numéro...) kay3emmerhom `add_document`.
- `tt_lines`: table dial positions = Beleg kamel.

```abap
    TYPES:
      BEGIN OF ty_invoice,
        partner     TYPE zhk_jrnl_item-customer,
        amount      TYPE zhk_jrnl_item-amount,
        due_in_days TYPE i,
        paid        TYPE abap_bool,
        gl_account  TYPE zhk_jrnl_item-gl_account,
        cost_center TYPE zhk_jrnl_item-cost_center,
      END OF ty_invoice,
      tt_invoices TYPE STANDARD TABLE OF ty_invoice WITH EMPTY KEY.
```
- Wsf dial Rechnung: l-partner, Betrag, **ch7al men nhar b9at l Fälligkeit** (`due_in_days`), w wach t'khelsat (`paid`).
- `TYPE i` = integer. `due_in_days = -40` = Fälligkeit kant 9bel 40 yom (überfällig). `+20` = ba9i 20 yom.
- `abap_bool`: `abap_true` (`'X'`) wla `abap_false` (`' '`). ABAP ma3ndoch boolean 7a9i9i, hadi hiya l-convention.
- `gl_account`, `cost_center`: ghir l Eingangsrechnungen (Aufwand 3la ina Kostenstelle).

```abap
    TYPES:
      BEGIN OF ty_cost_base,
        cost_center TYPE zhk_jrnl_item-cost_center,
        gl_account  TYPE zhk_jrnl_item-gl_account,
        amount      TYPE zhk_jrnl_item-amount,
      END OF ty_cost_base,
```
- **Budget chhri** l kol Kostenstelle × Kostenart. Kansta3mlouh l jouj: Plan (kif howa) w Ist (± chwiya).

```abap
    DATA mv_key_date    TYPE d.
    DATA mv_doc_counter TYPE i.
    DATA mt_items       TYPE tt_journal_items.
```
- **Attributes** dial l-objet (instance variables):
  - `mv_key_date`: "lyoum" (Stichtag).
  - `mv_doc_counter`: compteur bach kol Beleg yakhod numéro jdid (1, 2, 3...). B7al **Nummernkreis**.
  - `mt_items`: kol positions li tsn3o. Methods `add_*` kayzido fiha.

```abap
    METHODS add_document
      IMPORTING iv_posting_date  TYPE d
                it_lines         TYPE tt_lines
      RETURNING VALUE(rv_doc_no) TYPE zhk_jrnl_item-accounting_doc.
```
- Kat'posti Beleg (b positions dialo) w katrj3 numéro dial Beleg. Ghadi n7tajouh f `clear_items`.

```abap
    METHODS clear_items
      IMPORTING iv_invoice_doc   TYPE zhk_jrnl_item-accounting_doc
                iv_payment_doc   TYPE zhk_jrnl_item-accounting_doc
                iv_clearing_date TYPE d.
```
- Kat'ausgleichi Rechnung b Zahlung.

```abap
    METHODS first_day_of_period
      IMPORTING iv_period      TYPE i
      RETURNING VALUE(rv_date) TYPE d.
```
- Mn période (ex. `3`) kat3tik awel nhar f chhar: `20260301`.

### 3.4 IMPLEMENTATION: method b method

#### `constructor`

```abap
  METHOD constructor.
    mv_key_date = COND #( WHEN iv_key_date IS INITIAL
                          THEN cl_abap_context_info=>get_system_date( )
                          ELSE iv_key_date ).
  ENDMETHOD.
```
- `COND #( WHEN ... THEN ... ELSE ... )`: **conditional expression**, b7al `IF` walakin kayrj3 9ima. `#` = "type dial target" (hna `d`).
- `IS INITIAL`: wach l-variable khawya (date initial = `00000000`).
- `cl_abap_context_info=>get_system_date( )`: **released API** dial SAP li katrj3 date dial lyoum. F ABAP Cloud, `sy-datum` ma mzyanch (deprecated f Cloud), kansta3mlo had API.
- `=>` = static method. `->` = instance method.

#### `if_oo_adt_classrun~main`

```abap
  METHOD if_oo_adt_classrun~main.
```
- `~` kayfre9 bin smiya dial interface w smiya dial method: "method `main` dial interface `if_oo_adt_classrun`". Hadi li kat'tkhddem f F9. Parameter `out` kay3tik `out->write( )` bach tkteb f Console.

```abap
    DATA(lt_company_codes) = get_company_codes( ).
    ...
    DATA(lt_plan_values)   = get_plan_values( ).
```
- `DATA(...)` = **inline declaration**: kat-déclari variable f nfs stmar, w l-type kayt'7ded men l-résultat. Bla `DATA lt_... TYPE ...` f l-fo9.
- Hna kanwejdo kolchi f l-mémoire **9bel** ma nmessou database.

```abap
    DELETE FROM zhk_compcode.                             "#EC CI_NOWHERE
    ...
```
- `DELETE FROM table` bla `WHERE` = ms7 kol lignes (dial client dialk).
- `"#EC CI_NOWHERE` = **pseudo comment** li kay9oul l Code Inspector (ATC): "3arf bli ma kaynch WHERE, w hadchi maqsoud". Bla bih, ATC kay3tik warning.
- 3lach nms7o? Bach F9 tkhddem ch7al ma bghiti, w kol mra kat3tik data n9iya relative l lyoum.

```abap
    INSERT zhk_compcode   FROM TABLE @lt_company_codes.
    ...
    COMMIT WORK.
```
- `INSERT dbtab FROM TABLE @itab`: kaydkhel kol lignes dial internal table f database. `@` = **host variable** (variable dial ABAP dakhel SQL). F ABAP SQL l-jdid, `@` obligatoire.
- `COMMIT WORK`: kaysejjel l-changements f DB b chkel nihā'i (LUW kaysali).

```abap
    out->write( |Demo data created (key date { mv_key_date DATE = ISO }):| ).
    out->write( |  { lines( lt_company_codes ) } company codes| ).
```
- `|...|` = **string template**. Dakhel `{ }` kat7et expression.
- `DATE = ISO`: kat'formati date b7al `2026-11-27`.
- `lines( itab )`: ch7al men ligne f internal table.

#### `get_company_codes`, `get_gl_accounts`, `get_partners`, `get_cost_centers`

```abap
  METHOD get_company_codes.
    rt_result = VALUE #( ( company_code = c_company_code
                           company_name = 'ZRAP Demo GmbH'
                           country      = 'DE'
                           currency     = c_currency ) ).
  ENDMETHOD.
```
- `VALUE #( ( ... ) ( ... ) )` = **constructor expression** bach t3emmer internal table:
  - L-9aws l-kharji `VALUE #( ... )` = table.
  - Kol `( champ = 9ima ... )` dakhel = ligne wa7da.
- `client` ma 3emmernahch: ABAP SQL kay3emmro automatique f `INSERT`.
- `get_gl_accounts`, `get_partners`, `get_cost_centers` kaydiro nfs l-7aja (Stammdaten).

#### `get_journal_items`

```abap
  METHOD get_journal_items.
    CLEAR: mv_doc_counter, mt_items.
    add_customer_invoices( ).
    add_supplier_invoices( ).
    add_monthly_costs( ).
    rt_result = mt_items.
  ENDMETHOD.
```
- `CLEAR`: kayrej3 variables l 9ima initial (counter = 0, table khawya). Hakka ila 3eyyetti 3liha jouj mrat, ma kaytkerrerch data.
- 3 methods kayzido Belege f `mt_items`, w f l-akhir kanrj3ouha.

#### `get_plan_values`

```abap
  METHOD get_plan_values.
    DATA(lv_year) = CONV zhk_cc_plan-fiscal_year( mv_key_date(4) ).

    LOOP AT get_cost_base( ) INTO DATA(ls_base).
      DO 12 TIMES.
        APPEND VALUE #( company_code  = c_company_code
                        fiscal_year   = lv_year
                        fiscal_period = sy-index
                        ...
                        plan_amount   = ls_base-amount
                        currency      = c_currency ) TO rt_result.
      ENDDO.
    ENDLOOP.
  ENDMETHOD.
```
- `mv_key_date(4)`: **offset/length**: awel 4 caractères men date `20261127` → `2026`.
- `CONV type( ... )`: **conversion** l type mo3ayyan (hna `numc(4)`).
- `LOOP AT ... INTO DATA(ls_base)`: kandouro 3la kol ligne dial budget.
- `DO 12 TIMES`: 12 chhar. `sy-index` = ra9m dial tour (1..12) → période `001`..`012`.
- `APPEND VALUE #( ... ) TO rt_result`: kanzido ligne jdida.
- Résultat: 8 lignes budget × 12 chhar = **96 plan values**.

#### `get_cost_base`

```abap
      ( cost_center = 'CC1000' gl_account = c_gl-office amount = '1200.00' )
```
- Budget chhri: Verwaltung kat'sref 1.200 € f Bürobedarf w 4.000 € f Miete... 
- `'1200.00'`: texte literal li ABAP kay7ewlo l CURR automatique.

#### `add_customer_invoices` (Ausgangsrechnungen + Zahlungseingänge)

```abap
    DATA(lt_invoices) = VALUE tt_invoices(
      ( partner = 'C001' amount = '12500.00' due_in_days = 20   paid = abap_false )
      ( partner = 'C001' amount = '8300.00'  due_in_days = -15  paid = abap_false )
      ( partner = 'C001' amount = '4100.00'  due_in_days = -40  paid = abap_true )
      ...
```
- 11 Rechnungen. `due_in_days` mkhtalfin bach kol bucket dial Altersstruktur fih chi 7aja:
  - `> 0` w `0` → **nicht fällig**
  - `-15`, `-25` → **1–30 Tage**
  - `-40`, `-50` → **31–60** (walakin homa paid, donc ma ghadich yban)
  - `-70` → **61–90**
  - `-95`, `-120` → **> 90 Tage**
- `paid = abap_true` → ghadi ndiro Zahlung w Ausgleich.

```abap
    LOOP AT lt_invoices INTO DATA(ls_invoice).
      DATA(lv_due_date)     = CONV d( mv_key_date + ls_invoice-due_in_days ).
```
- **Date arithmetic**: f ABAP, `date + integer` = date + n yom. `20261127 + 20` = `20261217`.

```abap
      DATA(lv_posting_date) = CONV d( lv_due_date - 30 ).
      IF lv_posting_date > mv_key_date.
        lv_posting_date = mv_key_date.
      ENDIF.
```
- **Zahlungsbedingung: 30 Tage netto** → Buchungsdatum = Fälligkeit − 30.
- `IF`: ila Buchungsdatum ja f l-mosta9bal (ex. Fälligkeit +45 → Buchung +15), kanrj3oh l lyoum. Ma ymkench tposti Beleg f ghedda.

```abap
      DATA(lv_invoice_doc) = add_document(
        iv_posting_date = lv_posting_date
        it_lines        = VALUE #(
          ( gl_account   = c_gl-receivables
            account_type = c_account_type-customer
            customer     = ls_invoice-partner
            amount       = ls_invoice-amount
            net_due_date = lv_due_date )
          ( gl_account   = c_gl-revenue
            account_type = c_account_type-gl
            amount       = - ls_invoice-amount ) ) ).
```
- **Buchungssatz:** `Forderungen (D) 12.500 an Umsatzerlöse 12.500`
  - Position 1: compte Forderungen, `account_type = D`, Kunde, **+12.500** (Soll), b Fälligkeit.
  - Position 2: compte Erlöse, `account_type = S`, **−12.500** (Haben).
- `- ls_invoice-amount`: signe moins (Haben).
- (F l-wa9i3, kayna ta Umsatzsteuer. Hna 7yednaha bach l-mithal yb9a sahl.)

```abap
      IF ls_invoice-paid = abap_true.
        DATA(lv_payment_date) = CONV d( lv_due_date - 2 ).
        DATA(lv_payment_doc) = add_document(
          iv_posting_date = lv_payment_date
          it_lines        = VALUE #(
            ( gl_account   = c_gl-bank
              account_type = c_account_type-gl
              amount       = ls_invoice-amount )
            ( gl_account   = c_gl-receivables
              account_type = c_account_type-customer
              customer     = ls_invoice-partner
              amount       = - ls_invoice-amount
              net_due_date = lv_payment_date ) ) ).
```
- Kunde khelles 2 yam 9bel Fälligkeit.
- **Buchungssatz:** `Bank 4.100 an Forderungen (D) 4.100`
  - Bank kat'zid (Aktivkonto → Soll +).
  - Forderung kat'n9es (Aktivkonto → Haben −).
- Hadi hiya jawab dial soual: Bank w Forderungen jouj **Aktivkonten**. Flous dkhlat l Bank (Zugang → Soll), w l-Forderung t'msa7at (Abgang → Haben).

```abap
        clear_items( iv_invoice_doc   = lv_invoice_doc
                     iv_payment_doc   = lv_payment_doc
                     iv_clearing_date = lv_payment_date ).
```
- **Ausgleich**: kanrbto Rechnung b Zahlung (b7al F-32 / Zahlungseingang mit Ausgleich).

#### `add_supplier_invoices` (Eingangsrechnungen + Zahlungsausgänge)

Nfs structure, walakin b l-3aks:
- **Rechnung:** `Aufwand (S) + Kostenstelle an Verbindlichkeiten (K)`
  - Position 1: compte Aufwand (ex. Miete), `cost_center = CC3000`, **+** (Soll).
  - Position 2: Verbindlichkeiten, `account_type = K`, Lieferant, **−** (Haben), b Fälligkeit.
- **Zahlung:** `Verbindlichkeiten (K) an Bank`
  - Verbindlichkeit kat'n9es (Passivkonto → Soll +).
  - Bank kat'n9es (Aktivkonto → Haben −).
- Hadi Kreditoren-OP katkoun **négative** f amount (Haben). F l-query, ghadi tchouf Kreditoren b signe −.

#### `add_monthly_costs` (Ist-Kosten chhriya)

```abap
    DATA(lv_current_period) = CONV i( mv_key_date+4(2) ).
```
- `mv_key_date+4(2)`: men position 4, 2 caractères: `20261127` → `11` (chhar). `+4` = offset, `(2)` = length.

```abap
    DO lv_current_period TIMES.
      DATA(lv_period) = sy-index.
      LOOP AT lt_cost_base INTO DATA(ls_base).
        DATA(lv_factor) = 90 + ( lv_period * 7 + sy-tabix * 3 ) MOD 26.
        DATA(lv_amount) = CONV zhk_jrnl_item-amount( ls_base-amount * lv_factor / 100 ).
```
- L kol chhar men 1 l chhar dial lyoum, w l kol ligne dial budget.
- `sy-tabix` = index dial ligne f `LOOP`.
- `MOD 26` = l-ba9i dial l-9isma 3la 26 → 0..25. Donc `lv_factor` = **90..115** (%).
- `lv_amount` = budget × factor / 100 → Ist bin **−10% w +15%** men Plan. Hadi formule "pseudo-random" walakin **déterministe**: kol mra nfs l-ar9am, w hadchi mohim l tests.

```abap
        add_document(
          iv_posting_date = first_day_of_period( lv_period )
          it_lines        = VALUE #(
            ( gl_account   = ls_base-gl_account
              account_type = c_account_type-gl
              cost_center  = ls_base-cost_center
              amount       = lv_amount )
            ( gl_account   = c_gl-bank
              account_type = c_account_type-gl
              amount       = - lv_amount ) ) ).
```
- **Buchungssatz:** `Aufwand + Kostenstelle an Bank` (direkte Zahlung, bla Kreditor).
- Ma kanst3mloch résultat dial `add_document` hna (numéro dial Beleg ma m7tajinouch).

#### `add_document` (l-qalb dial class)

```abap
  METHOD add_document.
    mv_doc_counter += 1.
    rv_doc_no = |{ mv_doc_counter WIDTH = 10 ALIGN = RIGHT PAD = '0' }|.
```
- `+= 1`: zid 1 (b7al `mv_doc_counter = mv_doc_counter + 1`).
- String template b formatting: `WIDTH = 10` (10 caractères), `ALIGN = RIGHT`, `PAD = '0'` → `7` kaywelli `0000000007`. B7al Belegnummer f SAP.

```abap
    LOOP AT it_lines INTO DATA(ls_line).
      APPEND VALUE #( company_code   = c_company_code
                      fiscal_year    = iv_posting_date(4)
                      accounting_doc = rv_doc_no
                      doc_item       = sy-tabix
                      posting_date   = iv_posting_date
                      fiscal_period  = iv_posting_date+4(2)
                      ...
                      debit_credit   = COND #( WHEN ls_line-amount >= 0 THEN 'S' ELSE 'H' )
                      amount         = ls_line-amount
                      currency       = c_currency
                      net_due_date   = ls_line-net_due_date ) TO mt_items.
    ENDLOOP.
```
- L kol position f Beleg, kanzido ligne f `mt_items` b:
  - champs mochtarakin (Buchungskreis, 3am, numéro, date, période, currency),
  - champs dial position (compte, partner, Kostenstelle, Betrag).
- `fiscal_year = iv_posting_date(4)` → `2026`.
- `fiscal_period = iv_posting_date+4(2)` → `11` → `numc(3)` kaywelli `011`. (Hna Geschäftsjahr = Kalenderjahr.)
- `doc_item = sy-tabix` → 1, 2, ... → `001`, `002`.
- `debit_credit`: ila amount ≥ 0 → `S` (Soll), sinon `H` (Haben). Donc Soll/Haben dima mtab9in m3a signe.

#### `clear_items`

```abap
  METHOD clear_items.
    LOOP AT mt_items ASSIGNING FIELD-SYMBOL(<ls_item>)
         WHERE ( accounting_doc = iv_invoice_doc OR accounting_doc = iv_payment_doc )
           AND ( account_type = c_account_type-customer OR account_type = c_account_type-supplier ).
      <ls_item>-clearing_date = iv_clearing_date.
      <ls_item>-clearing_doc  = iv_payment_doc.
    ENDLOOP.
  ENDMETHOD.
```
- `ASSIGNING FIELD-SYMBOL(<ls_item>)`: **field symbol** = pointer 3la ligne f table. Ila bddelti `<ls_item>-...`, rak katbeddel **direct** f `mt_items` (bla `MODIFY`). Hadi as-ra3 men `INTO`.
- `WHERE`: ghir positions dial Rechnung w Zahlung, w ghir D/K (machi Bank wla Erlöse; Sachkonten hna ma kay'ausgleichawch).
- Kan3emmro `clearing_date` w `clearing_doc` → jouj positions walaw **ausgeglichen** (offen = la).

#### `first_day_of_period`

```abap
  METHOD first_day_of_period.
    rv_date = |{ mv_key_date(4) }{ iv_period WIDTH = 2 ALIGN = RIGHT PAD = '0' }01|.
  ENDMETHOD.
```
- Kanbniw date b texte: `2026` + `03` + `01` → `20260301`.
- 3lach nhar 01? Bach Buchung dial chhar dial lyoum ma tkounch f l-mosta9bal.

---

## 4. L-logique comptable

| Ma3amala | Buchungssatz | account_type | Signe |
|---|---|---|---|
| Ausgangsrechnung | Forderungen **an** Umsatzerlöse | D / S | + / − |
| Zahlungseingang | Bank **an** Forderungen | S / D | + / − |
| Eingangsrechnung | Aufwand (Kostenstelle) **an** Verbindlichkeiten | S / K | + / − |
| Zahlungsausgang | Verbindlichkeiten **an** Bank | K / S | + / − |
| Direkte Kosten | Aufwand (Kostenstelle) **an** Bank | S / S | + / − |

**3 9awa3id li l-unit tests kaychekiwhom:**
1. Kol Beleg: `SUM(amount) = 0` (Soll = Haben).
2. `debit_credit` dima mtab9 m3a signe.
3. Ma kaynch Buchungsdatum f l-mosta9bal, w kol D/K position 3ndha Fälligkeit.

**Résultat dial F9 (l 27.11.2026):**
- 11 Ausgangsrechnungen × 2 = 22 positions + 2 Zahlungen × 2 = 4
- 7 Eingangsrechnungen × 2 = 14 + 1 Zahlung × 2 = 2
- 11 chhar × 8 budget lines × 2 = 176
- **Total = 218 journal entry items**, w **96 plan values**.

---

## 5. Glossaire

| Terme | Ma3na |
|---|---|
| Annotation (`@...`) | Metadata 3la objet, kat9oul l système kifach yt3amel m3ah |
| Built-in type | Type dial ABAP direct (`abap.char(10)`), bla data element |
| Data element | Type semantic f DDIC b labels w documentation (b7al `BUKRS`) |
| Internal table | Table f l-mémoire dial programme (machi f DB) |
| Structure | Ligne wa7da b bzaf d champs |
| Inline declaration `DATA(...)` | Déclaration dial variable f nfs stmar li kat3emmerha |
| Constructor expression (`VALUE`, `COND`, `CONV`) | Expressions li kat3emmer/katrj3 9ima f stmar wa7ed |
| Field symbol `<...>` | Pointer 3la data f l-mémoire |
| String template `\|...\|` | Texte fih expressions `{ }` |
| Released API | Classes/views dial SAP li msmo7 tsta3melhom f ABAP Cloud |
| Offener Posten (OP) | Position D/K mazal ma t'ausgleichatch |
| Ausgleich | Rbet Rechnung b Zahlung (clearing) |
| Altersstruktur (Aging) | Taqsim OP 3la 7sab ch7al men nhar t'akhrou |
| Plan/Ist-Vergleich | Mqarna bin Budget w Kosten l-7a9i9iyin |

---

**Step jaya (Step 3):** awel CDS view: `ZHK_I_JournalEntryItem`. Ghadi ntbeddlo smiyat technique b smiyat semantic (`company_code` → `CompanyCode`) w nzido **associations** l Stammdaten.
