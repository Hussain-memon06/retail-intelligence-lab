# Retail Intelligence Lab

If a retail manager sees sales rise, did customers place more orders or spend more per order? This project investigates that question by month and country. The first reporting decision is what to count as an order and which transaction lines belong in sales.

## Power BI Sales Overview

![Power BI dashboard showing November 2011 sales, orders, average order value, and a monthly sales trend](sales-overview.png)

**November 2011 sales reached £1.51 million, up 30.7% from October.** Orders rose from 2,040 to 2,769, while average order value fell from £566.17 to £545.14. More orders drove the increase.

The chart covers December 2009 through November 2011. December 2011 is excluded from the trend because the dataset covers only its first nine days.

[Monthly reporting SQL](sql/04_monthly_sales.sql) · [Monthly data used in Power BI](data/monthly_sales.csv)

## Data and method

Daqing Chen’s *Online Retail II* (2012) records transactions for a UK online retailer from 1 December 2009 to 9 December 2011. Prices are in pounds sterling. The project combines the two original Excel sheets into a CSV, preserving the eight source columns and missing customer IDs. [UCI dataset and workbook](https://doi.org/10.24432/C5CG6D) · [CC BY 4.0 license](https://creativecommons.org/licenses/by/4.0/)

The [pandas notebook](notebooks/01_data_check.ipynb) explores prices, cancellations and adjustments, then calculates provisional monthly and country summaries for the 2010–2011 sheet. The [PostgreSQL schema](sql/01_create_retail_transactions.sql), [invoice counts](sql/02_invoice_counts.sql) and [data checks](sql/03_data_quality_checks.sql) cover the combined export.

The two sheets contain **1,067,371 invoice lines** and **53,628 distinct invoice references**. For example, invoice `489434` has eight different stock codes. Counting rows would count that invoice eight times. Distinct references also include cancellations and accounting adjustments, so a sales order count needs an inclusion rule.

## Verified finding — a positive adjustment passed the sales filter

The provisional sales rule kept lines with positive quantity and positive price. On the **2010–2011 worksheet**, invoice `A563185` passed both tests. Its description was `Adjust bad debt`, its quantity was 1 and its price was £11,062.06.

| 2010–2011 worksheet rule | Lines included | Sum of quantity × price |
| --- | ---: | ---: |
| Positive quantity and positive price | 530,105 | £10,666,702.544 |
| Same rule, excluding lines labelled `Adjust bad debt` | 530,104 | £10,655,640.484 |

That one exclusion lowers this provisional total by **£11,062.06**. Across **both worksheets**, six lines carry the label. Five have negative amounts and one has a positive amount. Their signed sum is **−£147,614.08**. The first figure measures a change under a specific sales rule. The second totals all six accounting entries.

## Reproduce the finding

1. Download `online_retail_II.xlsx` from UCI into `data/raw/`. Install the Python packages in `requirements.txt`. Run the notebook with `notebooks/` as its working directory, through the final CSV export cell. That cell writes customer IDs as nullable integers.
2. For the two rows of the comparison table, run this in the same notebook after the analysis cells. `sales_lines_2010_2011` applies the positive-quantity and positive-price rule. `order_lines` applies it after excluding the labelled adjustments.

```python
for lines in (sales_lines_2010_2011, order_lines):
    print(len(lines), round(lines["Revenue"].sum(), 3))
```

3. For the two-year check, start `psql` from the repository root in a new, empty database. Create the table and import the combined CSV once. If the table is already loaded, go straight to the query.

```text
\i sql/01_create_retail_transactions.sql
\copy retail_transactions (invoice, stock_code, description, quantity, invoice_date, price, customer_id, country) FROM 'data/raw/retail_transactions.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')
```

```sql
SELECT COUNT(*) AS adjustment_lines,
       SUM(quantity * price) AS net_adjustment_gbp
FROM retail_transactions
WHERE description = 'Adjust bad debt';
```

Expected result across both sheets: `6` and `-147614.0800`. The row-level query in the [data checks](sql/03_data_quality_checks.sql) shows the six invoice references and their individual amounts.

## Current status

The Power BI Sales Overview is complete. I verified that the two source worksheets share 22,523 identical transaction lines from 1–9 December 2010. The monthly SQL counts that overlap once and produces the sales, order counts, and average order values used in the report.
