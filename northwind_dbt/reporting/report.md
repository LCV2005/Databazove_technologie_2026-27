# Northwind — reporting a vizualizácie

Databáza: `northwind_dbt`  
Nástroj: pgAdmin 4 — Query Tool a Graph Visualiser

Nasledujúce grafy zobrazujú tržby vypočítané z dodaných CSV. Pri každom je uvedený SQL dotaz, nastavenie grafu a interpretácia. Obrázky sú PNG vizualizácie vypočítané z rovnakých dát a agregácií ako dotazy.

> **Interpretácia tržieb:** Zdrojové CSV neobsahujú zľavy ani historické ceny v čase objednávky. Tržba je preto odhad `quantity * unit_price`, nie potvrdená suma faktúry. Zdroj neuvádza menu, preto hodnoty nemajú označenie meny.

## 1. Mesačný vývoj tržieb

**Typ grafu:** Line Chart  
**Os X:** `month_start`  
**Os Y:** `revenue`

```sql
SELECT month_start, revenue, order_count
FROM reporting.report_monthly_sales
ORDER BY month_start;
```

![Mesačné tržby od júla 1996 do februára 1997](charts/monthly_sales.png)

Najvyššie mesačné tržby sú v januári 1997 (**83 400,47**). Najnižšie sú v auguste 1996 (**33 285,49**). Február 1997 dosiahol **19 978,91** pri 11 objednávkach, ale údaje končia 12. februára; ide teda o neúplný mesiac, ktorý nemožno priamo porovnávať s celými mesiacmi.

## 2. Tržby podľa produktovej kategórie

**Typ grafu:** Bar Chart  
**Os X:** `category_name`  
**Os Y:** `revenue`

```sql
SELECT category_name, revenue, units_sold
FROM reporting.report_category_sales
ORDER BY revenue DESC;
```

![Tržby podľa produktovej kategórie](charts/category_sales.png)

Najvyššie tržby má kategória **Beverages (99 464,50)**, nasledujú **Dairy Products (69 921,00)**. Najnižšie sú **Grains/Cereals (22 327,75)**. Metrika `units_sold` umožňuje porovnať objem predaja a zistiť, či tržby súvisia s väčším počtom kusov alebo s vyššou jednotkovou cenou.

## 3. Desať zákazníkov s najvyššími tržbami

**Typ grafu:** Bar Chart  
**Os X:** `customer_name`  
**Os Y:** `revenue`

```sql
SELECT customer_name, country, revenue, order_count
FROM reporting.report_customer_sales
ORDER BY revenue DESC
LIMIT 10;
```

![Top 10 zákazníkov podľa tržieb](charts/top_customers.png)

Zákazník **Ernst Handel** je prvý s tržbami **35 631,21** z 10 objednávok. **Mère Paillarde** je druhý s **23 362,60** z 5 objednávok. Počet objednávok pomáha rozlíšiť zákazníkov s častými nákupmi od zákazníkov s menším počtom objednávok s vysokou hodnotou.

## Vytvorenie grafov v pgAdmin

1. V pgAdmin sa pripojte k databáze `northwind_dbt`.
2. Otvorte **Query Tool**, vložte a spustite príslušný SQL dotaz.
3. V paneli výsledkov otvorte **Graph Visualiser**.
4. Vyberte uvedený typ grafu, nastavte osi X a Y a kliknite na **Generate**.
5. Graf možno uložiť cez tlačidlo **Download** v Graph Visualiser.
