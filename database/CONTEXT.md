# database - schema, seed data and practice queries

One job: hold the SQL that builds and explores `db_ban_hang_ai`. The app never reads these files. You run them in a SQL client, or `npm run db:reset` runs the first two.

## Run order

| Order | File | What it changes |
|---|---|---|
| 1 | `schema.sql` | **Drops the whole database**, then creates the tables |
| 2 | `seed.sql` | **Empties all tables**, then loads sample data, indexes and extra tables |
| 3 | `queries/` | see below |

## Practice queries

| File | What it changes besides reading |
|---|---|
| `queries/all_parts.sql` | creates or replaces views |
| `queries/sheet_2.sql` | nothing |
| `queries/sheet_3.sql` | adds column `ram_gb` to `san_pham` and fills it |
| `queries/sheet_4.sql` | replaces view `vw_personalized_recommendation` (also in `all_parts.sql`; the last run wins) |
| `queries/sheet_5.sql` | drops, creates and fills `comment_sentiment_rule` |
| `queries/sheet_6.sql` | creates and drops schema `sheet6_demo` |
| `queries/sheet_8.sql` | creates and drops schema `sheet8_demo` |

There is no sheet 7.

## Check
After step 2, the first query in `queries/all_parts.sql` (section 0) returns a count above zero in every column.
