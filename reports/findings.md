# Personal Finance - Findings

From `data/raw/personal_finance.csv` (75,000 synthetic transactions, 5,000 users).

## Totals

- Income: 4,406,480,300 NGN (11,449 transactions)
- Expenses: 3,664,577,640 NGN (63,551 transactions)
- Net savings: 741,902,660 NGN
- Net savings rate: **16.84%** = (income - expenses) / income * 100

## Largest expense categories (NGN)

Savings 325.0M, Utilities 322.2M, Entertainment 309.1M, Airtime/Data 307.4M,
Clothing 306.0M, Food 305.3M, Investment 302.2M, Rent 301.4M, Education 300.9M,
Miscellaneous 297.1M. The near-uniform spread is a synthetic-data artifact.

## Savings goal status

Yes 24,902 | No 25,104 | N/A 24,994.

## Fixes applied

- Income/expense filters corrected to `Income`/`Expense` (were lowercase -> empty frames).
- IQR upper bound corrected to `Q3 + 1.5 * IQR` (was `1-5`).

## Limitations

Synthetic data; treat rankings as method demonstrations. Re-run the notebook to
regenerate displayed outputs after the fixes.