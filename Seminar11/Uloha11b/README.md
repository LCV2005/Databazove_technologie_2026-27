# AmazonBooks ELT — Uloha 11b

Projekt načíta päť CSV súborov do PostgreSQL Bronze vrstvy, dbt ich vyčistí v Silver vrstve a vytvorí dimenzionálny Star model v Gold vrstve. Súčasťou sú SCD Type 2 snapshot používateľov, testy, tri SQL reporty, ERD a PNG vizualizácie.

## Obsah

- `data/raw/amazonbooks/` — zdrojových päť CSV súborov.
- `ingestion/01_create_bronze.sql` — vytvorenie databázy/tabuliek a načítanie cez `\copy`.
- `models/staging/` — čistenie, deduplikácia, pretypovanie a kontrola zdrojov.
- `snapshots/snap_users.sql` — SCD Type 2 história demografických zmien používateľa.
- `models/marts/` — dimenzie a faktová tabuľka hodnotení.
- `models/reporting/` — agregované tabuľky pre vizualizácie.
- `erd/amazonbooks_star.png` — ERD Gold modelu.
- `reporting/charts/` — tri grafy a spoločný dashboard.
- `reporting/create_charts.ps1` — regenerovanie grafov priamo z CSV bez ďalších Python balíkov.

## 1. Predpoklady a pripojenie

Potrebný je PostgreSQL, jeho klient `psql` a dbt s PostgreSQL adaptérom (`dbt-postgres`). V termináli PowerShell prejdite do priečinka `Uloha11b` a pripravte profil:

```powershell
python -m pip install dbt-postgres
Copy-Item profiles.yml.example profiles.yml
$env:DBT_PASSWORD = 'heslo_k_postgres'
```

Profil používa predvolené pripojenie `localhost:5432` a používateľa `postgres`. Hostiteľa, port a používateľa možno nastaviť premennými `DBT_HOST`, `DBT_PORT` a `DBT_USER`. Heslo nastavte cez `DBT_PASSWORD`; súbor `profiles.yml` je v `.gitignore`.

## 2. Extract + Load: Bronze

Spustite z koreňového priečinka `Uloha11b`, aby relatívne cesty v príkazoch `\copy` ukazovali na CSV:

```powershell
psql -U postgres -f ingestion/01_create_bronze.sql
```

Skript vytvorí databázu `amazonbooks_dbt`, schému `bronze`, päť textových tabuliek a načíta CSV v transakcii. Vstupné hodnoty ostávajú v Bronze ako text, aby chybný formát jednej hodnoty neprerušil načítanie. Pri opakovanom načítaní sa tabuľky vyprázdnia; identifikátor `source_row_id` v tabuľke ratingov sa znovu vytvorí v poradí riadkov CSV.

## 3. Transform: dbt Silver + Gold

```powershell
dbt --profiles-dir . debug
dbt --profiles-dir . build
```

`dbt build` spustí modely, snapshoty a testy v poradí závislostí. Schémy sú pomenované `silver`, `gold`, `history` a `reporting` vďaka makru `generate_schema_name`.

### Grain a dimenzie

Jeden riadok `gold.fact_rating` predstavuje jedno zdrojové hodnotenie (grain: rating). Fakty obsahujú hodnotu 1–5, ISBN, používateľský surrogate key a kľúče dátumu a času. Dimenzie sú kniha, používateľ, povolanie, vzdelanie, dátum a čas.

`dim_user` je SCD Type 2 dimenzia: zmeny mena, veku, pohlavia, povolania alebo vzdelania sa zachytávajú snapshotom a verzie majú `valid_from`, `valid_to` a `is_current`. Faktová tabuľka sa pripája k aktuálnej verzii používateľa, pretože dataset neposkytuje historické verzie používateľov. Ak sa zdrojový profil zmení, pred ďalším zostavením faktov treba najprv spustiť `dbt snapshot`; historické ratingy nemožno bez historických zdrojových údajov spätne priradiť k vtedajšiemu profilu.

V `stg_books` sa ISBN deduplikuje deterministicky. Rok vydania sa pretypuje iba pri štvormiestnom roku od 1000 po aktuálny rok; prázdne, nečíselné, nulové a budúce roky sa nastavia na `NULL`. Hodnotenie má stabilný identifikátor zdrojového riadka `source_row_id`; po opätovnom načítaní Bronze sa môže zmeniť, ak sa zmení poradie vstupných riadkov.

## 4. Vizualizácie a reporty

Reportovacie dbt modely obsahujú rovnaké agregácie ako priložené obrázky:

1. Priemerné hodnotenie a počet hodnotení podľa roka — `report_ratings_by_year`.
2. Desať najčastejšie hodnotených kníh — `report_top_books`.
3. Priemerné hodnotenie podľa dosiahnutého vzdelania — `report_rating_by_education`.

PNG obrázky sú v `reporting/charts/`; spoločný súbor `amazonbooks_dashboard.png` obsahuje všetky tri grafy. Znovu ich vytvoríte z CSV:

```powershell
powershell -ExecutionPolicy Bypass -File reporting/create_charts.ps1
```

Grafy sú samostatné prezentačné PNG vytvorené priamo zo zdrojových CSV. Autoritatívne agregácie v databáze sú dbt report modely uvedené vyššie.

![AmazonBooks dashboard](reporting/charts/amazonbooks_dashboard.png)

## ERD Gold modelu

![ERD AmazonBooks Star model](erd/amazonbooks_star.png)
