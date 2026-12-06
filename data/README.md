# Dataset

`raw/personal_finance.csv` - 75,000 personal-finance transactions from 5,000 users.

## Provenance (synthetic)

The dataset is **synthetic/generated**:

- Expense categories are close to uniform (~300M NGN each).
- `savings_goal_met` is almost evenly split (Yes 24,902 / No 25,104 / N/A 24,994).
- Dates span exactly 2021-01-01 to 2024-01-01.

Results demonstrate analytical method only, not real financial behaviour.
There are no email/name fields - only pseudonymous `user_id` - so privacy risk is low.
`raw/personal_finance.xlsx` is the source workbook.

## Columns

transaction_id, user_id, transaction_date, month, year, transaction_type,
category, amount_ngn, description, payment_method, bank, savings_goal_met,
budget_category, notes.

## License

Same as the project (MIT). Synthetic data may be reused freely.