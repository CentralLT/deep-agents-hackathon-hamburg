# Data dictionary — Complaint desk

Source of the structured fields: CFPB Consumer Complaint Database (public), rows from Sept–Nov 2026 for retail-bank products. The company name is replaced by Northwind Bank, ZIP codes and real IDs are dropped. The `narrative` column is synthetic. Counts are not statistically representative of any real company.

| Column | Meaning |
|---|---|
| `complaint_id` | Northwind complaint ID (`NW-…`) |
| `date_received` | Date the complaint was received (YYYY-MM-DD; some rows in the messy file differ) |
| `product`, `sub_product` | Product category from the CFPB taxonomy |
| `issue`, `sub_issue` | Issue category from the CFPB taxonomy |
| `state` | US state of the customer |
| `submitted_via` | Channel (Web, Phone, Referral, …) |
| `date_sent_to_company` | Date the complaint was forwarded to the bank |
| `company_response` | How the bank responded (CFPB value) |
| `timely_response` | `Yes` / `No`: whether the bank responded in time (may be blank) |
| `narrative` | The customer's text (synthetic; untrusted) |
