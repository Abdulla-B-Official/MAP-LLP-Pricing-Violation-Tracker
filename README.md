# MAP & LLP Pricing Violation Analysis

![Python](https://img.shields.io/badge/Python-3.x-3776AB?style=flat&logo=python&logoColor=white)
![SQL](https://img.shields.io/badge/SQL-Database-4479A1?style=flat&logo=postgresql&logoColor=white)
![Jupyter](https://img.shields.io/badge/Jupyter-Notebook-F37626?style=flat&logo=jupyter&logoColor=white)
![Pandas](https://img.shields.io/badge/Pandas-Data%20Analysis-150458?style=flat&logo=pandas&logoColor=white)
![Status](https://img.shields.io/badge/Status-Active-2EA44F?style=flat)

A data and analytics workflow for detecting Minimum Advertised Price (MAP) and Lowest / Limited List Price (LLP) violations across sellers, SKUs, price lists, and promotions.

## Project Structure

### Data Tables (`*.csv`)
- **`SKU_Table.csv`** – Master product catalog with SKU identifiers, product attributes, and baseline pricing thresholds (MAP / LLP).
- **`Category_Mapping_Table.csv`** – Maps SKUs or products to categories and hierarchies.
- **`Price_List_Table.csv`** – Reference price lists across channels, regions, or tiers.
- **`PL_Table.csv`** – Product line (PL) reference or mapping table.
- **`Promotion_Table.csv`** – Active or historical promotional periods, discounts, and exceptions.
- **`Seller_Data.csv`** – Observed seller pricing, listings, and marketplace activity.
- **`Seller_Mapping_Table.csv`** – Standardizes seller names, IDs, channels, and authorized/unauthorized status.
- **`Violation_Table.csv`** – Output or summary table of detected MAP/LLP pricing violations.

### Scripts, Notebooks & Templates
- **`SQL-Database_SetUp.sql`** – SQL DDL/DML script to create tables, load data, and query or flag pricing violations.
- **`Python-Map_Project.ipynb`** – Jupyter Notebook for data cleaning, joining tables, violation detection logic, and analysis/reporting.
- **`Violation_Email.docx`** – Notice/email template for communicating pricing violations to sellers or internal stakeholders.

## Typical Workflow

1. **Database Setup:** Run `SQL-Database_SetUp.sql` to initialize the schema and load the CSV datasets (or load them directly in Python).
2. **Data Prep & Violation Detection:** Open `Python-Map_Project.ipynb` to normalize seller and category mappings, apply price list and promotion rules, compare observed prices against MAP/LLP thresholds, and export/update `Violation_Table.csv`.
3. **Outreach & Reporting:** Review flagged rows in `Violation_Table.csv` and generate notices using `Violation_Email.docx`.

## Prerequisites

- Python 3.x with `pandas`, `numpy`, and `jupyter` (plus any database connector if running SQL from Python)
- A SQL database engine (e.g., SQLite, PostgreSQL, MySQL, or SQL Server) if executing `SQL-Database_SetUp.sql` directly
- Microsoft Word, LibreOffice Writer, or `python-docx` to view or populate `Violation_Email.docx`
